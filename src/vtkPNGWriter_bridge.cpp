#include <vtkDataArray.h>
#include <vtkErrorCode.h>
#include <vtkImageData.h>
#include <vtkObjectFactory.h>
#include <vtkPNGWriter.h>
#include <vtkPointData.h>

#ifdef _WIN32
#define FV_API __declspec(dllexport)
#else
#define FV_API
#endif

namespace {
// VTK reports no error for these: it writes no file or reads outside the array.
bool is_png_image(vtkImageData* image) {
    if (!image) return false;
    const int* size = image->GetDimensions();
    auto* colors = image->GetPointData()->GetScalars();
    if (!colors || size[0] < 1 || size[1] < 1 || size[2] != 1) return false;
    const int type = colors->GetDataType(), components = colors->GetNumberOfComponents();
    return (type == VTK_UNSIGNED_CHAR || type == VTK_UNSIGNED_SHORT) && components >= 1 && components <= 4 &&
        colors->GetNumberOfTuples() >= image->GetNumberOfPoints();
}

class PNGWriter final : public vtkPNGWriter {
public:
    static PNGWriter* New();
    void Write() override {
        if (!this->FileName || !*this->FileName) this->SetErrorCode(vtkErrorCode::NoFileNameError);
        else if (!is_png_image(this->GetInput())) this->SetErrorCode(vtkErrorCode::FileFormatError);
        else this->vtkPNGWriter::Write();
    }
};
vtkStandardNewMacro(PNGWriter);

vtkPNGWriter* writer_of(void* p) { return static_cast<vtkPNGWriter*>(p); }
}

extern "C" {
FV_API void* vtkPNGWriter_New() {
    return PNGWriter::New();
}
// The name is UTF-8.
FV_API void vtkPNGWriter_SetFileName(void* p, const char* name) {
    if (p && name) writer_of(p)->SetFileName(name);
}
FV_API void vtkPNGWriter_SetInputData(void* p, void* data) {
    auto* image = vtkImageData::SafeDownCast(static_cast<vtkObjectBase*>(data));
    if (p && image) writer_of(p)->SetInputData(image);
}
FV_API void vtkPNGWriter_SetCompressionLevel(void* p, int level) {
    if (p) writer_of(p)->SetCompressionLevel(level);
}
FV_API int vtkPNGWriter_GetCompressionLevel(void* p) {
    return p ? writer_of(p)->GetCompressionLevel() : 0;
}
// Returns 1 if the file is complete.
FV_API int vtkPNGWriter_Write(void* p) {
    if (!p) return 0;
    writer_of(p)->Write();
    return writer_of(p)->GetErrorCode() == vtkErrorCode::NoError ? 1 : 0;
}
FV_API int vtkPNGWriter_GetErrorCode(void* p) {
    return p ? static_cast<int>(writer_of(p)->GetErrorCode()) : 0;
}
}
