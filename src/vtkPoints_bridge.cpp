#include <vtkPoints.h>

// Native vtkPoints bridge; existing C ABI and ownership are retained.
extern "C" {
#define API __declspec(dllexport)
API void* fv_points_new() {
    auto* points = vtkPoints::New();
    points->SetDataTypeToDouble();
    return points;
}
API long long fv_points_insert(void* p,const double* x){return p?static_cast<vtkPoints*>(p)->InsertNextPoint(x):-1;}
API int fv_points_get(void* p,long long i,double* x){
 if(!p||!x)return 0;auto q=static_cast<vtkPoints*>(p);if(i<0||i>=q->GetNumberOfPoints())return 0;
 q->GetPoint(i,x);return 1;}
API int fv_points_set(void* p,long long i,const double* x){
 if(!p||!x)return 0;auto q=static_cast<vtkPoints*>(p);if(i<0||i>=q->GetNumberOfPoints())return 0;
 q->SetPoint(i,x);q->Modified();return 1;}
API long long fv_points_count(void* p){return p?static_cast<vtkPoints*>(p)->GetNumberOfPoints():-1;}
API int vtkPoints_GetDataType(void* p) {
    return p ? static_cast<vtkPoints*>(p)->GetDataType() : -1;
}
#undef API
}

#include <limits>
extern "C" __declspec(dllexport) int vtkPoints_SetNumberOfPoints(void* p, long long n)
{
    if (!p || n < 0 || n > (std::numeric_limits<vtkIdType>::max)() / 3 ||
        static_cast<unsigned long long>(n) > (std::numeric_limits<std::size_t>::max)() / (3 * sizeof(double)))
        return 0;

    auto* points = static_cast<vtkPoints*>(p);
    try
    {
        points->SetNumberOfPoints(static_cast<vtkIdType>(n));
        return points->GetNumberOfPoints() == n;
    }
    catch (...)
    {
        return 0;
    }
}
