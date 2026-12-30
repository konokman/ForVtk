// Compares the glyph filter, the arrow and the sphere of ForVtk with VTK.
#include <vtkArrowSource.h>
#include <vtkCellArray.h>
#include <vtkCellData.h>
#include <vtkDataArray.h>
#include <vtkDataObject.h>
#include <vtkDoubleArray.h>
#include <vtkGlyph3D.h>
#include <vtkImageData.h>
#include <vtkNew.h>
#include <vtkOutputWindow.h>
#include <vtkPointData.h>
#include <vtkPoints.h>
#include <vtkPolyData.h>
#include <vtkSmartPointer.h>
#include <vtkSphereSource.h>
#include <vtkWeakPointer.h>

#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <limits>
#include <string>

#define API extern "C" __declspec(dllimport)
API void* vtkGlyph3D_New();
API int vtkGlyph3D_Update(void*);
API void* vtkGlyph3D_GetOutput(void*);
API void vtkGlyph3D_SetInputData(void*, void*);
API void vtkGlyph3D_SetSourceData(void*, int, void*);
API void vtkGlyph3D_SetInputArrayToProcess(void*, int, int, int, int, const char*);
API void vtkGlyph3D_SetScaleFactor(void*, double);
API void vtkGlyph3D_SetRange(void*, const double*);
API void* vtkArrowSource_New();
API int vtkArrowSource_Update(void*);
API void* vtkArrowSource_GetOutput(void*);
API void vtkArrowSource_SetTipLength(void*, double);
API void* vtkSphereSource_New();
API int vtkSphereSource_Update(void*);
API void* vtkSphereSource_GetOutput(void*);
API void vtkSphereSource_SetRadius(void*, double);
API void vtkSphereSource_SetCenter(void*, const double*);
API void vtkSphereSource_SetThetaResolution(void*, int);
API void vtkSphereSource_SetPhiResolution(void*, int);

namespace {
constexpr int POINTS = vtkDataObject::FIELD_ASSOCIATION_POINTS, CELLS = vtkDataObject::FIELD_ASSOCIATION_CELLS;
const double nan_value = std::numeric_limits<double>::quiet_NaN();
const double inf_value = std::numeric_limits<double>::infinity();
int compared = 0;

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
    std::string text;
    void DisplayText(const char* message) override {
        ++count;
        text += message;
    }
};

template <class T> vtkSmartPointer<T> take(void* p) { return vtkSmartPointer<T>::Take(static_cast<T*>(p)); }
using Mesh = vtkSmartPointer<vtkPolyData>;
using Glyph = vtkSmartPointer<vtkGlyph3D>;
Mesh output(vtkGlyph3D* f) { return take<vtkPolyData>(vtkGlyph3D_GetOutput(f)); }

bool same(vtkDataArray* a, vtkDataArray* b) {
    if (!a || !b) return a == b;
    if (a->GetDataType() != b->GetDataType() || a->GetNumberOfComponents() != b->GetNumberOfComponents() ||
        a->GetNumberOfTuples() != b->GetNumberOfTuples()) return false;
    if (std::string(a->GetName() ? a->GetName() : "") != (b->GetName() ? b->GetName() : "")) return false;
    const auto size = static_cast<std::size_t>(a->GetNumberOfValues()) * a->GetDataTypeSize();
    return size == 0 || std::memcmp(a->GetVoidPointer(0), b->GetVoidPointer(0), size) == 0;
}

bool same(vtkDataSetAttributes* a, vtkDataSetAttributes* b) {
    if (a->GetNumberOfArrays() != b->GetNumberOfArrays()) return false;
    for (int i = 0; i < a->GetNumberOfArrays(); ++i)
        if (!same(a->GetArray(i), b->GetArray(i))) return false;
    return same(a->GetScalars(), b->GetScalars()) && same(a->GetVectors(), b->GetVectors()) &&
        same(a->GetNormals(), b->GetNormals()) && same(a->GetTCoords(), b->GetTCoords());
}

