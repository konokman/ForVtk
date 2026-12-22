#include <vector>
#include <vtkCell.h>
#include <vtkCellType.h>
#include <vtkPoints.h>
#include <vtkUnstructuredGrid.h>
#include <vtkPointData.h>
#include <vtkCellData.h>

// Native grid bridge: preserve existing ABI and reference ownership.
extern "C" {
#define API __declspec(dllexport)
API void* fv_grid_new(){return vtkUnstructuredGrid::New();}
API void fv_grid_setpoints(void* g,void* p){
    if (!g || !p) return;
    static_cast<vtkUnstructuredGrid*>(g)->SetPoints(static_cast<vtkPoints*>(p));
}
API void* fv_grid_getpoints(void* g){
    if (!g) return nullptr;
    auto* p = static_cast<vtkUnstructuredGrid*>(g)->GetPoints();
    if (!p) return nullptr;
    p->Register(nullptr);
    return p;
}
API long long fv_grid_np(void* g){return g?static_cast<vtkUnstructuredGrid*>(g)->GetNumberOfPoints():-1;}
API long long fv_grid_nc(void* g){return g?static_cast<vtkUnstructuredGrid*>(g)->GetNumberOfCells():-1;}
API long long fv_grid_triangle(void* g,long long a,long long b,long long c){
 if(!g)return -1;auto p=static_cast<vtkUnstructuredGrid*>(g);auto n=p->GetNumberOfPoints();
 if(a<0||b<0||c<0||a>=n||b>=n||c>=n)return -1;
 vtkIdType ids[3]={a,b,c};return p->InsertNextCell(VTK_TRIANGLE,3,ids);
}
// read vtkUnstructuredGrid cells in global cell order.
API long long fv_grid_cell_size(void* grid, long long cellId) {
    if (!grid || cellId < 0) return -1;
    auto* g = static_cast<vtkUnstructuredGrid*>(grid);
    if (cellId >= g->GetNumberOfCells()) return -1;
    auto* cell = g->GetCell(static_cast<vtkIdType>(cellId));
    return cell ? static_cast<long long>(cell->GetNumberOfPoints()) : -1;
}
API int fv_grid_cell_type(void* grid, long long cellId) {
    if (!grid || cellId < 0) return -1;
    auto* g = static_cast<vtkUnstructuredGrid*>(grid);
    if (cellId >= g->GetNumberOfCells()) return -1;
    return g->GetCellType(static_cast<vtkIdType>(cellId));
}
API long long fv_grid_cell_ids(void* grid, long long cellId, long long* ids, long long capacity) {
    if (!grid || !ids || cellId < 0 || capacity < 0) return -1;
    auto* g = static_cast<vtkUnstructuredGrid*>(grid);
    if (cellId >= g->GetNumberOfCells()) return -1;
    auto* cell = g->GetCell(static_cast<vtkIdType>(cellId));
    if (!cell || cell->GetNumberOfPoints() > capacity) return -1;
    const auto n = cell->GetNumberOfPoints();
    for (vtkIdType i = 0; i < n; ++i)
        ids[i] = static_cast<long long>(cell->GetPointId(i));
    return static_cast<long long>(n);
}
API long long fv_grid_insert_cell(void* g, int cellType, long long count, const long long* ids) {
    if (!g || !ids || count <= 0) return -1;
    auto* grid = static_cast<vtkUnstructuredGrid*>(g);
    const vtkIdType nPoints = grid->GetNumberOfPoints();
    for (long long i = 0; i < count; ++i) {
        if (ids[i] < 0 || ids[i] >= nPoints) return -1;
    }
    if (cellType <= 0 || cellType > 255) return -1;
    std::vector<vtkIdType> pointIds(ids, ids + count);
    return grid->InsertNextCell(cellType, static_cast<vtkIdType>(count), pointIds.data());
}
API void* fv_grid_pointdata(void* g){
 if(!g)return nullptr;
 auto* p=static_cast<vtkUnstructuredGrid*>(g)->GetPointData();
 if(!p)return nullptr;
 // The caller owns one additional VTK reference, released by vtkPointData%Delete().
 p->Register(nullptr);
 return p;
}
API void* fv_grid_celldata(void* g){
 if(!g)return nullptr;
 auto* p=static_cast<vtkUnstructuredGrid*>(g)->GetCellData();
 if(!p)return nullptr;
 p->Register(nullptr); // Caller releases its extra reference through Delete()
 return p;
}
API void fv_grid_setpointdata(void* g,void* d){
 if(!g||!d)return;
 auto* target=static_cast<vtkUnstructuredGrid*>(g)->GetPointData();
 auto* source=static_cast<vtkPointData*>(d);
 if(target!=source)target->DeepCopy(source);
 static_cast<vtkUnstructuredGrid*>(g)->Modified();
}
API void fv_grid_setcelldata(void* g,void* d){
 if(!g||!d)return;
 auto* target=static_cast<vtkUnstructuredGrid*>(g)->GetCellData();
 auto* source=static_cast<vtkCellData*>(d);
 if(target!=source)target->DeepCopy(source);
 static_cast<vtkUnstructuredGrid*>(g)->Modified();
}
#undef API
}

