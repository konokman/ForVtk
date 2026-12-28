// ForVtkTemporalSource is a ForVtk helper. VTK has no class of this name.
#include "ForVtkTemporalAccess.hpp"

#include <vtkAlgorithm.h>
#include <vtkBoundingBox.h>
#include <vtkCell.h>
#include <vtkCellArray.h>
#include <vtkDataObject.h>
#include <vtkDoubleArray.h>
#include <vtkFieldData.h>
#include <vtkInformation.h>
#include <vtkInformationVector.h>
#include <vtkNew.h>
#include <vtkObjectFactory.h>
#include <vtkParticleTracerBase.h>
#include <vtkPointData.h>
#include <vtkPoints.h>
#include <vtkSmartPointer.h>
#include <vtkStaticCellLocator.h>
#include <vtkStreamingDemandDrivenPipeline.h>
#include <vtkUnstructuredGrid.h>
#include <vtkUnstructuredGridAlgorithm.h>
#include <vtkWeakPointer.h>

#include <algorithm>
#include <cmath>
#include <memory>
#include <new>
#include <vector>

#ifdef _WIN32
#define FV_API __declspec(dllexport)
#else
#define FV_API
#endif

namespace {
// The search structure of one time step on a moving mesh. Its search refers to
// the mesh that it was built for, so it keeps this mesh.
class MeshLocator : public vtkStaticCellLocator {
public:
    static MeshLocator* New();
    vtkTypeMacro(MeshLocator, vtkStaticCellLocator);
    void Build(vtkUnstructuredGrid* mesh) {
        this->Mesh = mesh;
        this->SetDataSet(mesh);
        this->CacheCellBoundsOn();
        this->UseExistingSearchStructureOn();
        this->BuildLocator();
        this->Ready = true;
    }
    // The mesh does not change. If the cells differ between the time steps, VTK
    // turns UseExistingSearchStructure off, and each filter would build this again.
    void BuildLocator() override {
        if (!this->Ready) this->Superclass::BuildLocator();
    }

protected:
    MeshLocator() = default;
    ~MeshLocator() override = default;

private:
    vtkSmartPointer<vtkUnstructuredGrid> Mesh;
    bool Ready = false;
};
vtkStandardNewMacro(MeshLocator);

// Why a time step was refused. ForVtkTemporalSource_m has the texts.
enum Refusal {
    Accepted = 0, NoMesh, BadTime, BadVelocity, BadPoints, StepInUse, OtherKind, EmptyMesh, BadCells, OtherDimension,
    LargeCell, NoOverlap, NoMemory
};

bool Finite(vtkPoints* points) {
    for (vtkIdType i = 0; i < points->GetNumberOfPoints(); ++i) {
        double x[3];
        points->GetPoint(i, x);
        if (!std::isfinite(x[0]) || !std::isfinite(x[1]) || !std::isfinite(x[2])) return false;
    }
    return true;
}
}

class ForVtkTemporalSource : public vtkUnstructuredGridAlgorithm {
public:
    static ForVtkTemporalSource* New();
    vtkTypeMacro(ForVtkTemporalSource, vtkUnstructuredGridAlgorithm);

    // Copies points and cells. Consumers keep time steps with this mesh, so it
    // cannot be replaced.
    bool SetMesh(vtkUnstructuredGrid* grid) {
        if (!grid || this->Mesh || this->Changing || grid->GetNumberOfPoints() < 1 || grid->GetNumberOfCells() < 1) return false;
        vtkNew<vtkUnstructuredGrid> structure;
        structure->CopyStructure(grid);
        auto copy = vtkSmartPointer<vtkUnstructuredGrid>::New();
        copy->DeepCopy(structure);
        auto locator = vtkSmartPointer<vtkStaticCellLocator>::New();
        locator->SetDataSet(copy);
        locator->CacheCellBoundsOn();
        locator->UseExistingSearchStructureOn();
        locator->BuildLocator();
        this->Mesh = copy;
        this->NumberOfPoints = copy->GetNumberOfPoints();
        this->Locator = locator;
        this->Modified();
        return true;
    }

