// Finite element results of ForVtk against VTK and against exact solutions, for all
// cell types of VTK with straight or curved sides.
#include <vtkArrayCalculator.h>
#include <vtkCell.h>
#include <vtkCellData.h>
#include <vtkCellType.h>
#include <vtkDataArray.h>
#include <vtkDataObject.h>
#include <vtkDataSetSurfaceFilter.h>
#include <vtkDoubleArray.h>
#include <vtkGenericCell.h>
#include <vtkIdList.h>
#include <vtkNew.h>
#include <vtkOutputWindow.h>
#include <vtkPointData.h>
#include <vtkPoints.h>
#include <vtkPolyData.h>
#include <vtkSmartPointer.h>
#include <vtkUnstructuredGrid.h>
#include <vtkWarpVector.h>
#include <vtkWeakPointer.h>
#include <vtkXMLUnstructuredGridReader.h>
#include <vtkXMLUnstructuredGridWriter.h>

#include <algorithm>
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <limits>
#include <string>
#include <vector>

#define API extern "C" __declspec(dllimport)
API void* vtkWarpVector_New();
API void vtkWarpVector_SetInputData(void*, void*);
API void vtkWarpVector_SetInputArrayToProcess(void*, int, int, int, int, const char*);
API void vtkWarpVector_SetScaleFactor(void*, double);
API double vtkWarpVector_GetScaleFactor(void*);
API int vtkWarpVector_Update(void*);
API void* vtkWarpVector_GetOutput(void*);
API void* vtkWarpVector_GetOutput_PolyData(void*);
API void* vtkArrayCalculator_New();
API void vtkArrayCalculator_SetInputData(void*, void*);
API void vtkArrayCalculator_AddScalarVariable(void*, const char*, const char*, int);
API void vtkArrayCalculator_SetFunction(void*, const char*);
API void vtkArrayCalculator_SetResultArrayName(void*, const char*);
API void vtkArrayCalculator_SetAttributeTypeToCellData(void*);
API int vtkArrayCalculator_Update(void*);
API void* vtkArrayCalculator_GetOutput(void*);
API void* vtkArrayCalculator_GetOutput_UnstructuredGrid(void*);
API void* vtkDataSetSurfaceFilter_New();
API void vtkDataSetSurfaceFilter_SetInputData(void*, void*);
API void vtkDataSetSurfaceFilter_SetNonlinearSubdivisionLevel(void*, int);
API int vtkDataSetSurfaceFilter_GetNonlinearSubdivisionLevel(void*);
API int vtkDataSetSurfaceFilter_Update(void*);
API void* vtkDataSetSurfaceFilter_GetOutput(void*);
API void* vtkGradientFilter_New();
API void vtkGradientFilter_SetInputData(void*, void*);
API void vtkGradientFilter_SetInputScalars(void*, int, const char*);
API void vtkGradientFilter_Update(void*);
API void* vtkGradientFilter_GetOutput(void*);

