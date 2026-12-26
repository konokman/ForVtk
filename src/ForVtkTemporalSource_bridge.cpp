// ForVtkTemporalSource is a ForVtk helper. VTK has no class of this name.
#include <vtkDataObject.h>
#include <vtkDoubleArray.h>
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

    // Copies points and cells. Consumers keep search structures for the mesh,
    // so it cannot be replaced.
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
        auto field = vtkSmartPointer<vtkDoubleArray>::New();
        field->SetName("Velocity");
        field->SetNumberOfComponents(3);
        field->SetNumberOfTuples(points);
        std::copy(velocity, velocity + 3 * points, field->GetPointer(0));
        this->Times.reserve(this->Times.size() + 1);
        this->Fields.push_back(field);
        this->Times.push_back(time);
        this->Modified();
        return true;
    }

    vtkIdType GetNumberOfTimeSteps() const { return static_cast<vtkIdType>(this->Times.size()); }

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
        // A filter for a static mesh keeps the locator of the first step for all
        // steps, but vtkStaticCellLocator does not keep the grid it was built
        // for. This locator refers to the mesh of the source, not to a step.
        grid->SetCellLocator(this->Locator);
        grid->GetPointData()->SetVectors(this->Fields[step]);
        grid->GetInformation()->Set(vtkDataObject::DATA_TIME_STEP(), this->Times[step]);
        return 1;
    }

private:
    ForVtkTemporalSource(const ForVtkTemporalSource&) = delete;
    void operator=(const ForVtkTemporalSource&) = delete;

    vtkSmartPointer<vtkUnstructuredGrid> Mesh;
    vtkSmartPointer<vtkStaticCellLocator> Locator;
    std::vector<double> Times;
    std::vector<vtkSmartPointer<vtkDoubleArray>> Fields;
};

vtkStandardNewMacro(ForVtkTemporalSource);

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