    // With coordinates the mesh moves: each step has its own points and all
    // steps share the cells. The first step decides if the mesh moves.
    //
    // If the first step has a grid, the cells can change. A later step has a new
    // grid, or it uses the cells of the step before it, with or without new points.
    Refusal AddTimeStep(double time, const double* velocity, vtkIdType points, const double* coordinates = nullptr,
                        vtkUnstructuredGrid* grid = nullptr) {
        const bool first = this->Times.empty();
        const bool changing = grid != nullptr || this->Changing;
        const bool moving = coordinates != nullptr;
        if (grid && (this->Mesh || (!first && !this->Changing))) return OtherKind;
        if (!grid && !this->Mesh && !this->Changing) return NoMesh;
        if (!std::isfinite(time) || (!first && time <= this->Times.back())) return BadTime;
        if (grid && (grid->GetNumberOfPoints() < 1 || grid->GetNumberOfCells() < 1)) return EmptyMesh;
        if (!velocity || points != (grid ? grid->GetNumberOfPoints() : this->NumberOfPoints)) return BadVelocity;
        if (!changing && !first && moving != this->Moving) return OtherKind;
        if (moving && !std::all_of(coordinates, coordinates + 3 * points, [](double x) { return std::isfinite(x); }))
            return BadPoints;
        if (grid) {
            const Refusal refusal = this->CheckGrid(grid);
            if (refusal != Accepted) return refusal;
        }
        if (changing && !first && (grid || moving)) {
            // No particle can go on if the two meshes have no common place.
            vtkBoundingBox box;
            if (grid) box.SetBounds(grid->GetBounds());
            else for (vtkIdType i = 0; i < points; ++i) box.AddPoint(coordinates[3 * i], coordinates[3 * i + 1], coordinates[3 * i + 2]);
            if (!box.Intersects(vtkBoundingBox(this->Steps.back()->Mesh->GetBounds()))) return NoOverlap;
        }
        const bool drop = this->TwoSteps && this->Times.size() == 2;
        vtkSmartPointer<vtkDoubleArray> field;
        if (drop) {
            // A filter keeps the last step that it used. If all filters are
            // past the oldest step, its memory is free for the new one.
            bool reuse = true;
            for (const auto& client : this->Clients) {
                if (!client.Filter) continue;
                if (client.Last < this->Dropped) return StepInUse;
                if (client.Last == this->Dropped) reuse = false;
            }
            if (reuse && this->Fields.front()->GetNumberOfTuples() == points) field = this->Fields.front();
        }
        if (!field) {
            field = vtkSmartPointer<vtkDoubleArray>::New();
            field->SetName("Velocity");
            field->SetNumberOfComponents(3);
            field->SetNumberOfTuples(points);
        }
        vtkSmartPointer<vtkPoints> position;
        std::shared_ptr<Step> next;
        if (grid) {
            vtkNew<vtkUnstructuredGrid> structure;
            structure->CopyStructure(grid);
            next = std::make_shared<Step>();
            next->Mesh = vtkSmartPointer<vtkUnstructuredGrid>::New();
            next->Mesh->DeepCopy(structure);
        } else if (moving) {
            if (drop && this->Steps.front().use_count() == 1) {
                // Use the memory of the dropped points if nothing else refers to them.
                auto* oldest = this->Steps.front()->Mesh.Get();
                if (oldest->GetReferenceCount() == 1 && oldest->GetPoints()->GetReferenceCount() == 1 &&
                    oldest->GetNumberOfPoints() == points && oldest->GetPoints()->GetDataType() == VTK_DOUBLE)
                    position = oldest->GetPoints();
            }
            if (!position) {
                position = vtkSmartPointer<vtkPoints>::New();
                position->SetDataTypeToDouble();
                position->SetNumberOfPoints(points);
            }
            next = std::make_shared<Step>();
            next->Mesh = vtkSmartPointer<vtkUnstructuredGrid>::New();
            next->Mesh->CopyStructure(changing ? this->Steps.back()->Mesh : this->Mesh); // shares cells
        } else if (changing) {
            next = this->Steps.back(); // the same mesh and search structure
        }
        this->Steps.reserve(this->Steps.size() + 1);
        this->Times.reserve(this->Times.size() + 1);
        this->Fields.reserve(this->Fields.size() + 1);
        std::copy(velocity, velocity + 3 * points, field->GetPointer(0));
        field->Modified();
        if (moving && !grid) {
            std::copy(coordinates, coordinates + 3 * points, static_cast<double*>(position->GetVoidPointer(0)));
            position->Modified();
            next->Mesh->SetPoints(position);
            if (first) {
                // The points of SetMesh and their search structure are not used.
                this->Mesh->SetPoints(nullptr);
                this->Locator = nullptr;
            }
        }
        if (next) {
            if (drop) this->Steps.erase(this->Steps.begin());
            this->Steps.push_back(next);
        }
        this->Moving = moving;
        this->NumberOfPoints = points;
        if (first && grid) {
            this->Changing = true;
            this->Dimension = grid->GetMaxSpatialDimension();
            for (const auto& client : this->Clients)
                if (client.Filter) this->SetMode(client.Filter);
        }
        if (drop) {
            this->Fields.erase(this->Fields.begin());
            this->Times.erase(this->Times.begin());
            ++this->Dropped;
        }
        this->Fields.push_back(field);
        this->Times.push_back(time);
        this->Modified();
        return Accepted;
    }

