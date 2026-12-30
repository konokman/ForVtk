module vtkDataSetSurfaceFilter_m
    use iso_c_binding, only: c_ptr, c_associated, c_int
    use vtk_precision_m, only: ip
    use vtkObjectHandle_m, only: vtkObjectHandle
    use vtkUnstructuredGrid_m, only: vtkUnstructuredGrid
    use vtkPolyData_m, only: vtkPolyData
    implicit none
    private
    public :: vtkDataSetSurfaceFilter

    ! The outer surface of a grid.
    !
    ! - NonlinearSubdivisionLevel is for cells with curved sides: 0 uses the corners
    !   only, 1 (default) also the points on the sides, and each further level divides
    !   every triangle into 4. The new points are on the curved side.
    ! - The optional argument of Update is false, and the output empty, if the number of
    !   points of a cell does not belong to its type, and for a level that is too large
    !   for the memory.
    type, extends(vtkObjectHandle) :: vtkDataSetSurfaceFilter
    contains
        procedure :: New => filter_new
        procedure :: SetInputData => filter_set_input
        procedure :: SetNonlinearSubdivisionLevel => set_subdivision_level
        procedure :: GetNonlinearSubdivisionLevel => get_subdivision_level
        procedure :: Update => filter_update
        procedure :: GetOutput => filter_get_output
    end type

    interface
        function new_c() bind(c, name="vtkDataSetSurfaceFilter_New") result(p)
            import :: c_ptr
            type(c_ptr) :: p
        end function
        subroutine input_c(p, data) bind(c, name="vtkDataSetSurfaceFilter_SetInputData")
            import :: c_ptr
            type(c_ptr), value :: p, data
        end subroutine
        function update_c(p) bind(c, name="vtkDataSetSurfaceFilter_Update") result(ok)
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int) :: ok
        end function
        subroutine set_level_c(p, value) bind(c, name="vtkDataSetSurfaceFilter_SetNonlinearSubdivisionLevel")
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int), value :: value
        end subroutine
        function get_level_c(p) bind(c, name="vtkDataSetSurfaceFilter_GetNonlinearSubdivisionLevel") result(value)
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int) :: value
        end function
        function output_c(p) bind(c, name="vtkDataSetSurfaceFilter_GetOutput") result(data)
            import :: c_ptr
            type(c_ptr), value :: p
            type(c_ptr) :: data
        end function
    end interface
contains
    subroutine filter_new(this)
        class(vtkDataSetSurfaceFilter), intent(inout) :: this
        call this%AdoptInternalHandle(new_c())
    end subroutine

    subroutine filter_set_input(this, data)
        class(vtkDataSetSurfaceFilter), intent(inout) :: this
        type(vtkUnstructuredGrid), intent(in) :: data
        if (.not. c_associated(this%GetInternalHandle())) return
        if (.not. c_associated(data%GetInternalHandle())) return
        call input_c(this%GetInternalHandle(), data%GetInternalHandle())
    end subroutine

    subroutine filter_update(this, ok)
        class(vtkDataSetSurfaceFilter), intent(inout) :: this
        logical, optional, intent(out) :: ok
        logical :: success
        success = .false.
        if (c_associated(this%GetInternalHandle())) success = update_c(this%GetInternalHandle()) /= 0_c_int
        if (present(ok)) ok = success
    end subroutine

    subroutine set_subdivision_level(this, value)
        class(vtkDataSetSurfaceFilter), intent(inout) :: this
        integer(ip), intent(in) :: value
        if (c_associated(this%GetInternalHandle())) call set_level_c(this%GetInternalHandle(), int(value, c_int))
    end subroutine

    integer(ip) function get_subdivision_level(this) result(value)
        class(vtkDataSetSurfaceFilter), intent(in) :: this
        value = 0_ip
        if (c_associated(this%GetInternalHandle())) value = int(get_level_c(this%GetInternalHandle()), ip)
    end function

    subroutine filter_get_output(this, data)
        class(vtkDataSetSurfaceFilter), intent(in) :: this
        type(vtkPolyData), intent(inout) :: data
        call data%Delete()
        if (.not. c_associated(this%GetInternalHandle())) return
        call data%AdoptInternalHandle(output_c(this%GetInternalHandle()))
    end subroutine
end module
