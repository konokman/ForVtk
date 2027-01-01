module vtkCompositeDataGeometryFilter_m
    use iso_c_binding, only: c_ptr, c_int, c_associated
    use vtkObjectHandle_m, only: vtkObjectHandle
    use vtkMultiBlockDataSet_m, only: vtkMultiBlockDataSet
    use vtkPolyData_m, only: vtkPolyData
    implicit none
    private
    public :: vtkCompositeDataGeometryFilter

    ! The outer surfaces of all blocks in one vtkPolyData.
    type, extends(vtkObjectHandle) :: vtkCompositeDataGeometryFilter
    contains
        procedure :: New => filter_new
        procedure :: SetInputDataObject => filter_input
        procedure :: Update => filter_update
        procedure :: GetOutput => filter_output
    end type

    interface
        function new_c() bind(c, name="vtkCompositeDataGeometryFilter_New") result(p)
            import :: c_ptr
            type(c_ptr) :: p
        end function
        subroutine input_c(p, data) bind(c, name="vtkCompositeDataGeometryFilter_SetInputDataObject")
            import :: c_ptr
            type(c_ptr), value :: p, data
        end subroutine
        function update_c(p) bind(c, name="vtkCompositeDataGeometryFilter_Update") result(ok)
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int) :: ok
        end function
        function output_c(p) bind(c, name="vtkCompositeDataGeometryFilter_GetOutput") result(data)
            import :: c_ptr
            type(c_ptr), value :: p
            type(c_ptr) :: data
        end function
    end interface
contains
    subroutine filter_new(this)
        class(vtkCompositeDataGeometryFilter), intent(inout) :: this
        call this%AdoptInternalHandle(new_c())
    end subroutine

    subroutine filter_input(this, data)
        class(vtkCompositeDataGeometryFilter), intent(inout) :: this
        type(vtkMultiBlockDataSet), intent(in) :: data
        if (.not. c_associated(this%GetInternalHandle())) return
        if (.not. c_associated(data%GetInternalHandle())) return
        call input_c(this%GetInternalHandle(), data%GetInternalHandle())
    end subroutine

    ! ok is false if a block is not valid. The output is then empty.
    subroutine filter_update(this, ok)
        class(vtkCompositeDataGeometryFilter), intent(inout) :: this
        logical, intent(out), optional :: ok
        integer(c_int) :: done
        done = 0
        if (c_associated(this%GetInternalHandle())) done = update_c(this%GetInternalHandle())
        if (present(ok)) ok = done /= 0
    end subroutine

    subroutine filter_output(this, data)
        class(vtkCompositeDataGeometryFilter), intent(in) :: this
        type(vtkPolyData), intent(inout) :: data
        call data%Delete()
        if (.not. c_associated(this%GetInternalHandle())) return
        call data%AdoptInternalHandle(output_c(this%GetInternalHandle()))
    end subroutine
end module
