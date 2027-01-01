// Surfaces and drawing of a vtkMultiBlockDataSet: equal to VTK, and with a message or
// a false result where VTK would read a null pointer or outside the memory.
#include <vtkActor.h>
#include <vtkCellData.h>
#include <vtkCompositeDataDisplayAttributes.h>
#include <vtkCompositeDataGeometryFilter.h>
#include <vtkCompositePolyDataMapper.h>
#include <vtkDoubleArray.h>
#include <vtkIdList.h>
#include <vtkImageData.h>
#include <vtkMultiBlockDataSet.h>
#include <vtkNew.h>
#include <vtkObjectFactory.h>
#include <vtkOutputWindow.h>
#include <vtkPointData.h>
#include <vtkPoints.h>
#include <vtkPolyData.h>
#include <vtkRenderWindow.h>
#include <vtkRenderer.h>
#include <vtkSmartPointer.h>
#include <vtkSphereSource.h>
#include <vtkUnsignedCharArray.h>
#include <vtkUnstructuredGrid.h>
#include <vtkWeakPointer.h>

#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <string>

#define API extern "C" __declspec(dllimport)
API void* vtkCompositeDataGeometryFilter_New();
API void vtkCompositeDataGeometryFilter_SetInputDataObject(void*, void*);
API int vtkCompositeDataGeometryFilter_Update(void*);
API void* vtkCompositeDataGeometryFilter_GetOutput(void*);
API void* vtkCompositePolyDataMapper_New();
API int vtkCompositePolyDataMapper_SetInputDataObject(void*, void*);
API int vtkCompositePolyDataMapper_SetBlockVisibility(void*, int, int);
API int vtkCompositePolyDataMapper_GetBlockVisibility(void*, int);
API void vtkCompositePolyDataMapper_RemoveBlockVisibilities(void*);
API int vtkCompositePolyDataMapper_SetBlockColor(void*, int, double, double, double);
API void vtkCompositePolyDataMapper_RemoveBlockColor(void*, int);
API int vtkCompositePolyDataMapper_SetBlockOpacity(void*, int, double);
API void vtkCompositePolyDataMapper_RemoveBlockOpacities(void*);

