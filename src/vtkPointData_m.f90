module vtkPointData_m
use vtk_precision_m, only: ip
use iso_c_binding, only: c_signed_char
use vtkObjectHandle_m, only: vtkObjectHandle
use ForVtkObjectHandleABI_m, only: c_data_add
use ForVtkObjectHandleABI_m, only: c_data_new
use ForVtkObjectHandleABI_m, only: c_data_scalars
use vtkUnsignedCharArray_m, only: vtkUnsignedCharArray
use vtkDoubleArray_m,only:vtkDoubleArray
use vtkDataArray_m,only:vtkDataArray
use vtkStringArray_m, only: vtkStringArray
use vtk_generic_array_abi_m,only: c_generic_get_array
use vtkAbstractArray_m, only: ForVtkGetStringArrayFromFieldData
use iso_c_binding,only:c_associated,c_null_char,c_ptr,c_char,c_int
use vtk_generic_array_abi_m, only: remove_name_c, remove_index_c
implicit none
private
public :: vtkPointData
type,extends(vtkObjectHandle)::vtkPointData
contains
procedure :: New => data_new
procedure, private :: AddDoubleArray => data_add
procedure, private :: AddStringArray => data_add_string
procedure, private :: AddBytes => add_bytes
generic :: AddArray => AddDoubleArray, AddStringArray, AddBytes
procedure, private :: remove_name, remove_index
generic :: RemoveArray => remove_name, remove_index
procedure :: GetNumberOfArrays => data_number_of_arrays
procedure :: GetArrayName => data_array_name
procedure, private :: GetDoubleArray => data_get
procedure, private :: GetGenericArray => data_get_generic
procedure, private :: GetIndexedArray => data_get_indexed
generic :: GetArray => GetDoubleArray, GetGenericArray, GetIndexedArray
procedure :: GetAbstractArray => data_get_abstract
procedure :: SetScalars => data_setscalars
procedure :: SetActiveScalars => data_set_active_scalars
end type

interface
    function c_get_indexed(p, index) bind(C, name="fv_datasetattributes_get_array_index") result(q)
        import c_ptr, c_int
        type(c_ptr), value :: p
        integer(c_int), value :: index
        type(c_ptr) :: q
    end function
end interface

interface
    function c_data_get_double_exact(field, name) result(array) bind(C, name="fv_data_get_double_exact")
        use iso_c_binding, only: c_ptr, c_char
        type(c_ptr), value :: field
        character(kind=c_char), intent(in) :: name(*)
        type(c_ptr) :: array
    end function
end interface

interface
    integer(c_int) function c_add_string(field, array) bind(C, name="fv_br_add_string")
        import :: c_ptr, c_int
        type(c_ptr), value :: field, array
    end function
end interface

interface
 integer(c_int) function vtkPointData_SetActiveScalars(p,name) bind(C,name="vtkPointData_SetActiveScalars")
  import :: c_ptr,c_char,c_int
  type(c_ptr),value :: p
  character(kind=c_char),intent(in) :: name(*)
 end function
end interface
interface
 integer(c_int) function vtkDataSetAttributes_GetNumberOfArrays(p) bind(C,name="vtkDataSetAttributes_GetNumberOfArrays")
  import :: c_ptr,c_int
  type(c_ptr),value :: p
 end function
 integer(c_int) function vtkDataSetAttributes_GetArrayName(p,idx,buf,capacity) bind(C,name="vtkDataSetAttributes_GetArrayName")
  import :: c_ptr,c_int,c_signed_char
  type(c_ptr),value :: p
  integer(c_int),value :: idx,capacity
  integer(c_signed_char),intent(out) :: buf(*)
 end function
end interface

interface
    function add_bytes_c(p,a) result(idx) bind(C,name="vtkDataSetAttributes_AddUnsignedCharArray")
        import c_ptr,c_int
        type(c_ptr), value :: p,a
        integer(c_int) :: idx
    end function
end interface
contains
function add_bytes(this,array) result(idx)
    class(vtkPointData), intent(inout) :: this
    type(vtkUnsignedCharArray), intent(in) :: array
    integer(ip) :: idx
    idx=int(add_bytes_c(this%GetInternalHandle(),array%GetInternalHandle()),ip)
