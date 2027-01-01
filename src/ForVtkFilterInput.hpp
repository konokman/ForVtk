#pragma once
// Checks of the input of a filter. VTK 9.6 does not compare the lengths of arrays,
// the dimensions of a grid and the points of a cell with each other, and reads
// outside the memory if they do not fit.
#include <vtkCell.h>
#include <vtkCellData.h>
#include <vtkCellType.h>
#include <vtkDataArray.h>
#include <vtkDataSet.h>
#include <vtkExecutive.h>
#include <vtkGenericCell.h>
#include <vtkPointData.h>
#include <vtkRectilinearGrid.h>
#include <vtkSmartPointer.h>
#include <vtkStructuredGrid.h>
#include <vtkUnstructuredGrid.h>

#include <algorithm>
#include <array>
#include <string>

namespace forvtk {
// Returns 1 if the output is complete. VTK takes the output of a failed update as
// up to date, so the next update would succeed without data. Modified prevents that.
template <class Filter>
int Update(Filter* filter) {
    if (filter->GetExecutive()->Update()) return 1;
    filter->Modified();
    return 0;
}

inline std::string ArrayProblem(vtkAbstractArray* array, vtkIdType count) {
    if (!array || array->GetNumberOfTuples() >= count) return {};
    return std::string("Array with too few values: ") + (array->GetName() ? array->GetName() : "");
}

inline std::string ArrayProblem(vtkFieldData* fields, vtkIdType count) {
    std::string problem;
    for (int i = 0; i < fields->GetNumberOfArrays() && problem.empty(); ++i)
        problem = ArrayProblem(fields->GetAbstractArray(i), count);
    return problem;
}

// The points of a structured grid and the coordinates of a rectilinear grid.
inline std::string ShapeProblem(vtkDataSet* data) {
    int size[3];
    if (auto* grid = vtkStructuredGrid::SafeDownCast(data)) {
        grid->GetDimensions(size);
        const vtkIdType count = static_cast<vtkIdType>(size[0]) * size[1] * size[2];
        if ((grid->GetPoints() ? grid->GetPoints()->GetNumberOfPoints() : 0) != count)
            return "The number of points does not fit the dimensions of the grid.";
    } else if (auto* lines = vtkRectilinearGrid::SafeDownCast(data)) {
        lines->GetDimensions(size);
        vtkDataArray* arrays[3] = { lines->GetXCoordinates(), lines->GetYCoordinates(), lines->GetZCoordinates() };
        for (int i = 0; i < 3; ++i)
            if ((arrays[i] ? arrays[i]->GetNumberOfTuples() : 0) < size[i])
                return "The number of coordinates does not fit the dimensions of the grid.";
    }
    return {};
}

// The number of points of a type: positive if it is fixed, 0 if it varies and
// -1 if VTK cannot make such a cell.
inline int PointsOf(int type) {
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
inline bool Fits(int type, vtkIdType count, const double* degrees) {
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

// Why VTK cannot use the cells of the grid, or an empty text. Sets the largest number of points.
inline std::string CellProblem(vtkUnstructuredGrid* grid, vtkIdType& largest) {
    largest = 1;
    const vtkIdType cells = grid->GetNumberOfCells();
    if (cells < 1) return {};
    if (!grid->GetPoints()) return "The cells have no points.";
    std::array<int, 256> points;
    points.fill(-2);
    auto* orders = grid->GetCellData()->GetHigherOrderDegrees();
    if (orders && (orders->GetNumberOfComponents() != 3 || orders->GetNumberOfTuples() < cells))
        return "The higher order degrees do not fit the cells.";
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
        vtkIdType size;
        const vtkIdType* ids;
        grid->GetCellPoints(i, size, ids);
        for (vtkIdType j = 0; j < size; ++j)
            if (ids[j] < 0 || ids[j] >= grid->GetNumberOfPoints())
                return "Cell " + std::to_string(i) + " has the point " + std::to_string(ids[j]) + ", which does not exist.";
    }
    return {};
}
}
