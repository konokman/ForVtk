#include <vtkActor2DCollection.h>
#include <vtkColorTransferFunction.h>
#include <vtkScalarBarActor.h>
#include <vtkTextActor.h>
#include <vtkTextProperty.h>
#include <vtkRenderer.h>
#include <vtkRenderWindow.h>
#include <vtkWindowToImageFilter.h>
#include <vtkImageData.h>
#include <vtkNew.h>
#include <cstring>
#include <windows.h>

#define API __declspec(dllexport)
extern "C" {
// Test only. Read the lower data band independently of the header.
API int fv_overlay_probe(void* p, void* w, const char* expected) {
    if (!p || !w || !expected) return -1;
    const char* s = static_cast<vtkTextActor*>(p)->GetInput();
    if (std::strcmp(s ? s : "",expected)!=0) return -2;
    vtkNew<vtkWindowToImageFilter> f;
    f->SetInput(static_cast<vtkRenderWindow*>(w));
    f->ReadFrontBufferOff();
    f->Update();
    auto* image=f->GetOutput();
    if (image->GetDimensions()[0]<400 || image->GetDimensions()[1]<90) return -3;
    int pixels=0;
    for (int y=0; y<90; ++y) {
        for (int x=0; x<400; ++x) {
            auto* rgb=static_cast<unsigned char*>(image->GetScalarPointer(x,y,0));
            if (rgb && rgb[0]>120 && rgb[1]>120 && rgb[2]>120) ++pixels;
        }
    }
    return pixels;
}

// Test only. Mean color of a pixel box (x0, y0, x1, y1) and the number of
// pixels in it that are not black.
API int fv_region_probe(void* w, const int* box, double* rgb) {
    if (!w || !box || !rgb) return -1;
    vtkNew<vtkWindowToImageFilter> f;
    f->SetInput(static_cast<vtkRenderWindow*>(w));
    f->ReadFrontBufferOff();
    f->Update();
    auto* image=f->GetOutput();
    const int* size=image->GetDimensions();
    if (box[0]<0 || box[1]<0 || box[2]>=size[0] || box[3]>=size[1] || box[2]<box[0] || box[3]<box[1]) return -2;
    double sum[3]={0,0,0};
    int drawn=0;
    for (int y=box[1]; y<=box[3]; ++y) {
        for (int x=box[0]; x<=box[2]; ++x) {
            const auto* pixel=static_cast<unsigned char*>(image->GetScalarPointer(x,y,0));
            for (int i=0; i<3; ++i) sum[i]+=pixel[i]/255.0;
            if (pixel[0] || pixel[1] || pixel[2]) ++drawn;
        }
    }
    for (int i=0; i<3; ++i) rgb[i]=sum[i]/((box[2]-box[0]+1)*(box[3]-box[1]+1));
    return drawn;
}

// Test only. Scene membership, the actor list kept by the renderer and references.
API int fv_has_prop(void* r, void* p) {
    return static_cast<vtkRenderer*>(r)->HasViewProp(static_cast<vtkProp*>(p));
}

API int fv_list_actors2d(void* r) {
    return static_cast<vtkRenderer*>(r)->GetActors2D()->GetNumberOfItems();
}

API int fv_reference_count(void* p) {
    return static_cast<vtkObjectBase*>(p)->GetReferenceCount();
}

// Test only. Set the text scale mode when mode is not negative and return it.
API int fv_text_scale_mode(void* p, int mode) {
    auto* text = static_cast<vtkTextActor*>(p);
    if (mode >= 0) text->SetTextScaleMode(mode);
    return text->GetTextScaleMode();
}

// Test only. Give the bar a color class that is not a vtkLookupTable.
API void fv_set_color_function(void* bar) {
    vtkNew<vtkColorTransferFunction> colors;
    static_cast<vtkScalarBarActor*>(bar)->SetLookupTable(colors);
}

// Test only. Send a key to the window, as Windows does. The code is a virtual key.
API int fv_test_post_key(void* w, int code) {
    return PostMessage(static_cast<HWND>(static_cast<vtkRenderWindow*>(w)->GetGenericWindowId()), WM_KEYDOWN, code, 0) != 0;
}

// Test only. Send a mouse message to the window and wait for it. button: 0 move,
// 1 left press, -1 left release. y goes down, as in Windows. keys: 4 is Shift.
API void fv_test_send_mouse(void* w, int button, int x, int y, int keys) {
    const UINT message = button == 0 ? WM_MOUSEMOVE : button > 0 ? WM_LBUTTONDOWN : WM_LBUTTONUP;
    SendMessage(static_cast<HWND>(static_cast<vtkRenderWindow*>(w)->GetGenericWindowId()), message, keys, MAKELPARAM(x, y));
}

// Test only. Change the outer size of the window, as a user does it with the frame.
API void fv_test_resize(void* w, int width, int height) {
    SetWindowPos(static_cast<HWND>(static_cast<vtkRenderWindow*>(w)->GetGenericWindowId()), nullptr, 0, 0, width, height,
                 SWP_NOMOVE | SWP_NOZORDER | SWP_NOACTIVATE);
}
}