end function
subroutine data_new(this)
class(vtkPointData),intent(inout)::this
call this%AdoptInternalHandle(c_data_new(1))
end subroutine
subroutine remove_name(this, name, ok)
    class(vtkPointData), intent(inout) :: this
    character(*), intent(in) :: name
    logical, optional, intent(out) :: ok
    integer(c_int) :: status

    status = remove_name_c(this%GetInternalHandle(), trim(name)//c_null_char)
    if (present(ok)) ok = status == 1
end subroutine

subroutine remove_index(this, index, ok)
    class(vtkPointData), intent(inout) :: this
    integer(ip), intent(in) :: index
    logical, optional, intent(out) :: ok
    integer(c_int) :: status

    status = remove_index_c(this%GetInternalHandle(), int(index,c_int))
    if (present(ok)) ok = status == 1
end subroutine

function data_add(this,a) result(n)
class(vtkPointData),intent(inout)::this
type(vtkDoubleArray),intent(in)::a
integer(ip)::n
n=-1
if(c_associated(this%GetInternalHandle()).and.c_associated(a%GetInternalHandle())) &
 n=c_data_add(this%GetInternalHandle(),a%GetInternalHandle())
end function
function data_add_string(this, array) result(index)
    class(vtkPointData), intent(inout) :: this
    type(vtkStringArray), intent(in) :: array
    integer(ip) :: index
    index = -1
    if (.not. c_associated(this%GetInternalHandle())) return
    if (.not. c_associated(array%GetInternalHandle())) return
    index = c_add_string(this%GetInternalHandle(), array%GetInternalHandle())
end function

subroutine data_get(this,name,a)
class(vtkPointData),intent(in)::this
character(*),intent(in)::name
type(vtkDoubleArray),intent(inout)::a
call a%Delete()
if(c_associated(this%GetInternalHandle()))call a%AdoptInternalHandle(c_data_get_double_exact(this%GetInternalHandle(), &
        & trim(name)//c_null_char))
end subroutine
subroutine data_get_indexed(this, index, array)
    class(vtkPointData), intent(in) :: this
    integer(ip), intent(in) :: index
    type(vtkDataArray), intent(inout) :: array

    call array%Delete()
    if (c_associated(this%GetInternalHandle())) &
        call array%AdoptInternalHandle(c_get_indexed(this%GetInternalHandle(), int(index, c_int)))
end subroutine

subroutine data_get_generic(this,name,a)
class(vtkPointData),intent(in)::this
character(*),intent(in)::name
type(vtkDataArray),intent(inout)::a
call a%Delete()
if(c_associated(this%GetInternalHandle()))call a%AdoptInternalHandle(c_generic_get_array(this%GetInternalHandle(), &
        & trim(name)//c_null_char))
end subroutine
! VTK-style abstract-array access; vtkStringArray is the supported output type.
subroutine data_get_abstract(this, name, array)
    class(vtkPointData), intent(in) :: this
    character(*), intent(in) :: name
    type(vtkStringArray), intent(inout) :: array

    call ForVtkGetStringArrayFromFieldData(this, name, array)
end subroutine

subroutine data_setscalars(this,a,ok)
class(vtkPointData),intent(inout)::this
type(vtkDoubleArray),intent(in)::a
logical,intent(out)::ok
ok=.false.
if(c_associated(this%GetInternalHandle()).and.c_associated(a%GetInternalHandle())) &
 ok=c_data_scalars(this%GetInternalHandle(),a%GetInternalHandle())==1
end subroutine
subroutine data_set_active_scalars(this,name,ok)
class(vtkPointData),intent(inout)::this
character(*),intent(in)::name
logical,intent(out)::ok
ok=.false.
if(c_associated(this%GetInternalHandle())) &
 ok=vtkPointData_SetActiveScalars(this%GetInternalHandle(),trim(name)//c_null_char)>=0
end subroutine

function data_number_of_arrays(this) result(n)
 class(vtkPointData),intent(in) :: this
 integer(ip) :: n
 n=0
 if(c_associated(this%GetInternalHandle())) n=vtkDataSetAttributes_GetNumberOfArrays(this%GetInternalHandle())
end function
function data_array_name(this,index) result(name)
 class(vtkPointData),intent(in) :: this
 integer(ip),intent(in) :: index
 character(:),allocatable :: name
 integer(c_signed_char) :: bytes(1024)
 integer(ip) :: n,i
 name=''
 if(.not.c_associated(this%GetInternalHandle())) return
 if(index<0.or.index>=this%GetNumberOfArrays()) return
 bytes=0
 n=vtkDataSetAttributes_GetArrayName(this%GetInternalHandle(),int(index,c_int),bytes,1024_c_int)
 if(n<=0.or.n>=1024) return
 do i=1,n
  name=name//achar(iand(int(bytes(i)),255))
 enddo
end function
end module
