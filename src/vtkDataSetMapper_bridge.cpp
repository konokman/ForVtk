// Native vtkDataSetMapper ABI and compatibility helpers.
#include <vtkDataSetMapper.h>
#include <vtkDataSet.h>
#include <vtkLookupTable.h>
#include <cstring>
#define API __declspec(dllexport)
#if defined(_WIN32)
#define FORVTK_API __declspec(dllexport)
#else
#define FORVTK_API
#endif

extern "C" {
__declspec(dllexport) void* fv_dataset_mapper_new() { return vtkDataSetMapper::New(); }
}

extern "C" {
__declspec(dllexport) void fv_dataset_mapper_input(void* m, void* d) {
    if (m && d) static_cast<vtkDataSetMapper*>(m)->SetInputData(static_cast<vtkDataSet*>(d));
}
}

extern "C" {
__declspec(dllexport) long long fv_dataset_mapper_input_points(void* m) {
    if (!m) return -1;
    auto* d = static_cast<vtkDataSetMapper*>(m)->GetInput();
    return d ? d->GetNumberOfPoints() : -1;
}
}

extern "C" {
__declspec(dllexport) void vtkDataSetMapper_ScalarVisibilityOn(void* p) {
    if(p) static_cast<vtkDataSetMapper*>(p)->ScalarVisibilityOn();
}
}

extern "C" {
__declspec(dllexport) void vtkDataSetMapper_SetScalarModeToUsePointFieldData(void* p) {
    if(p) static_cast<vtkDataSetMapper*>(p)->SetScalarModeToUsePointFieldData();
}
}

extern "C" {
__declspec(dllexport) void vtkDataSetMapper_SelectColorArray(void* p,const char* n) {
    if(p && n) static_cast<vtkDataSetMapper*>(p)->SelectColorArray(n);
}
}

extern "C" {
__declspec(dllexport) void vtkDataSetMapper_SetScalarRange(void* p,double lo,double hi) {
    if(p) static_cast<vtkDataSetMapper*>(p)->SetScalarRange(lo,hi);
}
}

extern "C" API void vtkDataSetMapper_SetScalarModeToUseCellFieldData(void* m) {
    if(m) static_cast<vtkDataSetMapper*>(m)->SetScalarModeToUseCellFieldData();
}

extern "C" {
API void fv_c2_mapper_lut(void* m,void* l){if(m) static_cast<vtkDataSetMapper*>(m)->SetLookupTable(static_cast<vtkLookupTable*>(l));}
}

// ForVtk diagnostic helper, not a native VTK method.
extern "C" __declspec(dllexport) int vtkDataSetMapper_ForVtkIsColorArraySelected(void* m,const char* name) {
 if (!m || !name) return 0;
 const char* selected=static_cast<vtkDataSetMapper*>(m)->GetArrayName();
 return selected && std::strcmp(selected,name)==0 ? 1 : 0;
}

extern "C" __declspec(dllexport) void vtkDataSetMapper_SetColorModeToMapScalars(void* p) {
 if(p) static_cast<vtkDataSetMapper*>(p)->SetColorModeToMapScalars();
}

extern "C" __declspec(dllexport) int vtkDataSetMapper_GetColorMode(void* p) {
 return p ? static_cast<vtkDataSetMapper*>(p)->GetColorMode() : -1;
}

extern "C" __declspec(dllexport) int vtkDataSetMapper_GetScalarMode(void* p) {
 return p ? static_cast<vtkDataSetMapper*>(p)->GetScalarMode() : -1;
}

extern "C" __declspec(dllexport) void vtkDataSetMapper_GetScalarRange(void* p,double* out) {
 if(!out) return;
 out[0]=out[1]=0.;
 if(p) { double* q=static_cast<vtkDataSetMapper*>(p)->GetScalarRange(); out[0]=q[0];out[1]=q[1]; }
}

extern "C" __declspec(dllexport) int vtkDataSetMapper_ForVtkSetFieldArrayComponent(void* p,int cell_mode,int component) {
 if(!p || cell_mode<0 || cell_mode>1 || component < -1) return 0;
 auto* m=static_cast<vtkDataSetMapper*>(p);
 if(cell_mode==1) m->SetScalarModeToUseCellFieldData();
 m->SetArrayComponent(component);
 return 1;
}

extern "C" FORVTK_API void vtkDataSetMapper_ScalarVisibilityOff(void* handle) {
    if (handle) {
        static_cast<vtkDataSetMapper*>(handle)->ScalarVisibilityOff();
    }
}

extern "C" __declspec(dllexport) int vtkDataSetMapper_GetScalarVisibility(void* p) {
    return p && static_cast<vtkDataSetMapper*>(p)->GetScalarVisibility() ? 1 : 0;
}

extern "C" __declspec(dllexport) void vtkDataSetMapper_InterpolateScalarsBeforeMappingOn(void* p) {
    if (p) static_cast<vtkDataSetMapper*>(p)->InterpolateScalarsBeforeMappingOn();
}

extern "C" __declspec(dllexport) void vtkDataSetMapper_InterpolateScalarsBeforeMappingOff(void* p) {
    if (p) static_cast<vtkDataSetMapper*>(p)->InterpolateScalarsBeforeMappingOff();
}

extern "C" __declspec(dllexport) int vtkDataSetMapper_GetInterpolateScalarsBeforeMapping(void* p) {
    return p && static_cast<vtkDataSetMapper*>(p)->GetInterpolateScalarsBeforeMapping() ? 1 : 0;
}