void compare(vtkPolyData* a, vtkPolyData* b, const std::string& what) {
    check(a && b && a->GetNumberOfPoints() > 0, what + ": empty");
    check(same(a->GetPoints()->GetData(), b->GetPoints()->GetData()), what + ": points");
    check(a->GetNumberOfCells() == b->GetNumberOfCells(), what + ": number of cells");
    vtkNew<vtkIdList> x, y;
    for (vtkIdType i = 0; i < a->GetNumberOfCells(); ++i) {
        a->GetCellPoints(i, x);
        b->GetCellPoints(i, y);
        bool equal = a->GetCellType(i) == b->GetCellType(i) && x->GetNumberOfIds() == y->GetNumberOfIds();
        for (vtkIdType k = 0; equal && k < x->GetNumberOfIds(); ++k) equal = x->GetId(k) == y->GetId(k);
        check(equal, what + ": cells");
    }
    check(same(a->GetPointData(), b->GetPointData()), what + ": point data");
    check(same(a->GetCellData(), b->GetCellData()), what + ": cell data");
    ++compared;
}

void add(vtkDataSet* mesh, const char* name, int components, double (*value)(vtkIdType, int), vtkIdType count = -1) {
    vtkNew<vtkDoubleArray> array;
    array->SetName(name);
    array->SetNumberOfComponents(components);
    array->SetNumberOfTuples(count < 0 ? mesh->GetNumberOfPoints() : count);
    for (vtkIdType i = 0; i < array->GetNumberOfTuples(); ++i)
        for (int c = 0; c < components; ++c) array->SetComponent(i, c, value(i, c));
    mesh->GetPointData()->AddArray(array);
}

// Zero vectors, vectors along the axes and general ones; also negative scalars.
double velocity(vtkIdType i, int c) {
    if (i == 0) return 0;
    if (i < 7) return c == (i - 1) / 2 ? (i % 2 ? 1.5 : -0.75) : 0;
    return std::sin(1.7 * static_cast<double>(i) + 2.1 * c) * static_cast<double>(i % 5);
}
double pressure(vtkIdType i, int) { return 0.25 * static_cast<double>(i) - 1; }
double heat(vtkIdType i, int) { return 300 + std::cos(static_cast<double>(i)); }
double normal(vtkIdType i, int c) { return c == i % 3 ? 1 : 0; }

Mesh cloud(int count = 23) {
    auto mesh = Mesh::New();
    vtkNew<vtkPoints> points;
    for (int i = 0; i < count; ++i) points->InsertNextPoint(3 * std::cos(i), 0.4 * i, std::sin(2.0 * i));
    mesh->SetPoints(points);
    add(mesh, "Velocity", 3, velocity);
    add(mesh, "Pressure", 1, pressure);
    add(mesh, "Heat", 1, heat);
    add(mesh, "Direction", 3, normal);
    return mesh;
}

Mesh arrow() {
    auto source = take<vtkArrowSource>(vtkArrowSource_New());
    check(vtkArrowSource_Update(source) == 1, "arrow");
    return take<vtkPolyData>(vtkArrowSource_GetOutput(source));
}
Mesh sphere() {
    auto source = take<vtkSphereSource>(vtkSphereSource_New());
    check(vtkSphereSource_Update(source) == 1, "sphere");
    return take<vtkPolyData>(vtkSphereSource_GetOutput(source));
}

