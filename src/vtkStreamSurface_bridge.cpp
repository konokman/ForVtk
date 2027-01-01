#include "ForVtkStreamInput.hpp"

#include <vtkStreamSurface.h>

#ifdef _WIN32
#define FV_API __declspec(dllexport)
#else
#define FV_API
#endif

extern "C" {
// Inherited vtkStreamTracer bridges receive this handle as vtkStreamTracer*.
FV_API void* vtkStreamSurface_New() {
    return static_cast<vtkStreamTracer*>(forvtk::CheckedTracer<vtkStreamSurface>::New());
}

FV_API void vtkStreamSurface_SetUseIterativeSeeding(void* p, int enabled) {
    if (p) static_cast<vtkStreamSurface*>(static_cast<vtkStreamTracer*>(p))->SetUseIterativeSeeding(enabled != 0);
}

FV_API int vtkStreamSurface_GetUseIterativeSeeding(void* p) {
    return p && static_cast<vtkStreamSurface*>(static_cast<vtkStreamTracer*>(p))->GetUseIterativeSeeding() ? 1 : 0;
}

// VTK 9.6 vtkStreamSurface::RequestData reads the optional seed port without a
// null check. SetSourceData and pipeline connections both connect port 1.
// Without a connection this call does nothing and keeps any previous output.
FV_API int vtkStreamSurface_Update(void* p) {
    auto* surface = static_cast<vtkStreamTracer*>(p);
    return surface && surface->GetNumberOfInputConnections(1) > 0 ? forvtk::Update(surface) : 0;
}
}
