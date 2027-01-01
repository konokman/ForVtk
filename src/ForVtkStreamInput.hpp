#pragma once
#include "ForVtkFilterInput.hpp"

#include <vtkInformation.h>
#include <vtkInformationVector.h>
#include <vtkPolyData.h>
#include <vtkStreamTracer.h>

#include <new>

namespace forvtk {
// vtkStreamTracer or vtkStreamSurface that refuses input that VTK would read outside
// its arrays, and a missing array, for which the tracer gives an empty output
// without a message.
template <class Tracer>
class CheckedTracer final : public Tracer {
public:
    static CheckedTracer* New() {
        auto* result = new CheckedTracer;
        result->InitializeObjectBase();
        return result;
    }

protected:
    int RequestData(vtkInformation* request, vtkInformationVector** input, vtkInformationVector* output) override {
        auto* data = vtkDataSet::GetData(input[0]);
        auto* result = vtkPolyData::GetData(output);
        if (!data || !result) return 0;
        std::string problem = ShapeProblem(data);
        if (problem.empty()) problem = ArrayProblem(data->GetPointData(), data->GetNumberOfPoints());
        if (problem.empty() && data->GetNumberOfCells() > 0) {
            int association = 0;
            auto* vectors = this->GetInputArrayToProcess(0, data, association);
            if (!vectors)
                problem = "There is no such vector array.";
            else if (vectors->GetNumberOfComponents() != 3)
                problem = "The vectors must have 3 components.";
            else if (association == vtkDataObject::FIELD_ASSOCIATION_CELLS)
                problem = ArrayProblem(vectors, data->GetNumberOfCells());
        }
        int ok = 0;
        if (problem.empty()) {
            try {
                ok = this->Tracer::RequestData(request, input, output);
            } catch (const std::bad_alloc&) {
                problem = "Not enough memory.";
            }
        }
        if (!problem.empty()) vtkErrorWithObjectMacro(this, << problem);
        if (!ok) result->Initialize();
        return ok;
    }
};
}
