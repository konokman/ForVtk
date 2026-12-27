#include "ForVtkTemporalAccess.hpp"

#include <vtkAlgorithmOutput.h>
#include <vtkNew.h>
#include <vtkParticleTracerBase.h>
#include <vtkPolyData.h>

#include <cmath>

#ifdef _WIN32
#define FV_API __declspec(dllexport)
#else
#define FV_API
#endif

extern "C" {
// ForVtk helper. The filter keeps time steps of its last run, so a second source
// is refused.
FV_API int vtkParticleTracerBase_ForVtkSetInputSource(void* p, void* data) {
    auto* source = vtkAlgorithm::SafeDownCast(static_cast<vtkObjectBase*>(data));
    if (!p || !source) return 0;
    auto* filter = static_cast<vtkParticleTracerBase*>(p);
    if (filter->GetNumberOfInputConnections(0) > 0)
        return filter->GetInputConnection(0, 0)->GetProducer() == source ? 1 : 0;
    if (!ForVtkConnectFilter(source, filter)) return 0;
    // A mesh can move, but its cells stay the same. A fixed mesh uses this mode
    // too: in the static mode VTK 9.6 computes the vorticity and rotation arrays
    // with the velocity of the previous time step. VTK takes the search structure
    // of each time step from the source.
    filter->SetMeshOverTimeToSameTopology();
    filter->SetInputConnection(0, source->GetOutputPort());
    return 1;
}

// Port 1 takes the seeds. VTK adds an array to its seed input and merges equal
// points, so the filter gets a copy.
FV_API int vtkParticleTracerBase_SetInputData(void* p, int port, void* data) {
    auto* seeds = vtkPolyData::SafeDownCast(static_cast<vtkObjectBase*>(data));
    if (!p || port != 1 || !seeds || seeds->GetNumberOfPoints() < 1) return 0;
    auto* filter = static_cast<vtkParticleTracerBase*>(p);
    if (filter->GetNumberOfInputConnections(0) > 0 &&
        ForVtkCannotRestart(filter->GetInputConnection(0, 0)->GetProducer(), filter)) return 0;
    vtkNew<vtkPolyData> copy;
    copy->DeepCopy(seeds);
    filter->SetInputData(1, copy);
    return 1;
}

FV_API int vtkParticleTracerBase_UpdateTimeStep(void* p, double time) {
    if (!p || !std::isfinite(time)) return 0;
    auto* filter = static_cast<vtkParticleTracerBase*>(p);
    if (filter->GetNumberOfInputConnections(0) < 1 || filter->GetNumberOfInputConnections(1) < 1) return 0;
    return ForVtkUpdateFilter(filter->GetInputConnection(0, 0)->GetProducer(), filter, time) ? 1 : 0;
}

FV_API void* vtkParticleTracerBase_GetOutput(void* p) {
    if (!p) return nullptr;
    auto* output = static_cast<vtkParticleTracerBase*>(p)->GetOutput();
    if (output) output->Register(nullptr);
    return output;
}
}
