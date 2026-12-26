// Internal to the bridge: cells for the output of the particle filters.
#pragma once
#include <vtkCellArray.h>
#include <vtkDataArray.h>
#include <vtkNew.h>
#include <vtkPointData.h>
#include <vtkPolyData.h>

// Joins neighbouring points with the same seed number: one point gives a
// vertex, more points give a polyline.
inline void ForVtkSetCellsBySeed(vtkPolyData* output) {
    auto* seed = output->GetPointData()->GetArray("InjectedPointId");
    if (!seed) return;
    vtkNew<vtkCellArray> verts, lines;
    const vtkIdType count = output->GetNumberOfPoints();
    for (vtkIdType first = 0, last; first < count; first = last) {
        last = first + 1;
        while (last < count && seed->GetComponent(last, 0) == seed->GetComponent(first, 0)) ++last;
        auto* cells = last - first == 1 ? verts.Get() : lines.Get();
        cells->InsertNextCell(static_cast<int>(last - first));
        for (vtkIdType i = first; i < last; ++i) cells->InsertCellPoint(i);
    }
    output->SetVerts(verts);
    output->SetLines(lines);
}
