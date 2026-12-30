#include <vtkImageData.h>
#include <vtkObjectFactory.h>
#include <vtkPointData.h>
#include <vtkRenderWindow.h>
#include <vtkRenderWindowInteractor.h>
#include <vtkRenderer.h>
#include <vtkRendererCollection.h>
#include <vtkSmartPointer.h>
#include <vtkWindowToImageFilter.h>

#include <cstdint>
#include <limits>
#include <new>

#ifdef _WIN32
#define FV_API __declspec(dllexport)
#else
#define FV_API
#endif

namespace {
// VTK 9.6 renders through the interactor of the window. Before Initialize this
// does nothing, and the image is black or old. Then render the window itself.
class WindowImage final : public vtkWindowToImageFilter {
public:
    static WindowImage* New();
protected:
    void Render() override {
        auto* window = vtkRenderWindow::SafeDownCast(this->Input);
        auto* interactor = window ? window->GetInteractor() : nullptr;
        if (interactor && !interactor->GetEnabled()) window->Render();
        else this->Superclass::Render();
    }
private:
    using Superclass = vtkWindowToImageFilter;
};
vtkStandardNewMacro(WindowImage);

vtkWindowToImageFilter* filter_of(void* p) { return static_cast<vtkWindowToImageFilter*>(p); }

// The first Render of a renderer without a camera makes one that sees all actors.
// The filter makes the camera earlier, and then this step would be missing.
void prepare_cameras(vtkRenderWindow* window) {
    if (!window) return;
    auto* renderers = window->GetRenderers();
    vtkCollectionSimpleIterator position;
    renderers->InitTraversal(position);
    while (auto* renderer = renderers->GetNextRenderer(position))
        if (!renderer->IsActiveCameraCreated()) renderer->ResetCamera();
}

// VTK does not check these: a minimized window has no pixels, and an image that
// does not fit in memory throws an exception.
bool can_capture(vtkWindowToImageFilter* filter) {
    auto* window = filter->GetInput();
    if (!window) return false;
    // Before the first Render a window without SetSize has no size.
    if (!window->GetMapped() && window->GetSize()[0] < 1) window->Render();
    const int* size = window->GetSize();
    const int* scale = filter->GetScale();
    if (!size || size[0] < 1 || size[1] < 1) return false;
    const std::int64_t components = filter->GetInputBufferType() == VTK_RGBA ? 4 : 3;
    const std::int64_t line = components * size[0] * (scale[0] > 1 ? scale[0] : 1);
    const std::int64_t height = static_cast<std::int64_t>(size[1]) * (scale[1] > 1 ? scale[1] : 1);
    const std::int64_t tile = components * size[0] * size[1];
    constexpr std::int64_t limit = std::numeric_limits<int>::max();
    if (line > limit || height > limit || tile > limit) return false;
    char* memory = new (std::nothrow) char[static_cast<std::size_t>(line * height + tile)];
    const bool fits = memory != nullptr;
    delete[] memory;
    return fits;
}
}

extern "C" {
FV_API void* vtkWindowToImageFilter_New() {
    return WindowImage::New();
}
FV_API void vtkWindowToImageFilter_SetInput(void* p, void* window) {
    if (p && window) filter_of(p)->SetInput(static_cast<vtkRenderWindow*>(window));
}
FV_API void vtkWindowToImageFilter_SetScale(void* p, int x, int y) {
    if (p) filter_of(p)->SetScale(x, y);
}
FV_API void vtkWindowToImageFilter_GetScale(void* p, int* scale) {
    if (p && scale) filter_of(p)->GetScale(scale);
}
FV_API void vtkWindowToImageFilter_SetFixBoundary(void* p, int value) {
    if (p) filter_of(p)->SetFixBoundary(value != 0);
}
FV_API int vtkWindowToImageFilter_GetFixBoundary(void* p) {
    return p && filter_of(p)->GetFixBoundary() ? 1 : 0;
}
FV_API void vtkWindowToImageFilter_SetReadFrontBuffer(void* p, int value) {
    if (p) filter_of(p)->SetReadFrontBuffer(value);
}
FV_API int vtkWindowToImageFilter_GetReadFrontBuffer(void* p) {
    return p && filter_of(p)->GetReadFrontBuffer() ? 1 : 0;
}
FV_API void vtkWindowToImageFilter_SetShouldRerender(void* p, int value) {
    if (p) filter_of(p)->SetShouldRerender(value);
}
FV_API int vtkWindowToImageFilter_GetShouldRerender(void* p) {
    return p && filter_of(p)->GetShouldRerender() ? 1 : 0;
}
FV_API void vtkWindowToImageFilter_SetInputBufferTypeToRGB(void* p) {
    if (p) filter_of(p)->SetInputBufferTypeToRGB();
}
FV_API void vtkWindowToImageFilter_SetInputBufferTypeToRGBA(void* p) {
    if (p) filter_of(p)->SetInputBufferTypeToRGBA();
}
FV_API int vtkWindowToImageFilter_GetInputBufferType(void* p) {
    return p ? filter_of(p)->GetInputBufferType() : 0;
}
// Returns 1 if the output has an image. After a refused call it is empty.
FV_API int vtkWindowToImageFilter_Update(void* p) {
    if (!p) return 0;
    vtkSmartPointer<vtkWindowToImageFilter> filter = filter_of(p);
    if (can_capture(filter)) {
        try {
            prepare_cameras(vtkRenderWindow::SafeDownCast(filter->GetInput()));
            filter->Update();
        } catch (const std::bad_alloc&) {
            return 0;
        }
        auto* image = filter->GetOutput();
        return image && image->GetNumberOfPoints() > 0 && image->GetPointData()->GetScalars() ? 1 : 0;
    }
    if (auto* image = filter->GetOutput()) image->Initialize();
    filter->Modified(); // the next call makes a new image
    return 0;
}
FV_API void* vtkWindowToImageFilter_GetOutput(void* p) {
    auto* image = p ? filter_of(p)->GetOutput() : nullptr;
    if (image) image->Register(nullptr);
    return image;
}
}
