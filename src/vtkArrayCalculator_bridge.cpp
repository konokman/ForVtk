#include <vtkArrayCalculator.h>
#include <vtkDataSet.h>
#include <vtkDataSetAttributes.h>
#include <vtkExecutive.h>
#include <vtkPolyData.h>
#include <vtkUnstructuredGrid.h>

#ifdef _WIN32
#define FV_API __declspec(dllexport)
#else
#define FV_API
#endif

extern "C" {
FV_API void* vtkArrayCalculator_New() {
    return vtkArrayCalculator::New();
}

FV_API void vtkArrayCalculator_SetInputData(void* filter, void* data) {
    auto* object = static_cast<vtkObjectBase*>(data);
    vtkDataSet* input = vtkPolyData::SafeDownCast(object);
    if (!input) input = vtkUnstructuredGrid::SafeDownCast(object);
    if (filter && input)
        static_cast<vtkArrayCalculator*>(filter)->SetInputData(input);
}

// Returns 1 if the output has a new result array. VTK reports success also without one.
FV_API int vtkArrayCalculator_Update(void* filter) {
    if (!filter) return 0;
    auto* self = static_cast<vtkArrayCalculator*>(filter);
    if (!self->GetExecutive()->Update()) return 0;
    auto* input = vtkDataSet::SafeDownCast(self->GetInputDataObject(0, 0));
    auto* output = vtkDataSet::SafeDownCast(self->GetOutputDataObject(0));
    const char* name = self->GetResultArrayName();
    if (!input || !output || !name) return 0;
    const int type = self->GetAttributeType() == vtkDataObject::CELL ? vtkDataObject::CELL : vtkDataObject::POINT;
    auto* result = output->GetAttributes(type)->GetAbstractArray(name);
    return result && result != input->GetAttributes(type)->GetAbstractArray(name) ? 1 : 0;
}

FV_API void* vtkArrayCalculator_GetOutput(void* filter) {
    if (!filter) return nullptr;
    auto* output = vtkPolyData::SafeDownCast(static_cast<vtkArrayCalculator*>(filter)->GetOutputDataObject(0));
    if (output) output->Register(nullptr);
    return output;
}
FV_API void* vtkArrayCalculator_GetOutput_UnstructuredGrid(void* filter) {
    if (!filter) return nullptr;
    auto* output = vtkUnstructuredGrid::SafeDownCast(static_cast<vtkArrayCalculator*>(filter)->GetOutputDataObject(0));
    if (output) output->Register(nullptr);
    return output;
}
FV_API void vtkArrayCalculator_SetAttributeTypeToCellData(void* filter) {
    if (filter) static_cast<vtkArrayCalculator*>(filter)->SetAttributeTypeToCellData();
}
FV_API void vtkArrayCalculator_SetAttributeTypeToPointData(void* filter) {
    if (filter) static_cast<vtkArrayCalculator*>(filter)->SetAttributeTypeToPointData();
}
FV_API void vtkArrayCalculator_AddVectorArrayName(void* filter, const char* value) {
    if (filter && value) static_cast<vtkArrayCalculator*>(filter)->AddVectorArrayName(value);
}
// VTK does not check for a negative component and would read outside the array.
FV_API void vtkArrayCalculator_AddScalarVariable(void* filter, const char* variable, const char* array, int component) {
    if (filter && variable && array && component >= 0)
        static_cast<vtkArrayCalculator*>(filter)->AddScalarVariable(variable, array, component);
}
FV_API void vtkArrayCalculator_SetFunction(void* filter, const char* value) {
    if (filter && value) static_cast<vtkArrayCalculator*>(filter)->SetFunction(value);
}
FV_API void vtkArrayCalculator_SetResultArrayName(void* filter, const char* value) {
    if (filter && value) static_cast<vtkArrayCalculator*>(filter)->SetResultArrayName(value);
}
}