namespace {
constexpr int POINTS = vtkDataObject::FIELD_ASSOCIATION_POINTS, CELLS = vtkDataObject::FIELD_ASSOCIATION_CELLS;
const double nan_value = std::numeric_limits<double>::quiet_NaN();
int compared = 0;

void check(bool ok, const std::string& what) {
    if (ok) return;
    std::printf("FAILED: %s\n", what.c_str());
    std::fflush(stdout);
    std::exit(1);
}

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

using Grid = vtkSmartPointer<vtkUnstructuredGrid>;
using Mesh = vtkSmartPointer<vtkPolyData>;
template <class T> vtkSmartPointer<T> take(void* p) { return vtkSmartPointer<T>::Take(static_cast<T*>(p)); }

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
    return same(a->GetScalars(), b->GetScalars()) && same(a->GetVectors(), b->GetVectors());
}
void compare(vtkPointSet* a, vtkPointSet* b, const std::string& what) {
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

// order: the largest degree of a polynomial that the cell represents. solid: its body
// is x, y, z in 0...1 (1), the part with x+y <= 1 (2) or with x+y+z <= 1 (3), other (0).
struct Kind { int type, points, order, solid; };
const std::vector<Kind> kinds = {
    { VTK_TRIANGLE, 3, 1, 0 }, { VTK_QUAD, 4, 1, 0 }, { VTK_TETRA, 4, 1, 3 }, { VTK_VOXEL, 8, 1, 1 },
    { VTK_HEXAHEDRON, 8, 1, 1 }, { VTK_WEDGE, 6, 1, 2 }, { VTK_PYRAMID, 5, 1, 0 },
    { VTK_QUADRATIC_TRIANGLE, 6, 2, 0 }, { VTK_BIQUADRATIC_TRIANGLE, 7, 2, 0 }, { VTK_QUADRATIC_QUAD, 8, 2, 0 },
    { VTK_BIQUADRATIC_QUAD, 9, 2, 0 }, { VTK_QUADRATIC_LINEAR_QUAD, 6, 1, 0 },
    { VTK_QUADRATIC_TETRA, 10, 2, 3 }, { VTK_QUADRATIC_HEXAHEDRON, 20, 2, 1 },
    { VTK_BIQUADRATIC_QUADRATIC_HEXAHEDRON, 24, 2, 1 }, { VTK_TRIQUADRATIC_HEXAHEDRON, 27, 2, 1 },
    { VTK_QUADRATIC_WEDGE, 15, 2, 2 }, { VTK_QUADRATIC_LINEAR_WEDGE, 12, 1, 2 },
    { VTK_BIQUADRATIC_QUADRATIC_WEDGE, 18, 2, 2 }, { VTK_QUADRATIC_PYRAMID, 13, 1, 0 },
    { VTK_TRIQUADRATIC_PYRAMID, 19, 1, 0 },
    { VTK_LAGRANGE_TRIANGLE, 6, 2, 0 }, { VTK_LAGRANGE_TRIANGLE, 10, 3, 0 }, { VTK_LAGRANGE_QUADRILATERAL, 9, 2, 0 },
    { VTK_LAGRANGE_QUADRILATERAL, 16, 3, 0 }, { VTK_LAGRANGE_TETRAHEDRON, 10, 2, 3 },
    { VTK_LAGRANGE_TETRAHEDRON, 15, 2, 3 }, { VTK_LAGRANGE_TETRAHEDRON, 20, 3, 3 },
    { VTK_LAGRANGE_TETRAHEDRON, 35, 4, 3 }, { VTK_LAGRANGE_HEXAHEDRON, 8, 1, 1 },
    { VTK_LAGRANGE_HEXAHEDRON, 27, 2, 1 }, { VTK_LAGRANGE_HEXAHEDRON, 64, 3, 1 }, { VTK_LAGRANGE_HEXAHEDRON, 125, 4, 1 },
    { VTK_LAGRANGE_WEDGE, 18, 2, 2 }, { VTK_LAGRANGE_WEDGE, 21, 2, 2 }, { VTK_LAGRANGE_WEDGE, 40, 3, 2 },
    { VTK_BEZIER_TRIANGLE, 6, 1, 0 }, { VTK_BEZIER_QUADRILATERAL, 9, 1, 0 }, { VTK_BEZIER_TETRAHEDRON, 10, 1, 3 },
    { VTK_BEZIER_HEXAHEDRON, 27, 1, 1 }, { VTK_BEZIER_WEDGE, 18, 1, 2 } };

std::string label(const Kind& k) { return "type " + std::to_string(k.type) + " with " + std::to_string(k.points) + " points"; }

// One cell with its points at the places that VTK gives them.
Grid one_cell(int type, int count) {
    auto grid = Grid::New();
    vtkNew<vtkPoints> points;
    points->SetDataTypeToDouble();
    vtkNew<vtkIdList> ids;
    for (int i = 0; i < count; ++i) ids->InsertNextId(points->InsertNextPoint(i, 0, 0));
    grid->SetPoints(points);
    grid->InsertNextCell(type, ids);
    vtkNew<vtkGenericCell> cell;
    grid->GetCell(0, cell);
    const double* places = cell->GetParametricCoords();
    check(places != nullptr, "places of the points");
    for (int i = 0; i < count; ++i) points->SetPoint(i, places + 3 * i);
    return grid;
}

template <class F> void add(vtkUnstructuredGrid* grid, const char* name, int components, F value) {
    vtkNew<vtkDoubleArray> array;
    array->SetName(name);
    array->SetNumberOfComponents(components);
    std::vector<double> tuple(components);
    for (vtkIdType i = 0; i < grid->GetNumberOfPoints(); ++i) {
        value(grid->GetPoint(i), tuple.data());
        array->InsertNextTuple(tuple.data());
    }
    grid->GetPointData()->AddArray(array);
}

// Pure bending with curvature k. The exact stress is sxx = E k y, all others are 0.
constexpr double k = 0.02, nu = 0.3, E = 210000;
void bending(const double* p, double* u) {
    const double x = p[0], y = p[1], z = p[2];
    u[0] = k * x * y;
    u[1] = -k / 2 * (x * x + nu * (y * y - z * z));
    u[2] = -k * nu * y * z;
}
const char* mises = "sqrt(0.5*((xx-yy)^2+(yy-zz)^2+(zz-xx)^2)+0.75*((xy+yx)^2+(yz+zy)^2+(zx+xz)^2))*210000/1.3";
const char* names[9] = { "xx", "xy", "xz", "yx", "yy", "yz", "zx", "zy", "zz" };

template <class T> T* find(vtkDataSet* data, const char* name) {
    auto* array = T::SafeDownCast(data->GetPointData()->GetArray(name));
    check(array != nullptr, std::string("array ") + name);
    return array;
}

// Largest error of the von Mises stress from the displacement, relative to the stress.
double stress_error(vtkUnstructuredGrid* grid, double unit) {
    auto gradient = take<vtkObjectBase>(vtkGradientFilter_New());
    vtkGradientFilter_SetInputData(gradient, grid);
    vtkGradientFilter_SetInputScalars(gradient, POINTS, "Displacement");
    vtkGradientFilter_Update(gradient);
    auto strained = take<vtkUnstructuredGrid>(vtkGradientFilter_GetOutput(gradient));
    auto calculator = take<vtkArrayCalculator>(vtkArrayCalculator_New());
    vtkArrayCalculator_SetInputData(calculator, strained);
    for (int i = 0; i < 9; ++i) vtkArrayCalculator_AddScalarVariable(calculator, names[i], "Gradients", i);
    vtkArrayCalculator_SetFunction(calculator, mises);
    vtkArrayCalculator_SetResultArrayName(calculator, "Mises");
    check(vtkArrayCalculator_Update(calculator) == 1, "calculator");
    check(!vtkArrayCalculator_GetOutput(calculator), "surface output of a grid");
    auto result = take<vtkUnstructuredGrid>(vtkArrayCalculator_GetOutput_UnstructuredGrid(calculator));
    vtkNew<vtkArrayCalculator> native;
    native->SetInputData(strained);
    for (int i = 0; i < 9; ++i) native->AddScalarVariable(names[i], "Gradients", i);
    native->SetFunction(mises);
    native->SetResultArrayName("Mises");
    native->Update();
    compare(result, native->GetUnstructuredGridOutput(), "calculator");
    double worst = 0;
    auto* values = find<vtkDataArray>(result, "Mises");
    for (vtkIdType i = 0; i < values->GetNumberOfTuples(); ++i)
        worst = std::max(worst, std::fabs(values->GetComponent(i, 0) - E * k * std::fabs(grid->GetPoint(i)[1] / unit)));
    return worst / (E * k);
}

void check_stress() {
    for (const Kind& kind : kinds) {
        if (!kind.solid || kind.order < 2) continue;
        Grid grid = one_cell(kind.type, kind.points);
        add(grid, "Displacement", 3, bending);
        const double error = stress_error(grid, 1);
        std::printf("stress error %.1e, %s\n", error, label(kind).c_str());
        check(error < 1e-9, "stress: " + label(kind));
    }
}

// The body with z moved by x*x or, for order 3 and more, by x*x*x.
double bump(double x, int order) { return 0.3 * (order > 2 ? x * x * x : x * x); }

// Distance of a point from the surface of the body.
double from_surface(const double* p, int solid) {
    double d = std::min({ std::fabs(p[0]), std::fabs(p[1]), std::fabs(p[2]) });
    if (solid == 1) d = std::min({ d, std::fabs(1 - p[0]), std::fabs(1 - p[1]), std::fabs(1 - p[2]) });
    if (solid == 2) d = std::min({ d, std::fabs(1 - p[0] - p[1]), std::fabs(1 - p[2]) });
    if (solid == 3) d = std::min(d, std::fabs(1 - p[0] - p[1] - p[2]));
    return d;
}

void check_surfaces(Messages* messages) {
    double largest = 0;
    for (const Kind& kind : kinds) {
        Grid grid = one_cell(kind.type, kind.points);
        for (vtkIdType i = 0; i < kind.points; ++i) {
            double p[3];
            grid->GetPoint(i, p);
            if (kind.type != VTK_VOXEL) p[2] += bump(p[0], kind.order);
            grid->GetPoints()->SetPoint(i, p);
        }
        add(grid, "Displacement", 3, bending);
        add(grid, "Height", 1, [](const double* p, double* v) { v[0] = p[2]; });
        vtkIdType before = 0;
        for (int level = 0; level < 5; ++level) {
            const std::string what = "surface: " + label(kind) + ", level " + std::to_string(level);
            auto mine = take<vtkDataSetSurfaceFilter>(vtkDataSetSurfaceFilter_New());
            vtkNew<vtkDataSetSurfaceFilter> native;
            vtkDataSetSurfaceFilter_SetInputData(mine, grid);
            vtkDataSetSurfaceFilter_SetNonlinearSubdivisionLevel(mine, level);
            check(vtkDataSetSurfaceFilter_GetNonlinearSubdivisionLevel(mine) == level, what);
            native->SetInputData(grid);
            native->SetNonlinearSubdivisionLevel(level);
            check(vtkDataSetSurfaceFilter_Update(mine) == 1, what + ": update");
            native->Update();
            Mesh surface = take<vtkPolyData>(vtkDataSetSurfaceFilter_GetOutput(mine));
            compare(surface, native->GetOutput(), what);
            if (kind.order < 2 || level < 1) continue;
            if (level > 1) check(surface->GetNumberOfCells() == 4 * before, what + ": number of triangles");
            before = surface->GetNumberOfCells();
            // The new points are on the curved sides, and the fields are those of the cell.
            auto* height = find<vtkDataArray>(surface, "Height");
            double worst = 0;
            for (vtkIdType i = 0; i < surface->GetNumberOfPoints(); ++i) {
                double p[3];
                surface->GetPoint(i, p);
                worst = std::max(worst, std::fabs(height->GetComponent(i, 0) - p[2]));
                p[2] -= bump(p[0], kind.order);
                worst = std::max(worst, kind.solid ? from_surface(p, kind.solid) : std::fabs(p[2]));
            }
            // VTK writes these points in single precision.
            check(surface->GetPoints()->GetDataType() == VTK_FLOAT && worst < 1e-6, what + ": curved side");
            largest = std::max(largest, worst);
        }
        // The deformed cell, and the deformed surface.
        for (int poly = 0; poly < 2; ++poly) {
            auto mine = take<vtkWarpVector>(vtkWarpVector_New());
            vtkNew<vtkWarpVector> native;
            vtkNew<vtkDataSetSurfaceFilter> flat;
            flat->SetInputData(grid);
            flat->SetNonlinearSubdivisionLevel(3);
            flat->Update();
            vtkPointSet* input = poly ? static_cast<vtkPointSet*>(flat->GetOutput()) : grid;
            vtkWarpVector_SetInputData(mine, input);
            vtkWarpVector_SetInputArrayToProcess(mine, 0, 0, 0, POINTS, "Displacement");
            vtkWarpVector_SetScaleFactor(mine, 7.5);
            check(vtkWarpVector_GetScaleFactor(mine) == 7.5, "scale factor");
            native->SetInputData(input);
            native->SetInputArrayToProcess(0, 0, 0, POINTS, "Displacement");
            native->SetScaleFactor(7.5);
            check(vtkWarpVector_Update(mine) == 1, "warp: " + label(kind));
            native->Update();
            auto a = take<vtkPointSet>(vtkWarpVector_GetOutput(mine));
            auto b = take<vtkPointSet>(vtkWarpVector_GetOutput_PolyData(mine));
            check(poly ? !a && b : a && !b, "warp: type of the output");
            compare(poly ? b : a, native->GetOutput(), "warp: " + label(kind));
        }
    }
    std::printf("distance from the curved sides %.1e\n%s", largest, messages->text.c_str());
    check(messages->count == 0, "messages for good cells");
}

// A Lagrange cell of degree 3, 2 and 1 in its three directions, also read from a file.
void check_degrees() {
    auto grid = Grid::New();
    vtkNew<vtkPoints> points;
    points->SetDataTypeToDouble();
    vtkNew<vtkIdList> ids;
    for (int i = 0; i < 24; ++i) ids->InsertNextId(points->InsertNextPoint(i, 0, 0));
    grid->SetPoints(points);
    grid->InsertNextCell(VTK_LAGRANGE_HEXAHEDRON, ids);
    vtkNew<vtkDoubleArray> degrees;
    degrees->SetName("Degrees");
    degrees->SetNumberOfComponents(3);
    degrees->InsertNextTuple3(3, 2, 1);
    grid->GetCellData()->SetHigherOrderDegrees(degrees);
    vtkNew<vtkGenericCell> cell;
    grid->GetCell(0, cell);
    const double* places = cell->GetParametricCoords();
    for (int i = 0; i < 24; ++i) {
        const double* p = places + 3 * i;
        points->SetPoint(i, p[0], p[1], p[2] + bump(p[0], 3));
    }
    vtkNew<vtkXMLUnstructuredGridWriter> writer;
    writer->SetInputData(grid);
    writer->WriteToOutputStringOn();
    writer->Write();
    vtkNew<vtkXMLUnstructuredGridReader> reader;
    reader->ReadFromInputStringOn();
    reader->SetInputString(writer->GetOutputString());
    reader->Update();
    for (vtkUnstructuredGrid* input : { grid.Get(), reader->GetOutput() }) {
        auto f = take<vtkObjectBase>(vtkDataSetSurfaceFilter_New());
        vtkDataSetSurfaceFilter_SetInputData(f, input);
        vtkDataSetSurfaceFilter_SetNonlinearSubdivisionLevel(f, 3);
        check(vtkDataSetSurfaceFilter_Update(f) == 1, "degrees");
        Mesh surface = take<vtkPolyData>(vtkDataSetSurfaceFilter_GetOutput(f));
        // Level 1: two triangles for each piece, on two sides of 3*2, 3*1 and 2*1 pieces
        check(surface->GetNumberOfCells() == 16 * 2 * 2 * (6 + 3 + 2), "degrees: triangles");
        for (vtkIdType i = 0; i < surface->GetNumberOfPoints(); ++i) {
            double p[3];
            surface->GetPoint(i, p);
            p[2] -= bump(p[0], 3);
            check(from_surface(p, 1) < 1e-6, "degrees: curved side");
        }
    }
    degrees->SetTuple3(0, 2, 2, 2);
    grid->Modified();
    auto f = take<vtkObjectBase>(vtkDataSetSurfaceFilter_New());
    vtkDataSetSurfaceFilter_SetInputData(f, grid);
    check(vtkDataSetSurfaceFilter_Update(f) == 0, "wrong degrees");
}

// VTK looks for a point of a cell with a fixed distance of about 0.00035. If the points are
// closer, the strain is wrong without a message. The documents tell to use a smaller unit.
void check_small_cells() {
    for (double size : { 1., 1e-2, 1e-4 }) {
        Grid grid = one_cell(VTK_QUADRATIC_HEXAHEDRON, 20);
        add(grid, "Displacement", 3, [&](const double* p, double* u) {
            bending(p, u);
            for (int i = 0; i < 3; ++i) u[i] *= size;
        });
        for (vtkIdType i = 0; i < 20; ++i) {
            double p[3];
            grid->GetPoint(i, p);
            for (double& c : p) c *= size;
            grid->GetPoints()->SetPoint(i, p);
        }
        const double error = stress_error(grid, size);
        std::printf("stress error %.1e, size %g\n", error, size);
        check(size > 1e-3 ? error < 1e-9 : error > 1e-2, "size of the cells");
    }
}

void check_refused(Messages* messages) {
    const auto refused = [&](void* f, const std::string& reason, const std::string& what) {
        messages->text.clear();
        check(vtkDataSetSurfaceFilter_Update(f) == 0, what);
        check(messages->text.find(reason) != std::string::npos, what + ": message");
        check(vtkDataSetSurfaceFilter_Update(f) == 0, what + " again");
        check(take<vtkPolyData>(vtkDataSetSurfaceFilter_GetOutput(f))->GetNumberOfCells() == 0, what + ": output");
    };
    // Every type with one point less and one more, if this is not another order.
    for (const Kind& kind : kinds)
        for (int change : { -1, 1 }) {
            const int count = kind.points + change;
            if (kind.type == VTK_LAGRANGE_TRIANGLE && count == 7) continue;
            if (kind.type == VTK_BEZIER_TRIANGLE && count == 7) continue;
            auto grid = Grid::New();
            vtkNew<vtkPoints> points;
            vtkNew<vtkIdList> ids;
            for (int i = 0; i < count; ++i) ids->InsertNextId(points->InsertNextPoint(i, i * i, i % 3));
            grid->SetPoints(points);
            grid->InsertNextCell(kind.type, ids);
            auto f = take<vtkObjectBase>(vtkDataSetSurfaceFilter_New());
            vtkDataSetSurfaceFilter_SetInputData(f, grid);
            refused(f, "cannot have", "points of " + label(kind));
        }
    for (int type : { 60, 67, 74, 81, 200 }) {
        Grid grid = one_cell(VTK_HEXAHEDRON, 8);
        vtkNew<vtkIdList> ids;
        for (int i = 0; i < 8; ++i) ids->InsertNextId(i);
        grid->InsertNextCell(type, ids);
        auto f = take<vtkObjectBase>(vtkDataSetSurfaceFilter_New());
        vtkDataSetSurfaceFilter_SetInputData(f, grid);
        refused(f, "VTK has no cell of type", "type " + std::to_string(type));
    }
    Grid good = one_cell(VTK_QUADRATIC_HEXAHEDRON, 20);
    auto f = take<vtkObjectBase>(vtkDataSetSurfaceFilter_New());
    vtkDataSetSurfaceFilter_SetInputData(f, good);
    for (int level : { 24, 1000, std::numeric_limits<int>::max() }) {
        vtkDataSetSurfaceFilter_SetNonlinearSubdivisionLevel(f, level);
        refused(f, "too large for the memory", "level");
    }
    vtkDataSetSurfaceFilter_SetNonlinearSubdivisionLevel(f, 2);
    check(vtkDataSetSurfaceFilter_Update(f) == 1, "surface after an error");

    // Displacements
    add(good, "Displacement", 3, bending);
    add(good, "Plane", 2, [](const double*, double* u) { u[0] = u[1] = 1; });
    vtkNew<vtkDoubleArray> cell_vectors, few;
    cell_vectors->SetName("Cell");
    cell_vectors->SetNumberOfComponents(3);
    cell_vectors->InsertNextTuple3(1, 1, 1);
    good->GetCellData()->AddArray(cell_vectors);
    few->DeepCopy(cell_vectors);
    few->SetName("Few");
    good->GetPointData()->AddArray(few);
    auto warp = take<vtkObjectBase>(vtkWarpVector_New());
    check(vtkWarpVector_Update(warp) == 0, "warp without input");
    vtkWarpVector_SetInputData(warp, good);
    struct Case { int association; const char *name, *reason; double factor; vtkIdType points; };
    for (const Case& c : { Case{ POINTS, "Plane", "3 components", 1, 0 }, Case{ CELLS, "Cell", "point array", 1, 0 },
             Case{ POINTS, "Few", "fewer vectors", 1, 0 }, Case{ POINTS, "Displacement", "ScaleFactor", nan_value, 0 },
             Case{ POINTS, "Displacment", "no point vectors", 1, 20 } }) {
        vtkWarpVector_SetInputArrayToProcess(warp, 0, 0, 0, c.association, c.name);
        vtkWarpVector_SetScaleFactor(warp, c.factor);
        messages->text.clear();
        check(vtkWarpVector_Update(warp) == 0, std::string("warp ") + c.name);
        check(messages->text.find(c.reason) != std::string::npos, std::string("warp message ") + c.name);
        check(vtkWarpVector_Update(warp) == 0, std::string("warp again ") + c.name);
        auto output = take<vtkUnstructuredGrid>(vtkWarpVector_GetOutput(warp));
        check(output->GetNumberOfPoints() == c.points, std::string("warp output ") + c.name);
    }
    vtkWarpVector_SetInputArrayToProcess(warp, 0, 0, 0, POINTS, "Displacement");
    check(vtkWarpVector_Update(warp) == 1, "warp after an error");

    // Results that do not exist
    struct Formula { const char *array, *function; int component, ok; };
    for (const Formula& c : { Formula{ "Displacement", "2*a", 2, 1 }, Formula{ "Displacement", "2*a", 3, 0 },
             Formula{ "Absent", "2*a", 0, 0 }, Formula{ "Displacement", "2*(a", 0, 0 }, Formula{ "Displacement", "2*b", 0, 0 },
             Formula{ "Cell", "2*a", 0, 0 }, Formula{ "Displacement", "", 0, 0 } }) {
        auto calculator = take<vtkObjectBase>(vtkArrayCalculator_New());
        vtkArrayCalculator_SetInputData(calculator, good);
        vtkArrayCalculator_AddScalarVariable(calculator, "a", c.array, c.component);
        vtkArrayCalculator_SetFunction(calculator, c.function);
        vtkArrayCalculator_SetResultArrayName(calculator, "Displacement"); // replaces the array of the input
        for (int i = 0; i < 2; ++i)
            check(vtkArrayCalculator_Update(calculator) == c.ok, std::string("formula ") + c.function + " of " + c.array);
    }
    auto calculator = take<vtkObjectBase>(vtkArrayCalculator_New());
    check(vtkArrayCalculator_Update(calculator) == 0, "calculator without input");
    vtkArrayCalculator_SetInputData(calculator, good);
    vtkArrayCalculator_AddScalarVariable(calculator, "a", "Cell", 2);
    vtkArrayCalculator_SetFunction(calculator, "5*a");
    vtkArrayCalculator_SetAttributeTypeToCellData(calculator);
    check(vtkArrayCalculator_Update(calculator) == 1, "cell array");
}

void check_life() {
    vtkWeakPointer<vtkUnstructuredGrid> watch;
    vtkWeakPointer<vtkPolyData> surface_watch;
    Mesh result;
    {
        auto surface = take<vtkDataSetSurfaceFilter>(vtkDataSetSurfaceFilter_New());
        auto warp = take<vtkWarpVector>(vtkWarpVector_New());
        check(std::string(surface->GetClassName()) == "vtkDataSetSurfaceFilter" && surface->GetReferenceCount() == 1, "class");
        check(std::string(warp->GetClassName()) == "vtkWarpVector" && warp->GetReferenceCount() == 1, "class");
        {
            Grid grid = one_cell(VTK_QUADRATIC_TETRA, 10);
            watch = grid;
            add(grid, "Displacement", 3, bending);
            vtkDataSetSurfaceFilter_SetInputData(surface, grid);
        }
        check(watch != nullptr && vtkDataSetSurfaceFilter_Update(surface) == 1, "the filter keeps its input");
        {
            Mesh mesh = take<vtkPolyData>(vtkDataSetSurfaceFilter_GetOutput(surface));
            surface_watch = mesh;
            vtkWarpVector_SetInputData(warp, mesh);
        }
        vtkWarpVector_SetInputArrayToProcess(warp, 0, 0, 0, POINTS, "Displacement");
        surface = nullptr;
        check(!watch && surface_watch, "the grid is released, the surface is kept");
        check(vtkWarpVector_Update(warp) == 1, "warp of the surface");
        result = take<vtkPolyData>(vtkWarpVector_GetOutput_PolyData(warp));
    }
    check(!surface_watch && result->GetNumberOfPoints() == 10, "the result outlives the filters");
    check(!vtkWarpVector_Update(nullptr) && !vtkWarpVector_GetOutput_PolyData(nullptr) && !vtkArrayCalculator_Update(nullptr) &&
            !vtkArrayCalculator_GetOutput_UnstructuredGrid(nullptr) && !vtkDataSetSurfaceFilter_Update(nullptr), "null filters");
}
}

int main() {
    vtkNew<Messages> messages;
    vtkOutputWindow::SetInstance(messages);
    check_stress();
    check_small_cells();
    check_surfaces(messages);
    check_degrees();
    check_refused(messages);
    check_life();
    std::printf("FINITE_ELEMENTS_NATIVE_PASS %d comparisons\n", compared);
    return 0;
}
