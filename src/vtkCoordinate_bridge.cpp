#include <vtkCoordinate.h>

#ifdef _WIN32
#define FV_API __declspec(dllexport)
#else
#define FV_API
#endif

extern "C" {
FV_API void* vtkCoordinate_New() {
    return vtkCoordinate::New();
}

FV_API void vtkCoordinate_SetCoordinateSystemToNormalizedViewport(void* p) {
    if (p) static_cast<vtkCoordinate*>(p)->SetCoordinateSystemToNormalizedViewport();
}

FV_API int vtkCoordinate_GetCoordinateSystem(void* p) {
    return p ? static_cast<vtkCoordinate*>(p)->GetCoordinateSystem() : 0;
}

FV_API void vtkCoordinate_SetValue(void* p, const double* value) {
    if (p && value) static_cast<vtkCoordinate*>(p)->SetValue(value[0], value[1], value[2]);
}

FV_API void vtkCoordinate_GetValue(void* p, double* value) {
    if (p && value) static_cast<vtkCoordinate*>(p)->GetValue(value);
}
}
