// Native vtkRenderWindow ABI and compatibility helpers.
#include <vtkRenderWindow.h>
#include <vtkRenderer.h>
#include <vtkRendererCollection.h>

extern "C" {
__declspec(dllexport) void* fv_render_window_new() { return vtkRenderWindow::New(); }
__declspec(dllexport) void fv_render_window_add_renderer(void* w, void* r) { if(w && r) static_cast<vtkRenderWindow*>(w)->AddRenderer(static_cast<vtkRenderer*>(r)); }
__declspec(dllexport) int fv_render_window_renderer_count(void* w) { return w ? static_cast<vtkRenderWindow*>(w)->GetRenderers()->GetNumberOfItems() : -1; }
__declspec(dllexport) void fv_render_window_offscreen(void* w, int on) { if(w) static_cast<vtkRenderWindow*>(w)->SetOffScreenRendering(on); }
__declspec(dllexport) void fv_render_window_render(void* w) { if(w) static_cast<vtkRenderWindow*>(w)->Render(); }
__declspec(dllexport) void vtkRenderWindow_SetSize(void* w,int x,int y) { if(w) static_cast<vtkRenderWindow*>(w)->SetSize(x,y); }
// The drawing area in pixels, without the frame. A minimized window has 0 x 0.
__declspec(dllexport) void vtkRenderWindow_GetSize(void* w,int* size) {
    if(!size) return;
    const int* current = w ? static_cast<vtkRenderWindow*>(w)->GetSize() : nullptr;
    size[0] = current ? current[0] : 0;
    size[1] = current ? current[1] : 0;
}
__declspec(dllexport) void vtkRenderWindow_SetWindowName(void* w,const char* s) { if(w && s) static_cast<vtkRenderWindow*>(w)->SetWindowName(s); }
}
