#include "ForVtkFilterInput.hpp"

#include <vtkCellCenters.h>
#include <vtkInformation.h>
#include <vtkInformationVector.h>
#include <vtkObjectFactory.h>
#include <vtkPolyData.h>

#include <new>

#ifdef _WIN32
#define FV_API __declspec(dllexport)
#else
#define FV_API
#endif

namespace {
// Refuses cells and arrays that VTK would read outside the memory.
class Checked final : public vtkCellCenters {
public:
    static Checked* New();

protected:
    int RequestData(vtkInformation* request, vtkInformationVector** input, vtkInformationVector* output) override {
        auto* data = vtkDataSet::GetData(input[0]);
        auto* result = vtkPolyData::GetData(output);
        if (!data || !result) return 0;
        std::string problem = forvtk::ShapeProblem(data);
        if (problem.empty()) problem = forvtk::ArrayProblem(data->GetCellData(), data->GetNumberOfCells());
        auto* grid = vtkUnstructuredGrid::SafeDownCast(data);
        vtkIdType largest;
        if (problem.empty() && grid) problem = forvtk::CellProblem(grid, largest);
        int ok = 0;
        if (problem.empty()) {
            try {
                ok = this->vtkCellCenters::RequestData(request, input, output);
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

vtkCellCenters* self(void* p) { return static_cast<vtkCellCenters*>(p); }
}

extern "C" {
FV_API void* vtkCellCenters_New() {
    return Checked::New();
}
FV_API void vtkCellCenters_SetInputData(void* p, void* data) {
    auto* input = vtkDataSet::SafeDownCast(static_cast<vtkObjectBase*>(data));
    if (p && input) self(p)->SetInputData(input);
}
FV_API int vtkCellCenters_Update(void* p) {
    return p ? forvtk::Update(self(p)) : 0;
}
FV_API void* vtkCellCenters_GetOutput(void* p) {
    auto* data = p ? self(p)->GetOutput() : nullptr;
    if (data) data->Register(nullptr);
    return data;
}
FV_API void vtkCellCenters_SetVertexCells(void* p, int value) {
    if (p) self(p)->SetVertexCells(value != 0);
}
FV_API int vtkCellCenters_GetVertexCells(void* p) {
    return p && self(p)->GetVertexCells() ? 1 : 0;
}
FV_API void vtkCellCenters_SetCopyArrays(void* p, int value) {
    if (p) self(p)->SetCopyArrays(value != 0);
}
FV_API int vtkCellCenters_GetCopyArrays(void* p) {
    return p && self(p)->GetCopyArrays() ? 1 : 0;
}
FV_API void vtkCellCenters_SetConvertGhostCellsToGhostPoints(void* p, int value) {
    if (p) self(p)->SetConvertGhostCellsToGhostPoints(value != 0);
}
FV_API int vtkCellCenters_GetConvertGhostCellsToGhostPoints(void* p) {
    return p && self(p)->GetConvertGhostCellsToGhostPoints() ? 1 : 0;
}
}
