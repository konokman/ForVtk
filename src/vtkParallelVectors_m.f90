module vtkParallelVectors_m
    use iso_c_binding, only: c_ptr, c_associated, c_char, c_null_char
    use vtkObjectHandle_m, only: vtkObjectHandle
    use vtkUnstructuredGrid_m, only: vtkUnstructuredGrid
    use vtkPolyData_m, only: vtkPolyData
    implicit none
    private
    public :: vtkParallelVectors

    ! Lines along which two point vector fields are parallel.
    !
    ! - Both arrays need three components and one tuple per point. Otherwise VTK
    !   reports an error and the output is empty.
    ! - Only linear 3D cells are used. An input without them gives an empty output.
    ! - Each line point is on a cell face. All point arrays of the input are
    !   interpolated there.
    ! - VTK 9.6 splits each quad face in two triangles. A cell gives no line when
    !   the parallel line crosses the diagonal between them, or a cell edge.
    ! - VTK 9.6 finds no point on a face where the 3x3 matrices of both fields are
    !   singular, for example where both fields vary in one direction only. The
    !   line is then interrupted.
    type, extends(vtkObjectHandle) :: vtkParallelVectors
    contains
        procedure :: New => parallel_new
        procedure :: SetInputData => parallel_setinputdata
        procedure :: SetFirstVectorFieldName => parallel_setfirstvectorfieldname
        procedure :: SetSecondVectorFieldName => parallel_setsecondvectorfieldname
        procedure :: Update => parallel_update
        procedure :: GetOutput => parallel_getoutput
    end type

    interface
        function new_c() bind(c, name="vtkParallelVectors_New") result(p)
            import :: c_ptr
            type(c_ptr) :: p
        end function
        subroutine setinputdata_c(p, data) bind(c, name="vtkParallelVectors_SetInputData")
            import :: c_ptr
            type(c_ptr), value :: p, data
        end subroutine
        subroutine setfirst_c(p, name) bind(c, name="vtkParallelVectors_SetFirstVectorFieldName")
            import :: c_ptr, c_char
            type(c_ptr), value :: p
            character(kind=c_char), intent(in) :: name(*)
        end subroutine
        subroutine setsecond_c(p, name) bind(c, name="vtkParallelVectors_SetSecondVectorFieldName")
            import :: c_ptr, c_char
            type(c_ptr), value :: p
            character(kind=c_char), intent(in) :: name(*)
        end subroutine
        subroutine update_c(p) bind(c, name="vtkParallelVectors_Update")
            import :: c_ptr
            type(c_ptr), value :: p
        end subroutine
        function getoutput_c(p) bind(c, name="vtkParallelVectors_GetOutput") result(data)
            import :: c_ptr
            type(c_ptr), value :: p
            type(c_ptr) :: data
        end function
    end interface
contains
    subroutine parallel_new(this)
        class(vtkParallelVectors), intent(inout) :: this
        call this%AdoptInternalHandle(new_c())
    end subroutine

    subroutine parallel_setinputdata(this, data)
        class(vtkParallelVectors), intent(inout) :: this
        type(vtkUnstructuredGrid), intent(in) :: data
        if (.not. c_associated(this%GetInternalHandle())) return
        if (.not. c_associated(data%GetInternalHandle())) return
        call setinputdata_c(this%GetInternalHandle(), data%GetInternalHandle())
    end subroutine

    subroutine parallel_setfirstvectorfieldname(this, name)
        class(vtkParallelVectors), intent(inout) :: this
        character(*), intent(in) :: name
        if (c_associated(this%GetInternalHandle())) &
            call setfirst_c(this%GetInternalHandle(), trim(name)//c_null_char)
    end subroutine

    subroutine parallel_setsecondvectorfieldname(this, name)
        class(vtkParallelVectors), intent(inout) :: this
        character(*), intent(in) :: name
        if (c_associated(this%GetInternalHandle())) &
            call setsecond_c(this%GetInternalHandle(), trim(name)//c_null_char)
    end subroutine

    subroutine parallel_update(this)
        class(vtkParallelVectors), intent(inout) :: this
        if (c_associated(this%GetInternalHandle())) call update_c(this%GetInternalHandle())
    end subroutine

    subroutine parallel_getoutput(this, data)
        class(vtkParallelVectors), intent(in) :: this
        type(vtkPolyData), intent(inout) :: data
        call data%Delete()
        if (.not. c_associated(this%GetInternalHandle())) return
        call data%AdoptInternalHandle(getoutput_c(this%GetInternalHandle()))
    end subroutine
end module
