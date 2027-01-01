#include "ForVtkStreamInput.hpp"

#ifdef _WIN32
#define FV_API __declspec(dllexport)
#else
#define FV_API
#endif

extern "C" {
FV_API void* vtkStreamTracer_New() {
    return static_cast<vtkStreamTracer*>(forvtk::CheckedTracer<vtkStreamTracer>::New());
}

FV_API void vtkStreamTracer_SetInputData(void* filter, void* data) {
    auto* input = vtkDataSet::SafeDownCast(static_cast<vtkObjectBase*>(data));
    if (filter && input)
        static_cast<vtkStreamTracer*>(filter)->SetInputData(input);
}

FV_API void vtkStreamTracer_SetSourceData(void* filter, void* data) {
    auto* source = vtkPolyData::SafeDownCast(static_cast<vtkObjectBase*>(data));
    if (filter && source)
        static_cast<vtkStreamTracer*>(filter)->SetSourceData(source);
}

FV_API int vtkStreamTracer_Update(void* filter) {
    return filter ? forvtk::Update(static_cast<vtkStreamTracer*>(filter)) : 0;
}

FV_API void* vtkStreamTracer_GetOutput(void* filter) {
    if (!filter) return nullptr;
    auto* output = vtkPolyData::SafeDownCast(static_cast<vtkStreamTracer*>(filter)->GetOutputDataObject(0));
    if (output) output->Register(nullptr);
    return output;
}

FV_API void vtkStreamTracer_SetInputArrayToProcess(void* filter, int index, int port, int connection,
                                                 int association, const char* name) {
    if (filter && name)
        static_cast<vtkStreamTracer*>(filter)->SetInputArrayToProcess(index, port, connection, association, name);
}

FV_API void vtkStreamTracer_SetMaximumPropagation(void* filter, double scale) {
    if (filter) static_cast<vtkStreamTracer*>(filter)->SetMaximumPropagation(scale);
}

FV_API void vtkStreamTracer_SetStartPosition(void* p, const double* xyz) {
    if (p && xyz) static_cast<vtkStreamTracer*>(p)->SetStartPosition(xyz[0], xyz[1], xyz[2]);
}

FV_API void vtkStreamTracer_SetInitialIntegrationStep(void* p, double step) {
    if (p) static_cast<vtkStreamTracer*>(p)->SetInitialIntegrationStep(step);
}

FV_API void vtkStreamTracer_SetIntegrationDirectionToForward(void* p) {
    if (p) static_cast<vtkStreamTracer*>(p)->SetIntegrationDirectionToForward();
}

FV_API void vtkStreamTracer_SetIntegrationDirectionToBackward(void* p) {
    if (p) static_cast<vtkStreamTracer*>(p)->SetIntegrationDirectionToBackward();
}

FV_API void vtkStreamTracer_SetIntegrationDirectionToBoth(void* p) {
    if (p) static_cast<vtkStreamTracer*>(p)->SetIntegrationDirectionToBoth();
}

FV_API void vtkStreamTracer_SetIntegratorTypeToRungeKutta4(void* p) {
    if (p) static_cast<vtkStreamTracer*>(p)->SetIntegratorTypeToRungeKutta4();
}

FV_API void vtkStreamTracer_SetMaximumNumberOfSteps(void* p, long long steps) {
    if (p) static_cast<vtkStreamTracer*>(p)->SetMaximumNumberOfSteps(static_cast<vtkIdType>(steps));
}

FV_API long long vtkStreamTracer_GetMaximumNumberOfSteps(void* p) {
    return p ? static_cast<vtkStreamTracer*>(p)->GetMaximumNumberOfSteps() : 0;
}

FV_API void vtkStreamTracer_SetTerminalSpeed(void* p, double speed) {
    if (p) static_cast<vtkStreamTracer*>(p)->SetTerminalSpeed(speed);
}

FV_API double vtkStreamTracer_GetTerminalSpeed(void* p) {
    return p ? static_cast<vtkStreamTracer*>(p)->GetTerminalSpeed() : 0;
}

FV_API void vtkStreamTracer_SetIntegratorTypeToRungeKutta2(void* p) {
    if (p) static_cast<vtkStreamTracer*>(p)->SetIntegratorTypeToRungeKutta2();
}

FV_API void vtkStreamTracer_SetIntegratorTypeToRungeKutta45(void* p) {
    if (p) static_cast<vtkStreamTracer*>(p)->SetIntegratorTypeToRungeKutta45();
}

FV_API int vtkStreamTracer_GetIntegratorType(void* p) {
    return p ? static_cast<vtkStreamTracer*>(p)->GetIntegratorType() : 0;
}

FV_API void vtkStreamTracer_SetMaximumError(void* p, double error) {
    if (p) static_cast<vtkStreamTracer*>(p)->SetMaximumError(error);
}

FV_API double vtkStreamTracer_GetMaximumError(void* p) {
    return p ? static_cast<vtkStreamTracer*>(p)->GetMaximumError() : 0;
}

FV_API void vtkStreamTracer_SetMinimumIntegrationStep(void* p, double step) {
    if (p) static_cast<vtkStreamTracer*>(p)->SetMinimumIntegrationStep(step);
}

FV_API double vtkStreamTracer_GetMinimumIntegrationStep(void* p) {
    return p ? static_cast<vtkStreamTracer*>(p)->GetMinimumIntegrationStep() : 0;
}

FV_API void vtkStreamTracer_SetMaximumIntegrationStep(void* p, double step) {
    if (p) static_cast<vtkStreamTracer*>(p)->SetMaximumIntegrationStep(step);
}

FV_API double vtkStreamTracer_GetMaximumIntegrationStep(void* p) {
    return p ? static_cast<vtkStreamTracer*>(p)->GetMaximumIntegrationStep() : 0;
}
}

extern "C" __declspec(dllexport) double vtkStreamTracer_GetInitialIntegrationStep(void* p) {
    return p ? static_cast<vtkStreamTracer*>(p)->GetInitialIntegrationStep() : 0;
}

extern "C" __declspec(dllexport) double vtkStreamTracer_GetMaximumPropagation(void* p) {
    return p ? static_cast<vtkStreamTracer*>(p)->GetMaximumPropagation() : 0;
}

extern "C" __declspec(dllexport) int vtkStreamTracer_GetIntegrationDirection(void* p) {
    return p ? static_cast<vtkStreamTracer*>(p)->GetIntegrationDirection() : 0;
}

extern "C" __declspec(dllexport) void vtkStreamTracer_SetIntegrationStepUnit(void* p, int value) {
    if (p) static_cast<vtkStreamTracer*>(p)->SetIntegrationStepUnit(value);
}

extern "C" __declspec(dllexport) int vtkStreamTracer_GetIntegrationStepUnit(void* p) {
    return p ? static_cast<vtkStreamTracer*>(p)->GetIntegrationStepUnit() : 0;
}

extern "C" __declspec(dllexport) void vtkStreamTracer_SetComputeVorticity(void* p, int value) {
    if (p) static_cast<vtkStreamTracer*>(p)->SetComputeVorticity(value != 0);
}

extern "C" __declspec(dllexport) int vtkStreamTracer_GetComputeVorticity(void* p) {
    return p && static_cast<vtkStreamTracer*>(p)->GetComputeVorticity() ? 1 : 0;
}
