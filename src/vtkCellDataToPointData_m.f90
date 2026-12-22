! native-style OOP binding to vtkCellDataToPointData.
! Cell arrays are averaged onto incident points by VTK; values are interpolated,
! not guaranteed to reproduce the original cell values at each point.
module vtkCellDataToPointData_m
    use iso_c_binding, only: c_ptr, c_associated, c_int
    use vtkObjectHandle_m, only: vtkObjectHandle
    use vtkUnstructuredGrid_m, only: vtkUnstructuredGrid
    implicit none
    private
    public :: vtkCellDataToPointData

    type, extends(vtkObjectHandle) :: vtkCellDataToPointData
    contains
        procedure :: New => filter_new
        procedure :: SetInputData => filter_set_input_data
        procedure :: Update => filter_update
        procedure :: GetOutput => filter_get_output
        procedure :: SetPassCellData => filter_set_pass_cell_data
        procedure :: GetPassCellData => filter_get_pass_cell_data
        procedure :: PassCellDataOn => filter_pass_cell_data_on
        procedure :: PassCellDataOff => filter_pass_cell_data_off
    end type

    interface
        function new_c() bind(c, name='vtkCellDataToPointData_New') result(p)
            import :: c_ptr
            type(c_ptr) :: p
        end function
        subroutine input_c(p, data) bind(c, name='vtkCellDataToPointData_SetInputData')
            import :: c_ptr
            type(c_ptr), value :: p, data
        end subroutine
        subroutine set_pass_c(p, enabled) bind(c, name='vtkCellDataToPointData_SetPassCellData')
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int), value :: enabled
        end subroutine
        function get_pass_c(p) bind(c, name='vtkCellDataToPointData_GetPassCellData') result(enabled)
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int) :: enabled
        end function
        subroutine pass_off_c(p) bind(c, name='vtkCellDataToPointData_PassCellDataOff')
            import :: c_ptr
            type(c_ptr), value :: p
        end subroutine
        subroutine pass_cell_data_on_c(p) bind(c, name='vtkCellDataToPointData_PassCellDataOn')
            import :: c_ptr
            type(c_ptr), value :: p
        end subroutine
        subroutine update_c(p) bind(c, name='vtkCellDataToPointData_Update')
            import :: c_ptr
            type(c_ptr), value :: p
        end subroutine
        function output_c(p) bind(c, name='vtkCellDataToPointData_GetOutput') result(data)
            import :: c_ptr
            type(c_ptr), value :: p
            type(c_ptr) :: data
        end function
    end interface
contains
    subroutine filter_new(this)
        class(vtkCellDataToPointData), intent(inout) :: this
        call this%AdoptInternalHandle(new_c())
    end subroutine

    subroutine filter_set_input_data(this, data)
        class(vtkCellDataToPointData), intent(inout) :: this
        type(vtkUnstructuredGrid), intent(in) :: data
        if (.not. c_associated(this%GetInternalHandle())) return
        if (.not. c_associated(data%GetInternalHandle())) return
        call input_c(this%GetInternalHandle(), data%GetInternalHandle())
    end subroutine

    subroutine filter_set_pass_cell_data(this, enabled)
        class(vtkCellDataToPointData), intent(inout) :: this
        logical, intent(in) :: enabled

        if (.not. c_associated(this%GetInternalHandle())) return
        call set_pass_c(this%GetInternalHandle(), merge(1_c_int, 0_c_int, enabled))
    end subroutine

    logical function filter_get_pass_cell_data(this) result(enabled)
        class(vtkCellDataToPointData), intent(in) :: this

        enabled = .false.
        if (.not. c_associated(this%GetInternalHandle())) return
        enabled = get_pass_c(this%GetInternalHandle()) /= 0_c_int
    end function

    subroutine filter_pass_cell_data_off(this)
        class(vtkCellDataToPointData), intent(inout) :: this

        if (c_associated(this%GetInternalHandle())) call pass_off_c(this%GetInternalHandle())
    end subroutine

    subroutine filter_pass_cell_data_on(this)
        class(vtkCellDataToPointData), intent(inout) :: this

        if (c_associated(this%GetInternalHandle())) then
            call pass_cell_data_on_c(this%GetInternalHandle())
        end if
    end subroutine

    subroutine filter_update(this)
        class(vtkCellDataToPointData), intent(inout) :: this
        if (c_associated(this%GetInternalHandle())) call update_c(this%GetInternalHandle())
    end subroutine

    subroutine filter_get_output(this, data)
        class(vtkCellDataToPointData), intent(in) :: this
        type(vtkUnstructuredGrid), intent(inout) :: data
        call data%Delete()
        if (.not. c_associated(this%GetInternalHandle())) return
        call data%AdoptInternalHandle(output_c(this%GetInternalHandle()))
    end subroutine
end module
