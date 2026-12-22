module vtk_generic_array_abi_m
use iso_c_binding
implicit none
private
public :: c_generic_pointdata,c_generic_celldata,c_generic_get_array,c_generic_components,c_generic_tuples,c_generic_component
public :: remove_name_c, remove_index_c
interface
    function remove_name_c(p, name) result(status) bind(C, name="vtkFieldData_RemoveArrayByName")
        import c_ptr, c_int, c_char
        type(c_ptr), value :: p
        character(kind=c_char), intent(in) :: name(*)
        integer(c_int) :: status
    end function

    function remove_index_c(p, index) result(status) bind(C, name="vtkFieldData_RemoveArrayByIndex")
        import c_ptr, c_int
        type(c_ptr), value :: p
        integer(c_int), value :: index
        integer(c_int) :: status
    end function

 function c_generic_pointdata(p) bind(c,name="fv_ld2_pointdata") result(q)
 import c_ptr
 type(c_ptr),value::p
 type(c_ptr)::q
 end function
 function c_generic_celldata(p) bind(c,name="fv_ld2_celldata") result(q)
 import c_ptr
 type(c_ptr),value::p
 type(c_ptr)::q
 end function
 function c_generic_get_array(p,name) bind(c,name="fv_ld2_get_array") result(q)
 import c_ptr,c_char
 type(c_ptr),value::p
 character(c_char),intent(in)::name(*)
 type(c_ptr)::q
 end function
 function c_generic_components(p) bind(c,name="fv_ld2_components") result(n)
 import c_ptr,c_int
 type(c_ptr),value::p
 integer(c_int)::n
 end function
 function c_generic_tuples(p) bind(c,name="fv_ld2_tuples") result(n)
 import c_ptr,c_long_long
 type(c_ptr),value::p
 integer(c_long_long)::n
 end function
 function c_generic_component(p,i,j,v) bind(c,name="fv_ld2_component") result(ok)
 import c_ptr,c_long_long,c_int,c_double
 type(c_ptr),value::p
 integer(c_long_long),value::i
 integer(c_int),value::j
 real(c_double),intent(out)::v
 integer(c_int)::ok
 end function
end interface
end module
