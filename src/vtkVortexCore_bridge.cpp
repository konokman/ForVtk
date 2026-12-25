#include <vtkDataArray.h>
#include <vtkDataSet.h>
#include <vtkInformation.h>
#include <vtkInformationVector.h>
#include <vtkPointData.h>
#include <vtkPolyData.h>
#include <vtkUnstructuredGrid.h>
#include <vtkVortexCore.h>

#include <cstring>

#ifdef _WIN32
#define FV_API __declspec(dllexport)
#else
#define FV_API
#endif

namespace {
// The VTK filter with checks for the inputs that make VTK 9.6 crash or read the
// wrong array. The class name seen by VTK stays vtkVortexCore.
class CheckedVortexCore : public vtkVortexCore {
public:
    static CheckedVortexCore* New() {
        auto* filter = new CheckedVortexCore;
        filter->InitializeObjectBase();
        return filter;
    }

protected:
    int RequestData(vtkInformation* request, vtkInformationVector** input, vtkInformationVector* output) override {
        vtkDataSet* data = vtkDataSet::GetData(input[0]);
        // VTK reads the first cell without a check. No cells, no lines.
        if (!data || data->GetNumberOfCells() < 1) return 1;
        vtkDataArray* velocity = this->GetInputArrayToProcess(0, data);
        if (!velocity || !velocity->GetName() || velocity->GetNumberOfComponents() != 3 ||
            velocity->GetNumberOfTuples() != data->GetNumberOfPoints() ||
            data->GetPointData()->GetArray(velocity->GetName()) != velocity) {
            vtkErrorMacro("A named point vector array with three components is required.");
            return 0;
        }
        // VTK adds point arrays with these names and would then read one of them
        // in place of the velocity.
        for (const char* reserved : {"jacobian", "vorticity", "acceleration"}) {
            if (!std::strcmp(velocity->GetName(), reserved)) {
                vtkErrorMacro("The velocity array name " << reserved << " is reserved for the output. Rename the array.");
                return 0;
            }
        }
        return this->vtkVortexCore::RequestData(request, input, output);
    }
};
}

extern "C" {
FV_API void* vtkVortexCore_New() {
    return static_cast<vtkVortexCore*>(CheckedVortexCore::New());
}

FV_API void vtkVortexCore_SetInputData(void* filter, void* data) {
    auto* input = vtkUnstructuredGrid::SafeDownCast(static_cast<vtkObjectBase*>(data));
    if (filter && input) static_cast<vtkVortexCore*>(filter)->SetInputData(input);
}

FV_API void vtkVortexCore_SetInputArrayToProcess(void* filter, int index, int port, int connection, int association,
                                                  const char* name) {
    if (filter && name)
        static_cast<vtkVortexCore*>(filter)->SetInputArrayToProcess(index, port, connection, association, name);
}

FV_API void vtkVortexCore_Update(void* filter) {
    if (filter) static_cast<vtkVortexCore*>(filter)->Update();
}

FV_API void* vtkVortexCore_GetOutput(void* filter) {
    if (!filter) return nullptr;
    auto* output = vtkPolyData::SafeDownCast(static_cast<vtkVortexCore*>(filter)->GetOutputDataObject(0));
    if (output) output->Register(nullptr);
    return output;
}
}
