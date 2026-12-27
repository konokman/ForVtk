// ForVtkTemporalSource is a ForVtk helper. VTK has no class of this name.
#include "ForVtkTemporalAccess.hpp"

#include <vtkAlgorithm.h>
#include <vtkDataObject.h>
#include <vtkDoubleArray.h>
#include <vtkFieldData.h>
#include <vtkInformation.h>
#include <vtkInformationVector.h>
#include <vtkNew.h>
#include <vtkObjectFactory.h>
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
    }

protected:
    MeshLocator() = default;
    ~MeshLocator() override = default;

private:
    vtkSmartPointer<vtkUnstructuredGrid> Mesh;
};
vtkStandardNewMacro(MeshLocator);
}

class ForVtkTemporalSource : public vtkUnstructuredGridAlgorithm {
public:
    static ForVtkTemporalSource* New();
    vtkTypeMacro(ForVtkTemporalSource, vtkUnstructuredGridAlgorithm);

    // Copies points and cells. Consumers keep time steps with this mesh, so it
    // cannot be replaced.
    bool SetMesh(vtkUnstructuredGrid* grid) {
        if (!grid || this->Mesh || grid->GetNumberOfPoints() < 1 || grid->GetNumberOfCells() < 1) return false;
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
    bool AddTimeStep(double time, const double* velocity, vtkIdType points, const double* coordinates = nullptr) {
        if (!this->Mesh || !velocity || !std::isfinite(time)) return false;
        if (points != this->NumberOfPoints) return false;
        if (!this->Times.empty() && time <= this->Times.back()) return false;
        const bool moving = coordinates != nullptr;
        if (!this->Times.empty() && moving != this->Moving) return false;
        if (moving && !std::all_of(coordinates, coordinates + 3 * points, [](double x) { return std::isfinite(x); }))
            return false;
        const bool drop = this->TwoSteps && this->Times.size() == 2;
        vtkSmartPointer<vtkDoubleArray> field;
        if (drop) {
            // A filter keeps the last step that it used. If all filters are
            // past the oldest step, its memory is free for the new one.
            bool reuse = true;
            for (const auto& client : this->Clients) {
                if (!client.Filter) continue;
                if (client.Last < this->Dropped) return false;
                if (client.Last == this->Dropped) reuse = false;
            }
            if (reuse) field = this->Fields.front();
        }
        if (!field) {
            field = vtkSmartPointer<vtkDoubleArray>::New();
            field->SetName("Velocity");
            field->SetNumberOfComponents(3);
            field->SetNumberOfTuples(points);
        }
        vtkSmartPointer<vtkPoints> position;
        vtkSmartPointer<vtkUnstructuredGrid> mesh;
        if (moving) {
            if (drop) {
                // Use the memory of the dropped points if nothing else refers to them.
                auto* oldest = this->Steps.front().Mesh.Get();
                if (oldest->GetReferenceCount() == 1 && oldest->GetPoints()->GetReferenceCount() == 1)
                    position = oldest->GetPoints();
            }
            if (!position) {
                position = vtkSmartPointer<vtkPoints>::New();
                position->SetDataTypeToDouble();
                position->SetNumberOfPoints(points);
            }
            mesh = vtkSmartPointer<vtkUnstructuredGrid>::New();
            mesh->CopyStructure(this->Mesh); // shares cells
            this->Steps.reserve(this->Steps.size() + 1);
        }
        this->Times.reserve(this->Times.size() + 1);
        this->Fields.reserve(this->Fields.size() + 1);
        std::copy(velocity, velocity + 3 * points, field->GetPointer(0));
        field->Modified();
        if (moving) {
            std::copy(coordinates, coordinates + 3 * points, static_cast<double*>(position->GetVoidPointer(0)));
            position->Modified();
            mesh->SetPoints(position);
            if (this->Times.empty()) {
                // The points of SetMesh and their search structure are not used.
                this->Mesh->SetPoints(nullptr);
                this->Locator = nullptr;
            }
            if (drop) this->Steps.erase(this->Steps.begin());
            this->Steps.push_back({mesh, nullptr});
        }
        this->Moving = moving;
        if (drop) {
            this->Fields.erase(this->Fields.begin());
            this->Times.erase(this->Times.begin());
            ++this->Dropped;
        }
        this->Fields.push_back(field);
        this->Times.push_back(time);
        this->Modified();
        return true;
    }

    vtkIdType GetNumberOfTimeSteps() const { return this->Dropped + static_cast<vtkIdType>(this->Times.size()); }

    // Keep two steps. The key tells the VTK filters to go on from their last
    // step and not to ask for earlier ones.
    bool KeepTwoSteps() {
        if (!this->Times.empty()) return false;
        this->TwoSteps = true;
        this->SetNoPriorTemporalAccessInformationKey();
        return true;
    }

    bool Connect(vtkAlgorithm* filter) {
        if (this->Dropped > 0) return false;
        this->Clients.erase(std::remove_if(this->Clients.begin(), this->Clients.end(),
                                           [](const Client& client) { return !client.Filter; }),
                            this->Clients.end());
        Client client;
        client.Filter = filter;
        this->Clients.push_back(client);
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
        if (this->Moving) {
            // Points moved, so each step needs its own search structure. The
            // filters of one source share it, and it goes with the last of them.
            auto& moved = this->Steps[step];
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
        vtkWeakPointer<vtkAlgorithm> Filter;
        vtkIdType Last = -1; // number of the last step that the filter used
        double Time = 0;
        bool Failed = false;
    };

    struct Step {
        vtkSmartPointer<vtkUnstructuredGrid> Mesh;
        vtkWeakPointer<MeshLocator> Locator;
    };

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
    std::vector<Step> Steps; // moving mesh only, one for each time
    std::vector<Client> Clients;
    vtkIdType NumberOfPoints = 0;
    bool Moving = false;
    vtkIdType Dropped = 0; // number of steps before Times.front()
    bool TwoSteps = false;
};

vtkStandardNewMacro(ForVtkTemporalSource);

bool ForVtkConnectFilter(vtkAlgorithm* source, vtkAlgorithm* filter) {
    auto* temporal = ForVtkTemporalSource::SafeDownCast(source);
    return temporal && temporal->Connect(filter);
}

bool ForVtkUpdateFilter(vtkAlgorithm* source, vtkAlgorithm* filter, double time) {
    auto* temporal = ForVtkTemporalSource::SafeDownCast(source);
    return temporal && temporal->UpdateFilter(filter, time);
}

bool ForVtkCannotRestart(vtkAlgorithm* source, vtkAlgorithm* filter) {
    auto* temporal = ForVtkTemporalSource::SafeDownCast(source);
    return temporal && temporal->CannotRestart(filter);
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
    if (!p) return 0;
    try {
        return static_cast<ForVtkTemporalSource*>(p)->AddTimeStep(time, velocity, static_cast<vtkIdType>(points)) ? 1 : 0;
    } catch (const std::bad_alloc&) {
        return 0;
    }
}

FV_API int ForVtkTemporalSource_AddTimeStepWithPoints(void* p, double time, const double* velocity,
                                                     const double* coordinates, long long points) {
    if (!p || !coordinates) return 0;
    try {
        return static_cast<ForVtkTemporalSource*>(p)->AddTimeStep(time, velocity, static_cast<vtkIdType>(points), coordinates) ? 1 : 0;
    } catch (const std::bad_alloc&) {
        return 0;
    }
}

FV_API long long ForVtkTemporalSource_GetNumberOfTimeSteps(void* p) {
    return p ? static_cast<ForVtkTemporalSource*>(p)->GetNumberOfTimeSteps() : 0;
}
}
