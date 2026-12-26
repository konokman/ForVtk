// vtkPolyDataMapper bridge. The producer argument is a
// vtkContourFilter, and its output port is passed to SetInputConnection.
#include <vtkPolyDataMapper.h>
#include <vtkContourFilter.h>
#include <vtkPolyData.h>
#include <vtkLookupTable.h>

#if defined(_WIN32)
#define FORVTK_DW_API __declspec(dllexport)
#else
#define FORVTK_DW_API
#endif

extern "C" {
FORVTK_DW_API void* vtkPolyDataMapper_New() {
    return vtkPolyDataMapper::New();
}
FORVTK_DW_API void vtkPolyDataMapper_SetInputConnection(void* p, void* producer) {
    if (p && producer) {
        static_cast<vtkPolyDataMapper*>(p)->SetInputConnection(
            static_cast<vtkContourFilter*>(producer)->GetOutputPort());
    }
}
FORVTK_DW_API void vtkPolyDataMapper_SetInputData(void* p, void* data) {
    if (p && data) {
        static_cast<vtkPolyDataMapper*>(p)->SetInputData(static_cast<vtkPolyData*>(data));
    }
}
FORVTK_DW_API void vtkPolyDataMapper_SetScalarModeToUsePointFieldData(void* p) {
    if (p) static_cast<vtkPolyDataMapper*>(p)->SetScalarModeToUsePointFieldData();
}
FORVTK_DW_API void vtkPolyDataMapper_SelectColorArray(void* p, const char* name) {
    if (p && name) static_cast<vtkPolyDataMapper*>(p)->SelectColorArray(name);
}
FORVTK_DW_API void vtkPolyDataMapper_SetLookupTable(void* p, void* lut) {
    if (p && lut) static_cast<vtkPolyDataMapper*>(p)->SetLookupTable(static_cast<vtkLookupTable*>(lut));
}
}

// Native VTK mapper API extensions for independent color range control.
#include <vtkPolyDataMapper.h>
#if defined(_WIN32)
#define FORVTK_DZ_API __declspec(dllexport)
#else
#define FORVTK_DZ_API
#endif
extern "C" {
FORVTK_DZ_API void vtkPolyDataMapper_SetScalarRange(void* p, double lo, double hi) {
    if (p) static_cast<vtkPolyDataMapper*>(p)->SetScalarRange(lo, hi);
}
FORVTK_DZ_API void vtkPolyDataMapper_UseLookupTableScalarRangeOn(void* p) {
    if (p) static_cast<vtkPolyDataMapper*>(p)->UseLookupTableScalarRangeOn();
}
FORVTK_DZ_API void vtkPolyDataMapper_ScalarVisibilityOn(void* p) {
    if (p) static_cast<vtkPolyDataMapper*>(p)->ScalarVisibilityOn();
}
}

#include <cstring>

extern "C" __declspec(dllexport) void vtkPolyDataMapper_ScalarVisibilityOff(void* p) {
    if (p) static_cast<vtkPolyDataMapper*>(p)->ScalarVisibilityOff();
}

extern "C" __declspec(dllexport) int vtkPolyDataMapper_GetScalarVisibility(void* p) {
    return p && static_cast<vtkPolyDataMapper*>(p)->GetScalarVisibility() ? 1 : 0;
}

extern "C" __declspec(dllexport) void vtkPolyDataMapper_SetScalarModeToUseCellFieldData(void* p) {
    if (p) static_cast<vtkPolyDataMapper*>(p)->SetScalarModeToUseCellFieldData();
}

extern "C" __declspec(dllexport) int vtkPolyDataMapper_GetScalarMode(void* p) {
    return p ? static_cast<vtkPolyDataMapper*>(p)->GetScalarMode() : 0;
}

extern "C" __declspec(dllexport) int vtkPolyDataMapper_GetArrayName(void* p, char* text, int capacity) {
    const char* value = p ? static_cast<vtkPolyDataMapper*>(p)->GetArrayName() : nullptr;
    const int length = value ? static_cast<int>(std::strlen(value)) : 0;
    if (text && capacity > 0) {
        const int count = length < capacity ? length : capacity;
        if (count > 0) std::memcpy(text, value, count);
    }
    return length;
}

extern "C" __declspec(dllexport) void vtkPolyDataMapper_InterpolateScalarsBeforeMappingOn(void* p) {
    if (p) static_cast<vtkPolyDataMapper*>(p)->InterpolateScalarsBeforeMappingOn();
}

extern "C" __declspec(dllexport) void vtkPolyDataMapper_InterpolateScalarsBeforeMappingOff(void* p) {
    if (p) static_cast<vtkPolyDataMapper*>(p)->InterpolateScalarsBeforeMappingOff();
}

extern "C" __declspec(dllexport) int vtkPolyDataMapper_GetInterpolateScalarsBeforeMapping(void* p) {
    return p && static_cast<vtkPolyDataMapper*>(p)->GetInterpolateScalarsBeforeMapping() ? 1 : 0;
}
