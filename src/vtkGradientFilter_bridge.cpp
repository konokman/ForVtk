#include <vtkGradientFilter.h>
#include <vtkUnstructuredGrid.h>
#include <cstring>

#ifdef _WIN32
#define FV_API __declspec(dllexport)
#else
#define FV_API
#endif

namespace {
// Copies at most capacity characters and returns the full length. No terminator is added.
int copy_name(const char* value, char* text, int capacity) {
    const int length = value ? static_cast<int>(std::strlen(value)) : 0;
    const int count = length < capacity ? length : capacity;
    if (text && count > 0) std::memcpy(text, value, count);
    return length;
}
}

extern "C" {
FV_API void* vtkGradientFilter_New() {
    return vtkGradientFilter::New();
}

FV_API void vtkGradientFilter_SetInputData(void* filter, void* data) {
    auto* input = vtkUnstructuredGrid::SafeDownCast(static_cast<vtkObjectBase*>(data));
    if (filter && input)
        static_cast<vtkGradientFilter*>(filter)->SetInputData(input);
}

FV_API void vtkGradientFilter_SetComputeDivergence(void* filter, int enabled) {
    if (filter) static_cast<vtkGradientFilter*>(filter)->SetComputeDivergence(enabled != 0);
}

FV_API void vtkGradientFilter_SetComputeVorticity(void* filter, int enabled) {
    if (filter) static_cast<vtkGradientFilter*>(filter)->SetComputeVorticity(enabled != 0);
}
FV_API void vtkGradientFilter_SetComputeQCriterion(void* filter, int enabled) {
    if (filter) static_cast<vtkGradientFilter*>(filter)->SetComputeQCriterion(enabled != 0);
}

FV_API void vtkGradientFilter_Update(void* filter) {
    if (filter) static_cast<vtkGradientFilter*>(filter)->Update();
}

FV_API void* vtkGradientFilter_GetOutput(void* filter) {
    if (!filter) return nullptr;
    auto* output = vtkUnstructuredGrid::SafeDownCast(static_cast<vtkGradientFilter*>(filter)->GetOutputDataObject(0));
    if (output) output->Register(nullptr);
    return output;
}

FV_API void vtkGradientFilter_SetInputScalars(void* filter, int association, const char* name) {
    if (filter && name) static_cast<vtkGradientFilter*>(filter)->SetInputScalars(association, name);
}

FV_API void vtkGradientFilter_SetResultArrayName(void* filter, const char* name) {
    if (filter && name) static_cast<vtkGradientFilter*>(filter)->SetResultArrayName(name);
}

FV_API void vtkGradientFilter_SetDivergenceArrayName(void* filter, const char* name) {
    if (filter && name) static_cast<vtkGradientFilter*>(filter)->SetDivergenceArrayName(name);
}

FV_API void vtkGradientFilter_SetVorticityArrayName(void* filter, const char* name) {
    if (filter && name) static_cast<vtkGradientFilter*>(filter)->SetVorticityArrayName(name);
}

FV_API void vtkGradientFilter_SetQCriterionArrayName(void* filter, const char* name) {
    if (filter && name) static_cast<vtkGradientFilter*>(filter)->SetQCriterionArrayName(name);
}

FV_API int vtkGradientFilter_GetResultArrayName(void* filter, char* text, int capacity) {
    return copy_name(filter ? static_cast<vtkGradientFilter*>(filter)->GetResultArrayName() : nullptr, text, capacity);
}

FV_API int vtkGradientFilter_GetDivergenceArrayName(void* filter, char* text, int capacity) {
    return copy_name(filter ? static_cast<vtkGradientFilter*>(filter)->GetDivergenceArrayName() : nullptr, text, capacity);
}

FV_API int vtkGradientFilter_GetVorticityArrayName(void* filter, char* text, int capacity) {
    return copy_name(filter ? static_cast<vtkGradientFilter*>(filter)->GetVorticityArrayName() : nullptr, text, capacity);
}

FV_API int vtkGradientFilter_GetQCriterionArrayName(void* filter, char* text, int capacity) {
    return copy_name(filter ? static_cast<vtkGradientFilter*>(filter)->GetQCriterionArrayName() : nullptr, text, capacity);
}

FV_API void vtkGradientFilter_SetComputeGradient(void* filter, int enabled) {
    if (filter) static_cast<vtkGradientFilter*>(filter)->SetComputeGradient(enabled != 0);
}

FV_API int vtkGradientFilter_GetComputeGradient(void* filter) {
    return filter ? static_cast<vtkGradientFilter*>(filter)->GetComputeGradient() : 0;
}
}
