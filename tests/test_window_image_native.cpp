// Compares the window image and the PNG writer of ForVtk with VTK.
// Without an argument no window is needed. "window" uses a real window.
#include <vtkActor.h>
#include <vtkCamera.h>
#include <vtkCellArray.h>
#include <vtkErrorCode.h>
#include <vtkImageData.h>
#include <vtkNew.h>
#include <vtkOutputWindow.h>
#include <vtkPNGReader.h>
#include <vtkPNGWriter.h>
#include <vtkPointData.h>
#include <vtkPoints.h>
#include <vtkPolyData.h>
#include <vtkPolyDataMapper.h>
#include <vtkProperty.h>
#include <vtkRenderWindow.h>
#include <vtkRenderWindowInteractor.h>
#include <vtkRenderer.h>
#include <vtkSmartPointer.h>
#include <vtkTextActor.h>
#include <vtkUnsignedCharArray.h>
#include <vtkWeakPointer.h>
#include <vtkWindowToImageFilter.h>

#include <windows.h>

#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <filesystem>
#include <fstream>
#include <iterator>
#include <string>

#define API extern "C" __declspec(dllimport)
API void* vtkWindowToImageFilter_New();
API void vtkWindowToImageFilter_SetInput(void*, void*);
API void vtkWindowToImageFilter_SetScale(void*, int, int);
API void vtkWindowToImageFilter_GetScale(void*, int*);
API void vtkWindowToImageFilter_SetFixBoundary(void*, int);
API int vtkWindowToImageFilter_GetFixBoundary(void*);
API void vtkWindowToImageFilter_SetReadFrontBuffer(void*, int);
API int vtkWindowToImageFilter_GetReadFrontBuffer(void*);
API void vtkWindowToImageFilter_SetShouldRerender(void*, int);
API int vtkWindowToImageFilter_GetShouldRerender(void*);
API void vtkWindowToImageFilter_SetInputBufferTypeToRGB(void*);
API void vtkWindowToImageFilter_SetInputBufferTypeToRGBA(void*);
API int vtkWindowToImageFilter_GetInputBufferType(void*);
API int vtkWindowToImageFilter_Update(void*);
API void* vtkWindowToImageFilter_GetOutput(void*);
API void* vtkPNGWriter_New();
API void vtkPNGWriter_SetFileName(void*, const char*);
API void vtkPNGWriter_SetInputData(void*, void*);
API void vtkPNGWriter_SetCompressionLevel(void*, int);
API int vtkPNGWriter_GetCompressionLevel(void*);
API int vtkPNGWriter_Write(void*);
API int vtkPNGWriter_GetErrorCode(void*);

