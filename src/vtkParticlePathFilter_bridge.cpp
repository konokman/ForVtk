#include <vtkAlgorithmOutput.h>
#include <vtkCellArray.h>
#include <vtkDataArray.h>
#include <vtkNew.h>
#include <vtkParticlePathFilter.h>
#include <vtkPointData.h>
#include <vtkPolyData.h>

#include <cmath>

#ifdef _WIN32
#define FV_API __declspec(dllexport)
#else
#define FV_API
#endif

namespace {
// VTK 9.6 numbers the points of the vertices and of the lines separately, both
// from zero. If one particle has a single point and another has more, the
// cells then refer to the wrong points. The points themselves are grouped by
// particle, so the cells can be built from the particle numbers.
void RepairCells(vtkPolyData* output) {
    if (!output || !output->GetNumberOfVerts() || !output->GetNumberOfLines()) return;
    auto* particle = output->GetPointData()->GetArray("InjectedPointId");
    if (!particle) return;
    vtkNew<vtkCellArray> verts, lines;
    const vtkIdType count = output->GetNumberOfPoints();
    for (vtkIdType first = 0, last; first < count; first = last) {
        last = first + 1;
        while (last < count && particle->GetComponent(last, 0) == particle->GetComponent(first, 0)) ++last;
        auto* cells = last - first == 1 ? verts.Get() : lines.Get();
        cells->InsertNextCell(static_cast<int>(last - first));
        for (vtkIdType i = first; i < last; ++i) cells->InsertCellPoint(i);
    }
    output->SetVerts(verts);
    output->SetLines(lines);
}
}

extern "C" {
// With 100 particles or more VTK can use threads. The threads number the points
// in the order they finish, but the filter reads them in the order of the
// particles, so the paths would get points of other particles.
FV_API void* vtkParticlePathFilter_New() {
    auto* filter = vtkParticlePathFilter::New();
    filter->ForceSerialExecutionOn();
    return filter;
}

// ForVtk helper. The filter keeps the search structure of the first mesh, so a
// second source is refused.
FV_API int vtkParticlePathFilter_ForVtkSetInputSource(void* p, void* data) {
    auto* source = vtkAlgorithm::SafeDownCast(static_cast<vtkObjectBase*>(data));
    if (!p || !source || !source->IsA("ForVtkTemporalSource")) return 0;
    auto* filter = static_cast<vtkParticlePathFilter*>(p);
    if (filter->GetNumberOfInputConnections(0) > 0)
        return filter->GetInputConnection(0, 0)->GetProducer() == source ? 1 : 0;
    filter->SetMeshOverTimeToStatic();
    filter->SetInputConnection(0, source->GetOutputPort());
    return 1;
}

// Port 1 takes the seeds. VTK adds an array to its seed input and merges equal
// points, so the filter gets a copy.
FV_API int vtkParticlePathFilter_SetInputData(void* p, int port, void* data) {
    auto* seeds = vtkPolyData::SafeDownCast(static_cast<vtkObjectBase*>(data));
    if (!p || port != 1 || !seeds || seeds->GetNumberOfPoints() < 1) return 0;
    vtkNew<vtkPolyData> copy;
    copy->DeepCopy(seeds);
    static_cast<vtkParticlePathFilter*>(p)->SetInputData(1, copy);
    return 1;
}

FV_API int vtkParticlePathFilter_UpdateTimeStep(void* p, double time) {
    if (!p || !std::isfinite(time)) return 0;
    auto* filter = static_cast<vtkParticlePathFilter*>(p);
    if (filter->GetNumberOfInputConnections(0) < 1 || filter->GetNumberOfInputConnections(1) < 1) return 0;
    if (!filter->UpdateTimeStep(time)) return 0;
    RepairCells(filter->GetOutput());
    return 1;
}

FV_API void* vtkParticlePathFilter_GetOutput(void* p) {
    if (!p) return nullptr;
    auto* output = static_cast<vtkParticlePathFilter*>(p)->GetOutput();
    if (output) output->Register(nullptr);
    return output;
}
}