void check_sources(Messages* messages) {
    for (int tip : { 1, 6, 128 })
        for (int shaft : { 3, 17 })
            for (int invert = 0; invert < 2; ++invert)
                for (int center = 0; center < 2; ++center) {
                    auto mine = take<vtkArrowSource>(vtkArrowSource_New());
                    vtkNew<vtkArrowSource> native;
                    for (vtkArrowSource* a : { mine.Get(), native.Get() }) {
                        a->SetTipResolution(tip);
                        a->SetShaftResolution(shaft);
                        a->SetTipLength(0.2);
                        a->SetInvert(invert != 0);
                        if (center) a->SetArrowOriginToCenter();
                    }
                    check(vtkArrowSource_Update(mine) == 1, "arrow update");
                    native->Update();
                    compare(take<vtkPolyData>(vtkArrowSource_GetOutput(mine)), native->GetOutput(), "arrow");
                }
    for (int part = 0; part < 4; ++part)
        for (int precision = 0; precision < 2; ++precision)
            for (int quads = 0; quads < 2; ++quads) {
                auto mine = take<vtkSphereSource>(vtkSphereSource_New());
                vtkNew<vtkSphereSource> native;
                for (vtkSphereSource* s : { mine.Get(), native.Get() }) {
                    s->SetRadius(2.5);
                    s->SetCenter(1, -2, 3);
                    s->SetThetaResolution(13);
                    s->SetPhiResolution(7);
                    s->SetOutputPointsPrecision(precision);
                    s->SetLatLongTessellation(quads);
                    s->SetGenerateNormals(quads == 0);
                    if (part & 1) s->SetEndTheta(120);
                    if (part & 2) { s->SetStartPhi(20); s->SetEndPhi(95); }
                }
                check(vtkSphereSource_Update(mine) == 1, "sphere update");
                native->Update();
                compare(take<vtkPolyData>(vtkSphereSource_GetOutput(mine)), native->GetOutput(), "sphere");
            }
    check(messages->count == 0, "messages of the sources");

    auto a = take<vtkArrowSource>(vtkArrowSource_New());
    vtkArrowSource_SetTipLength(a, nan_value);
    check(vtkArrowSource_Update(a) == 0 && take<vtkPolyData>(vtkArrowSource_GetOutput(a))->GetNumberOfPoints() == 0, "NaN arrow");
    check(vtkArrowSource_Update(a) == 0, "NaN arrow again");
    vtkArrowSource_SetTipLength(a, 0.3);
    check(vtkArrowSource_Update(a) == 1, "arrow after an error");
    auto s = take<vtkSphereSource>(vtkSphereSource_New());
    vtkSphereSource_SetRadius(s, nan_value);
    check(vtkSphereSource_Update(s) == 0, "NaN radius");
    check(vtkSphereSource_Update(s) == 0, "NaN radius again");
    vtkSphereSource_SetRadius(s, 1);
    const double center[3] = { 0, inf_value, 0 };
    vtkSphereSource_SetCenter(s, center);
    check(vtkSphereSource_Update(s) == 0, "infinite center");
    const double origin[3] = { 0, 0, 0 };
    vtkSphereSource_SetCenter(s, origin);
    vtkSphereSource_SetThetaResolution(s, 2000000000);
    vtkSphereSource_SetPhiResolution(s, 2000000000);
    check(vtkSphereSource_Update(s) == 0, "too many points");
    check(take<vtkPolyData>(vtkSphereSource_GetOutput(s))->GetNumberOfPoints() == 0, "no output if too large");
    vtkSphereSource_SetThetaResolution(s, 8);
    vtkSphereSource_SetPhiResolution(s, 8);
    check(vtkSphereSource_Update(s) == 1, "sphere after an error");
}

void set_arrays(vtkGlyph3D* f, bool names) {
    if (!names) return;
    f->SetInputArrayToProcess(0, 0, 0, POINTS, "Pressure");
    f->SetInputArrayToProcess(1, 0, 0, POINTS, "Velocity");
    f->SetInputArrayToProcess(2, 0, 0, POINTS, "Direction");
    f->SetInputArrayToProcess(3, 0, 0, POINTS, "Heat");
}

