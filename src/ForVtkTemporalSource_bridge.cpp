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
        this->Locator = locator;
        this->Modified();
        return true;
    }

    bool AddTimeStep(double time, const double* velocity, vtkIdType points) {
        if (!this->Mesh || !velocity || !std::isfinite(time)) return false;
        if (points != this->Mesh->GetNumberOfPoints()) return false;
        if (!this->Times.empty() && time <= this->Times.back()) return false;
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
        this->Times.reserve(this->Times.size() + 1);
        this->Fields.reserve(this->Fields.size() + 1);
        std::copy(velocity, velocity + 3 * points, field->GetPointer(0));
        field->Modified();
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
        grid->CopyStructure(this->Mesh); // shares points and cells
        // All steps use one locator. vtkStaticCellLocator does not keep the grid
        // it was built for, and a filter can keep the locator longer than a step,
        // so this one refers to the mesh of the source.
        grid->SetCellLocator(this->Locator);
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
    std::vector<Client> Clients;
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

FV_API long long ForVtkTemporalSource_GetNumberOfTimeSteps(void* p) {
    return p ? static_cast<ForVtkTemporalSource*>(p)->GetNumberOfTimeSteps() : 0;
}
}