    Refusal LastRefusal = Accepted;

    vtkIdType GetNumberOfTimeSteps() const { return this->Dropped + static_cast<vtkIdType>(this->Times.size()); }

    // Keep two steps. The key tells the VTK filters to go on from their last
    // step and not to ask for earlier ones.
    bool KeepTwoSteps() {
        if (!this->Times.empty()) return false;
        this->TwoSteps = true;
        this->SetNoPriorTemporalAccessInformationKey();
        return true;
    }

    bool Connect(vtkParticleTracerBase* filter) {
        if (this->Dropped > 0) return false;
        this->Clients.erase(std::remove_if(this->Clients.begin(), this->Clients.end(),
                                           [](const Client& client) { return !client.Filter; }),
                            this->Clients.end());
        Client client;
        client.Filter = filter;
        this->Clients.push_back(client);
        this->SetMode(filter);
        return true;
    }

    bool CannotRestart(vtkAlgorithm* filter) {
        const auto* client = this->FindClient(filter);
        return this->TwoSteps && client && client->Last >= 0;
    }

    // With two steps VTK takes the requested time as the time of the data, and
    // would use a step again if it runs twice. So ask for each new step one
    // time, with its own time.
    bool UpdateFilter(vtkAlgorithm* filter, double time) {
        if (!this->TwoSteps) return filter->UpdateTimeStep(time) != 0;
        auto* client = this->FindClient(filter);
        if (!client || client->Failed || this->Times.empty()) return false;
        if (client->Last > 0 && time < client->Time) return false;
        for (size_t i = 0; i < this->Times.size(); ++i) {
            const vtkIdType step = this->Dropped + static_cast<vtkIdType>(i);
            if (step <= client->Last || (step > 0 && this->Times[i] > time)) continue;
            client->Failed = true;
            if (step != client->Last + 1 || !filter->UpdateTimeStep(this->Times[i])) return false;
            auto* used = filter->GetOutputDataObject(0)->GetFieldData()->GetArray("time_steps");
            if (!used || used->GetNumberOfTuples() != step + 1) return false;
            client->Failed = false;
            client->Last = step;
            client->Time = this->Times[i];
        }
        return true;
    }

    vtkTypeBool ProcessRequest(vtkInformation* request, vtkInformationVector** input,
                               vtkInformationVector* output) override {
        // The executive clears the current output before each execution, but a
        // consumer can still hold it as the previous time step. This request
        // comes before the clearing: put a new object in place.
        if (request->Has(vtkDemandDrivenPipeline::REQUEST_DATA_NOT_GENERATED())) {
            vtkNew<vtkUnstructuredGrid> next;
            output->GetInformationObject(0)->Set(vtkDataObject::DATA_OBJECT(), next);
        }
        return this->Superclass::ProcessRequest(request, input, output);
    }

protected:
    ForVtkTemporalSource() { this->SetNumberOfInputPorts(0); }
    ~ForVtkTemporalSource() override = default;

    int RequestInformation(vtkInformation*, vtkInformationVector**, vtkInformationVector* output) override {
        if (this->Times.empty()) {
            vtkErrorMacro("No time steps: call SetMesh and AddTimeStep first");
            return 0;
        }
        const double range[2] = {this->Times.front(), this->Times.back()};
        auto* info = output->GetInformationObject(0);
        info->Set(vtkStreamingDemandDrivenPipeline::TIME_STEPS(), this->Times.data(),
                  static_cast<int>(this->Times.size()));
        info->Set(vtkStreamingDemandDrivenPipeline::TIME_RANGE(), range, 2);
        return 1;
    }

