#include <vtkInteractorStyleTrackballCamera.h>

#ifdef _WIN32
#define FV_API __declspec(dllexport)
#else
#define FV_API
#endif

extern "C" {
FV_API void* vtkInteractorStyleTrackballCamera_New() {
    return vtkInteractorStyleTrackballCamera::New();
}

FV_API void vtkInteractorStyleTrackballCamera_SetMotionFactor(void* p, double value) {
    if (p) static_cast<vtkInteractorStyleTrackballCamera*>(p)->SetMotionFactor(value);
}

FV_API double vtkInteractorStyleTrackballCamera_GetMotionFactor(void* p) {
    return p ? static_cast<vtkInteractorStyleTrackballCamera*>(p)->GetMotionFactor() : 0.0;
}
}
