// Native vtkDataArray ABI.
#include <vtkDataArray.h>

extern "C" {
__declspec(dllexport) int fv_ld2_components(void* p){
 return p?static_cast<vtkDataArray*>(p)->GetNumberOfComponents():-1;
}
__declspec(dllexport) long long fv_ld2_tuples(void* p){
 return p?static_cast<long long>(static_cast<vtkDataArray*>(p)->GetNumberOfTuples()):-1;
}
__declspec(dllexport) int fv_ld2_component(void* p,long long i,int j,double* v){
 if(!p||!v)return 0;
 auto* a=static_cast<vtkDataArray*>(p);
 if(i<0||i>=a->GetNumberOfTuples()||j<0||j>=a->GetNumberOfComponents())return 0;
 *v=a->GetComponent(static_cast<vtkIdType>(i),j);return 1;
}
}

namespace {
vtkDataArray* checkedTuple(void* p, long long i, int count)
{
    auto* a = static_cast<vtkDataArray*>(p);
    if (!a || i < 0 || i >= a->GetNumberOfTuples() || count != a->GetNumberOfComponents())
        return nullptr;
    return a;
}
}

extern "C" {
__declspec(dllexport) int vtkDataArray_GetTuple(void* p, long long i, double* values, int count)
{
    auto* a = checkedTuple(p, i, count);
    if (!a || !values) return 0;
    a->GetTuple(static_cast<vtkIdType>(i), values);
    return 1;
}

__declspec(dllexport) int vtkDataArray_SetTuple(void* p, long long i, const double* values, int count)
{
    auto* a = checkedTuple(p, i, count);
    if (!a || !values) return 0;
    a->SetTuple(static_cast<vtkIdType>(i), values);
    return 1;
}

__declspec(dllexport) int vtkDataArray_SetComponent(void* p, long long i, int component, double value)
{
    auto* a = static_cast<vtkDataArray*>(p);
    if (!a || i < 0 || i >= a->GetNumberOfTuples() ||
        component < 0 || component >= a->GetNumberOfComponents()) return 0;
    a->SetComponent(static_cast<vtkIdType>(i), component, value);
    return 1;
}
}
