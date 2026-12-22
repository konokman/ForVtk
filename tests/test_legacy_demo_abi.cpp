#include <vtkDoubleArray.h>
#include <vtkNew.h>
#include <vtkPointData.h>
#include <vtkPoints.h>
#include <vtkUnstructuredGrid.h>

#include <cmath>
#include <cstring>
#include <iostream>

extern "C" int ForVtkDemoScalars_Apply(void* grid);
extern "C" void* fv_ld3_make_velocity_array();

namespace {
bool close_to(double actual, double expected) {
    return std::abs(actual - expected) < 1.0e-12;
}
}

int main() {
    if (ForVtkDemoScalars_Apply(nullptr) != 0) return 1;

    vtkNew<vtkPoints> points;
    points->InsertNextPoint(0.0, 0.0, 0.0);
    points->InsertNextPoint(1.0, 2.0, 3.0);
    vtkNew<vtkUnstructuredGrid> grid;
    grid->SetPoints(points);
    if (ForVtkDemoScalars_Apply(grid) != 1) return 2;

    auto* temperature = grid->GetPointData()->GetArray("temperature");
    auto* pressure = grid->GetPointData()->GetArray("pressure");
    if (!temperature || !pressure || temperature->GetNumberOfTuples() != 2 ||
        pressure->GetNumberOfTuples() != 2) return 3;
    if (!close_to(temperature->GetComponent(0, 0), 100.0) ||
        !close_to(temperature->GetComponent(1, 0), 400.0) ||
        !close_to(pressure->GetComponent(0, 0), 0.0) ||
        !close_to(pressure->GetComponent(1, 0), 1.0)) return 4;

    vtkNew<vtkUnstructuredGrid> empty_grid;
    if (ForVtkDemoScalars_Apply(empty_grid) != 0) return 5;

    auto* velocity = static_cast<vtkDoubleArray*>(fv_ld3_make_velocity_array());
    if (!velocity) return 6;
    const bool valid = velocity->GetNumberOfComponents() == 3 &&
                       velocity->GetNumberOfTuples() == 2 &&
                       std::strcmp(velocity->GetName(), "Velocity") == 0 &&
                       close_to(velocity->GetComponent(0, 0), 1.0) &&
                       close_to(velocity->GetComponent(0, 1), 2.0) &&
                       close_to(velocity->GetComponent(0, 2), 3.0) &&
                       close_to(velocity->GetComponent(1, 0), -4.0) &&
                       close_to(velocity->GetComponent(1, 1), 5.5) &&
                       close_to(velocity->GetComponent(1, 2), 6.0);
    velocity->Delete();
    if (!valid) return 7;

    std::cout << "FORVTK_LEGACY_DEMO_ABI_PASS\n";
    return 0;
}
