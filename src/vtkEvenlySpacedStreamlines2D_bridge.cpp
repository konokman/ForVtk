#include <vtkDataArray.h>
#include <vtkDataSet.h>
#include <vtkEvenlySpacedStreamlines2D.h>
#include <vtkImageData.h>
#include <vtkInformation.h>
#include <vtkInformationVector.h>
#include <vtkPolyData.h>
#include <vtkUnstructuredGrid.h>

#include <algorithm>
#include <cmath>
#include <cstring>

#ifdef _WIN32
#define FV_API __declspec(dllexport)
#else
#define FV_API
#endif

namespace {
// VTK 9.6 uses the cell id of this grid as an unchecked std::vector index. A
// point or seed on the edge of the domain can fall just outside the grid, for
// example when the separating distance divides the domain size. Such points
// belong to the nearest edge cell. Ids inside the grid are unchanged.
class EdgeSafeGrid : public vtkImageData {
public:
    static EdgeSafeGrid* New() {
        auto* grid = new EdgeSafeGrid;
        grid->InitializeObjectBase();
        return grid;
    }

    vtkIdType ComputeCellId(int ijk[3]) override {
        const int* extent = this->GetExtent();
        int inside[3];
        for (int i = 0; i < 3; ++i)
            inside[i] = std::max(extent[2 * i], std::min(ijk[i], std::max(extent[2 * i], extent[2 * i + 1] - 1)));
        return this->vtkImageData::ComputeCellId(inside);
    }
};

// The VTK filter with checks for the inputs that make VTK 9.6 crash or run
// without end. The class name seen by VTK stays vtkEvenlySpacedStreamlines2D.
class CheckedStreamlines : public vtkEvenlySpacedStreamlines2D {
public:
    static CheckedStreamlines* New() {
        auto* filter = new CheckedStreamlines;
        filter->InitializeObjectBase();
        return filter;
    }

protected:
    CheckedStreamlines() {
        this->SuperposedGrid->Delete();
        this->SuperposedGrid = EdgeSafeGrid::New();
    }

    int RequestData(vtkInformation* request, vtkInformationVector** input, vtkInformationVector* output) override {
        if (!std::isfinite(this->SeparatingDistance) || this->SeparatingDistance <= 0.0) {
            vtkErrorMacro("SeparatingDistance must be positive and finite.");
            return 0;
        }
        vtkDataArray* vectors = this->GetInputArrayToProcess(0, vtkDataSet::GetData(input[0]));
        if (!vectors || !vectors->GetName() || vectors->GetNumberOfComponents() != 3) {
            vtkErrorMacro("A named vector array with three components is required.");
            return 0;
        }
        // The tracer adds point arrays with these names to each streamline. VTK
        // would then read one of them in place of the velocity.
        for (const char* reserved : {"IntegrationTime", "Vorticity", "Rotation", "AngularVelocity"}) {
            if (!std::strcmp(vectors->GetName(), reserved)) {
                vtkErrorMacro("The vector array name " << reserved << " is reserved for the output. Rename the array.");
                return 0;
            }
        }
        // Start each execution with new loop detection tables. VTK otherwise
        // keeps tables sized for the previous separating distance when the last
        // streamline had no backward part.
        this->PreviousDirection = 0;
        return this->vtkEvenlySpacedStreamlines2D::RequestData(request, input, output);
    }
};
}

extern "C" {
FV_API void* vtkEvenlySpacedStreamlines2D_New() {
    return static_cast<vtkEvenlySpacedStreamlines2D*>(CheckedStreamlines::New());
}

FV_API void vtkEvenlySpacedStreamlines2D_SetInputData(void* filter, void* data) {
    auto* input = vtkUnstructuredGrid::SafeDownCast(static_cast<vtkObjectBase*>(data));
    if (filter && input) static_cast<vtkEvenlySpacedStreamlines2D*>(filter)->SetInputData(input);
}

FV_API void vtkEvenlySpacedStreamlines2D_SetInputArrayToProcess(void* filter, int index, int port, int connection,
                                                                 int association, const char* name) {
    if (filter && name)
        static_cast<vtkEvenlySpacedStreamlines2D*>(filter)->SetInputArrayToProcess(index, port, connection,
                                                                                   association, name);
}

FV_API void vtkEvenlySpacedStreamlines2D_SetStartPosition(void* filter, const double* xyz) {
    if (filter && xyz)
        static_cast<vtkEvenlySpacedStreamlines2D*>(filter)->SetStartPosition(xyz[0], xyz[1], xyz[2]);
}

FV_API void vtkEvenlySpacedStreamlines2D_SetSeparatingDistance(void* filter, double distance) {
    if (filter) static_cast<vtkEvenlySpacedStreamlines2D*>(filter)->SetSeparatingDistance(distance);
}

FV_API void vtkEvenlySpacedStreamlines2D_Update(void* filter) {
    if (filter) static_cast<vtkEvenlySpacedStreamlines2D*>(filter)->Update();
}

FV_API void* vtkEvenlySpacedStreamlines2D_GetOutput(void* filter) {
    if (!filter) return nullptr;
    auto* output =
        vtkPolyData::SafeDownCast(static_cast<vtkEvenlySpacedStreamlines2D*>(filter)->GetOutputDataObject(0));
    if (output) output->Register(nullptr);
    return output;
}
}
