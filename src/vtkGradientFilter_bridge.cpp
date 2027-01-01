#include "ForVtkFilterInput.hpp"

#include <vtkGradientFilter.h>
#include <vtkImageData.h>
#include <vtkInformation.h>
#include <vtkInformationVector.h>
#include <vtkObjectFactory.h>

#include <cstring>
#include <new>

#ifdef _WIN32
#define FV_API __declspec(dllexport)
#else
#define FV_API
#endif

namespace {
// Refuses input that VTK would read outside its arrays.
class Checked final : public vtkGradientFilter {
public:
    static Checked* New();

protected:
    int RequestData(vtkInformation* request, vtkInformationVector** input, vtkInformationVector* output) override {
        auto* data = vtkDataSet::GetData(input[0]);
        auto* result = vtkDataSet::GetData(output);
        if (!data || !result) return 0;
        std::string problem = forvtk::ShapeProblem(data);
        if (problem.empty()) {
            auto* array = this->GetInputArrayToProcess(0, input);
            for (vtkDataSetAttributes* fields : { static_cast<vtkDataSetAttributes*>(data->GetPointData()),
                     static_cast<vtkDataSetAttributes*>(data->GetCellData()) }) {
                bool found = false;
                for (int i = 0; array && i < fields->GetNumberOfArrays() && !found; ++i) found = fields->GetArray(i) == array;
                if (!found) continue;
                const vtkIdType count = fields == data->GetPointData() ? data->GetNumberOfPoints() : data->GetNumberOfCells();
                problem = forvtk::ArrayProblem(array, count);
                if (problem.empty()) problem = forvtk::ArrayProblem(fields->GetGhostArray(), count);
                break; // VTK also takes the point array if both kinds hold it
            }
        }
        int ok = 0;
        if (problem.empty()) {
            try {
                ok = this->vtkGradientFilter::RequestData(request, input, output);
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

template <class Data> void* output_as(void* filter) {
    auto* output = filter ? Data::SafeDownCast(static_cast<vtkGradientFilter*>(filter)->GetOutputDataObject(0)) : nullptr;
    if (output) output->Register(nullptr);
    return output;
}

// Copies at most capacity characters and returns the full length. No terminator is added.
int copy_name(const char* value, char* text, int capacity) {
    const int length = value ? static_cast<int>(std::strlen(value)) : 0;
    const int count = length < capacity ? length : capacity;
    if (text && count > 0) std::memcpy(text, value, count);
    return length;
}
}

extern "C" {
FV_API void* vtkGradientFilter_New() {
    return Checked::New();
}

FV_API void vtkGradientFilter_SetInputData(void* filter, void* data) {
    auto* input = vtkDataSet::SafeDownCast(static_cast<vtkObjectBase*>(data));
    if (filter && input)
        static_cast<vtkGradientFilter*>(filter)->SetInputData(input);
}

FV_API void vtkGradientFilter_SetComputeDivergence(void* filter, int enabled) {
    if (filter) static_cast<vtkGradientFilter*>(filter)->SetComputeDivergence(enabled != 0);
}

FV_API void vtkGradientFilter_SetComputeVorticity(void* filter, int enabled) {
    if (filter) static_cast<vtkGradientFilter*>(filter)->SetComputeVorticity(enabled != 0);
}
FV_API void vtkGradientFilter_SetComputeQCriterion(void* filter, int enabled) {
    if (filter) static_cast<vtkGradientFilter*>(filter)->SetComputeQCriterion(enabled != 0);
}

FV_API int vtkGradientFilter_Update(void* filter) {
    return filter ? forvtk::Update(static_cast<vtkGradientFilter*>(filter)) : 0;
}

FV_API void* vtkGradientFilter_GetOutput(void* filter) {
    return output_as<vtkUnstructuredGrid>(filter);
}

FV_API void* vtkGradientFilter_GetOutput_ImageData(void* filter) {
    return output_as<vtkImageData>(filter);
}

FV_API void* vtkGradientFilter_GetOutput_RectilinearGrid(void* filter) {
    return output_as<vtkRectilinearGrid>(filter);
}

FV_API void* vtkGradientFilter_GetOutput_StructuredGrid(void* filter) {
    return output_as<vtkStructuredGrid>(filter);
}

FV_API void vtkGradientFilter_SetInputScalars(void* filter, int association, const char* name) {
    if (filter && name) static_cast<vtkGradientFilter*>(filter)->SetInputScalars(association, name);
}

FV_API void vtkGradientFilter_SetResultArrayName(void* filter, const char* name) {
    if (filter && name) static_cast<vtkGradientFilter*>(filter)->SetResultArrayName(name);
}

FV_API void vtkGradientFilter_SetDivergenceArrayName(void* filter, const char* name) {
    if (filter && name) static_cast<vtkGradientFilter*>(filter)->SetDivergenceArrayName(name);
}

FV_API void vtkGradientFilter_SetVorticityArrayName(void* filter, const char* name) {
    if (filter && name) static_cast<vtkGradientFilter*>(filter)->SetVorticityArrayName(name);
}

FV_API void vtkGradientFilter_SetQCriterionArrayName(void* filter, const char* name) {
    if (filter && name) static_cast<vtkGradientFilter*>(filter)->SetQCriterionArrayName(name);
}

FV_API int vtkGradientFilter_GetResultArrayName(void* filter, char* text, int capacity) {
    return copy_name(filter ? static_cast<vtkGradientFilter*>(filter)->GetResultArrayName() : nullptr, text, capacity);
}

FV_API int vtkGradientFilter_GetDivergenceArrayName(void* filter, char* text, int capacity) {
    return copy_name(filter ? static_cast<vtkGradientFilter*>(filter)->GetDivergenceArrayName() : nullptr, text, capacity);
}

FV_API int vtkGradientFilter_GetVorticityArrayName(void* filter, char* text, int capacity) {
    return copy_name(filter ? static_cast<vtkGradientFilter*>(filter)->GetVorticityArrayName() : nullptr, text, capacity);
}

FV_API int vtkGradientFilter_GetQCriterionArrayName(void* filter, char* text, int capacity) {
    return copy_name(filter ? static_cast<vtkGradientFilter*>(filter)->GetQCriterionArrayName() : nullptr, text, capacity);
}

FV_API void vtkGradientFilter_SetComputeGradient(void* filter, int enabled) {
    if (filter) static_cast<vtkGradientFilter*>(filter)->SetComputeGradient(enabled != 0);
}

FV_API int vtkGradientFilter_GetComputeGradient(void* filter) {
    return filter ? static_cast<vtkGradientFilter*>(filter)->GetComputeGradient() : 0;
}
}
