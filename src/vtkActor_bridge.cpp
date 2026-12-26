// Native vtkActor ABI operations.
#include <vtkActor.h>
#include <vtkDataSetMapper.h>
#include <vtkMapper.h>
#include <vtkPolyDataMapper.h>
#include <vtkProperty.h>

extern "C" {
__declspec(dllexport) void* fv_actor_new() { return vtkActor::New(); }
__declspec(dllexport) void fv_actor_mapper(void* a, void* m) {
    if (!a || !m) return;
    // Both public overloads pass a VTK object through the same ABI.
    auto* mapper = vtkMapper::SafeDownCast(static_cast<vtkObjectBase*>(m));
    if (mapper) static_cast<vtkActor*>(a)->SetMapper(mapper);
}
__declspec(dllexport) int fv_actor_has_mapper(void* a) {
    return a && static_cast<vtkActor*>(a)->GetMapper() ? 1 : 0;
}
__declspec(dllexport) void* fv_actor_property(void* a) {
    if (!a) return nullptr;
    auto* p = static_cast<vtkActor*>(a)->GetProperty();
    if (p) p->Register(nullptr);
    return p;
}
}

extern "C" __declspec(dllexport) void vtkActor_SetVisibility(void* p, int value) {
    if (p) static_cast<vtkActor*>(p)->SetVisibility(value != 0);
}

extern "C" __declspec(dllexport) int vtkActor_GetVisibility(void* p) {
    return p && static_cast<vtkActor*>(p)->GetVisibility() ? 1 : 0;
}

extern "C" __declspec(dllexport) void vtkActor_VisibilityOn(void* p) {
    if (p) static_cast<vtkActor*>(p)->VisibilityOn();
}

extern "C" __declspec(dllexport) void vtkActor_VisibilityOff(void* p) {
    if (p) static_cast<vtkActor*>(p)->VisibilityOff();
}

extern "C" __declspec(dllexport) void* vtkActor_GetDataSetMapper(void* p) {
    auto* mapper = p ? vtkDataSetMapper::SafeDownCast(static_cast<vtkActor*>(p)->GetMapper()) : nullptr;
    // The caller owns one reference.
    if (mapper) mapper->Register(nullptr);
    return mapper;
}

extern "C" __declspec(dllexport) void* vtkActor_GetPolyDataMapper(void* p) {
    auto* mapper = p ? vtkPolyDataMapper::SafeDownCast(static_cast<vtkActor*>(p)->GetMapper()) : nullptr;
    // The caller owns one reference.
    if (mapper) mapper->Register(nullptr);
    return mapper;
}
