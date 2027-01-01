#include "ForVtkFilterInput.hpp"

#include <vtkDataSetSurfaceFilter.h>
#include <vtkExecutive.h>
#include <vtkInformation.h>
#include <vtkInformationVector.h>
#include <vtkObjectFactory.h>
#include <vtkPolyData.h>
#include <vtkUnstructuredGrid.h>

#include <cmath>
#include <new>
#include <string>

#ifdef _WIN32
#define FV_API __declspec(dllexport)
#else
#define FV_API
#endif

namespace {
// VTK 9.6 does not compare the number of points of a cell with its type, and reads
// outside the cell if it is wrong. This class refuses such cells.
class Checked final : public vtkDataSetSurfaceFilter {
public:
    static Checked* New();

protected:
    int RequestData(vtkInformation* request, vtkInformationVector** input, vtkInformationVector* output) override {
        auto* grid = vtkUnstructuredGrid::GetData(input[0]);
        auto* result = vtkPolyData::GetData(output);
        if (!grid || !result) return 0;
        std::string problem = Problem(grid);
        if (problem.empty()) {
            if (grid->CheckAttributes()) return 0; // VTK writes the message
            try {
                return this->vtkDataSetSurfaceFilter::RequestData(request, input, output);
            } catch (const std::bad_alloc&) {
                problem = "Not enough memory.";
            }
        }
        vtkErrorMacro(<< problem);
        result->Initialize();
        return 0;
    }

private:
    std::string Problem(vtkUnstructuredGrid* grid) {
        vtkIdType largest;
        const std::string problem = forvtk::CellProblem(grid, largest);
        if (!problem.empty()) return problem;
        // The pieces of one cell: at most 2 triangles for each point, 4 times more for each level.
        if (this->NonlinearSubdivisionLevel > 1) {
            const double bytes = 200. * static_cast<double>(largest) * std::pow(4., this->NonlinearSubdivisionLevel - 1);
            // Not a new expression, because the compiler may remove an unused one.
            void* memory = bytes < 1e15 ? ::operator new(static_cast<std::size_t>(bytes), std::nothrow) : nullptr;
            if (!memory) return "NonlinearSubdivisionLevel is too large for the memory.";
            ::operator delete(memory);
        }
        return {};
    }
};
vtkStandardNewMacro(Checked);
}

extern "C" {
FV_API void* vtkDataSetSurfaceFilter_New() {
    return Checked::New();
}

FV_API void vtkDataSetSurfaceFilter_SetInputData(void* filter, void* data) {
    auto* input = vtkUnstructuredGrid::SafeDownCast(static_cast<vtkObjectBase*>(data));
    if (filter && input)
        static_cast<vtkDataSetSurfaceFilter*>(filter)->SetInputData(input);
}

// Returns 1 if the output is complete. VTK takes the output of a failed update as
// up to date, so the next update would succeed without data. Modified prevents that.
FV_API int vtkDataSetSurfaceFilter_Update(void* filter) {
    if (!filter) return 0;
    auto* self = static_cast<vtkDataSetSurfaceFilter*>(filter);
    if (self->GetExecutive()->Update()) return 1;
    self->Modified();
    return 0;
}

FV_API void vtkDataSetSurfaceFilter_SetNonlinearSubdivisionLevel(void* filter, int value) {
    if (filter) static_cast<vtkDataSetSurfaceFilter*>(filter)->SetNonlinearSubdivisionLevel(value);
}

FV_API int vtkDataSetSurfaceFilter_GetNonlinearSubdivisionLevel(void* filter) {
    return filter ? static_cast<vtkDataSetSurfaceFilter*>(filter)->GetNonlinearSubdivisionLevel() : 0;
}

FV_API void* vtkDataSetSurfaceFilter_GetOutput(void* filter) {
    if (!filter) return nullptr;
    auto* output = static_cast<vtkDataSetSurfaceFilter*>(filter)->GetOutput();
    if (output) output->Register(nullptr);
    return output;
}
}
