// Gradient, threshold, streamlines, stream surface and cell centers of ForVtk for the
// structured grids of VTK: equal to VTK, exact where the solution is known, and with a
// message where VTK would read outside the memory.
#include <vtkCell.h>
#include <vtkCellCenters.h>
#include <vtkCellData.h>
#include <vtkCellType.h>
#include <vtkDataArray.h>
#include <vtkDataObject.h>
#include <vtkDoubleArray.h>
#include <vtkGenericCell.h>
#include <vtkGradientFilter.h>
#include <vtkIdList.h>
#include <vtkImageData.h>
#include <vtkNew.h>
#include <vtkOutputWindow.h>
#include <vtkPointData.h>
#include <vtkPoints.h>
#include <vtkPolyData.h>
#include <vtkRectilinearGrid.h>
#include <vtkSmartPointer.h>
#include <vtkStreamSurface.h>
#include <vtkStreamTracer.h>
#include <vtkStructuredGrid.h>
#include <vtkThreshold.h>
#include <vtkUnstructuredGrid.h>
#include <vtkWeakPointer.h>

#include <algorithm>
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <functional>
#include <string>
#include <vector>

#define API extern "C" __declspec(dllimport)
API void* vtkGradientFilter_New();
API void vtkGradientFilter_SetInputData(void*, void*);
API void vtkGradientFilter_SetInputScalars(void*, int, const char*);
API void vtkGradientFilter_SetComputeDivergence(void*, int);
API void vtkGradientFilter_SetComputeVorticity(void*, int);
API void vtkGradientFilter_SetComputeQCriterion(void*, int);
API int vtkGradientFilter_Update(void*);
API void* vtkGradientFilter_GetOutput(void*);
API void* vtkGradientFilter_GetOutput_ImageData(void*);
API void* vtkGradientFilter_GetOutput_RectilinearGrid(void*);
API void* vtkGradientFilter_GetOutput_StructuredGrid(void*);
API void* vtkThreshold_New();
API void vtkThreshold_SetInputData(void*, void*);
API void vtkThreshold_SetInputArrayToProcess(void*, int, int, int, int, const char*);
API void vtkThreshold_SetLowerThreshold(void*, double);
API void vtkThreshold_SetUpperThreshold(void*, double);
API void vtkThreshold_SetAllScalars(void*, int);
API int vtkThreshold_Update(void*);
API void* vtkThreshold_GetOutput(void*);
API void* vtkStreamTracer_New();
API void vtkStreamTracer_SetInputData(void*, void*);
API void vtkStreamTracer_SetSourceData(void*, void*);
API void vtkStreamTracer_SetInputArrayToProcess(void*, int, int, int, int, const char*);
API void vtkStreamTracer_SetMaximumPropagation(void*, double);
API void vtkStreamTracer_SetInitialIntegrationStep(void*, double);
API void vtkStreamTracer_SetIntegrationStepUnit(void*, int);
API void vtkStreamTracer_SetIntegratorTypeToRungeKutta4(void*);
API void vtkStreamTracer_SetIntegratorTypeToRungeKutta45(void*);
API int vtkStreamTracer_Update(void*);
API void* vtkStreamTracer_GetOutput(void*);
API void* vtkStreamSurface_New();
API void vtkStreamSurface_SetUseIterativeSeeding(void*, int);
API int vtkStreamSurface_Update(void*);
API void* vtkCellCenters_New();
API void vtkCellCenters_SetInputData(void*, void*);
API int vtkCellCenters_Update(void*);
API void* vtkCellCenters_GetOutput(void*);
API void vtkCellCenters_SetVertexCells(void*, int);
API int vtkCellCenters_GetVertexCells(void*);
API void vtkCellCenters_SetCopyArrays(void*, int);
API int vtkCellCenters_GetCopyArrays(void*);
API void vtkCellCenters_SetConvertGhostCellsToGhostPoints(void*, int);
API int vtkCellCenters_GetConvertGhostCellsToGhostPoints(void*);

