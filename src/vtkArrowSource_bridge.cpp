#include <vtkArrowSource.h>
#include <vtkExecutive.h>
#include <vtkObjectFactory.h>
#include <vtkPolyData.h>

#include <cmath>

#ifdef _WIN32
#define FV_API __declspec(dllexport)
#else
#define FV_API
#endif

namespace {
class Checked final : public vtkArrowSource {
public:
    static Checked* New();

protected:
    // The limits of VTK let NaN pass.
    int RequestData(vtkInformation* request, vtkInformationVector** input, vtkInformationVector* output) override {
        if (std::isfinite(this->TipLength) && std::isfinite(this->TipRadius) && std::isfinite(this->ShaftRadius))
            return this->vtkArrowSource::RequestData(request, input, output);
        vtkErrorMacro("The sizes of the arrow must be finite.");
        return 0;
    }
};
vtkStandardNewMacro(Checked);

vtkArrowSource* self(void* p) { return static_cast<vtkArrowSource*>(p); }
}

extern "C" {
FV_API void* vtkArrowSource_New() {
    return Checked::New();
}
// Returns 1 if the output is complete. VTK takes the output of a failed update as
// up to date, so the next update would succeed without data. Modified prevents that.
FV_API int vtkArrowSource_Update(void* p) {
    if (!p) return 0;
    if (self(p)->GetExecutive()->Update()) return 1;
    self(p)->Modified();
    return 0;
}
FV_API void* vtkArrowSource_GetOutput(void* p) {
    auto* data = p ? self(p)->GetOutput() : nullptr;
    if (data) data->Register(nullptr);
    return data;
}
FV_API void vtkArrowSource_SetTipLength(void* p, double value) {
    if (p) self(p)->SetTipLength(value);
}
FV_API double vtkArrowSource_GetTipLength(void* p) {
    return p ? self(p)->GetTipLength() : 0;
}
FV_API void vtkArrowSource_SetTipRadius(void* p, double value) {
    if (p) self(p)->SetTipRadius(value);
}
FV_API double vtkArrowSource_GetTipRadius(void* p) {
    return p ? self(p)->GetTipRadius() : 0;
}
FV_API void vtkArrowSource_SetTipResolution(void* p, int value) {
    if (p) self(p)->SetTipResolution(value);
}
FV_API int vtkArrowSource_GetTipResolution(void* p) {
    return p ? self(p)->GetTipResolution() : 0;
}
FV_API void vtkArrowSource_SetShaftRadius(void* p, double value) {
    if (p) self(p)->SetShaftRadius(value);
}
FV_API double vtkArrowSource_GetShaftRadius(void* p) {
    return p ? self(p)->GetShaftRadius() : 0;
}
FV_API void vtkArrowSource_SetShaftResolution(void* p, int value) {
    if (p) self(p)->SetShaftResolution(value);
}
FV_API int vtkArrowSource_GetShaftResolution(void* p) {
    return p ? self(p)->GetShaftResolution() : 0;
}
FV_API void vtkArrowSource_SetInvert(void* p, int value) {
    if (p) self(p)->SetInvert(value != 0);
}
FV_API int vtkArrowSource_GetInvert(void* p) {
    return p && self(p)->GetInvert() ? 1 : 0;
}
FV_API void vtkArrowSource_SetArrowOriginToDefault(void* p) {
    if (p) self(p)->SetArrowOriginToDefault();
}
FV_API void vtkArrowSource_SetArrowOriginToCenter(void* p) {
    if (p) self(p)->SetArrowOriginToCenter();
}
FV_API int vtkArrowSource_GetArrowOrigin(void* p) {
    return p ? static_cast<int>(self(p)->GetArrowOrigin()) : 0;
}
}
