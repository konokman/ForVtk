#include "ForVtkFilterInput.hpp"

#include <vtkInformation.h>
#include <vtkInformationVector.h>
#include <vtkObjectFactory.h>
#include <vtkThreshold.h>

#include <cstring>
#include <new>
#define API __declspec(dllexport)

namespace {
// Refuses input that VTK would read outside its arrays, and a missing array, for
// which VTK gives an empty output without a message.
class Checked final : public vtkThreshold {
public:
    static Checked* New();

protected:
    int RequestData(vtkInformation* request, vtkInformationVector** input, vtkInformationVector* output) override {
        auto* data = vtkDataSet::GetData(input[0]);
        auto* result = vtkUnstructuredGrid::GetData(output);
        if (!data || !result) return 0;
        std::string problem = forvtk::ShapeProblem(data);
        if (problem.empty()) problem = forvtk::ArrayProblem(data->GetPointData(), data->GetNumberOfPoints());
        if (problem.empty()) problem = forvtk::ArrayProblem(data->GetCellData(), data->GetNumberOfCells());
        if (problem.empty() && data->GetNumberOfCells() > 0 && !this->GetInputArrayToProcess(0, input))
            problem = "There is no such numeric array.";
        int ok = 0;
        if (problem.empty()) {
            try {
                ok = this->vtkThreshold::RequestData(request, input, output);
            } catch (const std::bad_alloc&) {
                problem = "Not enough memory.";
            }
        }
        if (!problem.empty()) vtkErrorMacro(<< problem);
        if (!ok) result->Initialize();
        return ok;
    }
};
vtkStandardNewMacro(Checked);
}

