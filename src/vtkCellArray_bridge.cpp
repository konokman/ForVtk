#include <vtkCellArray.h>
#include <vtkNew.h>
#include <vtkTypeInt64Array.h>
#include <algorithm>
#include <limits>

#define API __declspec(dllexport)
extern "C" {
API void* vtkCellArray_New() {
    try { return vtkCellArray::New(); } catch (...) { return nullptr; }
}
API long long vtkCellArray_GetNumberOfCells(void* p) {
    return p ? static_cast<vtkCellArray*>(p)->GetNumberOfCells() : -1;
}
API void vtkCellArray_Reset(void* p) {
    if (p) static_cast<vtkCellArray*>(p)->Reset();
}
API void vtkCellArray_Initialize(void* p) {
    if (p) static_cast<vtkCellArray*>(p)->Initialize();
}
API int vtkCellArray_SetData(void* p, long long n, const long long* offsets,
                             long long m, const long long* ids) {
    constexpr auto limit = (std::numeric_limits<vtkIdType>::max)();
    if (!p || n<1 || n>limit/8 || m<0 || m>limit/8 || !offsets || (m && !ids)) return 0;
    if (offsets[0]!=0 || offsets[n-1]!=m) return 0;
    for (long long i=1; i<n; ++i)
        if (offsets[i]<offsets[i-1]) return 0;
    for (long long i=0; i<m; ++i)
        if (ids[i]<0 || ids[i]>limit) return 0;
    try {
        vtkNew<vtkTypeInt64Array> off;
        vtkNew<vtkTypeInt64Array> conn;
        if (!off->SetNumberOfValues(n) || (m && !conn->SetNumberOfValues(m))) return 0;
        std::copy_n(offsets,n,off->GetPointer(0));
        if (m) std::copy_n(ids,m,conn->GetPointer(0));
        vtkDataArray* o=off.GetPointer();
        vtkDataArray* c=conn.GetPointer();
        return static_cast<vtkCellArray*>(p)->SetData(o,c) ? 1 : 0;
    } catch (...) { return 0; }
}
}
