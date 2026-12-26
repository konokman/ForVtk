#include <vtkCell.h>
#include <vtkDataArray.h>
#include <vtkDataSet.h>
#include <vtkInformation.h>
#include <vtkInformationVector.h>
#include <vtkPointData.h>
#include <vtkPolyData.h>
#include <vtkUnstructuredGrid.h>
#include <vtkVectorFieldTopology.h>

#include <cmath>

#ifdef _WIN32
#define FV_API __declspec(dllexport)
#else
#define FV_API
#endif

namespace {
// The VTK filter with checks for the inputs that make VTK 9.6 crash or return a
// wrong result without a message. The class name seen by VTK stays
// vtkVectorFieldTopology.
class CheckedTopology : public vtkVectorFieldTopology {
public:
    static CheckedTopology* New() {
        auto* filter = new CheckedTopology;
        filter->InitializeObjectBase();
        return filter;
    }

protected:
    int RequestData(vtkInformation* request, vtkInformationVector** input, vtkInformationVector* output) override {
        vtkDataSet* data = vtkDataSet::GetData(input[0]);
        // VTK reads the first cell without a check. No cells, no topology.
        if (!data || data->GetNumberOfCells() < 1) return 1;
        if (this->GetMaxNumSteps() < 0 || !(this->GetIntegrationStepSize() > 0.0) ||
            !(this->GetSeparatrixDistance() > 0.0) || !std::isfinite(this->GetIntegrationStepSize()) ||
            !std::isfinite(this->GetSeparatrixDistance())) {
            vtkErrorMacro("MaxNumSteps must not be negative. IntegrationStepSize and SeparatrixDistance must be positive and finite.");
            return 0;
        }
        // VTK would use another vector array in place of a missing one.
        vtkDataArray* vectors = this->GetInputArrayToProcess(0, data);
        if (!vectors || !vectors->GetName() || vectors->GetNumberOfComponents() != 3 ||
            vectors->GetNumberOfTuples() != data->GetNumberOfPoints() ||
            data->GetPointData()->GetArray(vectors->GetName()) != vectors) {
            vtkErrorMacro("A named point vector array with three components is required.");
            return 0;
        }
        bool solid = false;
        for (vtkIdType i = 0; i < data->GetNumberOfCells() && !solid; ++i) solid = data->GetCell(i)->GetCellDimension() == 3;
        // VTK never returns from its 3D mode and would find nothing in 2D.
        if (this->WasSolid && !solid) {
            vtkErrorMacro("This filter was used with 3D cells. Create a new filter for 2D cells.");
            return 0;
        }
        this->WasSolid = solid;
        return this->vtkVectorFieldTopology::RequestData(request, input, output);
    }

private:
    bool WasSolid = false;
};
}

extern "C" {
FV_API void* vtkVectorFieldTopology_New() {
    return static_cast<vtkVectorFieldTopology*>(CheckedTopology::New());
}

FV_API void vtkVectorFieldTopology_SetInputData(void* filter, void* data) {
    auto* input = vtkUnstructuredGrid::SafeDownCast(static_cast<vtkObjectBase*>(data));
    if (filter && input) static_cast<vtkVectorFieldTopology*>(filter)->SetInputData(input);
}

FV_API void vtkVectorFieldTopology_SetInputArrayToProcess(void* filter, int index, int port, int connection,
                                                           int association, const char* name) {
    if (filter && name)
        static_cast<vtkVectorFieldTopology*>(filter)->SetInputArrayToProcess(index, port, connection, association,
                                                                             name);
}

FV_API void vtkVectorFieldTopology_SetMaxNumSteps(void* filter, int steps) {
    if (filter) static_cast<vtkVectorFieldTopology*>(filter)->SetMaxNumSteps(steps);
}

FV_API void vtkVectorFieldTopology_SetIntegrationStepSize(void* filter, double size) {
    if (filter) static_cast<vtkVectorFieldTopology*>(filter)->SetIntegrationStepSize(size);
}

FV_API void vtkVectorFieldTopology_SetSeparatrixDistance(void* filter, double distance) {
    if (filter) static_cast<vtkVectorFieldTopology*>(filter)->SetSeparatrixDistance(distance);
}

FV_API void vtkVectorFieldTopology_SetComputeSurfaces(void* filter, int enabled) {
    if (filter) static_cast<vtkVectorFieldTopology*>(filter)->SetComputeSurfaces(enabled != 0);
}

FV_API void vtkVectorFieldTopology_Update(void* filter) {
    if (filter) static_cast<vtkVectorFieldTopology*>(filter)->Update();
}

FV_API void* vtkVectorFieldTopology_GetOutput(void* filter, int port) {
    auto* self = static_cast<vtkVectorFieldTopology*>(filter);
    if (!self || port < 0 || port >= self->GetNumberOfOutputPorts()) return nullptr;
    auto* output = vtkPolyData::SafeDownCast(self->GetOutputDataObject(port));
    if (output) output->Register(nullptr);
    return output;
}
}
