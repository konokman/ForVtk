// The particle filters of ForVtk against VTK classes that are used directly,
// with a time source that is written only for this test.
#include <vtkAbstractCellLocator.h>
#include <vtkAlgorithm.h>
#include <vtkCellType.h>
#include <vtkDataArray.h>
#include <vtkDoubleArray.h>
#include <vtkGenericCell.h>
#include <vtkIdList.h>
#include <vtkInformation.h>
#include <vtkInformationVector.h>
#include <vtkNew.h>
#include <vtkObjectFactory.h>
#include <vtkParticleTracer.h>
#include <vtkPointData.h>
#include <vtkPoints.h>
#include <vtkPolyData.h>
#include <vtkSmartPointer.h>
#include <vtkStreaklineFilter.h>
#include <vtkStreamingDemandDrivenPipeline.h>
#include <vtkUnstructuredGrid.h>
#include <vtkUnstructuredGridAlgorithm.h>

#include <algorithm>
#include <array>
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <initializer_list>
#include <map>
#include <string>
#include <utility>
#include <vector>

#ifdef _WIN32
#define FV_IMPORT extern "C" __declspec(dllimport)
#else
#define FV_IMPORT extern "C"
#endif
FV_IMPORT void* ForVtkTemporalSource_New();
FV_IMPORT int ForVtkTemporalSource_SetMesh(void*, void*);
FV_IMPORT int ForVtkTemporalSource_SetNoPriorTemporalAccessInformationKey(void*);
FV_IMPORT int ForVtkTemporalSource_AddTimeStep(void*, double, const double*, long long);
FV_IMPORT int ForVtkTemporalSource_AddTimeStepWithPoints(void*, double, const double*, const double*, long long);
FV_IMPORT int ForVtkTemporalSource_AddTimeStepWithMesh(void*, double, const double*, void*, long long);
FV_IMPORT int ForVtkTemporalSource_GetRefusal(void*);
FV_IMPORT void* vtkParticleTracer_New();
FV_IMPORT void vtkParticleTracer_SetForceReinjectionEveryNSteps(void*, int);
FV_IMPORT void* vtkStreaklineFilter_New();
FV_IMPORT void* vtkParticlePathFilter_New();
FV_IMPORT int vtkParticleTracerBase_ForVtkSetInputSource(void*, void*);
FV_IMPORT int vtkParticleTracerBase_SetInputData(void*, int, void*);
FV_IMPORT int vtkParticleTracerBase_UpdateTimeStep(void*, double);
FV_IMPORT void* vtkParticleTracerBase_GetOutput(void*);

