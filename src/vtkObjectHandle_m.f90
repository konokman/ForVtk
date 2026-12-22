module ForVtkObjectHandleABI_m
! Internal ForVtk ABI; not a supported application API.
use iso_c_binding
implicit none
private
public :: c_delete, c_points_new,c_points_insert,c_points_get,c_points_set,c_points_count
public :: c_grid_insert_cell
public :: c_grid_cell_size,c_grid_cell_type,c_grid_cell_ids
public :: c_poly_cell_size,c_poly_cell_type,c_poly_cell_ids
public :: c_grid_new,c_grid_setpoints,c_grid_getpoints,c_grid_np,c_grid_nc,c_grid_triangle
public :: c_reader_new,c_reader_file,c_reader_update,c_reader_output
public :: c_writer_new,c_writer_file,c_writer_input,c_writer_write
public :: c_double_new,c_double_name,c_double_components,c_double_getcomponents,c_double_getntuples
public :: c_double_insert,c_double_get,c_double_set,c_grid_pointdata,c_grid_celldata
public :: c_grid_setpointdata,c_grid_setcelldata,c_data_new,c_data_add,c_data_get,c_data_scalars
public :: c_poly_new,c_poly_setpoints,c_poly_getpoints,c_poly_np,c_poly_nc
public :: c_poly_insert_cell
public :: c_poly_addcell,c_poly_pointdata,c_poly_celldata,c_poly_setpointdata,c_poly_setcelldata
public :: c_poly_reader_new,c_poly_reader_file,c_poly_reader_update,c_poly_reader_output
public :: c_poly_writer_new,c_poly_writer_file,c_poly_writer_input,c_poly_writer_write
public :: c_struct_get_dimensions
public :: c_struct_new,c_struct_dimensions,c_struct_origin,c_struct_spacing,c_struct_setpoints
public :: c_struct_getpoints,c_struct_np,c_struct_nc,c_struct_pointdata,c_struct_celldata
public :: c_struct_setpointdata,c_struct_setcelldata,c_struct_setcoords,c_struct_getcoords
public :: c_struct_reader_new,c_struct_reader_file,c_struct_reader_update,c_struct_reader_output
public :: c_struct_writer_new,c_struct_writer_file,c_struct_writer_input,c_struct_writer_write
public :: c_register, c_object_modified, c_object_mtime
interface
    subroutine c_object_modified(p) bind(C, name="vtkObject_Modified")
        import c_ptr
        type(c_ptr), value :: p
    end subroutine

    function c_object_mtime(p) result(stamp) bind(C, name="vtkObject_GetMTime")
        import c_ptr, c_long_long
        type(c_ptr), value :: p
        integer(c_long_long) :: stamp
    end function
 subroutine c_register(p) bind(c,name="fv_register")
 import c_ptr
 type(c_ptr),value::p
 end subroutine
 subroutine c_delete(p) bind(c,name="fv_delete")
 import c_ptr
 type(c_ptr),value::p
 end subroutine
 function c_points_new() bind(c,name="fv_points_new") result(p)
 import c_ptr
 type(c_ptr)::p
 end function
 function c_points_insert(p,x) bind(c,name="fv_points_insert") result(n)
 import c_ptr,c_double,c_long_long
 type(c_ptr),value::p
 real(c_double),intent(in)::x(3)
 integer(c_long_long)::n
 end function
 function c_points_get(p,i,x) bind(c,name="fv_points_get") result(ok)
 import c_ptr,c_double,c_long_long,c_int
 type(c_ptr),value::p
 integer(c_long_long),value::i
 real(c_double),intent(out)::x(3)
 integer(c_int)::ok
 end function
 function c_points_set(p,i,x) bind(c,name="fv_points_set") result(ok)
 import c_ptr,c_double,c_long_long,c_int
 type(c_ptr),value::p
 integer(c_long_long),value::i
 real(c_double),intent(in)::x(3)
 integer(c_int)::ok
 end function
 function c_points_count(p) bind(c,name="fv_points_count") result(n)
 import c_ptr,c_long_long
 type(c_ptr),value::p
 integer(c_long_long)::n
 end function
 function c_grid_new() bind(c,name="fv_grid_new") result(p)
 import c_ptr
 type(c_ptr)::p
 end function
 subroutine c_grid_setpoints(g,p) bind(c,name="fv_grid_setpoints")
 import c_ptr
 type(c_ptr),value::g,p
 end subroutine
 function c_grid_getpoints(g) bind(c,name="fv_grid_getpoints") result(p)
 import c_ptr
 type(c_ptr),value::g
 type(c_ptr)::p
 end function
 function c_grid_np(g) bind(c,name="fv_grid_np") result(n)
 import c_ptr,c_long_long
 type(c_ptr),value::g
 integer(c_long_long)::n
 end function
 function c_grid_nc(g) bind(c,name="fv_grid_nc") result(n)
 import c_ptr,c_long_long
 type(c_ptr),value::g
 integer(c_long_long)::n
 end function
 function c_grid_triangle(g,a,b,c) bind(c,name="fv_grid_triangle") result(n)
 import c_ptr,c_long_long
 type(c_ptr),value::g
 integer(c_long_long),value::a,b,c
 integer(c_long_long)::n
 end function
 function c_poly_insert_cell(g,cellType,count,ids) bind(c,name="fv_poly_insert_cell") result(n)
    import c_ptr,c_int,c_long_long
    type(c_ptr), value :: g
    integer(c_int), value :: cellType
    integer(c_long_long), value :: count
    integer(c_long_long), intent(in) :: ids(*)
    integer(c_long_long) :: n
 end function
 function c_grid_insert_cell(g,cellType,count,ids) bind(c,name="fv_grid_insert_cell") result(n)
 import c_ptr,c_int,c_long_long
 type(c_ptr),value::g
 integer(c_int),value::cellType
 integer(c_long_long),value::count
 integer(c_long_long),intent(in)::ids(*)
 integer(c_long_long)::n
 end function
 function c_reader_new() bind(c,name="fv_reader_new") result(p)
 import c_ptr
 type(c_ptr)::p
 end function
 subroutine c_reader_file(p,s) bind(c,name="fv_reader_file")
 import c_ptr,c_char
 type(c_ptr),value::p
 character(c_char),intent(in)::s(*)
 end subroutine
 function c_reader_update(p) bind(c,name="fv_reader_update") result(ok)
 import c_ptr,c_int
 type(c_ptr),value::p
 integer(c_int)::ok
 end function
 function c_reader_output(p) bind(c,name="fv_reader_output") result(g)
 import c_ptr
 type(c_ptr),value::p
 type(c_ptr)::g
 end function
 function c_writer_new() bind(c,name="fv_writer_new") result(p)
 import c_ptr
 type(c_ptr)::p
 end function
 subroutine c_writer_file(p,s) bind(c,name="fv_writer_file")
 import c_ptr,c_char
 type(c_ptr),value::p
 character(c_char),intent(in)::s(*)
 end subroutine
 subroutine c_writer_input(p,g) bind(c,name="fv_writer_input")
 import c_ptr
 type(c_ptr),value::p,g
 end subroutine
 function c_writer_write(p) bind(c,name="fv_writer_write") result(ok)
 import c_ptr,c_int
 type(c_ptr),value::p
 integer(c_int)::ok
 end function

 function c_double_new() bind(c,name="fv_double_new") result(p)
 import c_ptr
 type(c_ptr)::p
 end function
 subroutine c_double_name(p,s) bind(c,name="fv_double_name")
 import c_ptr,c_char
 type(c_ptr),value::p
 character(c_char),intent(in)::s(*)
 end subroutine
 subroutine c_double_components(p,n) bind(c,name="fv_double_components")
 import c_ptr,c_int
 type(c_ptr),value::p
 integer(c_int),value::n
 end subroutine
 function c_double_getcomponents(p) bind(c,name="fv_double_getcomponents") result(n)
 import c_ptr,c_int
 type(c_ptr),value::p
 integer(c_int)::n
 end function
 function c_double_getntuples(p) bind(c,name="fv_double_getntuples") result(n)
 import c_ptr,c_long_long
 type(c_ptr),value::p
 integer(c_long_long)::n
 end function
 function c_double_insert(p,x,n) bind(c,name="fv_double_insert") result(i)
 import c_ptr,c_double,c_int,c_long_long
 type(c_ptr),value::p
 real(c_double),intent(in)::x(*)
 integer(c_int),value::n
 integer(c_long_long)::i
 end function
 function c_double_get(p,i,x,n) bind(c,name="fv_double_get") result(ok)
 import c_ptr,c_double,c_int,c_long_long
 type(c_ptr),value::p
 integer(c_long_long),value::i
 real(c_double),intent(out)::x(*)
 integer(c_int),value::n
 integer(c_int)::ok
 end function
 function c_double_set(p,i,x,n) bind(c,name="fv_double_set") result(ok)
 import c_ptr,c_double,c_int,c_long_long
 type(c_ptr),value::p
 integer(c_long_long),value::i
 real(c_double),intent(in)::x(*)
 integer(c_int),value::n
 integer(c_int)::ok
 end function
 function c_grid_pointdata(g) bind(c,name="fv_grid_pointdata") result(p)
 import c_ptr
 type(c_ptr),value::g
 type(c_ptr)::p
 end function
 function c_grid_celldata(g) bind(c,name="fv_grid_celldata") result(p)
 import c_ptr
 type(c_ptr),value::g
 type(c_ptr)::p
 end function
 subroutine c_grid_setpointdata(g,d) bind(c,name="fv_grid_setpointdata")
 import c_ptr
 type(c_ptr),value::g,d
 end subroutine
 subroutine c_grid_setcelldata(g,d) bind(c,name="fv_grid_setcelldata")
 import c_ptr
 type(c_ptr),value::g,d
 end subroutine
 function c_data_new(kind) bind(c,name="fv_data_new") result(p)
 import c_ptr,c_int
 integer(c_int),value::kind
 type(c_ptr)::p
 end function
 function c_data_add(d,a) bind(c,name="fv_data_add") result(n)
 import c_ptr,c_int
 type(c_ptr),value::d,a
 integer(c_int)::n
 end function
 function c_data_get(d,s) bind(c,name="fv_data_get") result(p)
 import c_ptr,c_char
 type(c_ptr),value::d
 character(c_char),intent(in)::s(*)
 type(c_ptr)::p
 end function
 function c_data_scalars(d,a) bind(c,name="fv_data_scalars") result(ok)
 import c_ptr,c_int
 type(c_ptr),value::d,a
 integer(c_int)::ok
 end function

 function c_poly_new() bind(c,name="fv_poly_new") result(p)
 import c_ptr
 type(c_ptr)::p
 end function
 subroutine c_poly_setpoints(g,p) bind(c,name="fv_poly_setpoints")
 import c_ptr
 type(c_ptr),value::g,p
 end subroutine
 function c_poly_getpoints(g) bind(c,name="fv_poly_getpoints") result(p)
 import c_ptr
 type(c_ptr),value::g
 type(c_ptr)::p
 end function
 function c_poly_np(g) bind(c,name="fv_poly_np") result(n)
 import c_ptr,c_long_long
 type(c_ptr),value::g
 integer(c_long_long)::n
 end function
 function c_poly_nc(g) bind(c,name="fv_poly_nc") result(n)
 import c_ptr,c_long_long
 type(c_ptr),value::g
 integer(c_long_long)::n
 end function
 function c_poly_addcell(g,kind,ids,n) bind(c,name="fv_poly_addcell") result(i)
 import c_ptr,c_int,c_long_long
 type(c_ptr),value::g
 integer(c_int),value::kind,n
 integer(c_long_long),intent(in)::ids(*)
 integer(c_long_long)::i
 end function
 function c_poly_pointdata(g) bind(c,name="fv_poly_pointdata") result(p)
 import c_ptr
 type(c_ptr),value::g
 type(c_ptr)::p
 end function
 function c_poly_celldata(g) bind(c,name="fv_poly_celldata") result(p)
 import c_ptr
 type(c_ptr),value::g
 type(c_ptr)::p
 end function
 subroutine c_poly_setpointdata(g,d) bind(c,name="fv_poly_setpointdata")
 import c_ptr
 type(c_ptr),value::g,d
 end subroutine
 subroutine c_poly_setcelldata(g,d) bind(c,name="fv_poly_setcelldata")
 import c_ptr
 type(c_ptr),value::g,d
 end subroutine
 function c_poly_reader_new() bind(c,name="fv_poly_reader_new") result(p)
 import c_ptr
 type(c_ptr)::p
 end function
 subroutine c_poly_reader_file(p,s) bind(c,name="fv_poly_reader_file")
 import c_ptr,c_char
 type(c_ptr),value::p
 character(c_char),intent(in)::s(*)
 end subroutine
 function c_poly_reader_update(p) bind(c,name="fv_poly_reader_update") result(ok)
 import c_ptr,c_int
 type(c_ptr),value::p
 integer(c_int)::ok
 end function
 function c_poly_reader_output(p) bind(c,name="fv_poly_reader_output") result(g)
 import c_ptr
 type(c_ptr),value::p
 type(c_ptr)::g
 end function
 function c_poly_writer_new() bind(c,name="fv_poly_writer_new") result(p)
 import c_ptr
 type(c_ptr)::p
 end function
 subroutine c_poly_writer_file(p,s) bind(c,name="fv_poly_writer_file")
 import c_ptr,c_char
 type(c_ptr),value::p
 character(c_char),intent(in)::s(*)
 end subroutine
 subroutine c_poly_writer_input(p,g) bind(c,name="fv_poly_writer_input")
 import c_ptr
 type(c_ptr),value::p,g
 end subroutine
 function c_poly_writer_write(p) bind(c,name="fv_poly_writer_write") result(ok)
 import c_ptr,c_int
 type(c_ptr),value::p
 integer(c_int)::ok
 end function

 function c_struct_new(k) bind(c,name="fv_struct_new") result(p)
 import c_ptr,c_int
 integer(c_int),value::k
 type(c_ptr)::p
 end function
 subroutine c_struct_dimensions(p,k,d) bind(c,name="fv_struct_dimensions")
 import c_ptr,c_int
 type(c_ptr),value::p
 integer(c_int),value::k
 integer(c_int),intent(in)::d(3)
 end subroutine
 function c_struct_get_dimensions(p,k,d) bind(c,name="fv_struct_get_dimensions") result(ok)
 import c_ptr,c_int
 type(c_ptr),value::p
 integer(c_int),value::k
 integer(c_int),intent(out)::d(3)
 integer(c_int)::ok
 end function
 subroutine c_struct_origin(p,k,x) bind(c,name="fv_struct_origin")
 import c_ptr,c_int,c_double
 type(c_ptr),value::p
 integer(c_int),value::k
 real(c_double),intent(in)::x(3)
 end subroutine
 subroutine c_struct_spacing(p,k,x) bind(c,name="fv_struct_spacing")
 import c_ptr,c_int,c_double
 type(c_ptr),value::p
 integer(c_int),value::k
 real(c_double),intent(in)::x(3)
 end subroutine
 subroutine c_struct_setpoints(p,k,q) bind(c,name="fv_struct_setpoints")
 import c_ptr,c_int
 type(c_ptr),value::p,q
 integer(c_int),value::k
 end subroutine
 function c_struct_getpoints(p,k) bind(c,name="fv_struct_getpoints") result(q)
 import c_ptr,c_int
 type(c_ptr),value::p
 integer(c_int),value::k
 type(c_ptr)::q
 end function
 function c_struct_np(p,k) bind(c,name="fv_struct_np") result(n)
 import c_ptr,c_int,c_long_long
 type(c_ptr),value::p
 integer(c_int),value::k
 integer(c_long_long)::n
 end function
 function c_struct_nc(p,k) bind(c,name="fv_struct_nc") result(n)
 import c_ptr,c_int,c_long_long
 type(c_ptr),value::p
 integer(c_int),value::k
 integer(c_long_long)::n
 end function
 function c_struct_pointdata(p,k) bind(c,name="fv_struct_pointdata") result(q)
 import c_ptr,c_int
 type(c_ptr),value::p
 integer(c_int),value::k
 type(c_ptr)::q
 end function
 function c_struct_celldata(p,k) bind(c,name="fv_struct_celldata") result(q)
 import c_ptr,c_int
 type(c_ptr),value::p
 integer(c_int),value::k
 type(c_ptr)::q
 end function
 subroutine c_struct_setpointdata(p,k,q) bind(c,name="fv_struct_setpointdata")
 import c_ptr,c_int
 type(c_ptr),value::p,q
 integer(c_int),value::k
 end subroutine
 subroutine c_struct_setcelldata(p,k,q) bind(c,name="fv_struct_setcelldata")
 import c_ptr,c_int
 type(c_ptr),value::p,q
 integer(c_int),value::k
 end subroutine
 subroutine c_struct_setcoords(p,axis,a) bind(c,name="fv_struct_setcoords")
 import c_ptr,c_int
 type(c_ptr),value::p,a
 integer(c_int),value::axis
 end subroutine
 function c_struct_getcoords(p,axis) bind(c,name="fv_struct_getcoords") result(a)
 import c_ptr,c_int
 type(c_ptr),value::p
 integer(c_int),value::axis
 type(c_ptr)::a
 end function
 function c_struct_reader_new(k) bind(c,name="fv_struct_reader_new") result(p)
 import c_ptr,c_int
 integer(c_int),value::k
 type(c_ptr)::p
 end function
 subroutine c_struct_reader_file(p,k,s) bind(c,name="fv_struct_reader_file")
 import c_ptr,c_int,c_char
 type(c_ptr),value::p
 integer(c_int),value::k
 character(c_char),intent(in)::s(*)
 end subroutine
 function c_struct_reader_update(p,k) bind(c,name="fv_struct_reader_update") result(ok)
 import c_ptr,c_int
 type(c_ptr),value::p
 integer(c_int),value::k
 integer(c_int)::ok
 end function
 function c_struct_reader_output(p,k) bind(c,name="fv_struct_reader_output") result(q)
 import c_ptr,c_int
 type(c_ptr),value::p
 integer(c_int),value::k
 type(c_ptr)::q
 end function
 function c_struct_writer_new(k) bind(c,name="fv_struct_writer_new") result(p)
 import c_ptr,c_int
 integer(c_int),value::k
 type(c_ptr)::p
 end function
 subroutine c_struct_writer_file(p,k,s) bind(c,name="fv_struct_writer_file")
 import c_ptr,c_int,c_char
 type(c_ptr),value::p
 integer(c_int),value::k
 character(c_char),intent(in)::s(*)
 end subroutine
 subroutine c_struct_writer_input(p,k,q) bind(c,name="fv_struct_writer_input")
 import c_ptr,c_int
 type(c_ptr),value::p,q
 integer(c_int),value::k
 end subroutine
 function c_struct_writer_write(p,k) bind(c,name="fv_struct_writer_write") result(ok)
 import c_ptr,c_int
 type(c_ptr),value::p
 integer(c_int),value::k
 integer(c_int)::ok
 end function

 ! read-only cell topology C interfaces, existing C++ bridge.
 function c_grid_cell_size(p,id) bind(c,name="fv_grid_cell_size") result(n)
 import c_ptr,c_long_long
 type(c_ptr),value::p
 integer(c_long_long),value::id
 integer(c_long_long)::n
 end function
 function c_grid_cell_type(p,id) bind(c,name="fv_grid_cell_type") result(n)
 import c_ptr,c_long_long,c_int
 type(c_ptr),value::p
 integer(c_long_long),value::id
 integer(c_int)::n
 end function
 function c_grid_cell_ids(p,id,ids,capacity) bind(c,name="fv_grid_cell_ids") result(n)
 import c_ptr,c_long_long
 type(c_ptr),value::p
 integer(c_long_long),value::id,capacity
 integer(c_long_long),intent(out)::ids(*)
 integer(c_long_long)::n
 end function
 function c_poly_cell_size(p,id) bind(c,name="fv_poly_cell_size") result(n)
 import c_ptr,c_long_long
 type(c_ptr),value::p
 integer(c_long_long),value::id
 integer(c_long_long)::n
 end function
 function c_poly_cell_type(p,id) bind(c,name="fv_poly_cell_type") result(n)
 import c_ptr,c_long_long,c_int
 type(c_ptr),value::p
 integer(c_long_long),value::id
 integer(c_int)::n
 end function
 function c_poly_cell_ids(p,id,ids,capacity) bind(c,name="fv_poly_cell_ids") result(n)
 import c_ptr,c_long_long
 type(c_ptr),value::p
 integer(c_long_long),value::id,capacity
 integer(c_long_long),intent(out)::ids(*)
 integer(c_long_long)::n
 end function