void run(vtkDataSet* input, vtkGlyph3D* mine, vtkGlyph3D* native, const std::string& what) {
    vtkGlyph3D_SetInputData(mine, input);
    native->SetInputData(input);
    check(vtkGlyph3D_Update(mine) == 1, what + ": update");
    native->Update();
    compare(output(mine), native->GetOutput(), what);
}

void check_modes(Messages* messages) {
    Mesh mesh = cloud(), shapes[2] = { arrow(), sphere() };
    vtkNew<vtkImageData> image;
    image->SetDimensions(4, 3, 2);
    image->SetSpacing(0.5, 1, 2);
    add(image, "Velocity", 3, velocity);
    add(image, "Pressure", 1, pressure);
    add(image, "Heat", 1, heat);
    add(image, "Direction", 3, normal);
    for (int scale = 0; scale < 4; ++scale)
        for (int color = 0; color < 3; ++color)
            for (int vector = 0; vector < 3; ++vector)
                for (int index = 0; index < 3; ++index)
                    for (int flags = 0; flags < 16; ++flags) {
                        Glyph mine = take<vtkGlyph3D>(vtkGlyph3D_New());
                        vtkNew<vtkGlyph3D> native;
                        for (vtkGlyph3D* f : { mine.Get(), native.Get() }) {
                            f->SetSourceData(0, shapes[0]);
                            if (index) f->SetSourceData(1, shapes[1]);
                            set_arrays(f, true);
                            f->SetScaleMode(scale);
                            f->SetColorMode(color);
                            f->SetVectorMode(vector);
                            f->SetIndexMode(index);
                            f->SetScaling(flags & 1);
                            f->SetClamping((flags & 2) != 0);
                            f->SetOrient((flags & 4) != 0);
                            f->SetGeneratePointIds((flags & 8) != 0);
                            f->SetFillCellData((flags & 8) != 0);
                            f->SetOutputPointsPrecision(flags & 8 ? 1 : 2);
                            f->SetScaleFactor(0.7);
                            f->SetRange(-0.5, 2);
                        }
                        const std::string what = "modes " + std::to_string(scale) + std::to_string(color) +
                            std::to_string(vector) + std::to_string(index) + " " + std::to_string(flags);
                        run(flags % 3 ? static_cast<vtkDataSet*>(mesh) : image, mine, native, what);
                    }
    // Active arrays, no arrays, and the default line of VTK.
    mesh->GetPointData()->SetActiveScalars("Pressure");
    mesh->GetPointData()->SetActiveVectors("Velocity");
    auto bare = cloud();
    for (int i = 0; i < 3; ++i) {
        Glyph mine = take<vtkGlyph3D>(vtkGlyph3D_New());
        vtkNew<vtkGlyph3D> native;
        if (i != 2)
            for (vtkGlyph3D* f : { mine.Get(), native.Get() }) f->SetSourceData(shapes[0]);
        run(i == 1 ? bare : mesh, mine, native, "active arrays " + std::to_string(i));
    }
    // No points.
    Glyph mine = take<vtkGlyph3D>(vtkGlyph3D_New());
    vtkNew<vtkPolyData> empty;
    vtkGlyph3D_SetInputData(mine, empty);
    vtkGlyph3D_SetSourceData(mine, 0, shapes[0]);
    check(vtkGlyph3D_Update(mine) == 1 && output(mine)->GetNumberOfPoints() == 0, "no points");
    check(messages->count == 0, "messages of the modes");
}