namespace {
void check(bool ok, const std::string& what) {
    if (ok) return;
    std::printf("FAILED: %s\n", what.c_str());
    std::fflush(stdout);
    std::exit(1);
}

// Counts the messages of VTK. Without it Windows shows them in a window.
class Messages : public vtkOutputWindow {
public:
    static Messages* New() { return new Messages; }
    int count = 0;
    void DisplayText(const char* text) override {
        ++count;
        std::printf("%s", text);
    }
};

using Filter = vtkSmartPointer<vtkWindowToImageFilter>;
using Writer = vtkSmartPointer<vtkPNGWriter>;
using Image = vtkSmartPointer<vtkImageData>;
Filter bridge_filter() {
    return Filter::Take(static_cast<vtkWindowToImageFilter*>(vtkWindowToImageFilter_New()));
}
Writer bridge_writer() { return Writer::Take(static_cast<vtkPNGWriter*>(vtkPNGWriter_New())); }
Image bridge_output(vtkWindowToImageFilter* f) { return Image::Take(static_cast<vtkImageData*>(vtkWindowToImageFilter_GetOutput(f))); }

Image make_image(int type, int components, int nx = 7, int ny = 5, int nz = 1) {
    auto image = Image::New();
    image->SetDimensions(nx, ny, nz);
    image->AllocateScalars(type, components);
    auto* scalars = image->GetPointData()->GetScalars();
    for (vtkIdType i = 0; i < scalars->GetNumberOfTuples(); ++i)
        for (int c = 0; c < components; ++c) scalars->SetComponent(i, c, static_cast<double>((i * 37 + c * 91) % 251));
    return image;
}

std::string bytes(const std::string& name) {
    std::ifstream file(std::filesystem::u8path(name), std::ios::binary);
    return { std::istreambuf_iterator<char>(file), std::istreambuf_iterator<char>() };
}

bool same(vtkImageData* a, vtkImageData* b) {
    auto* x = a->GetPointData()->GetScalars();
    auto* y = b->GetPointData()->GetScalars();
    if (!x || !y || std::memcmp(a->GetDimensions(), b->GetDimensions(), 3 * sizeof(int)) != 0) return false;
    if (x->GetDataType() != y->GetDataType() || x->GetNumberOfComponents() != y->GetNumberOfComponents()) return false;
    const auto size = static_cast<std::size_t>(x->GetNumberOfValues()) * x->GetDataTypeSize();
    return size > 0 && size == static_cast<std::size_t>(y->GetNumberOfValues()) * y->GetDataTypeSize() &&
        std::memcmp(x->GetVoidPointer(0), y->GetVoidPointer(0), size) == 0;
}

// Write with both, compare the files, and read the file again.
void check_file(vtkImageData* image, const std::string& name, int level) {
    const std::string mine = name + ".png", theirs = name + "_vtk.png";
    std::filesystem::remove(std::filesystem::u8path(mine));
    std::filesystem::remove(std::filesystem::u8path(theirs));
    Writer writer = bridge_writer();
    vtkPNGWriter_SetFileName(writer, mine.c_str());
    vtkPNGWriter_SetInputData(writer, image);
    vtkPNGWriter_SetCompressionLevel(writer, level);
    check(vtkPNGWriter_Write(writer) == 1 && vtkPNGWriter_GetErrorCode(writer) == 0, name + ": write");
    vtkNew<vtkPNGWriter> native;
    native->SetFileName(theirs.c_str());
    native->SetInputData(image);
    native->SetCompressionLevel(level);
    native->Write();
    const std::string data = bytes(mine);
    check(data.size() > 8 && data == bytes(theirs), name + ": file bytes");
    vtkNew<vtkPNGReader> reader;
    reader->SetFileName(mine.c_str());
    reader->Update();
    check(same(image, reader->GetOutput()), name + ": pixels in the file");
}

void check_filter_values(Messages* messages) {
    Filter f = bridge_filter();
    vtkNew<vtkWindowToImageFilter> plain;
    int scale[2] = { 0, 0 };
    vtkWindowToImageFilter_GetScale(f, scale);
    check(std::string(f->GetClassName()) == "vtkWindowToImageFilter", "class");
    check(scale[0] == 1 && scale[1] == 1, "default scale");
    check(vtkWindowToImageFilter_GetReadFrontBuffer(f) == plain->GetReadFrontBuffer(), "default front buffer");
    check(vtkWindowToImageFilter_GetShouldRerender(f) == plain->GetShouldRerender(), "default rerender");
    check((vtkWindowToImageFilter_GetFixBoundary(f) != 0) == plain->GetFixBoundary(), "default boundary");
    check(vtkWindowToImageFilter_GetInputBufferType(f) == plain->GetInputBufferType(), "default buffer");
    vtkWindowToImageFilter_SetScale(f, 3, 2);
    vtkWindowToImageFilter_SetFixBoundary(f, 1);
    vtkWindowToImageFilter_SetReadFrontBuffer(f, 0);
    vtkWindowToImageFilter_SetShouldRerender(f, 0);
    vtkWindowToImageFilter_SetInputBufferTypeToRGBA(f);
    check(f->GetScale()[0] == 3 && f->GetScale()[1] == 2 && f->GetFixBoundary() && !f->GetReadFrontBuffer() &&
        !f->GetShouldRerender() && f->GetInputBufferType() == VTK_RGBA, "values");
    vtkWindowToImageFilter_SetInputBufferTypeToRGB(f);
    check(f->GetInputBufferType() == VTK_RGB, "RGB");
    vtkWindowToImageFilter_SetInput(f, nullptr);
    check(vtkWindowToImageFilter_Update(f) == 0 && bridge_output(f)->GetNumberOfPoints() == 0, "no window");
    check(vtkWindowToImageFilter_Update(nullptr) == 0 && !vtkWindowToImageFilter_GetOutput(nullptr), "null filter");
    check(messages->count == 0, "messages");
}

void check_writer(Messages* messages) {
    for (int components = 1; components <= 4; ++components) {
        check_file(make_image(VTK_UNSIGNED_CHAR, components), "image_8bit_" + std::to_string(components), 5);
        check_file(make_image(VTK_UNSIGNED_SHORT, components), "image_16bit_" + std::to_string(components), 9);
    }
    check_file(make_image(VTK_UNSIGNED_CHAR, 3), "image_level_0", 0);
    check_file(make_image(VTK_UNSIGNED_CHAR, 3), "image_\xC5\x9F\xC4\x9F\xC4\xB1 1", 5); // UTF-8 and a space
    check(GetFileAttributesW(L"image_\u015F\u011F\u0131 1.png") != INVALID_FILE_ATTRIBUTES, "UTF-8 name on the disk");
    check_file(make_image(VTK_UNSIGNED_CHAR, 3, 1, 1), "image_one_pixel", 5);

    Writer w = bridge_writer();
    vtkNew<vtkPNGWriter> plain;
    check(vtkPNGWriter_GetCompressionLevel(w) == plain->GetCompressionLevel(), "default level");
    vtkPNGWriter_SetCompressionLevel(w, 99);
    check(vtkPNGWriter_GetCompressionLevel(w) == 9, "highest level");
    vtkPNGWriter_SetCompressionLevel(w, -1);
    check(vtkPNGWriter_GetCompressionLevel(w) == 0, "lowest level");

    auto good = make_image(VTK_UNSIGNED_CHAR, 3);
    vtkPNGWriter_SetInputData(w, good);
    check(vtkPNGWriter_Write(w) == 0 && vtkPNGWriter_GetErrorCode(w) == vtkErrorCode::NoFileNameError, "no name");
    vtkPNGWriter_SetFileName(w, "");
    check(vtkPNGWriter_Write(w) == 0 && vtkPNGWriter_GetErrorCode(w) == vtkErrorCode::NoFileNameError, "empty name");

    // Refused images leave an old file as it is.
    vtkPNGWriter_SetFileName(w, "image_keep.png");
    check(vtkPNGWriter_Write(w) == 1 && vtkPNGWriter_GetErrorCode(w) == 0, "write after an error");
    const std::string kept = bytes("image_keep.png");
    auto bare = Image::New();
    bare->SetDimensions(4, 3, 1);
    auto few = Image::New();
    few->SetDimensions(4, 3, 1);
    vtkNew<vtkUnsignedCharArray> two;
    two->SetNumberOfComponents(3);
    two->SetNumberOfTuples(2);
    few->GetPointData()->SetScalars(two);
    for (Image bad : { Image::New(), bare, few, make_image(VTK_FLOAT, 3), make_image(VTK_UNSIGNED_CHAR, 5),
             make_image(VTK_UNSIGNED_CHAR, 3, 4, 4, 2) }) {
        vtkPNGWriter_SetInputData(w, bad);
        check(vtkPNGWriter_Write(w) == 0 && vtkPNGWriter_GetErrorCode(w) == vtkErrorCode::FileFormatError, "bad image");
    }
    check(bytes("image_keep.png") == kept, "old file");
    Writer none = bridge_writer();
    vtkPNGWriter_SetFileName(none, "image_none.png");
    check(vtkPNGWriter_Write(none) == 0 && GetFileAttributesA("image_none.png") == INVALID_FILE_ATTRIBUTES, "no image");
    check(messages->count == 0, "messages of refused calls");

    vtkPNGWriter_SetInputData(w, good);
    for (const char* name : { "no/such/directory/x.png", ".", "image_bad|name.png" }) {
        vtkPNGWriter_SetFileName(w, name);
        check(vtkPNGWriter_Write(w) == 0 && vtkPNGWriter_GetErrorCode(w) == vtkErrorCode::CannotOpenFileError, name);
    }
    check(messages->count > 0, "VTK writes a message");
    SetFileAttributesA("image_keep.png", FILE_ATTRIBUTE_READONLY);
    vtkPNGWriter_SetFileName(w, "image_keep.png");
    const int written = vtkPNGWriter_Write(w);
    SetFileAttributesA("image_keep.png", FILE_ATTRIBUTE_NORMAL);
    check(written == 0 && bytes("image_keep.png") == kept, "read-only file");
    check(vtkPNGWriter_Write(w) == 1, "write after the errors");
    check(vtkPNGWriter_Write(nullptr) == 0 && vtkPNGWriter_GetErrorCode(nullptr) == 0, "null writer");

    vtkWeakPointer<vtkImageData> watch = good;
    good = nullptr;
    check(watch != nullptr, "the writer keeps the image");
    w = nullptr;
    check(watch == nullptr, "the image is released");
}

struct Scene {
    vtkNew<vtkRenderWindow> window;
    vtkNew<vtkRenderer> renderer, inset;
    explicit Scene(bool offscreen) {
        vtkNew<vtkPoints> points;
        points->InsertNextPoint(-1, -1, 0);
        points->InsertNextPoint(1, -0.8, 0.5);
        points->InsertNextPoint(0.2, 1, -0.5);
        vtkNew<vtkCellArray> cells;
        const vtkIdType ids[3] = { 0, 1, 2 };
        cells->InsertNextCell(3, ids);
        vtkNew<vtkPolyData> mesh;
        mesh->SetPoints(points);
        mesh->SetPolys(cells);
        vtkNew<vtkPolyDataMapper> mapper;
        mapper->SetInputData(mesh);
        vtkNew<vtkActor> actor;
        actor->SetMapper(mapper);
        actor->GetProperty()->SetColor(0.9, 0.3, 0.1);
        actor->GetProperty()->EdgeVisibilityOn();
        vtkNew<vtkTextActor> text;
        text->SetInput("ForVtk");
        text->SetPosition(12, 14);
        renderer->AddActor(actor);
        renderer->AddActor(text);
        renderer->SetBackground(0.1, 0.2, 0.4);
        renderer->GetActiveCamera()->Azimuth(20);
        renderer->ResetCamera();
        inset->AddActor(actor);
        inset->SetBackground(0.4, 0.4, 0.1);
        inset->SetViewport(0.7, 0.7, 1, 1);
        window->AddRenderer(renderer);
        window->AddRenderer(inset);
        window->SetSize(211, 157); // odd numbers show errors of the row length
        window->SetOffScreenRendering(offscreen);
    }
};

void check_images(bool offscreen) {
    Scene scene(offscreen);
    const std::string where = offscreen ? "offscreen" : "window";
    const double angle = scene.renderer->GetActiveCamera()->GetViewAngle();
    vtkCamera* camera = scene.renderer->GetActiveCamera();
    const int scales[4][2] = { { 1, 1 }, { 2, 2 }, { 3, 1 }, { 1, 4 } };
    for (int rgba = 0; rgba < 2; ++rgba)
        for (int front = 0; front < 2; ++front)
            for (int fix = 0; fix < 2; ++fix)
                for (const auto& scale : scales) {
                    const std::string name = where + (rgba ? " RGBA" : " RGB") + (front ? " front" : " back") +
                        (fix ? " fix " : " ") + std::to_string(scale[0]) + "x" + std::to_string(scale[1]);
                    Filter mine = bridge_filter();
                    vtkWindowToImageFilter_SetInput(mine, scene.window);
                    vtkWindowToImageFilter_SetScale(mine, scale[0], scale[1]);
                    vtkWindowToImageFilter_SetFixBoundary(mine, fix);
                    vtkWindowToImageFilter_SetReadFrontBuffer(mine, front);
                    if (rgba) vtkWindowToImageFilter_SetInputBufferTypeToRGBA(mine);
                    check(vtkWindowToImageFilter_Update(mine) == 1, name + ": update");
                    vtkNew<vtkWindowToImageFilter> native;
                    native->SetInput(scene.window);
                    native->SetScale(scale[0], scale[1]);
                    native->SetFixBoundary(fix != 0);
                    native->SetReadFrontBuffer(front);
                    if (rgba) native->SetInputBufferTypeToRGBA();
                    native->Update();
                    Image image = bridge_output(mine);
                    const int* size = scene.window->GetSize();
                    check(size[0] == 211 && size[1] == 157, name + ": window size");
                    check(image->GetDimensions()[0] == 211 * scale[0] && image->GetDimensions()[1] == 157 * scale[1] &&
                        image->GetNumberOfScalarComponents() == (rgba ? 4 : 3), name + ": image size");
                    check(same(image, native->GetOutput()), name + ": pixels");
                    check(scene.renderer->GetActiveCamera() == camera && camera->GetViewAngle() == angle, name + ": camera");
                    if (scale[0] == 1 && scale[1] == 1) {
                        vtkNew<vtkUnsignedCharArray> pixels;
                        scene.window->Render();
                        if (rgba) scene.window->GetRGBACharPixelData(0, 0, 210, 156, front, pixels);
                        else scene.window->GetPixelData(0, 0, 210, 156, front, pixels);
                        check(std::memcmp(pixels->GetPointer(0), image->GetScalarPointer(),
                                  static_cast<std::size_t>(pixels->GetNumberOfValues())) == 0, name + ": pixels of the window");
                    }
                    if (!front && !fix) check_file(image, "image_" + where + (rgba ? "_rgba_" : "_rgb_") +
                        std::to_string(scale[0]) + std::to_string(scale[1]), 5);
                }
    // Not every pixel is the background: the comparison above is not of empty images.
    Filter f = bridge_filter();
    vtkWindowToImageFilter_SetInput(f, scene.window);
    vtkWindowToImageFilter_Update(f);
    Image image = bridge_output(f);
    const auto* rgb = static_cast<unsigned char*>(image->GetScalarPointer(105, 70, 0));
    check(rgb[0] > rgb[2], where + ": the triangle is in the image");
}

void check_life() {
    vtkWeakPointer<vtkRenderWindow> window_watch;
    vtkWeakPointer<vtkImageData> image_watch;
    Image image;
    {
        Filter f;
        {
            Scene scene(true);
            window_watch = scene.window;
            const int before = scene.window->GetReferenceCount();
            f = bridge_filter();
            vtkWindowToImageFilter_SetInput(f, scene.window);
            check(scene.window->GetReferenceCount() == before + 1, "reference of the window");
        }
        check(window_watch != nullptr, "the filter keeps the window");
        check(vtkWindowToImageFilter_Update(f) == 1, "update without other references");
        image = bridge_output(f);
        image_watch = image;
    }
    check(window_watch == nullptr, "the window is released");
    check(image->GetNumberOfPoints() == 211 * 157, "the image outlives the filter");
    image = nullptr;
    check(image_watch == nullptr, "the image is released");
}

void check_refused(Messages* messages) {
    Scene scene(false);
    scene.window->Render();
    Filter f = bridge_filter();
    vtkWindowToImageFilter_SetInput(f, scene.window);
    check(vtkWindowToImageFilter_Update(f) == 1, "before");
    const auto handle = static_cast<HWND>(scene.window->GetGenericWindowId());
    ShowWindow(handle, SW_SHOWMINNOACTIVE);
    check(scene.window->GetSize()[0] == 0, "minimized size");
    vtkWindowToImageFilter_SetInputBufferTypeToRGBA(f);
    check(vtkWindowToImageFilter_Update(f) == 0, "minimized window");
    Image image = bridge_output(f);
    Writer w = bridge_writer();
    vtkPNGWriter_SetInputData(w, image);
    vtkPNGWriter_SetFileName(w, "image_minimized.png");
    check(vtkPNGWriter_Write(w) == 0, "image of a minimized window");
    ShowWindow(handle, SW_SHOWNOACTIVATE);
    check(vtkWindowToImageFilter_Update(f) == 1 && bridge_output(f)->GetDimensions()[0] == 211, "restored window");
    check(vtkPNGWriter_Write(w) == 1, "the writer follows the image");

    for (int scale : { 20000, 2000000000 }) {
        vtkWindowToImageFilter_SetScale(f, scale, scale);
        check(vtkWindowToImageFilter_Update(f) == 0, "too large");
        check(bridge_output(f)->GetNumberOfPoints() == 0, "no image if too large");
    }
    vtkWindowToImageFilter_SetScale(f, 1, 1);
    check(vtkWindowToImageFilter_Update(f) == 1 && bridge_output(f)->GetDimensions()[1] == 157, "after too large");
    check(messages->count == 0, "messages");
    vtkWindowToImageFilter_SetScale(f, 0, -5);
    check(vtkWindowToImageFilter_Update(f) == 1 && bridge_output(f)->GetDimensions()[0] == 211, "scale below 1");
    check(messages->count > 0, "VTK warns about a scale below 1");
}

// A window that nobody gave a size or rendered, and an interactor before Initialize.
void check_first_picture() {
    for (int offscreen = 0; offscreen < 2; ++offscreen) {
        vtkNew<vtkRenderWindow> window;
        vtkNew<vtkRenderer> renderer;
        renderer->SetBackground(0, 1, 0);
        window->AddRenderer(renderer);
        window->SetOffScreenRendering(offscreen);
        Filter f = bridge_filter();
        vtkWindowToImageFilter_SetInput(f, window);
        check(vtkWindowToImageFilter_Update(f) == 1, "window without a size");
        Image image = bridge_output(f);
        check(image->GetDimensions()[0] == window->GetSize()[0] && image->GetDimensions()[0] > 1, "default size");
        check(static_cast<unsigned char*>(image->GetScalarPointer(5, 5, 0))[1] == 255, "default size: color");
    }
    // Without a new Render: safe for a window that was never rendered, else its present picture.
    for (int offscreen = 0; offscreen < 2; ++offscreen) {
        Scene plain(offscreen != 0);
        Filter f = bridge_filter();
        vtkWindowToImageFilter_SetInput(f, plain.window);
        vtkWindowToImageFilter_SetShouldRerender(f, 0);
        vtkWindowToImageFilter_Update(f);
        plain.window->Render();
        plain.renderer->SetBackground(1, 1, 1);
        f->Modified();
        check(vtkWindowToImageFilter_Update(f) == 1, "copy without Render");
        check(static_cast<unsigned char*>(bridge_output(f)->GetScalarPointer(200, 5, 0))[2] == 102, "present picture");
    }
    // The automatic camera of the first Render, also if the first Render is ours.
    for (int scale = 1; scale < 3; ++scale) {
        Scene ours(true), theirs(true);
        for (Scene* scene : { &ours, &theirs }) {
            scene->renderer->SetActiveCamera(nullptr);
            scene->inset->SetActiveCamera(nullptr);
        }
        Filter mine = bridge_filter();
        vtkWindowToImageFilter_SetInput(mine, ours.window);
        vtkWindowToImageFilter_SetScale(mine, scale, scale);
        check(vtkWindowToImageFilter_Update(mine) == 1, "first Render");
        theirs.window->Render();
        vtkNew<vtkWindowToImageFilter> native;
        native->SetInput(theirs.window);
        native->SetScale(scale, scale);
        native->Update();
        check(same(bridge_output(mine), native->GetOutput()), "camera of the first Render");
    }
    Scene scene(false);
    vtkNew<vtkRenderWindowInteractor> interactor;
    interactor->SetRenderWindow(scene.window);
    Filter f = bridge_filter();
    vtkWindowToImageFilter_SetInput(f, scene.window);
    check(vtkWindowToImageFilter_Update(f) == 1, "before Initialize");
    Image image = Image::New();
    image->DeepCopy(bridge_output(f));
    check(static_cast<unsigned char*>(image->GetScalarPointer(200, 5, 0))[2] == 102, "before Initialize: color");
    interactor->Initialize();
    f->Modified();
    check(vtkWindowToImageFilter_Update(f) == 1 && same(image, bridge_output(f)), "after Initialize");
}
}

int main(int argc, char** argv) {
    vtkNew<Messages> messages;
    vtkOutputWindow::SetInstance(messages);
    if (argc > 1 && std::string(argv[1]) == "window") {
        check_images(true);
        check_images(false);
        check_life();
        check_first_picture();
        check(messages->count == 0, "messages of the images");
        check_refused(messages);
    } else {
        check_filter_values(messages);
        check_writer(messages);
    }
    std::printf("WINDOW_IMAGE_NATIVE_PASS\n");
    return 0;
}