end interface
end module ForVtkObjectHandleABI_m

module vtkObjectHandle_m
use iso_c_binding
use vtk_precision_m, only: id
use ForVtkObjectHandleABI_m, only: c_register, c_delete, c_object_modified, c_object_mtime
implicit none
private
public :: vtkObjectHandle
type :: vtkObjectHandle
    type(c_ptr), private :: handle = c_null_ptr
contains
    procedure, public :: GetInternalHandle => base_get_handle
    procedure, public :: AdoptInternalHandle => base_adopt_handle
    procedure, public :: RetainReferenceFrom => base_retain_reference_from
    procedure, public :: Delete => base_delete
    procedure, public :: Modified => object_modified
    procedure, public :: GetMTime => object_mtime
    procedure, private :: base_assign_reference
    generic, public :: assignment(=) => base_assign_reference
    procedure, public :: CopyAssignmentMetadataFrom => base_copy_assignment_metadata
    final :: base_final
end type
contains
! Notify VTK once after a batch of changes to this object.
subroutine object_modified(this)
    class(vtkObjectHandle), intent(inout) :: this

    if (c_associated(this%handle)) call c_object_modified(this%handle)
end subroutine object_modified

function object_mtime(this) result(stamp)
    class(vtkObjectHandle), intent(in) :: this
    integer(id) :: stamp

    stamp = 0_id
    if (c_associated(this%handle)) stamp = int(c_object_mtime(this%handle), id)
