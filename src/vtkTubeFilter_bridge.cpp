#include <vtkDataArray.h>
#include <vtkInformation.h>
#include <vtkInformationVector.h>
#include <vtkPointData.h>
#include <vtkPolyData.h>
#include <vtkTubeFilter.h>

#include <cmath>

#ifdef _WIN32
#define FV_API __declspec(dllexport)
#else
#define FV_API
#endif

namespace {
// The VTK filter with checks for the inputs that make VTK 9.6 read outside an
// array. The class name seen by VTK stays vtkTubeFilter.
class CheckedTubeFilter : public vtkTubeFilter {
public:
    static CheckedTubeFilter* New() {
        auto* filter = new CheckedTubeFilter;
        filter->InitializeObjectBase();
        return filter;
    }

protected:
    int RequestData(vtkInformation* request, vtkInformationVector** input, vtkInformationVector* output) override {
        vtkPolyData* data = vtkPolyData::GetData(input[0]);
        if (!data) return 1;
        if (!std::isfinite(this->Radius) || !std::isfinite(this->RadiusFactor)) {
            vtkErrorMacro("Radius and RadiusFactor must be finite.");
            return 0;
        }
        // VTK reads one scalar per point, also from a cell array.
        vtkDataArray* scalars = this->GetInputArrayToProcess(0, data);
        if (this->VaryRadius != VTK_VARY_RADIUS_OFF && scalars && data->GetNumberOfPoints() > 0 &&
            (scalars->GetNumberOfTuples() != data->GetNumberOfPoints() || !this->IsPointArray(data, scalars))) {
            vtkErrorMacro("A point array with one tuple per point is required to vary the radius.");
            return 0;
        }
        vtkDataArray* normals = data->GetPointData()->GetNormals();
        if (normals && !this->UseDefaultNormal && normals->GetNumberOfTuples() != data->GetNumberOfPoints()) {
            vtkErrorMacro("The point normals must have one tuple per point.");
            return 0;
        }
        return this->vtkTubeFilter::RequestData(request, input, output);
    }

private:
    static bool IsPointArray(vtkPolyData* data, vtkDataArray* array) {
        for (int i = 0; i < data->GetPointData()->GetNumberOfArrays(); ++i)
            if (data->GetPointData()->GetArray(i) == array) return true;
        return false;
    }
};
}

extern "C" {
FV_API void* vtkTubeFilter_New() {
    return static_cast<vtkTubeFilter*>(CheckedTubeFilter::New());
}

FV_API void vtkTubeFilter_SetInputData(void* filter, void* data) {
    auto* input = vtkPolyData::SafeDownCast(static_cast<vtkObjectBase*>(data));
    if (filter && input) static_cast<vtkTubeFilter*>(filter)->SetInputData(input);
}

FV_API void vtkTubeFilter_SetInputArrayToProcess(void* filter, int index, int port, int connection, int association,
                                                  const char* name) {
    if (filter && name)
        static_cast<vtkTubeFilter*>(filter)->SetInputArrayToProcess(index, port, connection, association, name);
}

FV_API void vtkTubeFilter_Update(void* filter) {
    if (filter) static_cast<vtkTubeFilter*>(filter)->Update();
}

FV_API void* vtkTubeFilter_GetOutput(void* filter) {
    if (!filter) return nullptr;
    auto* output = vtkPolyData::SafeDownCast(static_cast<vtkTubeFilter*>(filter)->GetOutputDataObject(0));
    if (output) output->Register(nullptr);
    return output;
}
}

extern "C" FV_API void vtkTubeFilter_SetRadius(void* p, double value) {
    if (p) static_cast<vtkTubeFilter*>(p)->SetRadius(value);
}

extern "C" FV_API double vtkTubeFilter_GetRadius(void* p) {
    return p ? static_cast<vtkTubeFilter*>(p)->GetRadius() : 0;
}

extern "C" FV_API void vtkTubeFilter_SetNumberOfSides(void* p, int value) {
    if (p) static_cast<vtkTubeFilter*>(p)->SetNumberOfSides(value);
}

extern "C" FV_API int vtkTubeFilter_GetNumberOfSides(void* p) {
    return p ? static_cast<vtkTubeFilter*>(p)->GetNumberOfSides() : 0;
}

extern "C" FV_API void vtkTubeFilter_SetRadiusFactor(void* p, double value) {
    if (p) static_cast<vtkTubeFilter*>(p)->SetRadiusFactor(value);
}

extern "C" FV_API double vtkTubeFilter_GetRadiusFactor(void* p) {
    return p ? static_cast<vtkTubeFilter*>(p)->GetRadiusFactor() : 0;
}

extern "C" FV_API void vtkTubeFilter_SetVaryRadiusToVaryRadiusOff(void* p) {
    if (p) static_cast<vtkTubeFilter*>(p)->SetVaryRadiusToVaryRadiusOff();
}

extern "C" FV_API void vtkTubeFilter_SetVaryRadiusToVaryRadiusByScalar(void* p) {
    if (p) static_cast<vtkTubeFilter*>(p)->SetVaryRadiusToVaryRadiusByScalar();
}

extern "C" FV_API void vtkTubeFilter_SetVaryRadiusToVaryRadiusByAbsoluteScalar(void* p) {
    if (p) static_cast<vtkTubeFilter*>(p)->SetVaryRadiusToVaryRadiusByAbsoluteScalar();
}

extern "C" FV_API int vtkTubeFilter_GetVaryRadius(void* p) {
    return p ? static_cast<vtkTubeFilter*>(p)->GetVaryRadius() : 0;
}

extern "C" FV_API void vtkTubeFilter_CappingOn(void* p) {
    if (p) static_cast<vtkTubeFilter*>(p)->CappingOn();
}

extern "C" FV_API void vtkTubeFilter_CappingOff(void* p) {
    if (p) static_cast<vtkTubeFilter*>(p)->CappingOff();
}

extern "C" FV_API int vtkTubeFilter_GetCapping(void* p) {
    return p && static_cast<vtkTubeFilter*>(p)->GetCapping() ? 1 : 0;
}