namespace {
using Pipeline = vtkStreamingDemandDrivenPipeline;

void Check(bool ok, const char* text) {
    if (ok) return;
    std::printf("FAILED: %s\n", text);
    std::exit(1);
}

// A moving mesh changes its place and the shape of its cells, which are then no
// longer rectangular.
bool Moving = false;
// The solver makes a new mesh in each step, with other numbers and types of cells.
bool Remesh = false;
enum Cells { Hexa, Tetra, Mixed } Kind = Hexa;

vtkSmartPointer<vtkUnstructuredGrid> MakeGrid(double t = 0) {
    const int step = Remesh ? static_cast<int>(std::lround(10 * t)) : 0;
    const vtkIdType n = Remesh ? 7 + (step * 5) % 11 : 12;
    const Cells kind = Remesh ? static_cast<Cells>((step + step / 10) % 3) : Kind;
    const double h = 5.5 / static_cast<double>(n - 1);
    vtkNew<vtkPoints> points;
    points->SetDataTypeToDouble();
    for (vtkIdType k = 0; k < 2; ++k)
        for (vtkIdType j = 0; j < n; ++j)
            for (vtkIdType i = 0; i < n; ++i) {
                const double x = h * i, y = h * j, s = Moving ? 1 : 0;
                points->InsertNextPoint(x + s * (0.3 * t + 0.15 * std::sin(2 * y + 3 * t)),
                                        y + s * 0.15 * std::sin(2 * x - 2 * t), 1.0 * k + s * 0.05 * std::sin(x + y + t));
            }
    auto grid = vtkSmartPointer<vtkUnstructuredGrid>::New();
    grid->SetPoints(points);
    grid->Allocate(n * n);
    for (vtkIdType j = 0; j + 1 < n; ++j)
        for (vtkIdType i = 0; i + 1 < n; ++i) {
            const vtkIdType p = i + n * j, z = n * n;
            const vtkIdType ids[8] = {p, p + 1, p + n + 1, p + n, p + z, p + 1 + z, p + n + 1 + z, p + n + z};
            const auto add = [&](int type, std::initializer_list<int> corners) {
                std::vector<vtkIdType> cell;
                for (const int c : corners) cell.push_back(ids[c]);
                grid->InsertNextCell(type, static_cast<vtkIdType>(cell.size()), cell.data());
            };
            // A box of a mixed mesh is one hexahedron, two wedges, or three pyramids
            // and tetrahedra.
            const vtkIdType shape = kind == Hexa ? 0 : kind == Tetra ? 3 : (i + 2 * j) % 4;
            if (shape == 0) {
                add(VTK_HEXAHEDRON, {0, 1, 2, 3, 4, 5, 6, 7});
            } else if (shape == 1) {
                add(VTK_WEDGE, {0, 2, 1, 4, 6, 5});
                add(VTK_WEDGE, {0, 3, 2, 4, 7, 6});
            } else if (shape == 2) {
                add(VTK_PYRAMID, {0, 1, 2, 3, 6});
                add(VTK_PYRAMID, {0, 4, 5, 1, 6});
                add(VTK_PYRAMID, {0, 3, 7, 4, 6});
            } else {
                for (const auto& c : {std::array<int, 2>{1, 2}, {2, 3}, {3, 7}, {7, 4}, {4, 5}, {5, 1}})
                    add(VTK_TETRA, {0, c[0], c[1], 6});
            }
        }
    return grid;
}

// Not linear in space or time. The largest speed is below 1.
vtkSmartPointer<vtkDoubleArray> MakeVelocity(vtkUnstructuredGrid* grid, double t) {
    auto velocity = vtkSmartPointer<vtkDoubleArray>::New();
    velocity->SetName("Velocity");
    velocity->SetNumberOfComponents(3);
    for (vtkIdType i = 0; i < grid->GetNumberOfPoints(); ++i) {
        double x[3];
        grid->GetPoint(i, x);
        velocity->InsertNextTuple3(0.4 + 0.2 * std::sin(x[1] + t), 0.3 * std::cos(x[0] - 2 * t), 0.02 * x[0] * (0.5 - x[2]));
    }
    return velocity;
}

// The mesh and the velocity of the solver at time t.
void AddStep(void* source, double t) {
    auto grid = MakeGrid(t);
    auto velocity = MakeVelocity(grid, t);
    const vtkIdType n = grid->GetNumberOfPoints();
    if (Remesh) {
        Check(ForVtkTemporalSource_AddTimeStepWithMesh(source, t, velocity->GetPointer(0), grid, n) == 1, "new mesh");
        // The source must not refer to the mesh or the velocity of the solver.
        velocity->Fill(1e30);
        grid->GetPoints()->GetData()->Fill(1e30);
        return;
    }
    const auto* points = static_cast<double*>(grid->GetPoints()->GetVoidPointer(0));
    Check((Moving ? ForVtkTemporalSource_AddTimeStepWithPoints(source, t, velocity->GetPointer(0), points, n)
                  : ForVtkTemporalSource_AddTimeStep(source, t, velocity->GetPointer(0), n)) == 1, "time step");
}

// Each time step has its own points, and its search structure finds the same
// cells as a test of all cells.
void CheckSearch(void* source, const std::vector<double>& times) {
    auto* algorithm = vtkAlgorithm::SafeDownCast(static_cast<vtkObjectBase*>(source));
    vtkNew<vtkGenericCell> cell;
    int inside = 0, outside = 0;
    std::vector<vtkSmartPointer<vtkUnstructuredGrid>> kept;
    for (const double t : times) {
        algorithm->UpdateTimeStep(t);
        kept.push_back(vtkUnstructuredGrid::SafeDownCast(algorithm->GetOutputDataObject(0)));
    }
    // All steps are still there: look at them again from the first one.
    for (size_t k = 0; k < times.size(); ++k) {
        auto expected = MakeGrid(times[k]);
        auto* grid = kept[k].Get();
        for (vtkIdType i = 0; i < expected->GetNumberOfPoints(); ++i) {
            double a[3], b[3];
            grid->GetPoint(i, a);
            expected->GetPoint(i, b);
            Check(a[0] == b[0] && a[1] == b[1] && a[2] == b[2], "points of the time step");
        }
        Check(grid->GetNumberOfCells() == expected->GetNumberOfCells(), "cells of the time step");
        for (int i = 0; i < 2000; ++i) {
            double x[3] = {-0.5 + 0.0973 * (i % 80), -0.4 + 0.2571 * (i / 80), 0.4}, near[3], p[3], w[8], d;
            int sub;
            std::vector<vtkIdType> cells;
            for (vtkIdType c = 0; c < expected->GetNumberOfCells(); ++c)
                if (expected->GetCell(c)->EvaluatePosition(x, near, sub, p, d, w) == 1) cells.push_back(c);
            const vtkIdType found = grid->GetCellLocator()->FindCell(x, 0, cell, sub, p, w);
            Check(cells.empty() ? found < 0 : std::find(cells.begin(), cells.end(), found) != cells.end(), "cell search");
            ++(cells.empty() ? outside : inside);
        }
    }
    std::printf("cell search: %d points inside, %d outside\n", inside, outside);
    Check(inside > 1000 && outside > 100, "search points");
}

class NativeSource : public vtkUnstructuredGridAlgorithm {
public:
    static NativeSource* New();
    vtkTypeMacro(NativeSource, vtkUnstructuredGridAlgorithm);
    std::vector<double> Times;

