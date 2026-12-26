#include <vtkPolyData.h>
#include <vtkCellType.h>
#include <limits>
#include <vector>
#include <vtkPoints.h>
#include <vtkCell.h>
#include <vtkCellArray.h>
#include <vtkNew.h>
#include <vtkPointData.h>
#include <vtkCellData.h>

// Native vtkPolyData bridge; existing C ABI and ownership are retained.
extern "C" {
#define API __declspec(dllexport)
API void* fv_poly_new(){return vtkPolyData::New();}
API void fv_poly_setpoints(void* g,void* p){
    if (!g || !p) return;
    static_cast<vtkPolyData*>(g)->SetPoints(static_cast<vtkPoints*>(p));
}
API void* fv_poly_getpoints(void* g){
    if (!g) return nullptr;
    auto* p = static_cast<vtkPolyData*>(g)->GetPoints();
    if (!p) return nullptr;
    p->Register(nullptr);
    return p;
}
API long long fv_poly_np(void* g){return g?static_cast<vtkPolyData*>(g)->GetNumberOfPoints():-1;}
API long long fv_poly_nc(void* g){return g?static_cast<vtkPolyData*>(g)->GetNumberOfCells():-1;}
// Cell insertion uses vtkPolyData's separate vertex/line/polygon arrays.
// Return local index in the selected cell array; not the global vtkPolyData cell ID.
API long long fv_poly_addcell(void* g,int kind,const long long* ids,int n){
    if (!g || !ids || kind < 1 || kind > 3 || n != kind) return -1;
    auto* p = static_cast<vtkPolyData*>(g);
    for (int k = 0; k < n; ++k) {
        if (ids[k] < 0 || ids[k] >= p->GetNumberOfPoints()) return -1;
    }
    vtkIdType vtkIds[3] = {};
    for (int k = 0; k < n; ++k) vtkIds[k] = static_cast<vtkIdType>(ids[k]);

    auto* cells = kind == 1 ? p->GetVerts() : kind == 2 ? p->GetLines() : p->GetPolys();
    // Invalidate cached global cell IDs and point-to-cell links before editing.
    p->DeleteLinks();
    p->DeleteCells();
    vtkNew<vtkCellArray> fresh;
    if (!cells || cells->GetNumberOfCells() == 0) {
        // Empty getters can return VTK's shared dummy array. Never mutate it.
        cells = fresh.GetPointer();
        if (kind == 1) p->SetVerts(cells);
        else if (kind == 2) p->SetLines(cells);
        else p->SetPolys(cells);
    }
    const vtkIdType index = cells->InsertNextCell(n, vtkIds);
    cells->Modified();
    p->Modified();
    return static_cast<long long>(index);
}
// Array adaptation: append to the appropriate native cell array.
// Existing helper ABI retains its historical local-index semantics.
API long long fv_poly_insert_cell(void* g, int type, long long count,
                                  const long long* ids) {
    if (!g || !ids || count <= 0 ||
        count > (std::numeric_limits<vtkIdType>::max)()) return -1;
    auto* p = static_cast<vtkPolyData*>(g);
    int group = -1;
    switch (type) {
        case VTK_VERTEX: if (count == 1) group = 0; break;
        case VTK_POLY_VERTEX: if (count >= 2) group = 0; break;
        case VTK_LINE: if (count == 2) group = 1; break;
        // vtkPolyData derives the type from the size, so two points read back as VTK_LINE.
        case VTK_POLY_LINE: if (count >= 2) group = 1; break;
        case VTK_TRIANGLE: if (count == 3) group = 2; break;
        case VTK_QUAD: if (count == 4) group = 2; break;
        case VTK_POLYGON: if (count >= 5) group = 2; break;
        case VTK_TRIANGLE_STRIP: if (count >= 3) group = 3; break;
        default: break;
    }
    if (group < 0) return -1;
    // Require canonical VTK group order to avoid shifting existing global IDs
    // and invalidating associated CellData tuples.
    vtkIdType counts[] = {p->GetNumberOfVerts(), p->GetNumberOfLines(),
                          p->GetNumberOfPolys(), p->GetNumberOfStrips()};
    for (int i = group + 1; i < 4; ++i) if (counts[i] != 0) return -1;
    try {
        std::vector<vtkIdType> nativeIds;
        for (long long i = 0; i < count; ++i) {
            if (ids[i] < 0 || ids[i] >= p->GetNumberOfPoints()) return -1;
            nativeIds.push_back(static_cast<vtkIdType>(ids[i]));
        }
        auto* cells = group == 0 ? p->GetVerts() : group == 1 ? p->GetLines() :
                      group == 2 ? p->GetPolys() : p->GetStrips();
        p->DeleteLinks();
        p->DeleteCells();
        vtkNew<vtkCellArray> fresh;
        if (!cells || counts[group] == 0) {
            cells = fresh.GetPointer();
            if (group == 0) p->SetVerts(cells);
            else if (group == 1) p->SetLines(cells);
            else if (group == 2) p->SetPolys(cells);
            else p->SetStrips(cells);
        }
        const auto local = cells->InsertNextCell(static_cast<vtkIdType>(count), nativeIds.data());
        cells->Modified();
        p->Modified();
        vtkIdType global = local;
        for (int i = 0; i < group; ++i) global += counts[i];
        return static_cast<long long>(global);
    } catch (...) {
        return -1;
    }
}

// vtkPolyData cell topology extraction (global VTK cell IDs).
API long long fv_poly_cell_size(void* poly, long long cellId) {
    if (!poly || cellId < 0) return -1;
    auto* p = static_cast<vtkPolyData*>(poly);
    if (cellId >= p->GetNumberOfCells()) return -1;
    auto* cell = p->GetCell(static_cast<vtkIdType>(cellId));
    return cell ? static_cast<long long>(cell->GetNumberOfPoints()) : -1;
}
API int fv_poly_cell_type(void* poly, long long cellId) {
    if (!poly || cellId < 0) return -1;
    auto* p = static_cast<vtkPolyData*>(poly);
    if (cellId >= p->GetNumberOfCells()) return -1;
    return p->GetCellType(static_cast<vtkIdType>(cellId));
}
API long long fv_poly_cell_ids(void* poly, long long cellId, long long* ids, long long capacity) {
    if (!poly || !ids || cellId < 0 || capacity < 0) return -1;
    auto* p = static_cast<vtkPolyData*>(poly);
    if (cellId >= p->GetNumberOfCells()) return -1;
    auto* cell = p->GetCell(static_cast<vtkIdType>(cellId));
    if (!cell || cell->GetNumberOfPoints() > capacity) return -1;
    const auto n = cell->GetNumberOfPoints();
    for (vtkIdType i = 0; i < n; ++i)
        ids[i] = static_cast<long long>(cell->GetPointId(i));
    return static_cast<long long>(n);
}
API void* fv_poly_pointdata(void* g){if(!g)return nullptr;auto d=static_cast<vtkPolyData*>(g)->GetPointData();if(!d)return nullptr;d->Register(nullptr);return d;}
API void* fv_poly_celldata(void* g){if(!g)return nullptr;auto d=static_cast<vtkPolyData*>(g)->GetCellData();if(!d)return nullptr;d->Register(nullptr);return d;}
API void fv_poly_setpointdata(void* g,void* d){if(!g||!d)return;auto p=static_cast<vtkPolyData*>(g);p->GetPointData()->DeepCopy(static_cast<vtkPointData*>(d));p->Modified();}
API void fv_poly_setcelldata(void* g,void* d){if(!g||!d)return;auto p=static_cast<vtkPolyData*>(g);p->GetCellData()->DeepCopy(static_cast<vtkCellData*>(d));p->Modified();}
#undef API
}
