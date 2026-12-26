#include <vtkCoordinate.h>
#include <vtkTextActor.h>
#include <vtkTextProperty.h>
#include <vtkRenderer.h>
#define API __declspec(dllexport)
extern "C" {
API void* vtkTextActor_New() { return vtkTextActor::New(); }

API void vtkTextActor_SetInput(void* p, const char* s) {
    if (p && s) static_cast<vtkTextActor*>(p)->SetInput(s);
}

API void vtkTextActor_SetDisplayPosition(void* p, int x, int y) {
    if (p) static_cast<vtkTextActor*>(p)->SetDisplayPosition(x,y);
}

API void* vtkTextActor_GetTextProperty(void* p) {
    auto* style = p ? static_cast<vtkTextActor*>(p)->GetTextProperty() : nullptr;
    if (style) style->Register(nullptr);
    return style;
}

API void* vtkTextActor_GetPositionCoordinate(void* p) {
    auto* position = p ? static_cast<vtkTextActor*>(p)->GetPositionCoordinate() : nullptr;
    // The caller owns one reference.
    if (position) position->Register(nullptr);
    return position;
}

API void vtkTextActor_SetTextScaleModeToNone(void* p) {
    if (p) static_cast<vtkTextActor*>(p)->SetTextScaleModeToNone();
}

API void fv_text_attach(void* p, void* r) {
    if (p && r) {
        auto* text = static_cast<vtkTextActor*>(p);
        text->PickableOff();
        static_cast<vtkRenderer*>(r)->AddViewProp(text);
    }
}
}
