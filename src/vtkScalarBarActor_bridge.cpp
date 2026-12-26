// Native vtkScalarBarActor ABI.
#include <vtkScalarBarActor.h>
#include <vtkLookupTable.h>
#include <vtkDoubleArray.h>
#include <vtkStringFormatter.h>
#include <vtkTextProperty.h>

#include <cstring>
#include <exception>
#include <string>
#define API __declspec(dllexport)

extern "C" {
API void* fv_c2_bar_new(){return vtkScalarBarActor::New();}
}

extern "C" {
API void fv_c2_bar_lut(void* b,void* l){if(b) static_cast<vtkScalarBarActor*>(b)->SetLookupTable(static_cast<vtkLookupTable*>(l));}
}

extern "C" {
API void fv_c2_bar_title(void* b,const char* s){if(b&&s) static_cast<vtkScalarBarActor*>(b)->SetTitle(s);}
}

extern "C" {
API void fv_c2_bar_labels(void* b,int n){if(b) static_cast<vtkScalarBarActor*>(b)->SetNumberOfLabels(n);}
}


extern "C" {

API void vtkScalarBarActor_SetCustomLabels(void* handle, void* labels) {
    auto* bar = static_cast<vtkScalarBarActor*>(handle);
    if (bar) bar->SetCustomLabels(static_cast<vtkDoubleArray*>(labels));
}

API void* vtkScalarBarActor_GetCustomLabels(void* handle) {
    auto* bar = static_cast<vtkScalarBarActor*>(handle);
    auto* labels = bar ? bar->GetCustomLabels() : nullptr;
    // Transfer one retained reference to AdoptInternalHandle.
    if (labels) labels->Register(nullptr);
    return labels;
}

API void vtkScalarBarActor_SetUseCustomLabels(void* handle, int enabled) {
    auto* bar = static_cast<vtkScalarBarActor*>(handle);
    if (bar) bar->SetUseCustomLabels(enabled != 0);
}

API int vtkScalarBarActor_GetUseCustomLabels(void* handle) {
    auto* bar = static_cast<vtkScalarBarActor*>(handle);
    return bar ? bar->GetUseCustomLabels() : 0;
}

API void vtkScalarBarActor_UseCustomLabelsOn(void* handle) {
    auto* bar = static_cast<vtkScalarBarActor*>(handle);
    if (bar) bar->UseCustomLabelsOn();
}

API void vtkScalarBarActor_UseCustomLabelsOff(void* handle) {
    auto* bar = static_cast<vtkScalarBarActor*>(handle);
    if (bar) bar->UseCustomLabelsOff();
}

API void vtkScalarBarActor_SetMaximumNumberOfColors(void* handle, int count) {
    auto* bar = static_cast<vtkScalarBarActor*>(handle);
    if (bar) bar->SetMaximumNumberOfColors(count);
}

API int vtkScalarBarActor_GetMaximumNumberOfColors(void* handle) {
    auto* bar = static_cast<vtkScalarBarActor*>(handle);
    return bar ? bar->GetMaximumNumberOfColors() : 0;
}
}

extern "C" __declspec(dllexport) void vtkScalarBarActor_SetVisibility(void* p, int value) {
    if (p) static_cast<vtkScalarBarActor*>(p)->SetVisibility(value != 0);
}

extern "C" __declspec(dllexport) int vtkScalarBarActor_GetVisibility(void* p) {
    return p && static_cast<vtkScalarBarActor*>(p)->GetVisibility() ? 1 : 0;
}

extern "C" __declspec(dllexport) void vtkScalarBarActor_SetOrientationToHorizontal(void* p) {
    if (p) static_cast<vtkScalarBarActor*>(p)->SetOrientationToHorizontal();
}

extern "C" __declspec(dllexport) void vtkScalarBarActor_SetOrientationToVertical(void* p) {
    if (p) static_cast<vtkScalarBarActor*>(p)->SetOrientationToVertical();
}

extern "C" __declspec(dllexport) int vtkScalarBarActor_GetOrientation(void* p) {
    return p ? static_cast<vtkScalarBarActor*>(p)->GetOrientation() : 0;
}

extern "C" __declspec(dllexport) void vtkScalarBarActor_SetPosition(void* p, const double* value) {
    if (p && value) static_cast<vtkScalarBarActor*>(p)->SetPosition(value[0], value[1]);
}

extern "C" __declspec(dllexport) void vtkScalarBarActor_GetPosition(void* p, double* value) {
    const double* current = p ? static_cast<vtkScalarBarActor*>(p)->GetPosition() : nullptr;
    if (value) for (int i = 0; i < 2; ++i) value[i] = current ? current[i] : 0.0;
}

