#include <vtkCell.h>
#include <vtkCellData.h>
#include <vtkCellType.h>
#include <vtkDataArray.h>
#include <vtkDataSetSurfaceFilter.h>
#include <vtkExecutive.h>
#include <vtkGenericCell.h>
#include <vtkInformation.h>
#include <vtkInformationVector.h>
#include <vtkObjectFactory.h>
#include <vtkPolyData.h>
#include <vtkSmartPointer.h>
#include <vtkUnstructuredGrid.h>

#include <algorithm>
#include <array>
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
    // The number of points of a type: positive if it is fixed, 0 if it varies and
    // -1 if VTK cannot make such a cell.
    static int PointsOf(int type) {
        switch (type) {
            case VTK_EMPTY_CELL: case VTK_POLY_VERTEX: case VTK_POLY_LINE: case VTK_TRIANGLE_STRIP: case VTK_POLYGON:
            case VTK_QUADRATIC_POLYGON: case VTK_CONVEX_POINT_SET: case VTK_POLYHEDRON:
            case VTK_LAGRANGE_CURVE: case VTK_BEZIER_CURVE: case VTK_LAGRANGE_TRIANGLE: case VTK_BEZIER_TRIANGLE:
            case VTK_LAGRANGE_QUADRILATERAL: case VTK_BEZIER_QUADRILATERAL:
            case VTK_LAGRANGE_TETRAHEDRON: case VTK_BEZIER_TETRAHEDRON:
            case VTK_LAGRANGE_HEXAHEDRON: case VTK_BEZIER_HEXAHEDRON: case VTK_LAGRANGE_WEDGE: case VTK_BEZIER_WEDGE:
                return 0;
            default: {
                auto cell = vtkSmartPointer<vtkCell>::Take(vtkGenericCell::InstantiateCell(type));
                return cell ? static_cast<int>(cell->GetNumberOfPoints()) : -1;
            }
        }
    }

    // Lagrange and Bezier cells: the order must belong to the number of points.
    static bool Fits(int type, vtkIdType count, const double* degrees) {
        const auto uniform = [&](auto points) {
            vtkIdType order = 1;
            while (points(order) < count) ++order;
            return points(order) == count;
        };
        const auto a = degrees ? static_cast<vtkIdType>(degrees[0]) : 0, b = degrees ? static_cast<vtkIdType>(degrees[1]) : 0,
                   c = degrees ? static_cast<vtkIdType>(degrees[2]) : 0;
        switch (type) {
            case VTK_LAGRANGE_CURVE: case VTK_BEZIER_CURVE:
                return count >= 2;
            case VTK_LAGRANGE_TRIANGLE: case VTK_BEZIER_TRIANGLE:
                return count == 7 || uniform([](vtkIdType n) { return (n + 1) * (n + 2) / 2; });
            case VTK_LAGRANGE_TETRAHEDRON: case VTK_BEZIER_TETRAHEDRON:
                return count == 15 || uniform([](vtkIdType n) { return (n + 1) * (n + 2) * (n + 3) / 6; });
            case VTK_LAGRANGE_QUADRILATERAL: case VTK_BEZIER_QUADRILATERAL:
                if (degrees) return a > 0 && b > 0 && (a + 1) * (b + 1) == count;
                return uniform([](vtkIdType n) { return (n + 1) * (n + 1); });
            case VTK_LAGRANGE_HEXAHEDRON: case VTK_BEZIER_HEXAHEDRON:
                if (degrees) return a > 0 && b > 0 && c > 0 && (a + 1) * (b + 1) * (c + 1) == count;
                return uniform([](vtkIdType n) { return (n + 1) * (n + 1) * (n + 1); });
            case VTK_LAGRANGE_WEDGE: case VTK_BEZIER_WEDGE:
                if (degrees && count == 21) return a == 2 && b == 2 && c == 2;
                if (degrees) return a > 0 && a == b && c > 0 && (a + 1) * (a + 2) / 2 * (c + 1) == count;
                return count == 21 || uniform([](vtkIdType n) { return (n + 1) * (n + 1) * (n + 2) / 2; });
            case VTK_QUADRATIC_POLYGON:
                return count >= 6 && count % 2 == 0;
            case VTK_TRIANGLE_STRIP: case VTK_POLYGON:
                return count >= 3;
            default:
                return true;
        }
    }

    std::string Problem(vtkUnstructuredGrid* grid) {
        const vtkIdType cells = grid->GetNumberOfCells();
        if (cells < 1) return {};
        if (!grid->GetPoints()) return "The cells have no points.";
        std::array<int, 256> points;
        points.fill(-2);
        auto* orders = grid->GetCellData()->GetHigherOrderDegrees();
        if (orders && (orders->GetNumberOfComponents() != 3 || orders->GetNumberOfTuples() < cells))
            return "The higher order degrees do not fit the cells.";
        vtkIdType largest = 1;
        for (vtkIdType i = 0; i < cells; ++i) {
            const int type = grid->GetCellType(i);
            const vtkIdType count = grid->GetCellSize(i);
            if (type < 0 || type > 255) return "Unknown cell type.";
            if (points[type] == -2) points[type] = PointsOf(type);
            if (points[type] < 0) return "VTK has no cell of type " + std::to_string(type) + ".";
            double degrees[3];
            if (points[type] == 0 && orders) orders->GetTuple(i, degrees);
            if (points[type] > 0 ? count != points[type] : !Fits(type, count, orders ? degrees : nullptr))
                return "Cell " + std::to_string(i) + " of type " + std::to_string(type) + " cannot have " +
                    std::to_string(count) + " points.";
            largest = std::max(largest, count);
        }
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
