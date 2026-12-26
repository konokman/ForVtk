#include <vtkParticleTracer.h>

#ifdef _WIN32
#define FV_API __declspec(dllexport)
#else
#define FV_API
#endif

extern "C" {
FV_API void* vtkParticleTracer_New() {
    return vtkParticleTracer::New();
}

FV_API void vtkParticleTracer_SetForceReinjectionEveryNSteps(void* p, int steps) {
    if (p) static_cast<vtkParticleTracer*>(p)->SetForceReinjectionEveryNSteps(steps);
}

FV_API int vtkParticleTracer_GetForceReinjectionEveryNSteps(void* p) {
    return p ? static_cast<vtkParticleTracer*>(p)->GetForceReinjectionEveryNSteps() : 0;
}
}