extern "C" __declspec(dllexport) void vtkScalarBarActor_SetWidth(void* p, double value) {
    if (p) static_cast<vtkScalarBarActor*>(p)->SetWidth(value);
}

extern "C" __declspec(dllexport) double vtkScalarBarActor_GetWidth(void* p) {
    return p ? static_cast<vtkScalarBarActor*>(p)->GetWidth() : 0;
}

extern "C" __declspec(dllexport) void vtkScalarBarActor_SetHeight(void* p, double value) {
    if (p) static_cast<vtkScalarBarActor*>(p)->SetHeight(value);
}

extern "C" __declspec(dllexport) double vtkScalarBarActor_GetHeight(void* p) {
    return p ? static_cast<vtkScalarBarActor*>(p)->GetHeight() : 0;
}

extern "C" __declspec(dllexport) void vtkScalarBarActor_SetTextPad(void* p, int value) {
    if (p) static_cast<vtkScalarBarActor*>(p)->SetTextPad(value);
}

extern "C" __declspec(dllexport) int vtkScalarBarActor_GetTextPad(void* p) {
    return p ? static_cast<vtkScalarBarActor*>(p)->GetTextPad() : 0;
}

extern "C" __declspec(dllexport) void vtkScalarBarActor_UnconstrainedFontSizeOn(void* p) {
    if (p) static_cast<vtkScalarBarActor*>(p)->UnconstrainedFontSizeOn();
}

extern "C" __declspec(dllexport) void vtkScalarBarActor_UnconstrainedFontSizeOff(void* p) {
    if (p) static_cast<vtkScalarBarActor*>(p)->UnconstrainedFontSizeOff();
}

extern "C" __declspec(dllexport) int vtkScalarBarActor_GetUnconstrainedFontSize(void* p) {
    return p && static_cast<vtkScalarBarActor*>(p)->GetUnconstrainedFontSize() ? 1 : 0;
}

extern "C" __declspec(dllexport) int vtkScalarBarActor_GetTitle(void* p, char* text, int capacity) {
    const char* value = p ? static_cast<vtkScalarBarActor*>(p)->GetTitle() : nullptr;
    const int length = value ? static_cast<int>(std::strlen(value)) : 0;
    if (text && capacity > 0) {
        const int count = length < capacity ? length : capacity;
        if (count > 0) std::memcpy(text, value, count);
    }
    return length;
}

extern "C" __declspec(dllexport) int vtkScalarBarActor_GetLabelFormat(void* p, char* text, int capacity) {
    const char* value = p ? static_cast<vtkScalarBarActor*>(p)->GetLabelFormat() : nullptr;
    const int length = value ? static_cast<int>(std::strlen(value)) : 0;
    if (text && capacity > 0) {
        const int count = length < capacity ? length : capacity;
        if (count > 0) std::memcpy(text, value, count);
    }
    return length;
}

extern "C" __declspec(dllexport) void* vtkScalarBarActor_GetTitleTextProperty(void* p) {
    auto* object = p ? static_cast<vtkScalarBarActor*>(p)->GetTitleTextProperty() : nullptr;
    // The caller owns one reference.
    if (object) object->Register(nullptr);
    return object;
}

extern "C" __declspec(dllexport) void* vtkScalarBarActor_GetLabelTextProperty(void* p) {
    auto* object = p ? static_cast<vtkScalarBarActor*>(p)->GetLabelTextProperty() : nullptr;
    // The caller owns one reference.
    if (object) object->Register(nullptr);
    return object;
}

// VTK 9.6 uses the format while drawing and crashes when it does not fit a double.
extern "C" __declspec(dllexport) void vtkScalarBarActor_SetLabelFormat(void* p, const char* text) {
    if (!p || !text) return;
    auto* bar = static_cast<vtkScalarBarActor*>(p);
    try {
        const std::string format = vtk::to_std_format(text);
        char label[64];
        vtk::format_to_n(label, sizeof(label), fmt::runtime(format), 1.0);
    } catch (const std::exception& e) {
        vtkErrorWithObjectMacro(bar, "The label format " << text << " cannot show a number: " << e.what());
        return;
    }
    bar->SetLabelFormat(text);
}

// VTK returns a vtkScalarsToColors. The result is null without a table and for
// a class other than vtkLookupTable.
extern "C" __declspec(dllexport) void* vtkScalarBarActor_GetLookupTable(void* p) {
    auto* table = p ? vtkLookupTable::SafeDownCast(static_cast<vtkScalarBarActor*>(p)->GetLookupTable()) : nullptr;
    // The caller owns one reference.
    if (table) table->Register(nullptr);
    return table;
}
