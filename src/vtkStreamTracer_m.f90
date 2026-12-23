module vtkStreamTracer_m
    use iso_c_binding, only: c_ptr, c_associated, c_int, c_char, c_null_char, c_double
    use vtkObjectHandle_m, only: vtkObjectHandle
    use vtkUnstructuredGrid_m, only: vtkUnstructuredGrid
    use vtk_precision_m, only: ip, rp
    use vtkPolyData_m, only: vtkPolyData
    implicit none
    private
    public :: vtkStreamTracer

    type, extends(vtkObjectHandle) :: vtkStreamTracer
    contains
        procedure :: New => filter_new
        procedure :: SetInputData => filter_set_input
        procedure :: SetInputArrayToProcess => set_input_array
        procedure :: SetMaximumPropagation => set_maximum_propagation
        procedure :: SetSourceData => set_source_data
        procedure :: Update => filter_update
        procedure :: GetOutput => filter_get_output
        procedure :: SetStartPosition => set_start
        procedure :: SetInitialIntegrationStep => set_step
        procedure :: SetIntegrationDirectionToForward => forward
        procedure :: SetIntegrationDirectionToBackward => backward
        procedure :: SetIntegratorTypeToRungeKutta4 => rk4
        procedure :: SetIntegrationDirectionToBoth => both
    end type

    interface
        function new_c() bind(c, name="vtkStreamTracer_New") result(p)
            import :: c_ptr
            type(c_ptr) :: p
        end function
        subroutine input_c(p, data) bind(c, name="vtkStreamTracer_SetInputData")
            import :: c_ptr
            type(c_ptr), value :: p, data
        end subroutine
        subroutine update_c(p) bind(c, name="vtkStreamTracer_Update")
            import :: c_ptr
            type(c_ptr), value :: p
        end subroutine
        function output_c(p) bind(c, name="vtkStreamTracer_GetOutput") result(data)
            import :: c_ptr
            type(c_ptr), value :: p
            type(c_ptr) :: data
        end function
        subroutine scalars_c(p, idx, port, connection, association, name) bind(c, name="vtkStreamTracer_SetInputArrayToProcess")
            import :: c_ptr, c_int, c_char
            type(c_ptr), value :: p
            integer(c_int), value :: idx, port, connection, association
            character(kind=c_char), intent(in) :: name(*)
        end subroutine
        subroutine scale_c(p, scale) bind(c, name="vtkStreamTracer_SetMaximumPropagation")
            import :: c_ptr, c_double
            type(c_ptr), value :: p
            real(c_double), value :: scale
        end subroutine
        subroutine set_start_c(p, xyz) bind(c, name="vtkStreamTracer_SetStartPosition")
            import :: c_ptr, c_double
            type(c_ptr), value :: p
            real(c_double), intent(in) :: xyz(3)
        end subroutine
        subroutine set_step_c(p, step) bind(c, name="vtkStreamTracer_SetInitialIntegrationStep")
            import :: c_ptr, c_double
            type(c_ptr), value :: p
            real(c_double), value :: step
        end subroutine
        subroutine forward_c(p) bind(c, name="vtkStreamTracer_SetIntegrationDirectionToForward")
            import :: c_ptr, c_double
            type(c_ptr), value :: p
        end subroutine
        subroutine backward_c(p) bind(c, name="vtkStreamTracer_SetIntegrationDirectionToBackward")
            import :: c_ptr, c_double
            type(c_ptr), value :: p
        end subroutine
        subroutine both_c(p) bind(c, name="vtkStreamTracer_SetIntegrationDirectionToBoth")
            import :: c_ptr
            type(c_ptr), value :: p
        end subroutine
        subroutine rk4_c(p) bind(c, name="vtkStreamTracer_SetIntegratorTypeToRungeKutta4")
            import :: c_ptr, c_double
            type(c_ptr), value :: p
        end subroutine
        subroutine source_c(p, data) bind(c, name="vtkStreamTracer_SetSourceData")
            import :: c_ptr
            type(c_ptr), value :: p, data
        end subroutine
    end interface
contains
    subroutine filter_new(this)
        class(vtkStreamTracer), intent(inout) :: this
        call this%AdoptInternalHandle(new_c())
    end subroutine

    subroutine filter_set_input(this, data)
        class(vtkStreamTracer), intent(inout) :: this
        type(vtkUnstructuredGrid), intent(in) :: data
        if (.not. c_associated(this%GetInternalHandle())) return
        if (.not. c_associated(data%GetInternalHandle())) return
        call input_c(this%GetInternalHandle(), data%GetInternalHandle())
    end subroutine

    subroutine filter_update(this)
        class(vtkStreamTracer), intent(inout) :: this
        if (c_associated(this%GetInternalHandle())) call update_c(this%GetInternalHandle())
    end subroutine

    subroutine filter_get_output(this, data)
        class(vtkStreamTracer), intent(in) :: this
        type(vtkPolyData), intent(inout) :: data
        call data%Delete()
        if (.not. c_associated(this%GetInternalHandle())) return
        call data%AdoptInternalHandle(output_c(this%GetInternalHandle()))
    end subroutine
    subroutine set_input_array(this, idx, port, connection, association, name)
        class(vtkStreamTracer), intent(inout) :: this
        integer(ip), intent(in) :: idx, port, connection, association
        character(*), intent(in) :: name
        if (c_associated(this%GetInternalHandle())) &
            call scalars_c(this%GetInternalHandle(), int(idx,c_int), int(port,c_int), int(connection,c_int), &
                           int(association,c_int), trim(name)//c_null_char)
    end subroutine

    subroutine set_maximum_propagation(this, scale)
        class(vtkStreamTracer), intent(inout) :: this
        real(rp), intent(in) :: scale
        if (c_associated(this%GetInternalHandle())) call scale_c(this%GetInternalHandle(), real(scale,c_double))
    end subroutine

    subroutine set_start(this, xyz)
        class(vtkStreamTracer), intent(inout) :: this
        real(rp), intent(in) :: xyz(3)
        if (c_associated(this%GetInternalHandle())) &
            call set_start_c(this%GetInternalHandle(), real(xyz,c_double))
    end subroutine

    subroutine set_step(this, step)
        class(vtkStreamTracer), intent(inout) :: this
        real(rp), intent(in) :: step
        if (c_associated(this%GetInternalHandle())) &
            call set_step_c(this%GetInternalHandle(), real(step,c_double))
    end subroutine

    subroutine forward(this)
        class(vtkStreamTracer), intent(inout) :: this
        if (c_associated(this%GetInternalHandle())) &
            call forward_c(this%GetInternalHandle())
    end subroutine

    subroutine backward(this)
        class(vtkStreamTracer), intent(inout) :: this
        if (c_associated(this%GetInternalHandle())) &
            call backward_c(this%GetInternalHandle())
    end subroutine

    subroutine both(this)
        class(vtkStreamTracer), intent(inout) :: this
        if (c_associated(this%GetInternalHandle())) call both_c(this%GetInternalHandle())
    end subroutine

    subroutine rk4(this)
        class(vtkStreamTracer), intent(inout) :: this
        if (c_associated(this%GetInternalHandle())) &
            call rk4_c(this%GetInternalHandle())
    end subroutine

    subroutine set_source_data(this, source)
        class(vtkStreamTracer), intent(inout) :: this
        type(vtkPolyData), intent(in) :: source

        if (.not. c_associated(this%GetInternalHandle())) return
        if (.not. c_associated(source%GetInternalHandle())) return
        call source_c(this%GetInternalHandle(), source%GetInternalHandle())
    end subroutine
end module
