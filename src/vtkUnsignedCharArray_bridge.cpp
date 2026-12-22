#include <vtkUnsignedCharArray.h>
#include <vtkDataSetAttributes.h>
#include <limits>

static_assert(vtkDataSetAttributes::HIDDENCELL == 32);
#define API __declspec(dllexport)
extern "C" {
API void* vtkUnsignedCharArray_New() {
    try { return vtkUnsignedCharArray::New(); }
    catch (...) { return nullptr; }
}
API int vtkUnsignedCharArray_SetName(void* p, const char* name) {
    if (!p || !name) return 0;
    try { static_cast<vtkUnsignedCharArray*>(p)->SetName(name); return 1; }
    catch (...) { return 0; }
}
API int vtkUnsignedCharArray_SetNumberOfTuples(void* p, long long n) {
    if (!p || n < 0 || n > (std::numeric_limits<vtkIdType>::max)()) return 0;
    auto* a = static_cast<vtkUnsignedCharArray*>(p);
    try {
        a->SetNumberOfTuples(static_cast<vtkIdType>(n));
        return a->GetNumberOfTuples() == n;
    } catch (...) { return 0; }
}
API int vtkUnsignedCharArray_SetValue(void* p, long long i, int value) {
    auto* a = static_cast<vtkUnsignedCharArray*>(p);
    if (!a || i < 0 || i >= a->GetNumberOfValues() || value < 0 || value > 255) return 0;
    a->SetValue(static_cast<vtkIdType>(i), static_cast<unsigned char>(value));
    return 1;
}
API int vtkUnsignedCharArray_GetValue(void* p, long long i) {
    auto* a = static_cast<vtkUnsignedCharArray*>(p);
    if (!a || i < 0 || i >= a->GetNumberOfValues()) return -1;
    return a->GetValue(static_cast<vtkIdType>(i));
}
API int vtkDataSetAttributes_AddUnsignedCharArray(void* p, void* array) {
    if (!p || !array) return -1;
    try {
        return static_cast<vtkDataSetAttributes*>(p)->AddArray(static_cast<vtkUnsignedCharArray*>(array));
    } catch (...) { return -1; }
}
}