    // The last step at or before the requested time, or the first step.
    int RequestData(vtkInformation*, vtkInformationVector**, vtkInformationVector* output) override {
        auto* info = output->GetInformationObject(0);
        size_t step = 0;
        if (info->Has(vtkStreamingDemandDrivenPipeline::UPDATE_TIME_STEP())) {
            const double time = info->Get(vtkStreamingDemandDrivenPipeline::UPDATE_TIME_STEP());
            const auto next = std::upper_bound(this->Times.begin(), this->Times.end(), time);
            if (next != this->Times.begin()) step = static_cast<size_t>(next - this->Times.begin()) - 1;
        }
        auto* grid = vtkUnstructuredGrid::GetData(info);
        if (!this->Steps.empty()) {
            // Points or cells changed, so the step has its own search structure. The
            // filters of one source share it, and it goes with the last of them.
            auto& moved = *this->Steps[step];
            vtkSmartPointer<MeshLocator> locator = moved.Locator.Get();
            if (!locator) {
                locator = vtkSmartPointer<MeshLocator>::New();
                locator->Build(moved.Mesh);
                moved.Locator = locator;
            }
            grid->CopyStructure(moved.Mesh); // shares points and cells
            grid->SetCellLocator(locator);
        } else {
            grid->CopyStructure(this->Mesh); // shares points and cells
            // All steps use one locator. vtkStaticCellLocator does not keep the grid
            // it was built for, and a filter can keep the locator longer than a step,
            // so this one refers to the mesh of the source.
            grid->SetCellLocator(this->Locator);
        }
        grid->GetPointData()->SetVectors(this->Fields[step]);
        grid->GetInformation()->Set(vtkDataObject::DATA_TIME_STEP(), this->Times[step]);
        return 1;
    }

private:
    struct Client {
        vtkWeakPointer<vtkParticleTracerBase> Filter;
        vtkIdType Last = -1; // number of the last step that the filter used
        double Time = 0;
        bool Failed = false;
    };

    struct Step {
        vtkSmartPointer<vtkUnstructuredGrid> Mesh;
        vtkWeakPointer<MeshLocator> Locator;
    };

    // The cells stay the same if the mesh is from SetMesh. A fixed mesh uses this
    // mode too: in the static mode VTK 9.6 computes the vorticity and rotation
    // arrays with the velocity of the previous time step. VTK takes the search
    // structure of each time step from this source.
    //
    // Cells that change need the other mode: the first one keeps the largest
    // number of points in a cell from the first time step.
    void SetMode(vtkParticleTracerBase* filter) const {
        if (this->Changing) filter->SetMeshOverTimeToDifferent();
        else filter->SetMeshOverTimeToSameTopology();
    }

    // VTK does not test these, and reads outside its arrays or gives wrong results.
    Refusal CheckGrid(vtkUnstructuredGrid* grid) const {
        const vtkIdType points = grid->GetNumberOfPoints();
        if (!Finite(grid->GetPoints())) return BadPoints;
        auto* cells = grid->GetCells();
        vtkIdType used = 0;
        for (vtkIdType c = 0; c < cells->GetNumberOfCells(); ++c) {
            vtkIdType n;
            const vtkIdType* ids;
            cells->GetCellAtId(c, n, ids);
            used += n;
            for (vtkIdType i = 0; i < n; ++i)
                if (ids[i] < 0 || ids[i] >= points) return BadCells;
        }
        if (used < 1) return BadCells;
        if (grid->GetMaxCellSize() > VTK_CELL_SIZE) return LargeCell;
        if (this->Changing && grid->GetMaxSpatialDimension() != this->Dimension) return OtherDimension;
        return Accepted;
    }

    Client* FindClient(vtkAlgorithm* filter) {
        for (auto& client : this->Clients)
            if (client.Filter == filter) return &client;
        return nullptr;
    }

    ForVtkTemporalSource(const ForVtkTemporalSource&) = delete;
    void operator=(const ForVtkTemporalSource&) = delete;