    vtkTypeBool ProcessRequest(vtkInformation* request, vtkInformationVector** input,
                               vtkInformationVector* output) override {
        if (request->Has(vtkDemandDrivenPipeline::REQUEST_DATA_NOT_GENERATED())) {
            vtkNew<vtkUnstructuredGrid> next;
            output->GetInformationObject(0)->Set(vtkDataObject::DATA_OBJECT(), next);
        }
        return this->Superclass::ProcessRequest(request, input, output);
    }

protected:
    NativeSource() { this->SetNumberOfInputPorts(0); }
    int RequestInformation(vtkInformation*, vtkInformationVector**, vtkInformationVector* output) override {
        const double range[2] = {this->Times.front(), this->Times.back()};
        auto* info = output->GetInformationObject(0);
        info->Set(Pipeline::TIME_STEPS(), this->Times.data(), static_cast<int>(this->Times.size()));
        info->Set(Pipeline::TIME_RANGE(), range, 2);
        return 1;
    }
    int RequestData(vtkInformation*, vtkInformationVector**, vtkInformationVector* output) override {
        auto* info = output->GetInformationObject(0);
        const double t = info->Get(Pipeline::UPDATE_TIME_STEP());
        auto grid = MakeGrid(t);
        grid->GetPointData()->SetVectors(MakeVelocity(grid, t));
        auto* out = vtkUnstructuredGrid::GetData(info);
        out->ShallowCopy(grid);
        out->GetInformation()->Set(vtkDataObject::DATA_TIME_STEP(), t);
        return 1;
    }
};
vtkStandardNewMacro(NativeSource);

using Key = std::pair<int, int>;

// VTK 9.6 stores only the x component in Vorticity.
// The values of each particle; its key is the seed and the time step of its start.
std::map<Key, std::vector<double>> Particles(vtkPolyData* data, bool rotation) {
    const std::array<std::pair<const char*, int>, 9> arrays = {{{"Velocity", 3}, {"ErrorCode", 1}, {"ParticleAge", 1},
        {"ParticleId", 1}, {"ParticleSourceId", 1}, {"Vorticity", 1}, {"AngularVelocity", 1}, {"InjectedPointId", 1},
        {"Rotation", 1}}};
    std::map<Key, std::vector<double>> result;
    auto* fields = data->GetPointData();
    auto* seed = fields->GetArray("InjectedPointId");
    auto* step = fields->GetArray("InjectionStepId");
    Check(seed && step, "particle numbers");
    for (vtkIdType i = 0; i < data->GetNumberOfPoints(); ++i) {
        std::vector<double> values(3);
        data->GetPoint(i, values.data());
        for (const auto& a : arrays) {
            if (!rotation && !std::strcmp(a.first, "Rotation")) continue;
            auto* array = fields->GetArray(a.first);
            Check(array && array->GetNumberOfComponents() == a.second && array->GetNumberOfTuples() == data->GetNumberOfPoints(), a.first);
            for (int c = 0; c < a.second; ++c) values.push_back(array->GetComponent(i, c));
        }
        const Key key(static_cast<int>(seed->GetComponent(i, 0)), static_cast<int>(step->GetComponent(i, 0)));
        Check(result.emplace(key, values).second, "repeated particle");
    }
    return result;
}

void Compare(const std::map<Key, std::vector<double>>& a, const std::map<Key, std::vector<double>>& b, const char* text) {
    double error = 0;
    Check(!a.empty() && a.size() == b.size(), text);
    for (const auto& p : a) {
        const auto q = b.find(p.first);
        Check(q != b.end() && q->second.size() == p.second.size(), text);
        for (size_t i = 0; i < p.second.size(); ++i) error = std::max(error, std::abs(p.second[i] - q->second[i]));
    }
    std::printf("%s: %zu particles, largest difference %.3g\n", text, a.size(), error);
    Check(error < 1e-5, text);
}

vtkSmartPointer<vtkPolyData> Output(void* filter) {
    vtkSmartPointer<vtkPolyData> data;
    data.TakeReference(static_cast<vtkPolyData*>(vtkParticleTracerBase_GetOutput(filter)));
    return data;
}

// Equal points, arrays and cells, in the same order
void CheckSame(vtkPolyData* a, vtkPolyData* b) {
    Check(a->GetNumberOfPoints() > 0 && a->GetNumberOfPoints() == b->GetNumberOfPoints(), "path points");
    Check(a->GetNumberOfCells() == b->GetNumberOfCells(), "path cells");
    Check(a->GetPointData()->GetNumberOfArrays() == b->GetPointData()->GetNumberOfArrays(), "path arrays");
    const auto same = [](vtkDataArray* x, vtkDataArray* y) {
        Check(x && y && x->GetNumberOfComponents() == y->GetNumberOfComponents(), "path components");
        for (vtkIdType i = 0; i < x->GetNumberOfTuples(); ++i)
            for (int c = 0; c < x->GetNumberOfComponents(); ++c)
                Check(x->GetComponent(i, c) == y->GetComponent(i, c), x->GetName() ? x->GetName() : "path position");
    };
    same(a->GetPoints()->GetData(), b->GetPoints()->GetData());
    for (int i = 0; i < a->GetPointData()->GetNumberOfArrays(); ++i)
        same(a->GetPointData()->GetArray(i), b->GetPointData()->GetArray(a->GetPointData()->GetArrayName(i)));
    for (vtkIdType c = 0; c < a->GetNumberOfCells(); ++c) {
        vtkNew<vtkIdList> p, q;
        a->GetCellPoints(c, p);
        b->GetCellPoints(c, q);
        Check(p->GetNumberOfIds() == q->GetNumberOfIds() && std::equal(p->begin(), p->end(), q->begin()), "path cell");
    }
}

// A source that keeps two steps gives the results of VTK with all steps. One
// more tracer runs only after every second step.
void CheckTwoSteps(NativeSource* native, void* all, vtkPolyData* seeds, bool rotation) {
    void* source = ForVtkTemporalSource_New();
    if (!Remesh) Check(ForVtkTemporalSource_SetMesh(source, MakeGrid()) == 1, "mesh");
    Check(ForVtkTemporalSource_SetNoPriorTemporalAccessInformationKey(source) == 1, "two steps");
    void* const filters[] = {vtkParticleTracer_New(), vtkParticleTracer_New(), vtkStreaklineFilter_New(),
                             vtkParticlePathFilter_New(), vtkParticlePathFilter_New()};
    for (void* filter : filters) {
        Check(vtkParticleTracerBase_ForVtkSetInputSource(filter, filter == filters[4] ? all : source) == 1, "source");
        Check(vtkParticleTracerBase_SetInputData(filter, 1, seeds) == 1, "seeds");
    }
    vtkParticleTracer_SetForceReinjectionEveryNSteps(filters[0], 2);
    vtkParticleTracer_SetForceReinjectionEveryNSteps(filters[1], 1);
    vtkNew<vtkParticleTracer> expected[2];
    for (int i = 0; i < 2; ++i) {
        vtkNew<vtkPolyData> copy;
        copy->DeepCopy(seeds);
        expected[i]->SetInputConnection(0, native->GetOutputPort());
        expected[i]->SetInputData(1, copy);
        expected[i]->SetForceReinjectionEveryNSteps(2 - i);
    }
    for (size_t k = 0; k < native->Times.size(); ++k) {
        const double t = native->Times[k];
        AddStep(source, t);
        const auto update = [t](void* filter) { Check(vtkParticleTracerBase_UpdateTimeStep(filter, t) == 1, "update"); };
        for (int i : {0, 2, 3, 4}) update(filters[i]);
        expected[0]->UpdateTimeStep(t);
        expected[1]->UpdateTimeStep(t);
        Compare(Particles(Output(filters[0]), rotation), Particles(expected[0]->GetOutput(), rotation), "two steps, vtkParticleTracer");
        const auto each = Particles(expected[1]->GetOutput(), rotation);
        Compare(Particles(Output(filters[2]), rotation), each, "two steps, vtkStreaklineFilter");
        CheckSame(Output(filters[3]), Output(filters[4]));
        if (k % 2) {
            update(filters[1]);
            Compare(Particles(Output(filters[1]), rotation), each, "two steps, every second update");
        }
    }
    static_cast<vtkObjectBase*>(source)->Delete();
    for (void* filter : filters) static_cast<vtkObjectBase*>(filter)->Delete();
}

// Meshes that VTK would use without a test.
void CheckRefused() {
    void* source = ForVtkTemporalSource_New();
    const auto refused = [&](vtkUnstructuredGrid* grid, int reason, const char* text) {
        const std::vector<double> velocity(3 * static_cast<size_t>(grid->GetNumberOfPoints()), 0.1);
        Check(ForVtkTemporalSource_AddTimeStepWithMesh(source, 1, velocity.data(), grid, grid->GetNumberOfPoints()) == 0, text);
        Check(ForVtkTemporalSource_GetRefusal(source) == reason, text);
    };
    for (const vtkIdType wrong : {vtkIdType(-1), vtkIdType(1) << 40}) {
        auto grid = MakeGrid();
        const vtkIdType ids[4] = {0, 1, 2, wrong < 0 ? wrong : grid->GetNumberOfPoints()};
        grid->InsertNextCell(VTK_TETRA, 4, ids);
        refused(grid, 8, "point of a cell");
    }
    auto grid = MakeGrid();
    std::vector<vtkIdType> many(513);
    for (size_t i = 0; i < many.size(); ++i) many[i] = static_cast<vtkIdType>(i) % grid->GetNumberOfPoints();
    grid->InsertNextCell(VTK_POLYGON, 513, many.data());
    refused(grid, 10, "large cell");
    vtkNew<vtkPolyData> other;
    const double velocity[3] = {0, 0, 0};
    Check(ForVtkTemporalSource_AddTimeStepWithMesh(source, 1, velocity, other, 1) == 0 && ForVtkTemporalSource_GetRefusal(source) == 7, "no grid");
    Check(ForVtkTemporalSource_AddTimeStepWithPoints(source, 1, velocity, nullptr, 1) == 0 && ForVtkTemporalSource_GetRefusal(source) == 4, "no points");
    static_cast<vtkObjectBase*>(source)->Delete();
}

// Cells that change need the mode of VTK that does not keep the cell size of the
// first step. The result can look right without it, so look at the mode.
void CheckMode() {
    for (const bool changing : {false, true})
        for (const bool early : {false, true}) {
            void* source = ForVtkTemporalSource_New();
            vtkNew<vtkParticleTracer> filter;
            const auto connect = [&] { Check(vtkParticleTracerBase_ForVtkSetInputSource(filter, source) == 1, "source"); };
            auto grid = MakeGrid();
            const vtkIdType n = grid->GetNumberOfPoints();
            const std::vector<double> velocity(3 * static_cast<size_t>(n), 0.1);
            if (early) connect();
            if (!changing) Check(ForVtkTemporalSource_SetMesh(source, grid) == 1, "mesh");
            Check((changing ? ForVtkTemporalSource_AddTimeStepWithMesh(source, 0, velocity.data(), grid, n)
                            : ForVtkTemporalSource_AddTimeStep(source, 0, velocity.data(), n)) == 1, "first step");
            if (!early) connect();
            Check(filter->GetMeshOverTime() == (changing ? vtkParticleTracerBase::DIFFERENT : vtkParticleTracerBase::SAME_TOPOLOGY),
                  "mode of VTK");
            static_cast<vtkObjectBase*>(source)->Delete();
        }
}

// Steps 1 and 2 have one mesh. Step 3 moves its points and drops step 1. Step 2
// must keep its points.
void CheckSharedMesh() {
    void* source = ForVtkTemporalSource_New();
    Check(ForVtkTemporalSource_SetNoPriorTemporalAccessInformationKey(source) == 1, "two steps");
    auto grid = MakeGrid();
    const vtkIdType n = grid->GetNumberOfPoints();
    const std::vector<double> velocity(3 * static_cast<size_t>(n), 0.1);
    const auto* points = static_cast<double*>(grid->GetPoints()->GetVoidPointer(0));
    std::vector<double> moved(points, points + 3 * n);
    for (double& x : moved) x += 0.25;
    Check(ForVtkTemporalSource_AddTimeStepWithMesh(source, 1, velocity.data(), grid, n) == 1 &&
              ForVtkTemporalSource_AddTimeStep(source, 2, velocity.data(), n) == 1 &&
              ForVtkTemporalSource_AddTimeStepWithPoints(source, 3, velocity.data(), moved.data(), n) == 1, "shared mesh");
    auto* algorithm = vtkAlgorithm::SafeDownCast(static_cast<vtkObjectBase*>(source));
    for (const int step : {2, 3}) {
        algorithm->UpdateTimeStep(step);
        auto* output = vtkUnstructuredGrid::SafeDownCast(algorithm->GetOutputDataObject(0));
        for (vtkIdType i = 0; i < n; ++i) {
            double x[3];
            output->GetPoint(i, x);
            for (int c = 0; c < 3; ++c) Check(x[c] == (step == 2 ? points : moved.data())[3 * i + c], "points of a shared mesh");
        }
    }
    static_cast<vtkObjectBase*>(source)->Delete();
}

std::vector<std::array<double, 3>> SortedPoints(vtkPolyData* data) {
    std::vector<std::array<double, 3>> points(static_cast<size_t>(data->GetNumberOfPoints()));
    for (size_t i = 0; i < points.size(); ++i) data->GetPoint(static_cast<vtkIdType>(i), points[i].data());
    std::sort(points.begin(), points.end());
    return points;
}
}

