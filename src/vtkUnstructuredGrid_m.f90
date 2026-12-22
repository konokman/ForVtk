module vtkUnstructuredGrid_m
use vtk_precision_m, only: ip, id
use vtkObjectHandle_m, only: vtkObjectHandle
use ForVtkObjectHandleABI_m, only: c_grid_cell_ids
use ForVtkObjectHandleABI_m, only: c_grid_cell_size
use ForVtkObjectHandleABI_m, only: c_grid_cell_type
use ForVtkObjectHandleABI_m, only: c_grid_celldata
use ForVtkObjectHandleABI_m, only: c_grid_getpoints
use ForVtkObjectHandleABI_m, only: c_grid_insert_cell
use ForVtkObjectHandleABI_m, only: c_grid_nc
use ForVtkObjectHandleABI_m, only: c_grid_new
use ForVtkObjectHandleABI_m, only: c_grid_np
use ForVtkObjectHandleABI_m, only: c_grid_pointdata
use ForVtkObjectHandleABI_m, only: c_grid_setcelldata
use ForVtkObjectHandleABI_m, only: c_grid_setpointdata
use ForVtkObjectHandleABI_m, only: c_grid_setpoints
use ForVtkObjectHandleABI_m, only: c_grid_triangle
use vtkCellArray_m, only: vtkCellArray
use vtkPoints_m,only:vtkPoints
use vtkPointData_m,only:vtkPointData
use vtkCellData_m,only:vtkCellData
use, intrinsic :: iso_c_binding, only: c_int
use iso_c_binding,only:c_associated,c_long_long
implicit none
private
public :: vtkUnstructuredGrid
type,extends(vtkObjectHandle)::vtkUnstructuredGrid
contains
procedure :: New => grid_new
procedure :: Initialize => grid_initialize
procedure :: AllocateExact => grid_allocate_exact
procedure, private :: grid_set_cells, grid_set_types
generic :: SetCells => grid_set_cells, grid_set_types
procedure :: SetPoints => grid_set
procedure :: GetPoints => grid_get
procedure :: GetNumberOfPoints => grid_np
procedure :: GetNumberOfCells => grid_nc
procedure :: InsertNextCell => grid_insert_cell
! ForVtk-specific convenience helper (not a native VTK method).
procedure :: ForVtkInsertNextTriangle => grid_tri
procedure :: GetPointData => grid_getpd
procedure :: GetCellData => grid_getcd
! ForVtk helper: deep-copy data into the dataset; not a native VTK method.
procedure :: ForVtkCopyPointData => grid_setpd
! Legacy compatibility alias (deprecated).
! ForVtk helper: deep-copy data into the dataset; not a native VTK method.
procedure :: ForVtkCopyCellData => grid_setcd
! Legacy compatibility alias (deprecated).
procedure :: GetCellType => grid_get_cell_type
procedure :: GetCellPointIds => grid_get_cell_ids
end type

interface
    function set_types_c(g,n,types,p) result(rc) bind(C,name="vtkUnstructuredGrid_SetCells_Types")
        use iso_c_binding, only: c_ptr,c_int,c_long_long
        type(c_ptr), value :: g,p
        integer(c_long_long), value :: n
        integer(c_int), intent(in) :: types(*)
        integer(c_int) :: rc
    end function
    function set_cells_c(g,t,p) result(rc) bind(C,name="vtkUnstructuredGrid_SetCells")
        use iso_c_binding, only: c_ptr,c_int
        type(c_ptr), value :: g,p
        integer(c_int), value :: t
        integer(c_int) :: rc
    end function
    subroutine initialize_c(grid) bind(C,name="vtkUnstructuredGrid_Initialize")
        use iso_c_binding, only: c_ptr
        type(c_ptr), value :: grid
    end subroutine

    function allocate_exact_c(grid,n,size_ids) result(ok) bind(C,name="vtkUnstructuredGrid_AllocateExact")
        use iso_c_binding, only: c_ptr,c_long_long,c_int
        type(c_ptr), value :: grid
        integer(c_long_long), value :: n,size_ids
        integer(c_int) :: ok
    end function
end interface

contains
subroutine grid_set_types(this,types,cells,ok)
    class(vtkUnstructuredGrid), intent(inout) :: this
    integer(ip), intent(in) :: types(:)
    type(vtkCellArray), intent(in) :: cells
    logical, optional, intent(out) :: ok
    logical :: success

    success=set_types_c(this%GetInternalHandle(),size(types,kind=c_long_long),types, &
        cells%GetInternalHandle())==1
    if (present(ok)) then
        ok=success
    else if (.not.success) then
        error stop 'SetCells failed: check type count, widths and point IDs'
    end if
end subroutine

subroutine grid_set_cells(this,cellType,cells,ok)
    class(vtkUnstructuredGrid), intent(inout) :: this
    integer(ip), intent(in) :: cellType
    type(vtkCellArray), intent(in) :: cells
    logical, optional, intent(out) :: ok
    logical :: success

    success=set_cells_c(this%GetInternalHandle(),int(cellType,c_int),cells%GetInternalHandle())==1
    if (present(ok)) then
        ok=success
    else if (.not.success) then
        error stop 'SetCells failed: check type, cell width and point IDs'
    end if
end subroutine

subroutine grid_initialize(this)
    class(vtkUnstructuredGrid), intent(inout) :: this
    call initialize_c(this%GetInternalHandle())
end subroutine

