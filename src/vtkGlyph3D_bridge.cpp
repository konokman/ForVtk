#include <vtkDataArray.h>
#include <vtkDataObject.h>
#include <vtkDataSet.h>
#include <vtkExecutive.h>
#include <vtkGlyph3D.h>
#include <vtkInformation.h>
#include <vtkInformationVector.h>
#include <vtkObjectFactory.h>
#include <vtkPointData.h>
#include <vtkPolyData.h>

#include <algorithm>
#include <cmath>
#include <new>
#include <string>

#ifdef _WIN32
#define FV_API __declspec(dllexport)
#else
#define FV_API
#endif

namespace {
// VTK 9.6 reads outside an array for some inputs, and draws a wrong picture for
// others without a message. This class refuses them.
class Checked final : public vtkGlyph3D {
public:
    static Checked* New();

    // A copy at a point that is not finite would spoil the bounds of all copies.
    int IsPointVisible(vtkDataSet* input, vtkIdType id) override {
        double x[3];
        input->GetPoint(id, x);
        for (double value : x)
            if (!std::isfinite(value)) return 0;
        for (vtkDataArray* array : { this->sizes, this->directions })
            for (int i = 0; array && i < array->GetNumberOfComponents(); ++i)
                if (!std::isfinite(array->GetComponent(id, i))) return 0;
        return 1;
    }

protected:
    int RequestData(vtkInformation* request, vtkInformationVector** input, vtkInformationVector* output) override {
        auto* data = vtkDataSet::GetData(input[0]);
        auto* result = vtkPolyData::GetData(output);
        if (!data || !result) return 0;
        if (data->GetNumberOfPoints() < 1) return this->vtkGlyph3D::RequestData(request, input, output);
        const std::string problem = this->Problem(data, input[1]);
        int ok = 0;
        if (problem.empty()) {
            try {
                ok = this->vtkGlyph3D::RequestData(request, input, output);
            } catch (const std::bad_alloc&) {
                vtkErrorMacro("Not enough memory.");
            }
        } else {
            vtkErrorMacro(<< problem);
        }
        this->sizes = this->directions = nullptr;
        if (!ok) result->Initialize();
        return ok;
    }

private:
    vtkDataArray* sizes = nullptr;
    vtkDataArray* directions = nullptr;

    std::string Problem(vtkDataSet* data, vtkInformationVector* sources) {
        if (!std::isfinite(this->ScaleFactor) || !std::isfinite(this->Range[0]) || !std::isfinite(this->Range[1]))
            return "ScaleFactor and Range must be finite.";

        const vtkIdType count = data->GetNumberOfPoints();
        auto* fields = data->GetPointData();
        double bytes = 100; // for each point of the output
        for (int i = 0; i < fields->GetNumberOfArrays(); ++i) {
            auto* array = fields->GetAbstractArray(i);
            if (array->GetNumberOfTuples() < count)
                return std::string("Point array with too few values: ") + (array->GetName() ? array->GetName() : "");
            bytes += static_cast<double>(array->GetNumberOfComponents()) * array->GetDataTypeSize();
        }

        const bool used[4] = { true, this->VectorMode == VTK_USE_VECTOR, this->VectorMode == VTK_USE_NORMAL,
            this->ColorMode == VTK_COLOR_BY_SCALAR };
        vtkDataArray* arrays[4] = { nullptr, nullptr, nullptr, nullptr };
        for (int k = 0; k < 4; ++k) {
            if (!used[k]) continue;
            arrays[k] = this->GetInputArrayToProcess(k, data);
            const char* name = this->GetInputArrayInformation(k)->Get(vtkDataObject::FIELD_NAME());
            if (!arrays[k] && name) return std::string("No such numeric point array: ") + name;
            if (!arrays[k]) continue;
            bool found = false;
            for (int i = 0; i < fields->GetNumberOfArrays() && !found; ++i) found = fields->GetArray(i) == arrays[k];
            if (!found) return "The arrays must be point arrays. vtkCellDataToPointData converts cell arrays.";
        }
        this->directions = arrays[1] ? arrays[1] : arrays[2];
        if (this->directions && this->directions->GetNumberOfComponents() > 3)
            return "The vectors have more than 3 components.";
        if ((this->Scaling && this->ScaleMode == VTK_SCALE_BY_SCALAR) || this->IndexMode == VTK_INDEXING_BY_SCALAR)
            this->sizes = arrays[0];

        vtkIdType points = 2, cells = 1;
        for (int i = 0; i < sources->GetNumberOfInformationObjects(); ++i) {
            auto* source = vtkPolyData::GetData(sources, i);
            if (!source || !source->GetPoints() || source->GetNumberOfPoints() < 1) return "A source has no points.";
            auto* normals = source->GetPointData()->GetNormals();
            auto* texture = source->GetPointData()->GetTCoords();
            if ((normals && normals->GetNumberOfTuples() < source->GetNumberOfPoints()) ||
                (texture && (texture->GetNumberOfTuples() < source->GetNumberOfPoints() ||
                                texture->GetNumberOfComponents() > 3)))
                return "The normals or texture coordinates of a source do not fit.";
            points = std::max(points, source->GetNumberOfPoints());
            cells = std::max(cells, source->GetNumberOfCells());
        }
        bytes *= static_cast<double>(count) * static_cast<double>(points + cells);
        // Not a new expression, because the compiler may remove an unused one.
        void* memory = bytes < 1e15 ? ::operator new(static_cast<std::size_t>(bytes), std::nothrow) : nullptr;
        if (!memory) return "The output does not fit in memory.";
        ::operator delete(memory);
        return {};
    }
};
vtkStandardNewMacro(Checked);

vtkGlyph3D* self(void* p) { return static_cast<vtkGlyph3D*>(p); }
}

