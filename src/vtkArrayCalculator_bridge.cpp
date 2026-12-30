#include <vtkArrayCalculator.h>
#include <vtkPolyData.h>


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
    auto* input = vtkPolyData::SafeDownCast(static_cast<vtkObjectBase*>(data));
    if (filter && input)
        static_cast<vtkArrayCalculator*>(filter)->SetInputData(input);
}

FV_API void vtkArrayCalculator_Update(void* filter) {
    if (filter) static_cast<vtkArrayCalculator*>(filter)->Update();
}

FV_API void* vtkArrayCalculator_GetOutput(void* filter) {
    if (!filter) return nullptr;
    auto* output = vtkPolyData::SafeDownCast(static_cast<vtkArrayCalculator*>(filter)->GetOutputDataObject(0));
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
