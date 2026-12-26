#include "ForVtkParticleCells.hpp"

#include <vtkInformationVector.h>
#include <vtkParticlePathFilter.h>

#ifdef _WIN32
#define FV_API __declspec(dllexport)
#else
#define FV_API
#endif

namespace {
class PathFilter : public vtkParticlePathFilter {
public:
    // With 100 particles or more VTK can use threads. The threads number the
    // points in the order they finish, but the filter reads them in the order
    // of the particles, so the paths would get points of other particles.
    PathFilter() { this->ForceSerialExecution = true; }

protected:
    // VTK 9.6 numbers the points of the vertices and of the lines separately,
    // both from zero. If one particle has a single point and another has more,
    // the cells then refer to the wrong points. The points themselves are
    // grouped by particle.
    int Finalize(vtkInformation* request, vtkInformationVector** input, vtkInformationVector* output) override {
        if (!this->vtkParticlePathFilter::Finalize(request, input, output)) return 0;
        auto* data = vtkPolyData::GetData(output);
        if (data->GetNumberOfVerts() && data->GetNumberOfLines()) ForVtkSetCellsBySeed(data);
        return 1;
    }
};
}

extern "C" FV_API void* vtkParticlePathFilter_New() {
    auto* filter = new PathFilter;
    filter->InitializeObjectBase();
    return static_cast<vtkParticlePathFilter*>(filter);
}