    vtkSmartPointer<vtkUnstructuredGrid> Mesh;
    vtkSmartPointer<vtkStaticCellLocator> Locator;
    std::vector<double> Times;
    std::vector<vtkSmartPointer<vtkDoubleArray>> Fields;
    std::vector<std::shared_ptr<Step>> Steps; // empty for a fixed mesh, or one for each time
    std::vector<Client> Clients;
    vtkIdType NumberOfPoints = 0;
    bool Moving = false;
    bool Changing = false; // the time steps bring their cells
    int Dimension = 0;     // of the cells, if they change
    vtkIdType Dropped = 0; // number of steps before Times.front()
    bool TwoSteps = false;
};

vtkStandardNewMacro(ForVtkTemporalSource);

bool ForVtkConnectFilter(vtkAlgorithm* source, vtkAlgorithm* filter) {
    auto* temporal = ForVtkTemporalSource::SafeDownCast(source);
    auto* tracer = vtkParticleTracerBase::SafeDownCast(filter);
    return temporal && tracer && temporal->Connect(tracer);
}

bool ForVtkUpdateFilter(vtkAlgorithm* source, vtkAlgorithm* filter, double time) {
    auto* temporal = ForVtkTemporalSource::SafeDownCast(source);
    return temporal && temporal->UpdateFilter(filter, time);
}

bool ForVtkCannotRestart(vtkAlgorithm* source, vtkAlgorithm* filter) {
    auto* temporal = ForVtkTemporalSource::SafeDownCast(source);
    return temporal && temporal->CannotRestart(filter);
}

static int AddStep(void* p, double time, const double* velocity, long long points, const double* coordinates,
                   vtkUnstructuredGrid* grid) {
    if (!p) return 0;
    auto* source = static_cast<ForVtkTemporalSource*>(p);
    try {
        source->LastRefusal = source->AddTimeStep(time, velocity, static_cast<vtkIdType>(points), coordinates, grid);
    } catch (const std::bad_alloc&) {
        source->LastRefusal = NoMemory;
    }
    return source->LastRefusal == Accepted ? 1 : 0;
}

extern "C" {
FV_API void* ForVtkTemporalSource_New() {
    return ForVtkTemporalSource::New();
}

FV_API int ForVtkTemporalSource_SetMesh(void* p, void* data) {
    if (!p) return 0;
    auto* grid = vtkUnstructuredGrid::SafeDownCast(static_cast<vtkObjectBase*>(data));
    try {
        return static_cast<ForVtkTemporalSource*>(p)->SetMesh(grid) ? 1 : 0;
    } catch (const std::bad_alloc&) {
        return 0;
    }
}

FV_API int ForVtkTemporalSource_SetNoPriorTemporalAccessInformationKey(void* p) {
    return p && static_cast<ForVtkTemporalSource*>(p)->KeepTwoSteps() ? 1 : 0;
}

FV_API int ForVtkTemporalSource_AddTimeStep(void* p, double time, const double* velocity, long long points) {
    return AddStep(p, time, velocity, points, nullptr, nullptr);
}

FV_API int ForVtkTemporalSource_AddTimeStepWithPoints(void* p, double time, const double* velocity,
                                                     const double* coordinates, long long points) {
    if (coordinates) return AddStep(p, time, velocity, points, coordinates, nullptr);
    if (p) static_cast<ForVtkTemporalSource*>(p)->LastRefusal = BadPoints;
    return 0;
}

FV_API int ForVtkTemporalSource_AddTimeStepWithMesh(void* p, double time, const double* velocity, void* data,
                                                   long long points) {
    auto* grid = vtkUnstructuredGrid::SafeDownCast(static_cast<vtkObjectBase*>(data));
    if (grid) return AddStep(p, time, velocity, points, nullptr, grid);
    if (p) static_cast<ForVtkTemporalSource*>(p)->LastRefusal = EmptyMesh;
    return 0;
}

// Zero if the last time step was accepted.
FV_API int ForVtkTemporalSource_GetRefusal(void* p) {
    return p ? static_cast<ForVtkTemporalSource*>(p)->LastRefusal : 0;
}

FV_API long long ForVtkTemporalSource_GetNumberOfTimeSteps(void* p) {
    return p ? static_cast<ForVtkTemporalSource*>(p)->GetNumberOfTimeSteps() : 0;
}
}
