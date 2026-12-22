#include <vtkPointData.h>
#include <vtkCellData.h>
#include <vtkDataSetAttributes.h>
#include <vtkDoubleArray.h>
#include <vtkObjectBase.h>
#include <cstring>

// Shared PointData/CellData ABI; existing ownership and signatures retained.
#define API __declspec(dllexport)
extern "C" {
API void* fv_data_new(int kind){return kind==1?static_cast<void*>(vtkPointData::New()):kind==2?static_cast<void*>(vtkCellData::New()):nullptr;}
API int fv_data_add(void* d,void* a){
 if(!d||!a)return -1;auto x=static_cast<vtkDataSetAttributes*>(d);return x->AddArray(static_cast<vtkDoubleArray*>(a));
}
API void* fv_data_get(void* d,const char* name){
 if(!d||!name)return nullptr;auto a=static_cast<vtkDataSetAttributes*>(d)->GetArray(name);
 if(!a)return nullptr;
 if(auto* exact=vtkDoubleArray::SafeDownCast(a)){exact->Register(nullptr);return exact;}
 // Legacy numeric conversion retained until callers migrate to vtkDataArray.
 auto cp=vtkDoubleArray::New();cp->DeepCopy(a);return cp;
}
// Strict typed lookup for the Fortran GetArray overload. Legacy ABI remains intact.
API void* fv_data_get_double_exact(void* d,const char* name){
    if(!d || !name)return nullptr;
    auto* attributes=vtkDataSetAttributes::SafeDownCast(static_cast<vtkObjectBase*>(d));
    if(!attributes)return nullptr;
    auto* array=vtkDoubleArray::SafeDownCast(attributes->GetArray(name));
    if(array)array->Register(nullptr);
    return array;
}
API int fv_data_scalars(void* d,void* a){
 if(!d||!a)return 0;return static_cast<vtkDataSetAttributes*>(d)->SetScalars(static_cast<vtkDoubleArray*>(a)) >= 0 ? 1 : 0;
}
}

// VTK-native array discovery (0-based)
#include <vtkDataSetAttributes.h>
#include <cstring>
extern "C" {
__declspec(dllexport) int vtkDataSetAttributes_GetNumberOfArrays(void* p) {
 return p ? static_cast<vtkDataSetAttributes*>(p)->GetNumberOfArrays() : 0;
}
__declspec(dllexport) int vtkDataSetAttributes_GetArrayName(void* p,int index,signed char* out,int capacity) {
 if(!p||!out||capacity<1) return -1;
 out[0]=0;
 auto* d=static_cast<vtkDataSetAttributes*>(p);
 if(index<0||index>=d->GetNumberOfArrays()) return -1;
 const char* s=d->GetArrayName(index);
 if(!s) return 0;
 int n=static_cast<int>(std::strlen(s));
 if(n>=capacity) return -2;
 std::memcpy(out,s,n);
 out[n]=0;
 return n;
}
}


// numeric array metadata; index is zero-based.
#include <vtkDataSetAttributes.h>
#include <vtkAbstractArray.h>
#include <vtkDataArray.h>
extern "C" {
__declspec(dllexport) int vtkDataSetAttributes_ForVtkGetArrayMetadata(void* p,int index,int* comps,long long* tuples) {
 if(!p||!comps||!tuples) return -1;
 auto* d=static_cast<vtkDataSetAttributes*>(p);
 if(index<0||index>=d->GetNumberOfArrays()) return -1;
 auto* a=d->GetAbstractArray(index);
 if(!a) return -1;
 *comps=a->GetNumberOfComponents();
 *tuples=static_cast<long long>(a->GetNumberOfTuples());
 return vtkDataArray::SafeDownCast(a) ? 1 : 0;
}
__declspec(dllexport) int vtkDataSetAttributes_ForVtkGetComponentRange(void* p,int index,int component,double* bounds) {
 if(!p||!bounds) return -1;
 auto* d=static_cast<vtkDataSetAttributes*>(p);
 if(index<0||index>=d->GetNumberOfArrays()) return -1;
 auto* a=vtkDataArray::SafeDownCast(d->GetAbstractArray(index));
 if(!a||component< -1||component>=a->GetNumberOfComponents()||a->GetNumberOfTuples()==0) return 0;
 a->GetRange(bounds,component);
 return 1;
}
}


#undef API

extern "C" __declspec(dllexport) void* fv_datasetattributes_get_array_index(void* p, int index) {
    if (!p) return nullptr;
    auto* attributes = static_cast<vtkDataSetAttributes*>(p);
    if (index < 0 || index >= attributes->GetNumberOfArrays()) return nullptr;
    auto* array = attributes->GetArray(index);
    if (array) array->Register(nullptr);
    return array;
}

extern "C" __declspec(dllexport) int fv_dataarray_get_range(void* p, int component, double* bounds) {
    if (!p || !bounds) return 0;
    auto* array = static_cast<vtkDataArray*>(p);
    if (component < -1 || component >= array->GetNumberOfComponents() || !array->GetNumberOfTuples()) return 0;
    array->GetRange(bounds, component);
    return 1;
}

extern "C" {
__declspec(dllexport) int vtkFieldData_RemoveArrayByName(void* p, const char* name)
{
    auto* data = static_cast<vtkDataSetAttributes*>(p);
    if (!data || !name || !*name || !data->HasArray(name)) return 0;
    data->RemoveArray(name);
    return 1;
}

__declspec(dllexport) int vtkFieldData_RemoveArrayByIndex(void* p, int index)
{
    auto* data = static_cast<vtkDataSetAttributes*>(p);
    if (!data || index < 0 || index >= data->GetNumberOfArrays()) return 0;
    data->RemoveArray(index);
    return 1;
}

__declspec(dllexport) int vtkCellData_SetActiveScalars(void* p, const char* name)
{
    if (!p || !name) return -1;
    return static_cast<vtkCellData*>(p)->SetActiveScalars(name);
}
}
