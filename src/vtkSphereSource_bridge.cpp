#include <vtkExecutive.h>
#include <vtkObjectFactory.h>
#include <vtkPolyData.h>
#include <vtkSphereSource.h>

#include <cmath>
#include <limits>
#include <new>

#ifdef _WIN32
#define FV_API __declspec(dllexport)
#else
#define FV_API
#endif

namespace {
class Checked final : public vtkSphereSource {
public:
    static Checked* New();

protected:
    int RequestData(vtkInformation* request, vtkInformationVector** input, vtkInformationVector* output) override {
        for (double value : { this->Radius, this->Center[0], this->Center[1], this->Center[2], this->StartTheta,
                 this->EndTheta, this->StartPhi, this->EndPhi })
            if (!std::isfinite(value)) {
                vtkErrorMacro("The sizes and angles of the sphere must be finite.");
                return 0;
            }
        // VTK counts in int. A point needs up to 24 bytes and two triangles of 32 bytes.
        const double points = static_cast<double>(this->ThetaResolution) * this->PhiResolution;
        if (points < std::numeric_limits<int>::max() / 4) {
            // Not a new expression, because the compiler may remove an unused one.
            void* memory = ::operator new(static_cast<std::size_t>(points) * 100, std::nothrow);
            if (memory) {
                ::operator delete(memory);
                return this->vtkSphereSource::RequestData(request, input, output);
            }
        }
        vtkErrorMacro("The resolution of the sphere is too large.");
        return 0;
    }
};
vtkStandardNewMacro(Checked);

vtkSphereSource* self(void* p) { return static_cast<vtkSphereSource*>(p); }
}

extern "C" {
FV_API void* vtkSphereSource_New() {
    return Checked::New();
}
// Returns 1 if the output is complete. VTK takes the output of a failed update as
// up to date, so the next update would succeed without data. Modified prevents that.
FV_API int vtkSphereSource_Update(void* p) {
    if (!p) return 0;
    if (self(p)->GetExecutive()->Update()) return 1;
    self(p)->Modified();
    return 0;
}
FV_API void* vtkSphereSource_GetOutput(void* p) {
    auto* data = p ? self(p)->GetOutput() : nullptr;
    if (data) data->Register(nullptr);
    return data;
}
FV_API void vtkSphereSource_SetRadius(void* p, double value) {
    if (p) self(p)->SetRadius(value);
}
FV_API double vtkSphereSource_GetRadius(void* p) {
    return p ? self(p)->GetRadius() : 0;
}
FV_API void vtkSphereSource_SetThetaResolution(void* p, int value) {
    if (p) self(p)->SetThetaResolution(value);
}
FV_API int vtkSphereSource_GetThetaResolution(void* p) {
    return p ? self(p)->GetThetaResolution() : 0;
}
FV_API void vtkSphereSource_SetPhiResolution(void* p, int value) {
    if (p) self(p)->SetPhiResolution(value);
}
FV_API int vtkSphereSource_GetPhiResolution(void* p) {
    return p ? self(p)->GetPhiResolution() : 0;
}
FV_API void vtkSphereSource_SetStartTheta(void* p, double value) {
    if (p) self(p)->SetStartTheta(value);
}
FV_API double vtkSphereSource_GetStartTheta(void* p) {
    return p ? self(p)->GetStartTheta() : 0;
}
FV_API void vtkSphereSource_SetEndTheta(void* p, double value) {
    if (p) self(p)->SetEndTheta(value);
}
FV_API double vtkSphereSource_GetEndTheta(void* p) {
    return p ? self(p)->GetEndTheta() : 0;
}
FV_API void vtkSphereSource_SetStartPhi(void* p, double value) {
    if (p) self(p)->SetStartPhi(value);
}
FV_API double vtkSphereSource_GetStartPhi(void* p) {
    return p ? self(p)->GetStartPhi() : 0;
}
FV_API void vtkSphereSource_SetEndPhi(void* p, double value) {
    if (p) self(p)->SetEndPhi(value);
}
FV_API double vtkSphereSource_GetEndPhi(void* p) {
    return p ? self(p)->GetEndPhi() : 0;
}
FV_API void vtkSphereSource_SetLatLongTessellation(void* p, int value) {
    if (p) self(p)->SetLatLongTessellation(value != 0);
}
FV_API int vtkSphereSource_GetLatLongTessellation(void* p) {
    return p && self(p)->GetLatLongTessellation() ? 1 : 0;
}
FV_API void vtkSphereSource_SetGenerateNormals(void* p, int value) {
    if (p) self(p)->SetGenerateNormals(value != 0);
}
FV_API int vtkSphereSource_GetGenerateNormals(void* p) {
    return p && self(p)->GetGenerateNormals() ? 1 : 0;
}
FV_API void vtkSphereSource_SetOutputPointsPrecision(void* p, int value) {
    if (p) self(p)->SetOutputPointsPrecision(value);
}
FV_API int vtkSphereSource_GetOutputPointsPrecision(void* p) {
    return p ? self(p)->GetOutputPointsPrecision() : 0;
}
FV_API void vtkSphereSource_SetCenter(void* p, const double* value) {
    if (p && value) self(p)->SetCenter(value[0], value[1], value[2]);
}
FV_API void vtkSphereSource_GetCenter(void* p, double* value) {
    if (p && value) self(p)->GetCenter(value);
}
}
