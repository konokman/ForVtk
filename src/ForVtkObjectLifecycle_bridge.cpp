#include <vtkObjectBase.h>
#include <vtkObject.h>
#include <vtkRenderWindow.h>
#include <vtkRenderWindowInteractor.h>
#include <cstdio>

extern "C" {
#define API __declspec(dllexport)

// Borrow the handle. No reference is transferred by either operation.
API void vtkObject_Modified(void* handle)
{
    if (auto* object = vtkObject::SafeDownCast(static_cast<vtkObjectBase*>(handle)))
        object->Modified();
}

API long long vtkObject_GetMTime(void* handle)
{
    static_assert(sizeof(vtkMTimeType) <= sizeof(long long), "Unsupported VTK timestamp width");
    auto* object = vtkObject::SafeDownCast(static_cast<vtkObjectBase*>(handle));
    return object ? static_cast<long long>(object->GetMTime()) : 0LL;
}

API void fv_register(void* p){if(p)static_cast<vtkObjectBase*>(p)->Register(nullptr);}
API void fv_delete(void* p){if(p)static_cast<vtkObjectBase*>(p)->Delete();}
}

extern "C" __declspec(dllexport) void ForVtkLifecycleDiagnostics_Report(void* wptr, void* iptr, int stage) {
    auto* w = static_cast<vtkRenderWindow*>(wptr);
    auto* i = static_cast<vtkRenderWindowInteractor*>(iptr);
    std::printf("Lifecycle DIAG stage=%d window=%s interactor=%s\n", stage,
        w ? w->GetClassName() : "NULL", i ? i->GetClassName() : "NULL");
    if (w) std::printf("Lifecycle DIAG offscreen=%d mapped=%d never_rendered=%d size=%d,%d window_interactor_match=%d\n",
        w->GetOffScreenRendering(), w->GetMapped(), w->GetNeverRendered(),
        w->GetSize()[0], w->GetSize()[1], w->GetInteractor() == i);
    if (i) std::printf("Lifecycle DIAG initialized=%d enabled=%d has_window=%d\n",
        i->GetInitialized(), i->GetEnabled(), i->GetRenderWindow() == w);
    std::fflush(stdout);
}
