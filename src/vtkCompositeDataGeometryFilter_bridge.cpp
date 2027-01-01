#include "ForVtkFilterInput.hpp"

#include <vtkCompositeDataGeometryFilter.h>
#include <vtkCompositeDataIterator.h>
#include <vtkCompositeDataSet.h>
#include <vtkInformation.h>
#include <vtkInformationVector.h>
#include <vtkObjectFactory.h>
#include <vtkPointData.h>
#include <vtkPolyData.h>
#include <vtkSmartPointer.h>

#include <new>

#ifdef _WIN32
#define FV_API __declspec(dllexport)
#else
#define FV_API
#endif

namespace {
// Refuses blocks with cells or arrays that VTK would read outside the memory.
class Checked final : public vtkCompositeDataGeometryFilter {
public:
    static Checked* New();

protected:
    int RequestCompositeData(vtkInformation* request, vtkInformationVector** input, vtkInformationVector* output) override {
        auto* data = vtkCompositeDataSet::GetData(input[0], 0);
        auto* result = vtkPolyData::GetData(output);
        if (!data || !result) return 0;
        std::string problem;
        vtkSmartPointer<vtkCompositeDataIterator> block;
        block.TakeReference(data->NewIterator());
        for (block->InitTraversal(); problem.empty() && !block->IsDoneWithTraversal(); block->GoToNextItem()) {
            auto* grid = vtkDataSet::SafeDownCast(block->GetCurrentDataObject());
            if (!grid) continue;
            problem = forvtk::ShapeProblem(grid);
            if (problem.empty()) problem = forvtk::ArrayProblem(grid->GetPointData(), grid->GetNumberOfPoints());
            if (problem.empty()) problem = forvtk::ArrayProblem(grid->GetCellData(), grid->GetNumberOfCells());
            vtkIdType largest;
            if (auto* cells = vtkUnstructuredGrid::SafeDownCast(grid); problem.empty() && cells)
                problem = forvtk::CellProblem(cells, largest);
            if (!problem.empty()) problem = "Block " + std::to_string(block->GetCurrentFlatIndex()) + ": " + problem;
        }
        int ok = 0;
        if (problem.empty()) {
            try {
                ok = this->vtkCompositeDataGeometryFilter::RequestCompositeData(request, input, output);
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

vtkCompositeDataGeometryFilter* self(void* p) { return static_cast<vtkCompositeDataGeometryFilter*>(p); }
}

extern "C" {
FV_API void* vtkCompositeDataGeometryFilter_New() {
    return Checked::New();
}
FV_API void vtkCompositeDataGeometryFilter_SetInputDataObject(void* p, void* data) {
    auto* input = vtkCompositeDataSet::SafeDownCast(static_cast<vtkObjectBase*>(data));
    if (p && input) self(p)->SetInputDataObject(input);
}
FV_API int vtkCompositeDataGeometryFilter_Update(void* p) {
    return p ? forvtk::Update(self(p)) : 0;
}
FV_API void* vtkCompositeDataGeometryFilter_GetOutput(void* p) {
    auto* data = p ? self(p)->GetOutput() : nullptr;
    if (data) data->Register(nullptr);
    return data;
}
}