void check_refused(Messages* messages) {
    Mesh mesh = cloud(), shape = arrow();
    vtkNew<vtkDoubleArray> per_cell;
    per_cell->SetName("Flux");
    per_cell->SetNumberOfComponents(3);
    per_cell->InsertNextTuple3(1, 2, 3);
    mesh->GetCellData()->AddArray(per_cell);
    add(mesh, "Tensor", 6, velocity);
    Glyph f = take<vtkGlyph3D>(vtkGlyph3D_New());
    check(vtkGlyph3D_Update(f) == 0, "no input");
    vtkGlyph3D_SetInputData(f, mesh);
    vtkGlyph3D_SetSourceData(f, 0, shape);
    f->SetScaleModeToScaleByVector();
    f->SetColorModeToColorByVector();
    auto good = [&](const std::string& what) {
        vtkGlyph3D_SetInputArrayToProcess(f, 1, 0, 0, POINTS, "Velocity");
        check(vtkGlyph3D_Update(f) == 1 && output(f)->GetNumberOfPoints() == 23 * shape->GetNumberOfPoints(), "after " + what);
    };
    auto bad = [&](const std::string& what, const char* reason) {
        messages->text.clear();
        check(vtkGlyph3D_Update(f) == 0 && output(f)->GetNumberOfPoints() == 0, what);
        check(messages->text.find(reason) != std::string::npos, what + ": message");
        check(vtkGlyph3D_Update(f) == 0, what + " again");
    };
    good("start");
    vtkGlyph3D_SetInputArrayToProcess(f, 1, 0, 0, CELLS, "Flux");
    bad("cell array", "must be point arrays");
    good("cell array");
    vtkGlyph3D_SetInputArrayToProcess(f, 1, 0, 0, POINTS, "Velocty");
    bad("unknown array", "No such numeric point array: Velocty");
    good("unknown array");
    vtkGlyph3D_SetInputArrayToProcess(f, 1, 0, 0, POINTS, "Tensor");
    bad("tensor", "more than 3 components");
    good("tensor");
    int before = messages->count;
    vtkGlyph3D_SetInputArrayToProcess(f, 4, 0, 0, POINTS, "Tensor");
    vtkGlyph3D_SetInputArrayToProcess(f, -1, 0, 0, POINTS, "Tensor");
    vtkGlyph3D_SetInputArrayToProcess(f, 1, 1, 0, POINTS, "Tensor");
    check(messages->count == before + 3, "array index");
    good("array index");
    for (double value : { nan_value, inf_value }) {
        vtkGlyph3D_SetScaleFactor(f, value);
        bad("scale factor", "must be finite");
        vtkGlyph3D_SetScaleFactor(f, 1);
        const double range[2] = { 0, value }, plain[2] = { 0, 1 };
        vtkGlyph3D_SetRange(f, range);
        bad("range", "must be finite");
        vtkGlyph3D_SetRange(f, plain);
    }
    good("settings");
    vtkNew<vtkPolyData> hollow;
    vtkGlyph3D_SetSourceData(f, 0, hollow);
    bad("source without points", "no points");
    vtkGlyph3D_SetSourceData(f, 0, shape);
    good("source without points");
    before = messages->count;
    vtkGlyph3D_SetSourceData(f, -1, shape);
    vtkGlyph3D_SetSourceData(f, 5, shape);
    check(messages->count == before + 2 && f->GetNumberOfInputConnections(1) == 1, "source index");
    add(mesh, "Short", 1, pressure, 4);
    bad("short array", "too few values: Short");
    mesh->GetPointData()->RemoveArray("Short");
    good("short array");

    // An output that no memory can hold: 1e6 points with 2e6 source points each.
    vtkNew<vtkPolyData> many, big;
    vtkNew<vtkPoints> many_points, big_points;
    many_points->SetNumberOfPoints(1000000);
    big_points->SetDataTypeToFloat();
    big_points->SetNumberOfPoints(2000000);
    many->SetPoints(many_points);
    big->SetPoints(big_points);
    Glyph large = take<vtkGlyph3D>(vtkGlyph3D_New());
    vtkGlyph3D_SetInputData(large, many);
    vtkGlyph3D_SetSourceData(large, 0, big);
    messages->text.clear();
    check(vtkGlyph3D_Update(large) == 0, "too large");
    check(messages->text.find("does not fit in memory") != std::string::npos, "too large: message");
    vtkGlyph3D_SetSourceData(large, 0, shape);
    vtkGlyph3D_SetInputData(large, mesh);
    check(vtkGlyph3D_Update(large) == 1, "after too large");
}