logical function grid_allocate_exact(this,numCells,connectivitySize) result(ok)
    class(vtkUnstructuredGrid), intent(inout) :: this
    integer(id), intent(in) :: numCells,connectivitySize
    ok=allocate_exact_c(this%GetInternalHandle(),int(numCells,c_long_long), &
        int(connectivitySize,c_long_long))==1
end function

subroutine grid_new(this)
class(vtkUnstructuredGrid),intent(inout)::this
call this%AdoptInternalHandle(c_grid_new())
end subroutine
subroutine grid_set(this,pts)
class(vtkUnstructuredGrid),intent(inout)::this
type(vtkPoints),intent(in)::pts
if(c_associated(this%GetInternalHandle()).and. &
        & c_associated(pts%GetInternalHandle()))call c_grid_setpoints(this%GetInternalHandle(),pts%GetInternalHandle())
end subroutine
subroutine grid_get(this,pts)
class(vtkUnstructuredGrid),intent(in)::this
type(vtkPoints),intent(inout)::pts
call pts%Delete()
if(c_associated(this%GetInternalHandle()))call pts%AdoptInternalHandle(c_grid_getpoints(this%GetInternalHandle()))
end subroutine
function grid_np(this) result(n)
class(vtkUnstructuredGrid),intent(in)::this
integer(id)::n
n=-1
if(c_associated(this%GetInternalHandle()))n=c_grid_np(this%GetInternalHandle())
end function
function grid_nc(this) result(n)
class(vtkUnstructuredGrid),intent(in)::this
integer(id)::n
n=-1
if(c_associated(this%GetInternalHandle()))n=c_grid_nc(this%GetInternalHandle())
end function
function grid_tri(this,a,b,c) result(n)
class(vtkUnstructuredGrid),intent(inout)::this
integer(id),intent(in)::a,b,c
integer(id)::n
n=-1
if(c_associated(this%GetInternalHandle())) &
 n=c_grid_triangle(this%GetInternalHandle(),int(a,c_long_long),int(b,c_long_long),int(c,c_long_long))
end function
function grid_insert_cell(this,cellType,pointIds) result(n)
    class(vtkUnstructuredGrid), intent(inout) :: this
    integer(ip), intent(in) :: cellType
    integer(id), intent(in) :: pointIds(:)
    integer(id) :: n

    n = -1_id
    if (.not. c_associated(this%GetInternalHandle())) return
    if (size(pointIds) == 0) return
    n = c_grid_insert_cell(this%GetInternalHandle(), int(cellType, c_int), &
        size(pointIds, kind=c_long_long), int(pointIds,c_long_long))
end function grid_insert_cell

subroutine grid_getpd(this,d)
class(vtkUnstructuredGrid),intent(in)::this
type(vtkPointData),intent(inout)::d
call d%Delete()
if(c_associated(this%GetInternalHandle()))call d%AdoptInternalHandle(c_grid_pointdata(this%GetInternalHandle()))
end subroutine
subroutine grid_getcd(this,d)
class(vtkUnstructuredGrid),intent(in)::this
type(vtkCellData),intent(inout)::d
call d%Delete()
if(c_associated(this%GetInternalHandle()))call d%AdoptInternalHandle(c_grid_celldata(this%GetInternalHandle()))
end subroutine
subroutine grid_setpd(this,d)
class(vtkUnstructuredGrid),intent(inout)::this
type(vtkPointData),intent(in)::d
if(c_associated(this%GetInternalHandle()).and.c_associated(d%GetInternalHandle())) &
 call c_grid_setpointdata(this%GetInternalHandle(),d%GetInternalHandle())
end subroutine
subroutine grid_setcd(this,d)
class(vtkUnstructuredGrid),intent(inout)::this
type(vtkCellData),intent(in)::d
if(c_associated(this%GetInternalHandle()).and.c_associated(d%GetInternalHandle())) &
 call c_grid_setcelldata(this%GetInternalHandle(),d%GetInternalHandle())
end subroutine

! ForVtk native VTK cell type and helper to retrieve 0-based point IDs.
function grid_get_cell_type(this,cellId) result(cellType)
class(vtkUnstructuredGrid),intent(in)::this
integer(id),intent(in)::cellId
integer(ip)::cellType
cellType=-1_ip
if (.not.c_associated(this%GetInternalHandle())) return
cellType=c_grid_cell_type(this%GetInternalHandle(),int(cellId,c_long_long))
end function
subroutine grid_get_cell_ids(this,cellId,pointIds,status)
class(vtkUnstructuredGrid),intent(in)::this
integer(id),intent(in)::cellId
integer(id),allocatable,intent(out)::pointIds(:)
integer(ip),intent(out),optional::status
integer(id)::n,got
integer(c_long_long), allocatable :: native_ids(:)
allocate(pointIds(0))
if(present(status))status=-1_ip
if (.not.c_associated(this%GetInternalHandle())) return
n=c_grid_cell_size(this%GetInternalHandle(),int(cellId,c_long_long))
if(n<0_id)return
if(n==0_id)then
 if(present(status))status=0_ip
 return
end if
deallocate(pointIds)
allocate(pointIds(n), native_ids(n))
got=c_grid_cell_ids(this%GetInternalHandle(),int(cellId,c_long_long),native_ids,int(n,c_long_long))
if(got/=n)then
 deallocate(pointIds)
 allocate(pointIds(0))
 return
end if
pointIds = int(native_ids,id)
if(present(status))status=0_ip
end subroutine
end module