namespace {
constexpr int POINTS = vtkDataObject::FIELD_ASSOCIATION_POINTS, CELLS = vtkDataObject::FIELD_ASSOCIATION_CELLS;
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

using Data = vtkSmartPointer<vtkDataSet>;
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
void compare(vtkDataSet* a, vtkDataSet* b, const std::string& what) {
    check(a && b && a->GetDataObjectType() == b->GetDataObjectType(), what + ": type");
    check(a->GetNumberOfPoints() > 0 && a->GetNumberOfPoints() == b->GetNumberOfPoints(), what + ": number of points");
    check(a->GetNumberOfCells() == b->GetNumberOfCells(), what + ": number of cells");
    for (vtkIdType i = 0; i < a->GetNumberOfPoints(); ++i) {
        double x[3], y[3];
        a->GetPoint(i, x);
        b->GetPoint(i, y);
        check(std::memcmp(x, y, sizeof x) == 0, what + ": points");
    }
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

using Field = std::function<void(const double*, double*)>;
void add(vtkDataSet* data, int association, const char* name, int components, const Field& value) {
    vtkNew<vtkDoubleArray> array;
    array->SetName(name);
    array->SetNumberOfComponents(components);
    vtkNew<vtkGenericCell> cell;
    std::vector<double> tuple(components);
    const vtkIdType count = association == POINTS ? data->GetNumberOfPoints() : data->GetNumberOfCells();
    for (vtkIdType i = 0; i < count; ++i) {
        double p[3], place[3], weights[64];
        if (association == POINTS) {
            data->GetPoint(i, p);
        } else {
            data->GetCell(i, cell);
            int part = cell->GetParametricCenter(place);
            cell->EvaluateLocation(part, place, p, weights);
        }
        value(p, tuple.data());
        array->InsertNextTuple(tuple.data());
    }
    data->GetAttributesAsFieldData(association)->AddArray(array);
}

const char* names[4] = { "image", "rectilinear", "structured", "unstructured" };
// A block of nx*ny*nz points. The last two kinds are skewed.
Data make(int kind, int nx, int ny, int nz, double size = 1) {
    const int n[3] = { nx, ny, nz };
    if (kind == 0) {
        auto grid = vtkSmartPointer<vtkImageData>::New();
        grid->SetDimensions(n);
        grid->SetOrigin(-1 * size, -1 * size, 0.5 * size);
        grid->SetSpacing(0.5 * size, 0.4 * size, 0.25 * size);
        return grid;
    }
    if (kind == 1) {
        auto grid = vtkSmartPointer<vtkRectilinearGrid>::New();
        grid->SetDimensions(n);
        for (int d = 0; d < 3; ++d) {
            vtkNew<vtkDoubleArray> x;
            for (int i = 0; i < n[d]; ++i) x->InsertNextValue((-1 + 0.4 * i + 0.05 * i * i) * size);
            d == 0 ? grid->SetXCoordinates(x) : d == 1 ? grid->SetYCoordinates(x) : grid->SetZCoordinates(x);
        }
        return grid;
    }
    vtkNew<vtkPoints> points;
    points->SetDataTypeToDouble();
    for (int k = 0; k < nz; ++k)
        for (int j = 0; j < ny; ++j)
            for (int i = 0; i < nx; ++i)
                points->InsertNextPoint((-1 + 0.5 * i + 0.1 * j) * size, (-1 + 0.4 * j + 0.1 * k) * size,
                    (0.25 * k + (nz > 1 ? 0.05 * i : 0)) * size);
    if (kind == 2) {
        auto grid = vtkSmartPointer<vtkStructuredGrid>::New();
        grid->SetDimensions(n);
        grid->SetPoints(points);
        return grid;
    }
    auto grid = vtkSmartPointer<vtkUnstructuredGrid>::New();
    grid->SetPoints(points);
    for (int k = 0; k + 1 < nz; ++k)
        for (int j = 0; j + 1 < ny; ++j)
            for (int i = 0; i + 1 < nx; ++i) {
                const vtkIdType a = i + nx * (j + ny * k), b = a + nx, c = a + nx * ny, d = c + nx;
                const vtkIdType ids[8] = { a, a + 1, b + 1, b, c, c + 1, d + 1, d };
                grid->InsertNextCell(VTK_HEXAHEDRON, 8, ids);
            }
    return grid;
}

void linear(const double* p, double* v) {
    v[0] = 1 + 2 * p[0] - 3 * p[1] + 0.5 * p[2];
    v[1] = -p[0] + 4 * p[1] + p[2];
    v[2] = 0.25 * p[0] + p[1] - 2 * p[2];
}
constexpr double slope[9] = { 2, -3, 0.5, -1, 4, 1, 0.25, 1, -2 };
void turn(const double* p, double* v) {
    v[0] = -p[1];
    v[1] = p[0];
    v[2] = 0.1;
}

vtkSmartPointer<vtkDataSet> gradient_output(void* f, int kind) {
    void* all[4] = { vtkGradientFilter_GetOutput_ImageData(f), vtkGradientFilter_GetOutput_RectilinearGrid(f),
        vtkGradientFilter_GetOutput_StructuredGrid(f), vtkGradientFilter_GetOutput(f) };
    for (int i = 0; i < 4; ++i) check((all[i] != nullptr) == (i == kind), "one type of output");
    return take<vtkDataSet>(all[kind]);
}

double* values(vtkDataSet* data, int association, const char* name) {
    auto* array = vtkDoubleArray::SafeDownCast(data->GetAttributesAsFieldData(association)->GetArray(name));
    check(array != nullptr, std::string("array ") + name);
    return array->GetPointer(0);
}

void check_gradient() {
    const int sizes[5][3] = { { 5, 4, 3 }, { 2, 2, 2 }, { 6, 5, 1 }, { 5, 1, 4 }, { 7, 1, 1 } };
    for (int kind = 0; kind < 4; ++kind)
        for (const auto& n : sizes) {
            if (kind == 3 && n[2] == 1) continue;
            if (kind > 1 && n[1] == 1) continue; // see check_upright_layer
            for (int association : { POINTS, CELLS }) {
                Data data = make(kind, n[0], n[1], n[2]);
                add(data, association, "V", 3, linear);
                const std::string what = std::string("gradient ") + names[kind] + (association == CELLS ? " cells " : " points ") +
                    std::to_string(n[0]) + "x" + std::to_string(n[1]) + "x" + std::to_string(n[2]);
                auto f = take<vtkGradientFilter>(vtkGradientFilter_New());
                vtkGradientFilter_SetInputData(f, data);
                vtkGradientFilter_SetInputScalars(f, association, "V");
                vtkGradientFilter_SetComputeDivergence(f, 1);
                vtkGradientFilter_SetComputeVorticity(f, 1);
                vtkGradientFilter_SetComputeQCriterion(f, 1);
                vtkNew<vtkGradientFilter> native;
                native->SetInputData(data);
                native->SetInputScalars(association, "V");
                native->ComputeDivergenceOn();
                native->ComputeVorticityOn();
                native->ComputeQCriterionOn();
                check(vtkGradientFilter_Update(f) == 1, what);
                native->Update();
                auto output = gradient_output(f, kind);
                compare(output, vtkDataSet::SafeDownCast(native->GetOutputDataObject(0)), what);
                // A linear field: exact also on the outer sides, in the directions that exist.
                const int cell_layers = association == CELLS ? 1 : 0;
                if (kind == 3 && cell_layers) continue; // VTK takes the mean of point values there
                const double* g = values(output, association, "Gradients");
                const double* div = values(output, association, "Divergence");
                const vtkIdType count = association == POINTS ? data->GetNumberOfPoints() : data->GetNumberOfCells();
                double worst = 0;
                for (vtkIdType i = 0; i < count; ++i) {
                    double sum = 0;
                    for (int c = 0; c < 9; ++c) {
                        const double exact = n[c % 3] - cell_layers > 1 ? slope[c] : 0;
                        if (c % 4 == 0) sum += exact;
                        worst = std::max(worst, std::fabs(g[9 * i + c] - exact));
                    }
                    worst = std::max(worst, std::fabs(div[i] - sum));
                }
                if (n[0] - cell_layers > 1 && !(kind > 1 && n[2] - cell_layers == 1)) check(worst < 1e-12, what + ": exact");
            }
        }
    // Structured grids do not have the limit of VTK for small unstructured cells.
    for (int kind = 0; kind < 3; ++kind)
        for (double size : { 1e-4, 1e-7 }) {
            Data data = make(kind, 5, 4, 3, size);
            add(data, POINTS, "V", 3, linear);
            auto f = take<vtkGradientFilter>(vtkGradientFilter_New());
            vtkGradientFilter_SetInputData(f, data);
            vtkGradientFilter_SetInputScalars(f, POINTS, "V");
            check(vtkGradientFilter_Update(f) == 1, "small grid");
            const double* g = values(gradient_output(f, kind), POINTS, "Gradients");
            double worst = 0;
            for (int i = 0; i < 9 * 60; ++i) worst = std::max(worst, std::fabs(g[i] - slope[i % 9]));
            std::printf("gradient error %.1e, %s, size %g\n", worst, names[kind], size);
            check(worst < 1e-15 / size * 10, "small grid: exact");
        }
    // x*x on equal steps h: exact inside, the error is h on the outer sides.
    Data data = make(0, 6, 3, 2);
    add(data, POINTS, "S", 1, [](const double* p, double* v) { v[0] = p[0] * p[0]; });
    auto f = take<vtkGradientFilter>(vtkGradientFilter_New());
    vtkGradientFilter_SetInputData(f, data);
    vtkGradientFilter_SetInputScalars(f, POINTS, "S");
    check(vtkGradientFilter_Update(f) == 1, "square");
    auto output = gradient_output(f, 0);
    const double* g = values(output, POINTS, "Gradients");
    for (vtkIdType i = 0; i < 36; ++i) {
        const double error = g[3 * i] - 2 * data->GetPoint(i)[0];
        const double expected = i % 6 == 0 ? 0.5 : i % 6 == 5 ? -0.5 : 0;
        check(std::fabs(error - expected) < 1e-12, "square: error on the outer sides");
    }
}

// The documents say: a layer that contains the direction without cells has the gradient 0.
void check_upright_layer() {
    auto grid = vtkSmartPointer<vtkStructuredGrid>::New();
    vtkNew<vtkPoints> points;
    for (int j = 0; j < 4; ++j)
        for (int i = 0; i < 4; ++i) points->InsertNextPoint(i, 0, j);
    grid->SetDimensions(4, 4, 1);
    grid->SetPoints(points);
    add(grid, POINTS, "V", 3, linear);
    auto f = take<vtkGradientFilter>(vtkGradientFilter_New());
    vtkGradientFilter_SetInputData(f, grid);
    vtkGradientFilter_SetInputScalars(f, POINTS, "V");
    check(vtkGradientFilter_Update(f) == 1, "upright layer");
    auto output = gradient_output(f, 2);
    const double* g = values(output, POINTS, "Gradients");
    for (int i = 0; i < 9 * 16; ++i) check(g[i] == 0, "upright layer: 0");
    grid->SetDimensions(4, 1, 4); // the same points with the layer in the other index
    check(vtkGradientFilter_Update(f) == 1, "upright layer, other index");
    output = gradient_output(f, 2);
    g = values(output, POINTS, "Gradients");
    for (int i = 0; i < 9 * 16; ++i) check(std::fabs(g[i] - (i % 3 == 1 ? 0 : slope[i % 9])) < 1e-12, "upright layer: exact");
}

void check_threshold() {
    for (int kind = 0; kind < 4; ++kind)
        for (int association : { POINTS, CELLS })
            for (int all : { 0, 1 }) {
                Data data = make(kind, 6, 5, 4);
                const auto field = [](const double* p, double* v) { v[0] = p[0] + 0.3 * p[1]; };
                add(data, POINTS, "S", 1, field);
                add(data, CELLS, "S", 1, field);
                add(data, POINTS, "V", 3, linear);
                const std::string what = std::string("threshold ") + names[kind] + (association == CELLS ? " cells" : " points");
                auto f = take<vtkThreshold>(vtkThreshold_New());
                vtkThreshold_SetInputData(f, data);
                vtkThreshold_SetInputArrayToProcess(f, 0, 0, 0, association, "S");
                vtkThreshold_SetLowerThreshold(f, -0.7);
                vtkThreshold_SetUpperThreshold(f, 0.9);
                vtkThreshold_SetAllScalars(f, all);
                vtkNew<vtkThreshold> native;
                native->SetInputData(data);
                native->SetInputArrayToProcess(0, 0, 0, association, "S");
                native->SetLowerThreshold(-0.7);
                native->SetUpperThreshold(0.9);
                native->SetAllScalars(all);
                check(vtkThreshold_Update(f) == 1, what);
                native->Update();
                auto output = take<vtkUnstructuredGrid>(vtkThreshold_GetOutput(f));
                compare(output, native->GetOutput(), what);
                // Independent selection, in the order of the cells
                const double* s = values(data, association, "S");
                vtkNew<vtkIdList> ids;
                std::vector<vtkIdType> kept;
                for (vtkIdType i = 0; i < data->GetNumberOfCells(); ++i) {
                    int inside = 0;
                    data->GetCellPoints(i, ids);
                    const int count = association == CELLS ? 1 : static_cast<int>(ids->GetNumberOfIds());
                    for (int k = 0; k < count; ++k) {
                        const double v = s[association == CELLS ? i : ids->GetId(k)];
                        inside += v >= -0.7 && v <= 0.9;
                    }
                    if (all ? inside == count : inside > 0) kept.push_back(i);
                }
                check(!kept.empty() && static_cast<vtkIdType>(kept.size()) < data->GetNumberOfCells(), what + ": useful range");
                check(static_cast<vtkIdType>(kept.size()) == output->GetNumberOfCells(), what + ": number of cells");
                const double* out_cells = values(output, CELLS, "S");
                const double* in_cells = values(data, CELLS, "S");
                for (std::size_t i = 0; i < kept.size(); ++i) {
                    check(out_cells[i] == in_cells[kept[i]], what + ": cell value");
                    double a[6], b[6];
                    data->GetCellBounds(kept[i], a);
                    output->GetCellBounds(static_cast<vtkIdType>(i), b);
                    for (int k = 0; k < 6; ++k) check(std::fabs(a[k] - b[k]) < 1e-6, what + ": place of the cell");
                }
                const double* v = values(output, POINTS, "V");
                for (vtkIdType i = 0; i < output->GetNumberOfPoints(); ++i) {
                    double exact[3];
                    linear(output->GetPoint(i), exact);
                    for (int k = 0; k < 3; ++k) check(std::fabs(v[3 * i + k] - exact[k]) < 1e-6, what + ": point value");
                }
                vtkThreshold_SetLowerThreshold(f, 50); // no cell
                vtkThreshold_SetUpperThreshold(f, 60);
                check(vtkThreshold_Update(f) == 1, what + ": no cell is not an error");
                check(take<vtkUnstructuredGrid>(vtkThreshold_GetOutput(f))->GetNumberOfCells() == 0, what + ": no cell");
            }
}

vtkSmartPointer<vtkPolyData> seeds(int count) {
    auto data = vtkSmartPointer<vtkPolyData>::New();
    vtkNew<vtkPoints> points;
    for (int i = 0; i < count; ++i) points->InsertNextPoint(0.4, 0, 0.55 + 0.05 * i);
    data->SetPoints(points);
    vtkNew<vtkIdList> ids;
    for (int i = 0; i < count; ++i) ids->InsertNextId(i);
    data->AllocateEstimate(1, count);
    data->InsertNextCell(VTK_POLY_LINE, ids);
    return data;
}

void check_streamlines() {
    double largest = 0;
    for (int kind = 0; kind < 4; ++kind)
        for (int mode = 0; mode < 5; ++mode) { // RK2, RK4, RK45, cell vectors, both kinds of surface
            Data data = make(kind, 7, 8, 5);
            add(data, POINTS, "V", 3, turn);
            add(data, CELLS, "W", 3, [](const double*, double* v) { v[0] = 1, v[1] = 0.5, v[2] = 0; });
            auto source = seeds(5);
            const std::string what = std::string("streamlines ") + names[kind] + " " + std::to_string(mode);
            const int association = mode == 3 ? CELLS : POINTS;
            const char* name = mode == 3 ? "W" : "V";
            const auto prepare = [&](vtkStreamTracer* t) {
                t->SetInputData(data);
                t->SetSourceData(source);
                t->SetInputArrayToProcess(0, 0, 0, association, name);
                t->SetMaximumPropagation(1);
                t->SetIntegrationStepUnit(vtkStreamTracer::LENGTH_UNIT);
                t->SetInitialIntegrationStep(0.08);
                if (mode == 1) t->SetIntegratorTypeToRungeKutta4();
                if (mode == 2) t->SetIntegratorTypeToRungeKutta45();
            };
            auto f = take<vtkStreamTracer>(vtkStreamTracer_New());
            vtkStreamTracer_SetInputData(f, data);
            vtkStreamTracer_SetSourceData(f, source);
            vtkStreamTracer_SetInputArrayToProcess(f, 0, 0, 0, association, name);
            vtkStreamTracer_SetMaximumPropagation(f, 1);
            vtkStreamTracer_SetIntegrationStepUnit(f, vtkStreamTracer::LENGTH_UNIT);
            vtkStreamTracer_SetInitialIntegrationStep(f, 0.08);
            if (mode == 1) vtkStreamTracer_SetIntegratorTypeToRungeKutta4(f);
            if (mode == 2) vtkStreamTracer_SetIntegratorTypeToRungeKutta45(f);
            vtkNew<vtkStreamTracer> native;
            prepare(native);
            check(vtkStreamTracer_Update(f) == 1, what);
            native->Update();
            auto lines = take<vtkPolyData>(vtkStreamTracer_GetOutput(f));
            compare(lines, native->GetOutput(), what);
            check(lines->GetNumberOfLines() == 5, what + ": lines");
            // Constant velocity gives straight lines, rotation keeps the distance from the axis.
            // Trilinear cells hold the linear field exactly, so only the time step has an error.
            const bool second = mode == 0 || mode == 4; // RK2 is the default
            double worst = 0;
            for (vtkIdType i = 0; i < lines->GetNumberOfPoints(); ++i) {
                const double* p = lines->GetPoint(i);
                worst = std::max(worst, mode == 3 ? std::fabs(p[1] - 0.5 * (p[0] - 0.4)) : std::fabs(std::hypot(p[0], p[1]) - 0.4));
            }
            // A step of 0.08 turns by q = 0.2 rad. The radius grows by q^4/8 with RK2 and shrinks
            // by q^6/144 with RK4, in 13 steps. RK45 keeps the error of a step below 1e-6.
            const double bound = second ? std::pow(0.2, 4) / 8 : mode == 2 ? 1e-6 : std::pow(0.2, 6) / 144;
            check(worst < 0.4 * 14 * bound, what + ": exact " + std::to_string(worst * 1e6) + "e-6");
            largest = std::max(largest, second ? 0 : worst);

            if (mode == 3) continue;
            auto surface = take<vtkStreamTracer>(vtkStreamSurface_New());
            vtkStreamTracer_SetInputData(surface, data);
            vtkStreamTracer_SetInputArrayToProcess(surface, 0, 0, 0, POINTS, "V");
            vtkStreamTracer_SetMaximumPropagation(surface, 0.5);
            vtkStreamTracer_SetInitialIntegrationStep(surface, 0.2);
            check(vtkStreamSurface_Update(surface) == 0, what + ": surface without seeds");
            vtkStreamTracer_SetSourceData(surface, source);
            vtkStreamSurface_SetUseIterativeSeeding(surface, mode == 4);
            vtkNew<vtkStreamSurface> native_surface;
            native_surface->SetInputData(data);
            native_surface->SetInputArrayToProcess(0, 0, 0, POINTS, "V");
            native_surface->SetMaximumPropagation(0.5);
            native_surface->SetInitialIntegrationStep(0.2);
            native_surface->SetSourceData(source);
            native_surface->SetUseIterativeSeeding(mode == 4);
            check(vtkStreamSurface_Update(surface) == 1, what + ": surface");
            native_surface->Update();
            compare(take<vtkPolyData>(vtkStreamTracer_GetOutput(surface)), native_surface->GetOutput(), what + ": surface");
        }
    std::printf("streamline error %.1e with RK4 and RK45\n", largest);
}

vtkSmartPointer<vtkPolyData> centers(vtkDataSet* data, const std::string& what, int vertices = 0, int arrays = 1, int ghosts = 1) {
    auto f = take<vtkCellCenters>(vtkCellCenters_New());
    check(vtkCellCenters_GetVertexCells(f) == 0 && vtkCellCenters_GetCopyArrays(f) == 1 &&
            vtkCellCenters_GetConvertGhostCellsToGhostPoints(f) == 1, "defaults");
    vtkCellCenters_SetInputData(f, data);
    vtkCellCenters_SetVertexCells(f, vertices);
    vtkCellCenters_SetCopyArrays(f, arrays);
    vtkCellCenters_SetConvertGhostCellsToGhostPoints(f, ghosts);
    check(vtkCellCenters_GetVertexCells(f) == vertices && vtkCellCenters_GetCopyArrays(f) == arrays &&
            vtkCellCenters_GetConvertGhostCellsToGhostPoints(f) == ghosts, "settings");
    vtkNew<vtkCellCenters> native;
    native->SetInputData(data);
    native->SetVertexCells(vertices != 0);
    native->SetCopyArrays(arrays != 0);
    native->SetConvertGhostCellsToGhostPoints(ghosts != 0);
    check(vtkCellCenters_Update(f) == 1, what);
    native->Update();
    auto output = take<vtkPolyData>(vtkCellCenters_GetOutput(f));
    compare(output, native->GetOutput(), what);
    return output;
}

void check_centers() {
    const auto place = [](const double* p, double* v) { std::copy(p, p + 3, v); };
    for (int kind = 0; kind < 4; ++kind) {
        Data data = make(kind, 5, 4, 3);
        add(data, POINTS, "P", 3, place);
        add(data, CELLS, "W", 3, turn);
        for (int options = 0; options < 4; ++options) {
            const std::string what = std::string("centers ") + names[kind];
            auto output = centers(data, what, options & 1, options >> 1);
            check(output->GetNumberOfPoints() == 24 && output->GetNumberOfVerts() == (options & 1 ? 24 : 0), what + ": count");
            check(output->GetPointData()->GetNumberOfArrays() == (options >> 1), what + ": arrays");
            vtkNew<vtkIdList> ids;
            for (vtkIdType i = 0; i < 24; ++i) { // the mean of the corners, because the sides are flat
                double mean[3] = { 0, 0, 0 };
                data->GetCellPoints(i, ids);
                for (int k = 0; k < 8; ++k)
                    for (int d = 0; d < 3; ++d) mean[d] += data->GetPoint(ids->GetId(k))[d] / 8;
                for (int d = 0; d < 3; ++d) check(std::fabs(output->GetPoint(i)[d] - mean[d]) < 1e-14, what + ": place");
            }
            if (options >> 1)
                check(std::memcmp(values(output, POINTS, "W"), values(data, CELLS, "W"), 72 * sizeof(double)) == 0,
                    what + ": values");
        }
    }
    // An empty cell gives no point, and the values stay with their cells. Ghost cells.
    auto grid = vtkSmartPointer<vtkUnstructuredGrid>::New();
    vtkNew<vtkPoints> points;
    for (int i = 0; i < 6; ++i) points->InsertNextPoint(i / 2, i % 2, 0);
    grid->SetPoints(points);
    const vtkIdType quads[2][4] = { { 0, 2, 3, 1 }, { 2, 4, 5, 3 } };
    grid->InsertNextCell(VTK_QUAD, 4, quads[0]);
    grid->InsertNextCell(VTK_EMPTY_CELL, 0, quads[0]);
    grid->InsertNextCell(VTK_QUAD, 4, quads[1]);
    vtkNew<vtkDoubleArray> number;
    number->SetName("Number");
    for (int i = 0; i < 3; ++i) number->InsertNextValue(i);
    grid->GetCellData()->AddArray(number);
    auto output = centers(grid, "empty cell");
    const double* n = values(output, POINTS, "Number");
    check(output->GetNumberOfPoints() == 2 && n[0] == 0 && n[1] == 2 && output->GetPoint(1)[0] == 1.5, "empty cell");
    grid->AllocateCellGhostArray();
    grid->GetCellGhostArray()->SetValue(2, vtkDataSetAttributes::HIDDENCELL);
    output = centers(grid, "ghost cell");
    check(output->GetPointData()->GetGhostArray()->GetValue(1) == vtkDataSetAttributes::HIDDENPOINT, "ghost point");
    centers(grid, "ghost cell without conversion", 0, 1, 0);
    // Cells of a surface, and cells with curved sides
    centers(seeds(4), "poly line");
    for (int type : { VTK_QUADRATIC_HEXAHEDRON, VTK_QUADRATIC_TETRA, VTK_TRIQUADRATIC_HEXAHEDRON, VTK_BIQUADRATIC_QUAD }) {
        auto cell = vtkSmartPointer<vtkCell>::Take(vtkGenericCell::InstantiateCell(type));
        const int count = static_cast<int>(cell->GetNumberOfPoints());
        const double* p = cell->GetParametricCoords();
        auto one = vtkSmartPointer<vtkUnstructuredGrid>::New();
        vtkNew<vtkPoints> x;
        x->SetDataTypeToDouble();
        vtkNew<vtkIdList> ids;
        // The sides are bent by z = x*x, so the center is at the bent place too.
        for (int i = 0; i < count; ++i) ids->InsertNextId(x->InsertNextPoint(p[3 * i], p[3 * i + 1],
            p[3 * i + 2] + p[3 * i] * p[3 * i]));
        one->SetPoints(x);
        one->InsertNextCell(type, ids);
        double middle[3];
        cell->GetParametricCenter(middle);
        const double* c = centers(one, "curved cell")->GetPoint(0);
        check(std::fabs(c[0] - middle[0]) + std::fabs(c[1] - middle[1])
            + std::fabs(c[2] - middle[2] - middle[0] * middle[0]) < 1e-14,
            "center of the curved cell");
    }
}

void check_refused(Messages* messages) {
    const auto refused = [&](const std::function<int()>& update, const std::function<vtkIdType()>& count, const std::string& reason,
                             const std::string& what) {
        messages->text.clear();
        check(update() == 0, what);
        check(messages->text.find(reason) != std::string::npos, what + ": message " + messages->text.substr(0, 300));
        check(update() == 0, what + " again");
        check(count() == 0, what + ": output");
    };
    const auto small = [](vtkDataSet* data, int association, const char* name, int components, vtkIdType count) {
        vtkNew<vtkDoubleArray> array;
        array->SetName(name);
        array->SetNumberOfComponents(components);
        array->SetNumberOfTuples(count);
        array->Fill(1);
        data->GetAttributesAsFieldData(association)->AddArray(array);
    };
    struct Case { const char *name, *reason; int association; };
    for (int kind = 0; kind < 4; ++kind)
        for (const Case& c : { Case{ "Few", "too few values: Few", POINTS }, Case{ "Few", "too few values: Few", CELLS },
                 Case{ "Absent", "o", POINTS }, Case{ "Absent", "o", CELLS } }) {
            Data data = make(kind, 4, 4, 4);
            add(data, POINTS, "V", 3, linear);
            add(data, CELLS, "V", 3, linear);
            if (c.name[0] == 'F') small(data, c.association, "Few", 3, 20);
            const std::string what = std::string(" ") + names[kind] + " " + c.name
                + (c.association == CELLS ? " cells" : " points");
            auto g = take<vtkGradientFilter>(vtkGradientFilter_New());
            vtkGradientFilter_SetInputData(g, data);
            vtkGradientFilter_SetInputScalars(g, c.association, c.name);
            refused([&] { return vtkGradientFilter_Update(g); }, [&] { return gradient_output(g,
                kind)->GetPointData()->GetNumberOfArrays(); },
                c.name[0] == 'F' ? c.reason : "No input array", "gradient" + what);
            vtkGradientFilter_SetInputScalars(g, c.association, "V"); // the short array is only passed
            check(vtkGradientFilter_Update(g) == 1, "gradient after an error" + what);
            auto t = take<vtkThreshold>(vtkThreshold_New());
            vtkThreshold_SetInputData(t, data);
            vtkThreshold_SetInputArrayToProcess(t, 0, 0, 0, c.association, c.name);
            refused([&] { return vtkThreshold_Update(t); },
                [&] { return take<vtkUnstructuredGrid>(vtkThreshold_GetOutput(t))->GetNumberOfPoints(); },
                c.name[0] == 'F' ? c.reason : "no such numeric array", "threshold" + what);
            auto s = take<vtkStreamTracer>(vtkStreamTracer_New());
            vtkStreamTracer_SetInputData(s, data);
            vtkStreamTracer_SetInputArrayToProcess(s, 0, 0, 0, c.association, c.name);
            refused([&] { return vtkStreamTracer_Update(s); },
                [&] { return take<vtkPolyData>(vtkStreamTracer_GetOutput(s))->GetNumberOfPoints(); },
                c.name[0] == 'F' ? c.reason : "no such vector array", "streamlines" + what);
            auto source = seeds(2);
            auto u = take<vtkStreamTracer>(vtkStreamSurface_New());
            vtkStreamTracer_SetInputData(u, data);
            vtkStreamTracer_SetSourceData(u, source);
            vtkStreamTracer_SetInputArrayToProcess(u, 0, 0, 0, c.association, c.name);
            refused([&] { return vtkStreamSurface_Update(u); },
                [&] { return take<vtkPolyData>(vtkStreamTracer_GetOutput(u))->GetNumberOfPoints(); },
                c.name[0] == 'F' ? c.reason : "no such vector array", "stream surface" + what);
            if (c.name[0] == 'F' && c.association == CELLS) {
                auto e = take<vtkCellCenters>(vtkCellCenters_New());
                vtkCellCenters_SetInputData(e, data);
                refused([&] { return vtkCellCenters_Update(e); },
                    [&] { return take<vtkPolyData>(vtkCellCenters_GetOutput(e))->GetNumberOfPoints(); }, c.reason,
                        "centers" + what);
            }
            small(data, POINTS, "Few", 3, 64);
            small(data, CELLS, "Few", 3, 27);
            small(data, POINTS, "Four", 4, 64);
            vtkStreamTracer_SetInputArrayToProcess(s, 0, 0, 0, POINTS, "Four");
            refused([&] { return vtkStreamTracer_Update(s); },
                [&] { return take<vtkPolyData>(vtkStreamTracer_GetOutput(s))->GetNumberOfPoints(); }, "3 components",
                    "4 components");
            vtkStreamTracer_SetInputArrayToProcess(s, 0, 0, 0, POINTS, "Few");
            check(vtkStreamTracer_Update(s) == 1, "streamlines after an error" + what);
        }
    // Dimensions that do not belong to the points
    for (int kind : { 1, 2 }) {
        Data data = make(kind, 4, 4, 4);
        if (kind == 1) vtkRectilinearGrid::SafeDownCast(data)->SetDimensions(5, 4, 4);
        else vtkStructuredGrid::SafeDownCast(data)->SetDimensions(4, 4, 5);
        small(data, POINTS, "V", 3, 100);
        small(data, CELLS, "V", 3, 100);
        const char* reason = "does not fit the dimensions";
        auto g = take<vtkGradientFilter>(vtkGradientFilter_New());
        vtkGradientFilter_SetInputData(g, data);
        vtkGradientFilter_SetInputScalars(g, POINTS, "V");
        refused([&] { return vtkGradientFilter_Update(g); }, [&] { return gradient_output(g,
            kind)->GetPointData()->GetNumberOfArrays(); },
            reason, "gradient dimensions");
        auto t = take<vtkThreshold>(vtkThreshold_New());
        vtkThreshold_SetInputData(t, data);
        vtkThreshold_SetInputArrayToProcess(t, 0, 0, 0, CELLS, "V");
        refused([&] { return vtkThreshold_Update(t); },
            [&] { return take<vtkUnstructuredGrid>(vtkThreshold_GetOutput(t))->GetNumberOfPoints(); }, reason,
                "threshold dimensions");
        auto s = take<vtkStreamTracer>(vtkStreamTracer_New());
        vtkStreamTracer_SetInputData(s, data);
        vtkStreamTracer_SetInputArrayToProcess(s, 0, 0, 0, POINTS, "V");
        refused([&] { return vtkStreamTracer_Update(s); },
            [&] { return take<vtkPolyData>(vtkStreamTracer_GetOutput(s))->GetNumberOfPoints(); }, reason, "streamline dimensions");
        auto e = take<vtkCellCenters>(vtkCellCenters_New());
        vtkCellCenters_SetInputData(e, data);
        refused([&] { return vtkCellCenters_Update(e); },
            [&] { return take<vtkPolyData>(vtkCellCenters_GetOutput(e))->GetNumberOfPoints(); }, reason, "center dimensions");
    }
    // A cell with too few points
    const vtkIdType ids[8] = { 0, 1, 2, 3, 4, 5, 6, 7 };
    auto bad = vtkSmartPointer<vtkUnstructuredGrid>::New();
    Data good = make(3, 3, 3, 3);
    bad->DeepCopy(good);
    bad->InsertNextCell(VTK_QUADRATIC_HEXAHEDRON, 8, ids);
    auto e = take<vtkCellCenters>(vtkCellCenters_New());
    check(vtkCellCenters_Update(e) == 0, "no input");
    vtkCellCenters_SetInputData(e, bad);
    refused([&] { return vtkCellCenters_Update(e); },
        [&] { return take<vtkPolyData>(vtkCellCenters_GetOutput(e))->GetNumberOfPoints(); }, "cannot have 8 points", "short cell");
    vtkCellCenters_SetInputData(e, good);
    check(vtkCellCenters_Update(e) == 1, "centers after an error");
    vtkCellCenters_SetInputData(e, vtkNew<vtkUnstructuredGrid>());
    check(vtkCellCenters_Update(e) == 1, "no cells");
}

void check_life() {
    vtkWeakPointer<vtkDataSet> watch;
    vtkSmartPointer<vtkPolyData> points;
    vtkSmartPointer<vtkDataSet> slopes;
    vtkWeakPointer<vtkGradientFilter> filter_watch;
    {
        auto e = take<vtkCellCenters>(vtkCellCenters_New());
        auto g = take<vtkGradientFilter>(vtkGradientFilter_New());
        auto s = take<vtkStreamTracer>(vtkStreamTracer_New());
        auto u = take<vtkStreamTracer>(vtkStreamSurface_New());
        auto t = take<vtkThreshold>(vtkThreshold_New());
        filter_watch = g;
        check(std::string(e->GetClassName()) == "vtkCellCenters" && e->GetReferenceCount() == 1, "class");
        check(std::string(g->GetClassName()) == "vtkGradientFilter" && g->GetReferenceCount() == 1, "class");
        check(std::string(s->GetClassName()) == "vtkStreamTracer" && s->GetReferenceCount() == 1, "class");
        check(std::string(u->GetClassName()) == "vtkStreamSurface" && u->GetReferenceCount() == 1, "class");
        check(std::string(t->GetClassName()) == "vtkThreshold" && t->GetReferenceCount() == 1, "class");
        {
            Data data = make(2, 4, 4, 4);
            add(data, POINTS, "V", 3, linear);
            add(data, CELLS, "V", 3, linear);
            watch = data;
            vtkCellCenters_SetInputData(e, data);
            vtkGradientFilter_SetInputData(g, data);
        }
        vtkGradientFilter_SetInputScalars(g, POINTS, "V");
        check(watch && vtkCellCenters_Update(e) == 1 && vtkGradientFilter_Update(g) == 1, "the filters keep their input");
        points = take<vtkPolyData>(vtkCellCenters_GetOutput(e));
        slopes = gradient_output(g, 2);
        // Another type of input gives another type of output. The first output stays.
        Data image = make(0, 3, 3, 3);
        add(image, POINTS, "V", 3, linear);
        vtkGradientFilter_SetInputData(g, image);
        check(vtkGradientFilter_Update(g) == 1 && gradient_output(g, 0)->GetNumberOfPoints() == 27, "new type");
    }
    check(!watch && !filter_watch && points->GetNumberOfPoints() == 27 && slopes->GetNumberOfPoints() == 64, "the results stay");
    check(std::fabs(values(slopes, POINTS, "Gradients")[4] - 4) < 1e-12 && values(points, POINTS, "V"), "values of the results");
    check(!vtkCellCenters_Update(nullptr) && !vtkCellCenters_GetOutput(nullptr) && !vtkGradientFilter_Update(nullptr) &&
            !vtkGradientFilter_GetOutput_ImageData(nullptr) && !vtkThreshold_Update(nullptr) && !vtkStreamTracer_Update(nullptr) &&
            !vtkStreamSurface_Update(nullptr) && !vtkCellCenters_GetCopyArrays(nullptr), "null filters");
}
}

int main() {
    vtkNew<Messages> messages;
    vtkOutputWindow::SetInstance(messages);
    check_gradient();
    check_upright_layer();
    check_threshold();
    check_streamlines();
    check_centers();
    check(messages->count == 0, "messages for good input: " + messages->text.substr(0, 400));
    check_refused(messages);
    check_life();
    std::printf("STRUCTURED_GRIDS_NATIVE_PASS %d comparisons\n", compared);
    return 0;
}