extern "C" {
FV_API void* vtkGlyph3D_New() {
    return Checked::New();
}
// Returns 1 if the output is complete. VTK takes the output of a failed update as
// up to date, so the next update would succeed without data. Modified prevents that.
FV_API int vtkGlyph3D_Update(void* p) {
    if (!p) return 0;
    if (self(p)->GetExecutive()->Update()) return 1;
    self(p)->Modified();
    return 0;
}
FV_API void* vtkGlyph3D_GetOutput(void* p) {
    auto* data = p ? self(p)->GetOutput() : nullptr;
    if (data) data->Register(nullptr);
    return data;
}
FV_API void vtkGlyph3D_SetInputData(void* p, void* data) {
    auto* input = vtkDataSet::SafeDownCast(static_cast<vtkObjectBase*>(data));
    if (p && input) self(p)->SetInputData(input);
}
FV_API void vtkGlyph3D_SetSourceData(void* p, int id, void* data) {
    auto* source = vtkPolyData::SafeDownCast(static_cast<vtkObjectBase*>(data));
    if (p && source) self(p)->SetSourceData(id, source);
}
FV_API void vtkGlyph3D_SetInputArrayToProcess(void* p, int index, int port, int connection, int association,
                                              const char* name) {
    if (!p || !name) return;
    if (index >= 0 && index < 4 && port == 0 && connection == 0)
        self(p)->SetInputArrayToProcess(index, port, connection, association, name);
    else
        vtkErrorWithObjectMacro(self(p), "The array index must be 0 to 3, the port and the connection 0.");
}
FV_API void vtkGlyph3D_SetScaling(void* p, int value) {
    if (p) self(p)->SetScaling(value != 0);
}
FV_API int vtkGlyph3D_GetScaling(void* p) {
    return p && self(p)->GetScaling() ? 1 : 0;
}
FV_API void vtkGlyph3D_SetScaleFactor(void* p, double value) {
    if (p) self(p)->SetScaleFactor(value);
}
FV_API double vtkGlyph3D_GetScaleFactor(void* p) {
    return p ? self(p)->GetScaleFactor() : 0;
}
FV_API void vtkGlyph3D_SetOrient(void* p, int value) {
    if (p) self(p)->SetOrient(value != 0);
}
FV_API int vtkGlyph3D_GetOrient(void* p) {
    return p && self(p)->GetOrient() ? 1 : 0;
}
FV_API void vtkGlyph3D_SetClamping(void* p, int value) {
    if (p) self(p)->SetClamping(value != 0);
}
FV_API int vtkGlyph3D_GetClamping(void* p) {
    return p && self(p)->GetClamping() ? 1 : 0;
}
FV_API void vtkGlyph3D_SetGeneratePointIds(void* p, int value) {
    if (p) self(p)->SetGeneratePointIds(value != 0);
}
FV_API int vtkGlyph3D_GetGeneratePointIds(void* p) {
    return p && self(p)->GetGeneratePointIds() ? 1 : 0;
}
FV_API void vtkGlyph3D_SetFillCellData(void* p, int value) {
    if (p) self(p)->SetFillCellData(value != 0);
}
FV_API int vtkGlyph3D_GetFillCellData(void* p) {
    return p && self(p)->GetFillCellData() ? 1 : 0;
}
FV_API void vtkGlyph3D_SetOutputPointsPrecision(void* p, int value) {
    if (p) self(p)->SetOutputPointsPrecision(value);
}
FV_API int vtkGlyph3D_GetOutputPointsPrecision(void* p) {
    return p ? self(p)->GetOutputPointsPrecision() : 0;
}
FV_API void vtkGlyph3D_SetScaleModeToScaleByScalar(void* p) {
    if (p) self(p)->SetScaleModeToScaleByScalar();
}
FV_API void vtkGlyph3D_SetScaleModeToScaleByVector(void* p) {
    if (p) self(p)->SetScaleModeToScaleByVector();
}
FV_API void vtkGlyph3D_SetScaleModeToScaleByVectorComponents(void* p) {
    if (p) self(p)->SetScaleModeToScaleByVectorComponents();
}
FV_API void vtkGlyph3D_SetScaleModeToDataScalingOff(void* p) {
    if (p) self(p)->SetScaleModeToDataScalingOff();
}
FV_API int vtkGlyph3D_GetScaleMode(void* p) {
    return p ? static_cast<int>(self(p)->GetScaleMode()) : 0;
}
FV_API void vtkGlyph3D_SetColorModeToColorByScale(void* p) {
    if (p) self(p)->SetColorModeToColorByScale();
}
FV_API void vtkGlyph3D_SetColorModeToColorByScalar(void* p) {
    if (p) self(p)->SetColorModeToColorByScalar();
}
FV_API void vtkGlyph3D_SetColorModeToColorByVector(void* p) {
    if (p) self(p)->SetColorModeToColorByVector();
}
FV_API int vtkGlyph3D_GetColorMode(void* p) {
    return p ? static_cast<int>(self(p)->GetColorMode()) : 0;
}
FV_API void vtkGlyph3D_SetVectorModeToUseVector(void* p) {
    if (p) self(p)->SetVectorModeToUseVector();
}
FV_API void vtkGlyph3D_SetVectorModeToUseNormal(void* p) {
    if (p) self(p)->SetVectorModeToUseNormal();
}
FV_API void vtkGlyph3D_SetVectorModeToVectorRotationOff(void* p) {
    if (p) self(p)->SetVectorModeToVectorRotationOff();
}
FV_API int vtkGlyph3D_GetVectorMode(void* p) {
    return p ? static_cast<int>(self(p)->GetVectorMode()) : 0;
}
FV_API void vtkGlyph3D_SetIndexModeToScalar(void* p) {
    if (p) self(p)->SetIndexModeToScalar();
}
FV_API void vtkGlyph3D_SetIndexModeToVector(void* p) {
    if (p) self(p)->SetIndexModeToVector();
}
FV_API void vtkGlyph3D_SetIndexModeToOff(void* p) {
    if (p) self(p)->SetIndexModeToOff();
}
FV_API int vtkGlyph3D_GetIndexMode(void* p) {
    return p ? static_cast<int>(self(p)->GetIndexMode()) : 0;
}
FV_API void vtkGlyph3D_SetRange(void* p, const double* value) {
    if (p && value) self(p)->SetRange(value[0], value[1]);
}
FV_API void vtkGlyph3D_GetRange(void* p, double* value) {
    if (p && value) self(p)->GetRange(value);
}
}
