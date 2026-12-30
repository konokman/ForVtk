#include <vtkDataArray.h>
#include <vtkDataObject.h>
#include <vtkExecutive.h>
#include <vtkInformation.h>
#include <vtkInformationVector.h>
#include <vtkObjectFactory.h>
#include <vtkPointSet.h>
#include <vtkPolyData.h>
#include <vtkUnstructuredGrid.h>
#include <vtkWarpVector.h>

#include <cmath>

#ifdef _WIN32
#define FV_API __declspec(dllexport)
#else
#define FV_API
#endif

namespace {
// VTK 9.6 reads outside an array that does not fit the points.
class Checked final : public vtkWarpVector {
public:
    static Checked* New();

protected:
    int RequestData(vtkInformation* request, vtkInformationVector** input, vtkInformationVector* output) override {
        auto* data = vtkPointSet::GetData(input[0]);
        auto* result = vtkPointSet::GetData(output);
        if (!data || !result) return 0;
        const char* problem = nullptr;
        if (data->GetNumberOfPoints() > 0) {
            int association = vtkDataObject::FIELD_ASSOCIATION_POINTS;
            auto* vectors = this->GetInputArrayToProcess(0, input, association);
            if (!vectors) {
                // VTK keeps the points as they are, without a message.
                this->vtkWarpVector::RequestData(request, input, output);
                vtkErrorMacro("There are no point vectors with this name. The points are not moved.");
                return 0;
            }
            if (association != vtkDataObject::FIELD_ASSOCIATION_POINTS)
                problem = "The vectors must be a point array.";
            else if (vectors->GetNumberOfComponents() != 3)
                problem = "The vectors must have 3 components.";
            else if (vectors->GetNumberOfTuples() < data->GetNumberOfPoints())
                problem = "There are fewer vectors than points.";
            else if (!std::isfinite(this->ScaleFactor))
                problem = "ScaleFactor must be finite.";
        }
        if (!problem) return this->vtkWarpVector::RequestData(request, input, output);
        vtkErrorMacro(<< problem);
        result->Initialize();
        return 0;
    }
};
vtkStandardNewMacro(Checked);
}

extern "C" {
FV_API void* vtkWarpVector_New() {
    return Checked::New();
}

FV_API void vtkWarpVector_SetInputData(void* filter, void* data) {
    auto* object = static_cast<vtkObjectBase*>(data);
    vtkPointSet* input = vtkUnstructuredGrid::SafeDownCast(object);
    if (!input) input = vtkPolyData::SafeDownCast(object);
    if (filter && input)
        static_cast<vtkWarpVector*>(filter)->SetInputData(input);
}

// Returns 1 if the output is complete. VTK takes the output of a failed update as
// up to date, so the next update would succeed without data. Modified prevents that.
FV_API int vtkWarpVector_Update(void* filter) {
    if (!filter) return 0;
    auto* self = static_cast<vtkWarpVector*>(filter);
    if (self->GetExecutive()->Update()) return 1;
    self->Modified();
    return 0;
}

FV_API void* vtkWarpVector_GetOutput(void* filter) {
    if (!filter) return nullptr;
    auto* output = vtkUnstructuredGrid::SafeDownCast(static_cast<vtkWarpVector*>(filter)->GetOutputDataObject(0));
    if (output) output->Register(nullptr);
    return output;
}

FV_API void* vtkWarpVector_GetOutput_PolyData(void* filter) {
    if (!filter) return nullptr;
    auto* output = vtkPolyData::SafeDownCast(static_cast<vtkWarpVector*>(filter)->GetOutputDataObject(0));
    if (output) output->Register(nullptr);
    return output;
}

FV_API void vtkWarpVector_SetInputArrayToProcess(void* filter, int index, int port, int connection,
                                                 int association, const char* name) {
    if (filter && name)
        static_cast<vtkWarpVector*>(filter)->SetInputArrayToProcess(index, port, connection, association, name);
}

FV_API void vtkWarpVector_SetScaleFactor(void* filter, double scale) {
    if (filter) static_cast<vtkWarpVector*>(filter)->SetScaleFactor(scale);
}

FV_API double vtkWarpVector_GetScaleFactor(void* filter) {
    return filter ? static_cast<vtkWarpVector*>(filter)->GetScaleFactor() : 0;
}
}
