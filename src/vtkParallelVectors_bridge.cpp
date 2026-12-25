#include <vtkDataArray.h>
#include <vtkDataSet.h>
#include <vtkInformation.h>
#include <vtkInformationVector.h>
#include <vtkParallelVectors.h>
#include <vtkPointData.h>
#include <vtkPolyData.h>
#include <vtkUnstructuredGrid.h>

#ifdef _WIN32
#define FV_API __declspec(dllexport)
#else
#define FV_API
#endif

namespace {
// The VTK filter with checks for the inputs that VTK 9.6 reads out of bounds.
// The class name seen by VTK stays vtkParallelVectors.
class CheckedParallelVectors : public vtkParallelVectors {
public:
    static CheckedParallelVectors* New() {
        auto* filter = new CheckedParallelVectors;
        filter->InitializeObjectBase();
        return filter;
    }

protected:
    int RequestData(vtkInformation* request, vtkInformationVector** input, vtkInformationVector* output) override {
        vtkDataSet* data = vtkDataSet::GetData(input[0]);
        // VTK reads the first cell without a check. No cells, no lines.
        if (!data || data->GetNumberOfCells() < 1) return 1;
        for (const char* name : {this->FirstVectorFieldName, this->SecondVectorFieldName}) {
            vtkDataArray* vectors = name ? data->GetPointData()->GetArray(name) : nullptr;
            if (vectors && vectors->GetNumberOfTuples() != data->GetNumberOfPoints()) {
                vtkErrorMacro("The vector array " << name << " must have one tuple per point.");
                return 0;
            }
        }
        // VTK reports unset names, missing arrays and wrong component counts.
        return this->vtkParallelVectors::RequestData(request, input, output);
    }
};
}

extern "C" {
FV_API void* vtkParallelVectors_New() {
    return static_cast<vtkParallelVectors*>(CheckedParallelVectors::New());
}

FV_API void vtkParallelVectors_SetInputData(void* filter, void* data) {
    auto* input = vtkUnstructuredGrid::SafeDownCast(static_cast<vtkObjectBase*>(data));
    if (filter && input) static_cast<vtkParallelVectors*>(filter)->SetInputData(input);
}

FV_API void vtkParallelVectors_SetFirstVectorFieldName(void* filter, const char* name) {
    if (filter && name) static_cast<vtkParallelVectors*>(filter)->SetFirstVectorFieldName(name);
}

FV_API void vtkParallelVectors_SetSecondVectorFieldName(void* filter, const char* name) {
    if (filter && name) static_cast<vtkParallelVectors*>(filter)->SetSecondVectorFieldName(name);
}

FV_API void vtkParallelVectors_Update(void* filter) {
    if (filter) static_cast<vtkParallelVectors*>(filter)->Update();
}

FV_API void* vtkParallelVectors_GetOutput(void* filter) {
    if (!filter) return nullptr;
    auto* output = vtkPolyData::SafeDownCast(static_cast<vtkParallelVectors*>(filter)->GetOutputDataObject(0));
    if (output) output->Register(nullptr);
    return output;
}
}
