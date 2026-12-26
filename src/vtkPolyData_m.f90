module vtkPolyData_m
use vtk_precision_m, only: ip, id
use vtkObjectHandle_m, only: vtkObjectHandle
use ForVtkObjectHandleABI_m, only: c_poly_insert_cell
use ForVtkObjectHandleABI_m, only: c_poly_addcell
use ForVtkObjectHandleABI_m, only: c_poly_cell_ids
use ForVtkObjectHandleABI_m, only: c_poly_cell_size
use ForVtkObjectHandleABI_m, only: c_poly_cell_type
use ForVtkObjectHandleABI_m, only: c_poly_celldata
use ForVtkObjectHandleABI_m, only: c_poly_getpoints
use ForVtkObjectHandleABI_m, only: c_poly_nc
use ForVtkObjectHandleABI_m, only: c_poly_new
use ForVtkObjectHandleABI_m, only: c_poly_np
use ForVtkObjectHandleABI_m, only: c_poly_pointdata
use ForVtkObjectHandleABI_m, only: c_poly_setcelldata
use ForVtkObjectHandleABI_m, only: c_poly_setpointdata
use ForVtkObjectHandleABI_m, only: c_poly_setpoints
use vtkPoints_m, only: vtkPoints
use vtkPointData_m, only: vtkPointData
use vtkCellData_m, only: vtkCellData
use iso_c_binding, only: c_associated,c_int,c_long_long
implicit none
private
public :: vtkPolyData
type, extends(vtkObjectHandle) :: vtkPolyData
contains
procedure :: New => poly_new
procedure :: InsertNextCell => poly_insert_cell
procedure :: SetPoints => poly_setpoints
procedure :: GetPoints => poly_getpoints
procedure :: GetNumberOfPoints => poly_np
procedure :: GetNumberOfCells => poly_nc
! ForVtk-specific convenience helper (not a native VTK method).
procedure :: ForVtkInsertNextVertex => poly_vertex
! ForVtk-specific convenience helper (not a native VTK method).
procedure :: ForVtkInsertNextLine => poly_line
! ForVtk-specific convenience helper (not a native VTK method).
procedure :: ForVtkInsertNextTriangle => poly_triangle
procedure :: GetPointData => poly_getpd
procedure :: GetCellData => poly_getcd
! ForVtk helper: deep-copy data into the dataset; not a native VTK method.
procedure :: ForVtkCopyPointData => poly_setpd
! Legacy compatibility alias (deprecated).
! ForVtk helper: deep-copy data into the dataset; not a native VTK method.
procedure :: ForVtkCopyCellData => poly_setcd
! Legacy compatibility alias (deprecated).
procedure :: GetCellType => poly_get_cell_type
procedure :: GetCellPointIds => poly_get_cell_ids
end type
contains
subroutine poly_new(this)
class(vtkPolyData),intent(inout)::this
call this%AdoptInternalHandle(c_poly_new())
end subroutine
subroutine poly_setpoints(this,p)
class(vtkPolyData),intent(inout)::this
type(vtkPoints),intent(in)::p
if(c_associated(this%GetInternalHandle()).and.c_associated(p%GetInternalHandle())) &
 call c_poly_setpoints(this%GetInternalHandle(),p%GetInternalHandle())
end subroutine
subroutine poly_getpoints(this,p)
class(vtkPolyData),intent(in)::this
type(vtkPoints),intent(inout)::p
call p%Delete()
if(c_associated(this%GetInternalHandle()))call p%AdoptInternalHandle(c_poly_getpoints(this%GetInternalHandle()))
end subroutine
function poly_np(this) result(n)
class(vtkPolyData),intent(in)::this
integer(id)::n
n=-1
if(c_associated(this%GetInternalHandle()))n=c_poly_np(this%GetInternalHandle())
end function
function poly_nc(this) result(n)
class(vtkPolyData),intent(in)::this
integer(id)::n
n=-1
if(c_associated(this%GetInternalHandle()))n=c_poly_nc(this%GetInternalHandle())
end function
! Fortran array adaptation of vtkPolyData::InsertNextCell.
! Point IDs and returned global cell IDs are zero-based; -1 means rejected.
! A VTK_POLY_LINE needs two points or more. With two, GetCellType returns VTK_LINE.
function poly_insert_cell(this, cellType, pointIds) result(n)
    class(vtkPolyData), intent(inout) :: this
    integer(ip), intent(in) :: cellType
    integer(id), intent(in) :: pointIds(:)
    integer(id) :: n

    n = -1_id
    if (.not. c_associated(this%GetInternalHandle())) return
    if (size(pointIds, kind=c_long_long) == 0) return

    n = c_poly_insert_cell(this%GetInternalHandle(), int(cellType, c_int), &
        size(pointIds, kind=c_long_long), int(pointIds,c_long_long))
