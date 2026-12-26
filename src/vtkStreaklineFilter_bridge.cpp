#include "ForVtkParticleCells.hpp"

#include <vtkIdList.h>
#include <vtkIdTypeArray.h>
#include <vtkInformationVector.h>
#include <vtkIntArray.h>
#include <vtkPoints.h>
#include <vtkStreaklineFilter.h>

#include <algorithm>
#include <numeric>
#include <utility>

#ifdef _WIN32
#define FV_API __declspec(dllexport)
#else
#define FV_API
#endif

namespace {
class StreaklineFilter : public vtkStreaklineFilter {
protected:
    // The tracking of VTK 9.6 is right, but vtkStreaklineFilter::Finalize joins
    // the particles of different seeds that have the same age, and uses the age
    // as an index without a check. Here each line joins the particles of one
    // seed, from the oldest one to the newest one.
    int Finalize(vtkInformation* request, vtkInformationVector** input, vtkInformationVector* output) override {
        if (!this->vtkParticleTracerBase::Finalize(request, input, output)) return 0;
        auto* data = vtkPolyData::GetData(output);
        data->Initialize();
        const vtkIdType count = this->OutputCoordinates->GetNumberOfPoints();
        if (count < 1) return 1;
        vtkNew<vtkIdList> order;
        order->SetNumberOfIds(count);
        auto* first = order->GetPointer(0);
        std::iota(first, first + count, vtkIdType(0));
        const auto key = [this](vtkIdType i) {
            return std::make_pair(this->InjectedPointIds->GetValue(i), this->InjectedStepIds->GetValue(i));
        };
        std::sort(first, first + count, [&key](vtkIdType a, vtkIdType b) { return key(a) < key(b); });
        vtkNew<vtkPoints> points;
        points->SetDataType(this->OutputCoordinates->GetDataType());
        this->OutputCoordinates->GetPoints(order, points);
        data->SetPoints(points);
        data->GetPointData()->CopyAllocate(this->OutputPointData, count);
        data->GetPointData()->CopyData(this->OutputPointData, order);
        ForVtkSetCellsBySeed(data);
        return 1;
    }
};
}

extern "C" FV_API void* vtkStreaklineFilter_New() {
    auto* filter = new StreaklineFilter;
    filter->InitializeObjectBase();
    return static_cast<vtkStreaklineFilter*>(filter);
}