// Points with a vector or a size that is not finite are left out. The others stay as they are.
void check_not_finite(Messages* messages) {
    messages->count = 0;
    Mesh mesh = cloud(9), shape = arrow();
    auto* vectors = mesh->GetPointData()->GetArray("Velocity");
    auto* sizes = mesh->GetPointData()->GetArray("Pressure");
    vectors->SetComponent(3, 1, nan_value);
    vectors->SetComponent(5, 2, -inf_value);
    sizes->SetComponent(8, 0, nan_value);
    for (int by_scalar = 0; by_scalar < 2; ++by_scalar) {
        Glyph f = take<vtkGlyph3D>(vtkGlyph3D_New());
        vtkGlyph3D_SetInputData(f, mesh);
        vtkGlyph3D_SetSourceData(f, 0, shape);
        set_arrays(f, true);
        f->SetScaleMode(by_scalar ? VTK_SCALE_BY_SCALAR : VTK_SCALE_BY_VECTOR);
        f->GeneratePointIdsOn();
        check(vtkGlyph3D_Update(f) == 1, "not finite: update");
        Mesh result = output(f);
        const vtkIdType each = shape->GetNumberOfPoints(), expected = by_scalar ? 6 : 7;
        check(result->GetNumberOfPoints() == expected * each, "not finite: number of copies");
        double bounds[6];
        result->GetBounds(bounds);
        for (double b : bounds) check(std::isfinite(b) && std::fabs(b) < 100, "not finite: bounds");
        auto* ids = result->GetPointData()->GetArray("InputPointIds");
        for (vtkIdType i = 0; i < ids->GetNumberOfTuples(); ++i) {
            const int id = static_cast<int>(ids->GetComponent(i, 0));
            check(id != 3 && id != 5 && (id != 8 || !by_scalar), "not finite: wrong point");
        }
    }
    check(messages->count == 0, "messages of values that are not finite");
}

void check_life() {
    vtkWeakPointer<vtkPolyData> input_watch, source_watch, output_watch;
    Mesh result;
    {
        Glyph f = take<vtkGlyph3D>(vtkGlyph3D_New());
        check(std::string(f->GetClassName()) == "vtkGlyph3D" && f->GetReferenceCount() == 1, "class");
        {
            Mesh mesh = cloud(), shape = arrow();
            input_watch = mesh;
            source_watch = shape;
            vtkGlyph3D_SetInputData(f, mesh);
            vtkGlyph3D_SetSourceData(f, 0, shape);
        }
        check(input_watch && source_watch, "the filter keeps its inputs");
        check(vtkGlyph3D_Update(f) == 1, "update without other references");
        result = output(f);
        output_watch = result;
        vtkGlyph3D_SetSourceData(f, 0, sphere());
        check(!source_watch, "the old source is released");
    }
    check(!input_watch, "the input is released");
    check(result->GetNumberOfPoints() > 0, "the output outlives the filter");
    result = nullptr;
    check(!output_watch, "the output is released");
    check(!vtkGlyph3D_GetOutput(nullptr) && !vtkGlyph3D_Update(nullptr), "null filter");
    vtkGlyph3D_SetInputData(nullptr, nullptr);
    vtkGlyph3D_SetSourceData(nullptr, 0, nullptr);
    vtkGlyph3D_SetInputArrayToProcess(nullptr, 0, 0, 0, 0, nullptr);
}
}

int main() {
    vtkNew<Messages> messages;
    vtkOutputWindow::SetInstance(messages);
    check_sources(messages);
    messages->count = 0;
    check_modes(messages);
    check_refused(messages);
    check_not_finite(messages);
    check_life();
    std::printf("GLYPH_NATIVE_PASS %d comparisons\n", compared);
    return 0;
}
