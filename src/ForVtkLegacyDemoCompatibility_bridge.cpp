// Temporary ABI compatibility for the v0.1.8-beta and v0.1.9-beta examples.
// These demo and fixture helpers are intentionally not part of the Fortran OOP API.
#include <vtkDoubleArray.h>
#include <vtkNew.h>
#include <vtkPointData.h>
#include <vtkPoints.h>
#include <vtkUnstructuredGrid.h>

extern "C" __declspec(dllexport) int ForVtkDemoScalars_Apply(void* handle) {
    if (!handle) return 0;

    auto* grid = static_cast<vtkUnstructuredGrid*>(handle);
    auto* points = grid->GetPoints();
    if (!points || points->GetNumberOfPoints() == 0) return 0;

    vtkNew<vtkDoubleArray> temperature;
    vtkNew<vtkDoubleArray> pressure;
    temperature->SetName("temperature");
    pressure->SetName("pressure");
    temperature->SetNumberOfComponents(1);
    pressure->SetNumberOfComponents(1);

    for (vtkIdType index = 0; index < points->GetNumberOfPoints(); ++index) {
        double xyz[3];
        points->GetPoint(index, xyz);
        temperature->InsertNextValue(100.0 + 200.0 * xyz[0] + 50.0 * xyz[1]);
        pressure->InsertNextValue(xyz[0]);
    }

    grid->GetPointData()->AddArray(temperature);
    grid->GetPointData()->AddArray(pressure);
    return 1;
}

extern "C" __declspec(dllexport) void* fv_ld3_make_velocity_array() {
    auto* array = vtkDoubleArray::New();
    array->SetName("Velocity");
    array->SetNumberOfComponents(3);
    array->InsertNextTuple3(1.0, 2.0, 3.0);
    array->InsertNextTuple3(-4.0, 5.5, 6.0);
    return array; // The caller owns one VTK reference and releases it with Delete().
}