end function object_mtime

function base_get_handle(this) result(p)
class(vtkObjectHandle),intent(in)::this
type(c_ptr)::p
p=this%handle
end function
subroutine base_adopt_handle(this,p)
class(vtkObjectHandle),intent(inout)::this
type(c_ptr),intent(in)::p
call this%Delete()
this%handle=p
end subroutine
! ForVtk helper: explicitly acquire an additional VTK reference.
! Do not use intrinsic assignment for owning wrappers.
subroutine base_retain_reference_from(this, source)
    class(vtkObjectHandle), intent(inout) :: this
    class(vtkObjectHandle), intent(in) :: source
    type(c_ptr) :: source_handle

    source_handle = source%GetInternalHandle()

    ! Register first, so self-aliasing does not destroy the object.
    if (c_associated(source_handle)) call c_register(source_handle)

    call this%Delete()
    this%handle = source_handle
end subroutine

! Experimental VTK-aware defined assignment. Review FBS-1.0 before release.
subroutine base_assign_reference(this, source)
    class(vtkObjectHandle), intent(inout) :: this
    class(vtkObjectHandle), intent(in) :: source
    type(c_ptr) :: incoming

    if (.not. same_type_as(this, source)) then
        error stop 'ForVtk assignment: incompatible dynamic types'
    end if

    incoming = source%GetInternalHandle()
    if (c_associated(incoming)) call c_register(incoming)
    call this%Delete()
    this%handle = incoming
    call this%CopyAssignmentMetadataFrom(source)
end subroutine base_assign_reference

! Default hook: subclasses with metadata may override.
subroutine base_copy_assignment_metadata(this, source)
    class(vtkObjectHandle), intent(inout) :: this
    class(vtkObjectHandle), intent(in) :: source
end subroutine base_copy_assignment_metadata

subroutine base_delete(this)
class(vtkObjectHandle),intent(inout)::this
if(c_associated(this%handle))call c_delete(this%handle)
this%handle=c_null_ptr
end subroutine
subroutine base_final(this)
type(vtkObjectHandle),intent(inout)::this
if(c_associated(this%handle))call c_delete(this%handle)
this%handle=c_null_ptr
end subroutine
end module
