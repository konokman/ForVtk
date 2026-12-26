// Native vtkRenderer ABI and compatibility helpers.
#include <vtkRenderer.h>
#include <vtkActor.h>
#include <vtkActorCollection.h>
#include <vtkScalarBarActor.h>
#define API __declspec(dllexport)

static_assert(static_cast<int>(vtkViewport::GradientModes::VTK_GRADIENT_VERTICAL) == 0);
static_assert(static_cast<int>(vtkViewport::GradientModes::VTK_GRADIENT_HORIZONTAL) == 1);
static_assert(static_cast<int>(vtkViewport::GradientModes::VTK_GRADIENT_RADIAL_VIEWPORT_FARTHEST_SIDE) == 2);
static_assert(static_cast<int>(vtkViewport::GradientModes::VTK_GRADIENT_RADIAL_VIEWPORT_FARTHEST_CORNER) == 3);

extern "C" {
__declspec(dllexport) void* fv_renderer_new() { return vtkRenderer::New(); }
}

extern "C" {
__declspec(dllexport) void fv_renderer_add_actor(void* r, void* a) { if(r && a) static_cast<vtkRenderer*>(r)->AddActor(static_cast<vtkActor*>(a)); }
}

extern "C" {
__declspec(dllexport) int fv_renderer_actor_count(void* r) { return r ? static_cast<vtkRenderer*>(r)->GetActors()->GetNumberOfItems() : -1; }
}

extern "C" __declspec(dllexport) void fv_renderer_reset_camera(void* r) {
    if (r) static_cast<vtkRenderer*>(r)->ResetCamera();
}

extern "C" {
__declspec(dllexport) void vtkRenderer_SetBackground(void* r,double x,double y,double z) { if(r) static_cast<vtkRenderer*>(r)->SetBackground(x,y,z); }
}

extern "C" {
API void fv_c2_renderer_bar(void* r,void* b){if(r&&b) static_cast<vtkRenderer*>(r)->AddViewProp(static_cast<vtkScalarBarActor*>(b));}
}


extern "C" API void vtkRenderer_SetBackground2(void* r, double x, double y, double z)
{
    if (r) static_cast<vtkRenderer*>(r)->SetBackground2(x, y, z);
}

extern "C" API void vtkRenderer_GetBackground(void* r, double* rgb)
{
    if (!rgb) return;
    if (r) {
        static_cast<vtkRenderer*>(r)->GetBackground(rgb);
    } else {
        rgb[0] = rgb[1] = rgb[2] = 0.0;
    }
}

extern "C" API void vtkRenderer_GetBackground2(void* r, double* rgb)
{
    if (!rgb) return;
    if (r) {
        static_cast<vtkRenderer*>(r)->GetBackground2(rgb);
    } else {
        rgb[0] = rgb[1] = rgb[2] = 0.0;
    }
}

extern "C" API void vtkRenderer_SetGradientBackground(void* r, bool value)
{
    if (r) static_cast<vtkRenderer*>(r)->SetGradientBackground(value);
}

extern "C" API bool vtkRenderer_GetGradientBackground(void* r)
{
    return r ? static_cast<vtkRenderer*>(r)->GetGradientBackground() : false;
}

extern "C" API void vtkRenderer_GradientBackgroundOn(void* r)
{
    if (r) static_cast<vtkRenderer*>(r)->GradientBackgroundOn();
}

extern "C" API void vtkRenderer_GradientBackgroundOff(void* r)
{
    if (r) static_cast<vtkRenderer*>(r)->GradientBackgroundOff();
}

extern "C" API void vtkRenderer_SetDitherGradient(void* r, bool value)
{
    if (r) static_cast<vtkRenderer*>(r)->SetDitherGradient(value);
}

extern "C" API bool vtkRenderer_GetDitherGradient(void* r)
{
    return r ? static_cast<vtkRenderer*>(r)->GetDitherGradient() : false;
}