extern "C" {
API void* vtkThreshold_New() { return Checked::New(); }
API void vtkThreshold_SetInputData(void* p, void* d) {
    auto* input = vtkDataSet::SafeDownCast(static_cast<vtkObjectBase*>(d));
    if (p && input) static_cast<vtkThreshold*>(p)->SetInputData(input);
}
API void vtkThreshold_SetInputArrayToProcess(void* p, int i, int port, int connection, int association, const char* name) {
    if (p && name && *name && i >= 0 && port >= 0 && connection >= 0)
        static_cast<vtkThreshold*>(p)->SetInputArrayToProcess(i, port, connection, association, name);
}
API int vtkThreshold_Update(void* p) { return p ? forvtk::Update(static_cast<vtkThreshold*>(p)) : 0; }
API void* vtkThreshold_GetOutput(void* p) {
    if (!p) return nullptr;
    auto* out = static_cast<vtkThreshold*>(p)->GetOutput();
    if (out) out->Register(nullptr);
    return out;
}
API void vtkThreshold_SetLowerThreshold(void* p, double v) {
    if (p) static_cast<vtkThreshold*>(p)->SetLowerThreshold(v);
}
API double vtkThreshold_GetLowerThreshold(void* p) {
    return p ? static_cast<vtkThreshold*>(p)->GetLowerThreshold() : 0;
}
API void vtkThreshold_SetUpperThreshold(void* p, double v) {
    if (p) static_cast<vtkThreshold*>(p)->SetUpperThreshold(v);
}
API double vtkThreshold_GetUpperThreshold(void* p) {
    return p ? static_cast<vtkThreshold*>(p)->GetUpperThreshold() : 0;
}
API void vtkThreshold_SetThresholdFunction(void* p, int v) {
    if (p && v >= 0 && v <= 2) static_cast<vtkThreshold*>(p)->SetThresholdFunction(v);
}
API int vtkThreshold_GetThresholdFunction(void* p) {
    return p ? static_cast<vtkThreshold*>(p)->GetThresholdFunction() : 0;
}
API void vtkThreshold_SetComponentMode(void* p, int v) {
    if (p) static_cast<vtkThreshold*>(p)->SetComponentMode(v);
}
API int vtkThreshold_GetComponentMode(void* p) {
    return p ? static_cast<int>(static_cast<vtkThreshold*>(p)->GetComponentMode()) : 0;
}
API void vtkThreshold_SetSelectedComponent(void* p, int v) {
    if (p) static_cast<vtkThreshold*>(p)->SetSelectedComponent(v);
}
API int vtkThreshold_GetSelectedComponent(void* p) {
    return p ? static_cast<int>(static_cast<vtkThreshold*>(p)->GetSelectedComponent()) : 0;
}
API void vtkThreshold_SetOutputPointsPrecision(void* p, int v) {
    if (p) static_cast<vtkThreshold*>(p)->SetOutputPointsPrecision(v);
}
API int vtkThreshold_GetOutputPointsPrecision(void* p) {
    return p ? static_cast<int>(static_cast<vtkThreshold*>(p)->GetOutputPointsPrecision()) : 0;
}
API void vtkThreshold_SetAllScalars(void* p, int v) {
    if (p) static_cast<vtkThreshold*>(p)->SetAllScalars(v != 0);
}
API int vtkThreshold_GetAllScalars(void* p) {
    return p ? static_cast<int>(static_cast<vtkThreshold*>(p)->GetAllScalars()) : 0;
}
API void vtkThreshold_AllScalarsOn(void* p) {
    if (p) static_cast<vtkThreshold*>(p)->AllScalarsOn();
}
API void vtkThreshold_AllScalarsOff(void* p) {
    if (p) static_cast<vtkThreshold*>(p)->AllScalarsOff();
}
API void vtkThreshold_SetInvert(void* p, int v) {
    if (p) static_cast<vtkThreshold*>(p)->SetInvert(v != 0);
}
API int vtkThreshold_GetInvert(void* p) {
    return p ? static_cast<int>(static_cast<vtkThreshold*>(p)->GetInvert()) : 0;
}
API void vtkThreshold_InvertOn(void* p) {
    if (p) static_cast<vtkThreshold*>(p)->InvertOn();
}
API void vtkThreshold_InvertOff(void* p) {
    if (p) static_cast<vtkThreshold*>(p)->InvertOff();
}
API void vtkThreshold_SetUseContinuousCellRange(void* p, int v) {
    if (p) static_cast<vtkThreshold*>(p)->SetUseContinuousCellRange(v != 0);
}
API int vtkThreshold_GetUseContinuousCellRange(void* p) {
    return p ? static_cast<int>(static_cast<vtkThreshold*>(p)->GetUseContinuousCellRange()) : 0;
}
API void vtkThreshold_UseContinuousCellRangeOn(void* p) {
    if (p) static_cast<vtkThreshold*>(p)->UseContinuousCellRangeOn();
}
API void vtkThreshold_UseContinuousCellRangeOff(void* p) {
    if (p) static_cast<vtkThreshold*>(p)->UseContinuousCellRangeOff();
}
API void vtkThreshold_SetComponentModeToUseSelected(void* p) {
    if (p) static_cast<vtkThreshold*>(p)->SetComponentModeToUseSelected();
}
API void vtkThreshold_SetComponentModeToUseAll(void* p) {
    if (p) static_cast<vtkThreshold*>(p)->SetComponentModeToUseAll();
}
API void vtkThreshold_SetComponentModeToUseAny(void* p) {
    if (p) static_cast<vtkThreshold*>(p)->SetComponentModeToUseAny();
}
API int vtkThreshold_GetComponentModeAsString(void* p, char* buf, int capacity) {
    if (!p || !buf || capacity <= 0) return -1;
    const char* value = static_cast<vtkThreshold*>(p)->GetComponentModeAsString();
    if (!value) return -1;
    const auto n = std::strlen(value);
    if (n >= static_cast<unsigned>(capacity)) return -1;
    std::memcpy(buf, value, n + 1);
    return static_cast<int>(n);
}
}
#undef API