#include <limits>
extern "C" __declspec(dllexport) void vtkUnstructuredGrid_Initialize(void* grid)
{
    if (grid) static_cast<vtkUnstructuredGrid*>(grid)->Initialize();
}

extern "C" __declspec(dllexport) int vtkUnstructuredGrid_AllocateExact(
    void* grid, long long numCells, long long connectivitySize)
{
    // Reserve space for the final offset as well as the cell ids.
    constexpr auto limit = (std::numeric_limits<vtkIdType>::max)() / sizeof(vtkIdType);
    if (!grid || numCells < 0 || connectivitySize < 0 ||
        static_cast<unsigned long long>(numCells) >= limit ||
        static_cast<unsigned long long>(connectivitySize) > limit) return 0;
    try {
        return static_cast<vtkUnstructuredGrid*>(grid)->AllocateExact(
            static_cast<vtkIdType>(numCells), static_cast<vtkIdType>(connectivitySize)) ? 1 : 0;
    } catch (...) { return 0; }
}

#include <vtkCellArray.h>
namespace {
vtkIdType linearWidth(int type)
{
    vtkIdType width;
    switch (type) {
        case VTK_VERTEX: width=1; break;
        case VTK_LINE: width=2; break;
        case VTK_TRIANGLE: width=3; break;
        case VTK_PIXEL: case VTK_QUAD: case VTK_TETRA: width=4; break;
        case VTK_PYRAMID: width=5; break;
        case VTK_WEDGE: width=6; break;
        case VTK_VOXEL: case VTK_HEXAHEDRON: width=8; break;
        default: return 0;
    }
    return width;
}

bool validCells(vtkUnstructuredGrid* grid, vtkCellArray* cells, int type, const int* types)
{
    if (!grid || !cells || !cells->IsValid()) return false;
    const auto np=grid->GetNumberOfPoints();
    if (!types && !linearWidth(type)) return false;
    for (vtkIdType i=0; i<cells->GetNumberOfCells(); ++i) {
        const auto width=linearWidth(types ? types[i] : type);
        if (!width) return false;
        vtkIdType n=0;
        const vtkIdType* ids=nullptr;
        cells->GetCellAtId(i,n,ids);
        if (n!=width || !ids) return false;
        for (vtkIdType k=0; k<n; ++k)
            if (ids[k]<0 || ids[k]>=np) return false;
    }
    return true;
}
}

extern "C" __declspec(dllexport) int vtkUnstructuredGrid_SetCells(void* g, int type, void* p)
{
    auto* grid=static_cast<vtkUnstructuredGrid*>(g);
    auto* cells=static_cast<vtkCellArray*>(p);
    try {
        if (!validCells(grid,cells,type,nullptr)) return 0;
        grid->SetCells(type,cells);
        return 1;
    } catch (...) { return 0; }
}

extern "C" __declspec(dllexport) int vtkUnstructuredGrid_SetCells_Types(
    void* g, long long count, const int* types, void* p)
{
    auto* grid=static_cast<vtkUnstructuredGrid*>(g);
    auto* cells=static_cast<vtkCellArray*>(p);
    if (!grid || !cells || count<0 || count!=cells->GetNumberOfCells() || (count && !types)) return 0;
    try {
        if (count==0) {
            grid->SetCells(VTK_VERTEX,cells);
            return 1;
        }
        if (!validCells(grid,cells,0,types)) return 0;
        // VTK accepts int*. Keep the Fortran input read-only.
        std::vector<int> native(types,types+count);
        grid->SetCells(native.data(),cells);
        return 1;
    } catch (...) { return 0; }
}