namespace {
class Messages final : public vtkOutputWindow {
public:
    static Messages* New();
    void DisplayText(const char* text) override { this->Text += text; }
    std::string Text;
};
vtkStandardNewMacro(Messages);
Messages* messages;

void check(bool good, const std::string& what) {
    if (good) return;
    std::printf("FAILED: %s\n%s\n", what.c_str(), messages->Text.c_str());
    std::exit(1);
}
vtkSmartPointer<vtkPolyData> sphere(double x, double y) {
    vtkNew<vtkSphereSource> s;
    s->SetCenter(x, y, 0);
    s->SetThetaResolution(24);
    s->SetPhiResolution(16);
    s->Update();
    return s->GetOutput();
}
// Flat numbers: 1 sphere, 2 empty, 3 nested with 4 and 5, 6 sphere.
vtkSmartPointer<vtkMultiBlockDataSet> surfaces() {
    auto data = vtkSmartPointer<vtkMultiBlockDataSet>::New();
    vtkNew<vtkMultiBlockDataSet> nested;
    nested->SetBlock(0, sphere(0, 1.2));
    nested->SetBlock(1, sphere(1.2, 1.2));
    data->SetNumberOfBlocks(4);
    data->SetBlock(0, sphere(0, 0));
    data->SetBlock(2, nested);
    data->SetBlock(3, sphere(1.2, 0));
    return data;
}
vtkSmartPointer<vtkUnstructuredGrid> tetra(vtkIdType last, vtkIdType values) {
    auto grid = vtkSmartPointer<vtkUnstructuredGrid>::New();
    vtkNew<vtkPoints> points;
    points->InsertNextPoint(0, 0, 0);
    points->InsertNextPoint(1, 0, 0);
    points->InsertNextPoint(0, 1, 0);
    points->InsertNextPoint(0, 0, 1);
    grid->SetPoints(points);
    const vtkIdType ids[] = {0, 1, 2, last};
    grid->InsertNextCell(VTK_TETRA, 4, ids);
    vtkNew<vtkDoubleArray> t;
    t->SetName("T");
    for (vtkIdType i = 0; i < values; ++i) t->InsertNextValue(1.5 * i);
    grid->GetPointData()->AddArray(t);
    return grid;
}
vtkSmartPointer<vtkMultiBlockDataSet> volumes(vtkIdType last, vtkIdType values) {
    auto data = vtkSmartPointer<vtkMultiBlockDataSet>::New();
    vtkNew<vtkImageData> image;
    image->SetDimensions(4, 3, 3);
    image->SetOrigin(3, 0, 0);
    for (const char* name : {"T", "only here"}) {
        vtkNew<vtkDoubleArray> t;
        t->SetName(name);
        for (int i = 0; i < 36; ++i) t->InsertNextValue(0.25 * i);
        image->GetPointData()->AddArray(t);
    }
    data->SetNumberOfBlocks(3);
    data->SetBlock(0, tetra(last, values));
    data->SetBlock(2, image);
    return data;
}
bool same(vtkPolyData* a, vtkPolyData* b) {
    if (a->GetNumberOfPoints() != b->GetNumberOfPoints() || a->GetNumberOfCells() != b->GetNumberOfCells()) return false;
    for (vtkIdType i = 0; i < a->GetNumberOfPoints(); ++i) {
        double p[3], q[3];
        a->GetPoint(i, p);
        b->GetPoint(i, q);
        if (std::memcmp(p, q, sizeof p) != 0) return false;
    }
    vtkNew<vtkIdList> c, d;
    for (vtkIdType i = 0; i < a->GetNumberOfCells(); ++i) {
        a->GetCellPoints(i, c);
        b->GetCellPoints(i, d);
        if (a->GetCellType(i) != b->GetCellType(i) || c->GetNumberOfIds() != d->GetNumberOfIds()) return false;
        for (vtkIdType j = 0; j < c->GetNumberOfIds(); ++j)
            if (c->GetId(j) != d->GetId(j)) return false;
    }
    if (a->GetPointData()->GetNumberOfArrays() != b->GetPointData()->GetNumberOfArrays()) return false;
    auto *t = a->GetPointData()->GetArray("T"), *u = b->GetPointData()->GetArray("T");
    for (vtkIdType i = 0; t && i < t->GetNumberOfTuples(); ++i)
        if (t->GetTuple1(i) != u->GetTuple1(i)) return false;
    return (t == nullptr) == (u == nullptr);
}
void geometry() {
    auto data = volumes(3, 4);
    void* f = vtkCompositeDataGeometryFilter_New();
    vtkCompositeDataGeometryFilter_SetInputDataObject(f, data);
    check(vtkCompositeDataGeometryFilter_Update(f) == 1, "surfaces");
    auto out = vtkSmartPointer<vtkPolyData>::Take(static_cast<vtkPolyData*>(vtkCompositeDataGeometryFilter_GetOutput(f)));
    vtkNew<vtkCompositeDataGeometryFilter> g;
    g->SetInputDataObject(data);
    g->Update();
    check(same(out, g->GetOutput()), "surfaces equal to VTK");
    check(out->GetNumberOfCells() == 4 + 2 * (6 + 6 + 4), "number of faces");
    check(out->GetPointData()->GetNumberOfArrays() == 1 && out->GetPointData()->GetArray("T"), "only common arrays");
    const char* reason[] = {"Block 1", "Block 1"};
    for (int i = 0; i < 2; ++i) {
        auto bad = i ? volumes(3, 2) : volumes(99, 4);
        messages->Text.clear();
        vtkCompositeDataGeometryFilter_SetInputDataObject(f, bad);
        for (int again = 0; again < 2; ++again)
            check(vtkCompositeDataGeometryFilter_Update(f) == 0, "a bad block is refused");
        check(messages->Text.find(reason[i]) != std::string::npos, "message with the block");
        auto empty = vtkSmartPointer<vtkPolyData>::Take(static_cast<vtkPolyData*>(vtkCompositeDataGeometryFilter_GetOutput(f)));
        check(empty->GetNumberOfPoints() == 0, "empty output");
    }
    vtkCompositeDataGeometryFilter_SetInputDataObject(f, data);
    check(vtkCompositeDataGeometryFilter_Update(f) == 1, "good input again");
    auto* keep = static_cast<vtkPolyData*>(vtkCompositeDataGeometryFilter_GetOutput(f));
    static_cast<vtkObjectBase*>(f)->Delete();
    check(keep->GetNumberOfCells() == 36, "output after the filter");
    keep->Delete();
}
void states() {
    void* m = vtkCompositePolyDataMapper_New();
    check(vtkCompositePolyDataMapper_SetBlockColor(m, 1, 1, 0, 0) == 0, "color without input");
    check(vtkCompositePolyDataMapper_GetBlockVisibility(m, 1) == 1, "visible without input");
    messages->Text.clear();
    check(vtkCompositePolyDataMapper_SetInputDataObject(m, volumes(3, 4)) == 0, "volume blocks are refused");
    check(messages->Text.find("Block 1 is not a vtkPolyData") != std::string::npos, "message for volume blocks");
    vtkWeakPointer<vtkMultiBlockDataSet> life;
    {
        auto data = surfaces();
        life = data;
        check(vtkCompositePolyDataMapper_SetInputDataObject(m, data) == 1, "surfaces as input");
    }
    check(life != nullptr, "the mapper keeps the data");
    for (int i : {-1, 2, 7, 1000})
        check(vtkCompositePolyDataMapper_SetBlockVisibility(m, i, 0) == 0, "no block " + std::to_string(i));
    for (int i : {0, 1, 3, 4, 5, 6})
        check(vtkCompositePolyDataMapper_SetBlockOpacity(m, i, 0.5) == 1, "block " + std::to_string(i));
    static_cast<vtkObjectBase*>(m)->Delete();
    check(life == nullptr, "nothing keeps the data");
}
vtkSmartPointer<vtkUnsignedCharArray> draw(vtkRenderWindow* window) {
    auto pixels = vtkSmartPointer<vtkUnsignedCharArray>::New();
    window->Render();
    window->GetRGBACharPixelData(0, 0, 299, 299, 0, pixels);
    return pixels;
}
struct Scene {
    vtkNew<vtkRenderWindow> window;
    vtkNew<vtkRenderer> renderer;
    vtkNew<vtkActor> actor;
    explicit Scene(vtkMapper* mapper) {
        actor->SetMapper(mapper);
        renderer->AddActor(actor);
        window->SetOffScreenRendering(1);
        window->SetMultiSamples(0);
        window->SetSize(300, 300);
        window->AddRenderer(renderer);
        renderer->ResetCamera();
    }
};
void drawing() {
    auto data = surfaces();
    auto* m = static_cast<vtkCompositePolyDataMapper*>(vtkCompositePolyDataMapper_New());
    vtkNew<vtkCompositePolyDataMapper> n;
    vtkNew<vtkCompositeDataDisplayAttributes> attributes;
    n->SetCompositeDataDisplayAttributes(attributes);
    check(vtkCompositePolyDataMapper_SetInputDataObject(m, data) == 1, "input");
    n->SetInputDataObject(data);
    Scene a(m), b(n);
    vtkSmartPointer<vtkUnsignedCharArray> before;
    for (int step = 0; step < 7; ++step) {
        if (step == 1) { vtkCompositePolyDataMapper_SetBlockColor(m, 1, 1, 0, 0); n->SetBlockColor(1, 1, 0, 0); }
        if (step == 2) { vtkCompositePolyDataMapper_SetBlockColor(m, 3, 0, 0, 1); n->SetBlockColor(3, 0, 0, 1); }
        if (step == 3) { vtkCompositePolyDataMapper_SetBlockVisibility(m, 4, 0); n->SetBlockVisibility(4, false); }
        if (step == 4) { vtkCompositePolyDataMapper_SetBlockOpacity(m, 6, 0.3); n->SetBlockOpacity(6, 0.3); }
        if (step == 5) { vtkCompositePolyDataMapper_RemoveBlockVisibilities(m); n->RemoveBlockVisibilities(); }
        if (step == 6) {
            vtkCompositePolyDataMapper_RemoveBlockOpacities(m);
            vtkCompositePolyDataMapper_RemoveBlockColor(m, 1);
            n->RemoveBlockOpacities();
            n->RemoveBlockColor(1);
        }
        auto p = draw(a.window), q = draw(b.window);
        const size_t size = 300 * 300 * 4;
        check(std::memcmp(p->GetPointer(0), q->GetPointer(0), size) == 0, "picture equal to VTK, step " + std::to_string(step));
        check(!before || std::memcmp(p->GetPointer(0), before->GetPointer(0), size) != 0,
            "picture changes, step " + std::to_string(step));
        before = p;
        if (step == 2) {                       // the nested number reaches both of its blocks
            const unsigned char* low = p->GetPointer(4 * (300 * 90 + 90));
            const unsigned char* high = p->GetPointer(4 * (300 * 210 + 90));
            check(low[0] > 100 && low[2] < 20 && high[2] > 100 && high[0] < 20, "red below, blue above");
        }
    }
    // An array that the mapper shows wins over the color of the block. Without scalars the color returns.
    for (int k : {0, 3}) {
        vtkNew<vtkDoubleArray> t;
        t->SetName("T");
        auto* block = vtkPolyData::SafeDownCast(data->GetBlock(k));
        for (vtkIdType i = 0; i < block->GetNumberOfPoints(); ++i) t->InsertNextValue(1);
        block->GetPointData()->SetScalars(t);
    }
    vtkCompositePolyDataMapper_SetBlockColor(m, 1, 0, 1, 0);
    n->SetBlockColor(1, 0, 1, 0);
    for (int visible : {1, 0}) {
        for (vtkPolyDataMapper* x : {static_cast<vtkPolyDataMapper*>(m), static_cast<vtkPolyDataMapper*>(n)}) {
            x->SetScalarVisibility(visible);
            x->SetScalarRange(0, 1);
        }
        auto p = draw(a.window), q = draw(b.window);
        check(std::memcmp(p->GetPointer(0), q->GetPointer(0), 300 * 300 * 4) == 0, "scalars equal to VTK");
        const unsigned char* low = p->GetPointer(4 * (300 * 90 + 90));
        const bool green = low[1] > 100 && low[0] < 20 && low[2] < 20;
        check(green == (visible == 0), "array or block color, scalars " + std::to_string(visible));
    }
    m->Delete();
}
}

int main(int argc, char**) {
    vtkNew<Messages> window;
    messages = window;
    vtkOutputWindow::SetInstance(window);
    if (argc > 1) {
        drawing();
    } else {
        geometry();
        states();
    }
    vtkOutputWindow::SetInstance(nullptr);
    std::printf("BLOCKS_NATIVE_PASS\n");
}