end function poly_insert_cell

function poly_vertex(this,a) result(i)
class(vtkPolyData),intent(inout)::this
integer(id),intent(in)::a
integer(id)::i
i=-1
if(c_associated(this%GetInternalHandle())) &
 i=c_poly_addcell(this%GetInternalHandle(),1_c_int,int([a],c_long_long),1_c_int)
end function
function poly_line(this,a,b) result(i)
class(vtkPolyData),intent(inout)::this
integer(id),intent(in)::a,b
integer(id)::i
i=-1
if(c_associated(this%GetInternalHandle())) &
 i=c_poly_addcell(this%GetInternalHandle(),2_c_int,int([a,b],c_long_long),2_c_int)
end function
function poly_triangle(this,a,b,c) result(i)
class(vtkPolyData),intent(inout)::this
integer(id),intent(in)::a,b,c
integer(id)::i
i=-1
if(c_associated(this%GetInternalHandle())) &
 i=c_poly_addcell(this%GetInternalHandle(),3_c_int,int([a,b,c],c_long_long),3_c_int)
end function
subroutine poly_getpd(this,d)
class(vtkPolyData),intent(in)::this
type(vtkPointData),intent(inout)::d
call d%Delete()
if(c_associated(this%GetInternalHandle()))call d%AdoptInternalHandle(c_poly_pointdata(this%GetInternalHandle()))
end subroutine
subroutine poly_getcd(this,d)
class(vtkPolyData),intent(in)::this
type(vtkCellData),intent(inout)::d
call d%Delete()
if(c_associated(this%GetInternalHandle()))call d%AdoptInternalHandle(c_poly_celldata(this%GetInternalHandle()))
end subroutine
subroutine poly_setpd(this,d)
class(vtkPolyData),intent(inout)::this
type(vtkPointData),intent(in)::d
if(c_associated(this%GetInternalHandle()).and.c_associated(d%GetInternalHandle())) &
 call c_poly_setpointdata(this%GetInternalHandle(),d%GetInternalHandle())
end subroutine
subroutine poly_setcd(this,d)
class(vtkPolyData),intent(inout)::this
type(vtkCellData),intent(in)::d
if(c_associated(this%GetInternalHandle()).and.c_associated(d%GetInternalHandle())) &
 call c_poly_setcelldata(this%GetInternalHandle(),d%GetInternalHandle())
end subroutine

! ForVtk native VTK cell type and helper to retrieve 0-based point IDs.
function poly_get_cell_type(this,cellId) result(cellType)
class(vtkPolyData),intent(in)::this
integer(id),intent(in)::cellId
integer(ip)::cellType
cellType=-1_ip
if (.not.c_associated(this%GetInternalHandle())) return
cellType=c_poly_cell_type(this%GetInternalHandle(),int(cellId,c_long_long))
end function
subroutine poly_get_cell_ids(this,cellId,pointIds,status)
class(vtkPolyData),intent(in)::this
integer(id),intent(in)::cellId
integer(id),allocatable,intent(out)::pointIds(:)
integer(ip),intent(out),optional::status
integer(id)::n,got
integer(c_long_long), allocatable :: native_ids(:)
allocate(pointIds(0))
if(present(status))status=-1_ip
if (.not.c_associated(this%GetInternalHandle())) return
n=c_poly_cell_size(this%GetInternalHandle(),int(cellId,c_long_long))
if(n<0_id)return
if(n==0_id)then
 if(present(status))status=0_ip
 return
end if
deallocate(pointIds)
allocate(pointIds(n), native_ids(n))
got=c_poly_cell_ids(this%GetInternalHandle(),int(cellId,c_long_long),native_ids,int(n,c_long_long))
if(got/=n)then
 deallocate(pointIds)
 allocate(pointIds(0))
 return
end if
pointIds = int(native_ids,id)
if(present(status))status=0_ip
end subroutine
end module
