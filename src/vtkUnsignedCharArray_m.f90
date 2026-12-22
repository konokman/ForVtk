module vtkUnsignedCharArray_m
    use iso_c_binding, only: c_ptr, c_int, c_long_long, c_char, c_null_char, c_associated
    use vtk_precision_m, only: ip, id
    use vtkDataArray_m, only: vtkDataArray
    implicit none
    private
    public :: vtkUnsignedCharArray

    type, extends(vtkDataArray) :: vtkUnsignedCharArray
    contains
        procedure :: New => create
        procedure :: SetName => set_name
        procedure :: SetNumberOfTuples => resize
        procedure :: SetValue => set_value
        procedure :: GetValue => get_value
    end type

    interface
        function make_c() result(p) bind(C,name="vtkUnsignedCharArray_New")
            import c_ptr
            type(c_ptr) :: p
        end function
        function name_c(p,s) result(rc) bind(C,name="vtkUnsignedCharArray_SetName")
            import c_int,c_ptr,c_char
            type(c_ptr), value :: p
            character(kind=c_char), intent(in) :: s(*)
            integer(c_int) :: rc
        end function
        function resize_c(p,n) result(rc) bind(C,name="vtkUnsignedCharArray_SetNumberOfTuples")
            import c_ptr,c_long_long,c_int
            type(c_ptr), value :: p
            integer(c_long_long), value :: n
            integer(c_int) :: rc
        end function
        function write_c(p,i,v) result(rc) bind(C,name="vtkUnsignedCharArray_SetValue")
            import c_ptr,c_long_long,c_int
            type(c_ptr), value :: p
            integer(c_long_long), value :: i
            integer(c_int), value :: v
            integer(c_int) :: rc
        end function
        function read_c(p,i) result(v) bind(C,name="vtkUnsignedCharArray_GetValue")
            import c_ptr,c_long_long,c_int
            type(c_ptr), value :: p
            integer(c_long_long), value :: i
            integer(c_int) :: v
        end function
    end interface
contains
    subroutine create(this)
        class(vtkUnsignedCharArray), intent(inout) :: this
        type(c_ptr) :: p
        p=make_c()
        if (.not.c_associated(p)) error stop 'vtkUnsignedCharArray allocation'
        call this%AdoptInternalHandle(p)
    end subroutine

    subroutine set_name(this,name)
        class(vtkUnsignedCharArray), intent(inout) :: this
        character(*), intent(in) :: name
        if (name_c(this%GetInternalHandle(),trim(name)//c_null_char)/=1) error stop 'Unsigned byte name'
    end subroutine

    subroutine resize(this,n,ok)
        class(vtkUnsignedCharArray), intent(inout) :: this
        integer(id), intent(in) :: n
        logical, optional, intent(out) :: ok
        call check(resize_c(this%GetInternalHandle(),int(n,c_long_long))==1,ok)
    end subroutine

    subroutine set_value(this,i,value,ok)
        class(vtkUnsignedCharArray), intent(inout) :: this
        integer(id), intent(in) :: i
        integer(ip), intent(in) :: value
        logical, optional, intent(out) :: ok
        call check(write_c(this%GetInternalHandle(),int(i,c_long_long),int(value,c_int))==1,ok)
    end subroutine

    subroutine get_value(this,i,value,ok)
        class(vtkUnsignedCharArray), intent(in) :: this
        integer(id), intent(in) :: i
        integer(ip), intent(out) :: value
        logical, optional, intent(out) :: ok
        value=int(read_c(this%GetInternalHandle(),int(i,c_long_long)),ip)
        call check(value>=0,ok)
    end subroutine

    subroutine check(success,ok)
        logical, intent(in) :: success
        logical, optional, intent(out) :: ok
        if (present(ok)) then
            ok=success
        else if (.not.success) then
            error stop 'Invalid unsigned byte array operation'
        end if
    end subroutine
end module