extern "C" API void vtkRenderer_DitherGradientOn(void* r)
{
    if (r) static_cast<vtkRenderer*>(r)->DitherGradientOn();
}

extern "C" API void vtkRenderer_DitherGradientOff(void* r)
{
    if (r) static_cast<vtkRenderer*>(r)->DitherGradientOff();
}

extern "C" API void vtkRenderer_SetGradientMode(void* r, int value)
{
    if (value < 0 || value > 3) return;
    if (r) static_cast<vtkRenderer*>(r)->SetGradientMode(static_cast<vtkViewport::GradientModes>(value));
}

extern "C" API int vtkRenderer_GetGradientMode(void* r)
{
    return r ? static_cast<int>(static_cast<vtkRenderer*>(r)->GetGradientMode()) : -1;
}

extern "C" API void vtkRenderer_SetGradientBackground_Int(void* r, int value)
{
    vtkRenderer_SetGradientBackground(r, value != 0);
}

extern "C" API void vtkRenderer_SetDitherGradient_Int(void* r, int value)
{
    vtkRenderer_SetDitherGradient(r, value != 0);
}

extern "C" API void vtkRenderer_SetBackgroundAlpha(void* r, double value)
{
    if (r) static_cast<vtkRenderer*>(r)->SetBackgroundAlpha(value);
}

extern "C" API double vtkRenderer_GetBackgroundAlpha(void* r)
{
    return r ? static_cast<vtkRenderer*>(r)->GetBackgroundAlpha() : 0.0;
}

extern "C" API double vtkRenderer_GetBackgroundAlphaMinValue(void* r)
{
    return r ? static_cast<vtkRenderer*>(r)->GetBackgroundAlphaMinValue() : 0.0;
}

extern "C" API double vtkRenderer_GetBackgroundAlphaMaxValue(void* r)
{
    return r ? static_cast<vtkRenderer*>(r)->GetBackgroundAlphaMaxValue() : 0.0;
}

extern "C" API void vtkRenderer_SetViewport(void* r, double x0, double y0, double x1, double y1)
{
    if (r) static_cast<vtkRenderer*>(r)->SetViewport(x0, y0, x1, y1);
}

#include <vtkCamera.h>
extern "C" API void* vtkRenderer_GetActiveCamera(void* p) {
    auto* c = p ? static_cast<vtkRenderer*>(p)->GetActiveCamera() : nullptr;
    if(c) c->Register(nullptr);
    return c;
}

#include <vtkAxesActor.h>
extern "C" __declspec(dllexport) void vtkRenderer_AddAxesActor(void* r, void* a) {
    if (r && a) static_cast<vtkRenderer*>(r)->AddActor(static_cast<vtkAxesActor*>(a));
}

#include <vtkAxisActor2D.h>
extern "C" API void vtkRenderer_AddAxisActor2D(void* r, void* a) {
    if (r && a) static_cast<vtkRenderer*>(r)->AddViewProp(static_cast<vtkAxisActor2D*>(a));
}

extern "C" __declspec(dllexport) void vtkRenderer_ResetCameraClippingRange(void* p) {
    if (p) static_cast<vtkRenderer*>(p)->ResetCameraClippingRange();
}

extern "C" API void vtkRenderer_RemoveActor(void* r, void* a) {
    auto* prop = vtkProp::SafeDownCast(static_cast<vtkObjectBase*>(a));
    if (r && prop) static_cast<vtkRenderer*>(r)->RemoveActor(prop);
}

// VTK 9.5 and later mark RemoveActor2D as deprecated. RemoveViewProp alone does
// not release the reference that GetActors2D keeps in the renderer.
extern "C" API void vtkRenderer_RemoveActor2D(void* r, void* a) {
    auto* prop = vtkProp::SafeDownCast(static_cast<vtkObjectBase*>(a));
    if (!r || !prop) return;
#pragma warning(suppress : 4996)
    static_cast<vtkRenderer*>(r)->RemoveActor2D(prop);
}
