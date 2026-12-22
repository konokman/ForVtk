module vtkCellArray_m
    use iso_c_binding, only: c_ptr,c_long_long,c_int,c_associated
    use vtk_precision_m, only: id
    use vtkObjectHandle_m, only: vtkObjectHandle
    implicit none
    private
    public :: vtkCellArray

    type, extends(vtkObjectHandle) :: vtkCellArray
    contains
        procedure :: New => create
        procedure :: SetData => set_data
        procedure :: GetNumberOfCells => count_cells
        procedure :: Initialize => initialize_cells
        procedure :: Reset => reset_cells
    end type

    interface
        function make_c() result(p) bind(C,name='vtkCellArray_New')
            import c_ptr
            type(c_ptr) :: p
        end function
        function set_c(p,n,o,m,c) result(ok) bind(C,name='vtkCellArray_SetData')
            import c_ptr,c_long_long,c_int
            type(c_ptr), value :: p
            integer(c_long_long), value :: n,m
            integer(c_long_long), intent(in) :: o(*),c(*)
            integer(c_int) :: ok
        end function
        function count_c(p) result(n) bind(C,name='vtkCellArray_GetNumberOfCells')
            import c_ptr,c_long_long
            type(c_ptr), value :: p
            integer(c_long_long) :: n
        end function
        subroutine reset_c(p) bind(C,name='vtkCellArray_Reset')
            import c_ptr
            type(c_ptr), value :: p
        end subroutine
        subroutine init_c(p) bind(C,name='vtkCellArray_Initialize')
            import c_ptr
            type(c_ptr), value :: p
        end subroutine
    end interface
contains
    subroutine create(this)
        class(vtkCellArray), intent(inout) :: this
        type(c_ptr) :: p
        p=make_c()
        if (.not.c_associated(p)) error stop 'vtkCellArray allocation'
        call this%AdoptInternalHandle(p)
    end subroutine

    logical function set_data(this,offsets,connectivity) result(ok)
        class(vtkCellArray), intent(inout) :: this
        integer(id), intent(in) :: offsets(:),connectivity(:)
        ! The bridge copies these buffers into VTK-owned storage during the call.
        ok=set_c(this%GetInternalHandle(),size(offsets,kind=c_long_long),offsets, &
            size(connectivity,kind=c_long_long),connectivity)==1
    end function

    integer(id) function count_cells(this) result(n)
        class(vtkCellArray), intent(in) :: this
        n=count_c(this%GetInternalHandle())
    end function

    subroutine reset_cells(this)
        class(vtkCellArray), intent(inout) :: this
        call reset_c(this%GetInternalHandle())
    end subroutine

    subroutine initialize_cells(this)
        class(vtkCellArray), intent(inout) :: this
        call init_c(this%GetInternalHandle())
    end subroutine
end module