int main(int argc, char** argv) {
    // The order of the points decides a part of Rotation, and threads change it.
    const bool rotation = std::string(argv[argc - 1]) != "threads";
    const std::string mode = argc > 1 ? argv[1] : "";
    Remesh = mode == "remesh";
    Moving = Remesh || mode.rfind("moving", 0) == 0;
    Kind = mode == "moving_tetra" ? Tetra : mode == "moving_mixed" ? Mixed : Hexa;
    vtkNew<vtkPoints> points;
    for (int i = 0; i < 150; ++i) points->InsertNextPoint(0.27 + 0.33 * (i % 15), 0.31 + 0.47 * (i / 15), 0.4);
    vtkNew<vtkPolyData> seeds;
    seeds->SetPoints(points);

    for (const bool uneven : {true, false}) {
        vtkNew<NativeSource> native;
        native->Times = uneven ? std::vector<double>{0.5, 0.7, 1.4, 1.5, 2.5, 4.0} : std::vector<double>{0, 1, 2, 3, 4};
        void* source = ForVtkTemporalSource_New();
        if (!Remesh) Check(ForVtkTemporalSource_SetMesh(source, MakeGrid()) == 1, "mesh");
        for (const double t : native->Times) AddStep(source, t);
        CheckSearch(source, native->Times);
        const auto connect = [&](void* filter) {
            Check(vtkParticleTracerBase_ForVtkSetInputSource(filter, source) == 1, "source");
            Check(vtkParticleTracerBase_SetInputData(filter, 1, seeds) == 1, "seeds");
        };

        std::map<Key, std::vector<double>> last;
        for (const int every : {0, 2, 1}) {
            vtkNew<vtkPolyData> copy;
            copy->DeepCopy(seeds);
            vtkNew<vtkParticleTracer> expected;
            expected->SetInputConnection(0, native->GetOutputPort());
            expected->SetInputData(1, copy);
            expected->SetForceReinjectionEveryNSteps(every);
            void* tracer = vtkParticleTracer_New();
            connect(tracer);
            vtkParticleTracer_SetForceReinjectionEveryNSteps(tracer, every);
            for (const double t : {native->Times[2], native->Times.back(), native->Times[1]}) {
                expected->UpdateTimeStep(t);
                Check(vtkParticleTracerBase_UpdateTimeStep(tracer, t) == 1, "tracer update");
                Check(Output(tracer)->GetNumberOfCells() == expected->GetOutput()->GetNumberOfCells(), "tracer cells");
                Compare(Particles(Output(tracer), rotation), Particles(expected->GetOutput(), rotation), "vtkParticleTracer");
            }
            expected->UpdateTimeStep(native->Times.back());
            last = Particles(expected->GetOutput(), rotation);
            static_cast<vtkObjectBase*>(tracer)->Delete();
        }

        void* streak = vtkStreaklineFilter_New();
        Check(std::string(static_cast<vtkObjectBase*>(streak)->GetClassName()) == "vtkStreaklineFilter", "class name");
        connect(streak);
        Check(vtkParticleTracerBase_UpdateTimeStep(streak, native->Times.back()) == 1, "streakline update");
        auto lines = Output(streak);
        // The same particles as a tracer that releases them in every step
        Compare(Particles(lines, rotation), last, "vtkStreaklineFilter particles");
        auto* seed = lines->GetPointData()->GetArray("InjectedPointId");
        auto* step = lines->GetPointData()->GetArray("InjectionStepId");
        vtkIdType used = 0;
        for (vtkIdType c = 0; c < lines->GetNumberOfCells(); ++c) {
            vtkNew<vtkIdList> ids;
            lines->GetCellPoints(c, ids);
            used += ids->GetNumberOfIds();
            for (vtkIdType i = 1; i < ids->GetNumberOfIds(); ++i)
                Check(seed->GetComponent(ids->GetId(i), 0) == seed->GetComponent(ids->GetId(i - 1), 0) &&
                          step->GetComponent(ids->GetId(i), 0) > step->GetComponent(ids->GetId(i - 1), 0), "streakline order");
        }
        Check(used == lines->GetNumberOfPoints(), "streakline points");
        // With steps of length 1 vtkStreaklineFilter of VTK 9.6 has the right
        // points, but it joins them in another way.
        if (!uneven) {
            vtkNew<vtkPolyData> copy;
            copy->DeepCopy(seeds);
            vtkNew<vtkStreaklineFilter> expected;
            expected->SetInputConnection(0, native->GetOutputPort());
            expected->SetInputData(1, copy);
            expected->UpdateTimeStep(native->Times.back());
            const auto a = SortedPoints(lines), b = SortedPoints(expected->GetOutput());
            Check(a.size() == b.size(), "native streakline size");
            // The search can choose another cell in the last digits, so compare the closest point.
            double error = 0;
            for (const auto& p : a) {
                double best = 1e30;
                for (const auto& q : b) best = std::min(best, std::hypot(p[0] - q[0], p[1] - q[1], p[2] - q[2]));
                error = std::max(error, best);
            }
            std::printf("vtkStreaklineFilter points: %zu, largest difference %.3g\n", a.size(), error);
            Check(error < 1e-5, "native streakline points");
        }
        static_cast<vtkObjectBase*>(streak)->Delete();
        CheckTwoSteps(native, source, seeds, rotation);
        static_cast<vtkObjectBase*>(source)->Delete();
    }
    if (Remesh) {
        CheckRefused();
        CheckMode();
        CheckSharedMesh();
    }
    std::puts("PARTICLE_NATIVE_PASS");
    return 0;
}
