module vtkStreamTracer_m
    use iso_c_binding, only: c_ptr, c_associated, c_int, c_char, c_null_char, c_double, c_long_long
    use vtkObjectHandle_m, only: vtkObjectHandle
    use vtkImageData_m, only: vtkImageData
    use vtkRectilinearGrid_m, only: vtkRectilinearGrid
    use vtkStructuredGrid_m, only: vtkStructuredGrid
    use vtkUnstructuredGrid_m, only: vtkUnstructuredGrid
    use vtk_precision_m, only: ip, rp, id
    use vtkPolyData_m, only: vtkPolyData
    implicit none
    private
    public :: vtkStreamTracer

    ! Lines along a vector field from the start position or from the points of a source.
    ! The input is a vtkUnstructuredGrid, vtkImageData, vtkRectilinearGrid or
    ! vtkStructuredGrid with point or cell vectors. The optional argument of Update is
    ! false, and the output empty, if there are no such vectors with 3 components or if
    ! an array or the points do not fit the grid. It is true if all seeds are outside.
    type, extends(vtkObjectHandle) :: vtkStreamTracer
    contains
        procedure :: New => filter_new
        procedure, private :: filter_set_input
        procedure, private :: set_input_image
        procedure, private :: set_input_rectilinear
        procedure, private :: set_input_structured
        generic :: SetInputData => filter_set_input, set_input_image, set_input_rectilinear, set_input_structured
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
        ! The limit is passed to VTK unchanged. The VTK 9.6 header states that
        ! one step more than MaximumNumberOfSteps is generated.
        procedure :: SetMaximumNumberOfSteps => set_max_steps
        procedure :: GetMaximumNumberOfSteps => get_max_steps
        procedure :: SetTerminalSpeed => set_terminal_speed
        procedure :: GetTerminalSpeed => get_terminal_speed
        procedure :: SetIntegratorTypeToRungeKutta2 => rk2
        procedure :: SetIntegratorTypeToRungeKutta45 => rk45
        procedure :: GetIntegratorType => get_integrator_type
        ! Used by the adaptive RK45 solver. Step sizes are in cell lengths by default.
        procedure :: SetMaximumError => set_max_error
        procedure :: GetMaximumError => get_max_error
        procedure :: SetMinimumIntegrationStep => set_min_step
        procedure :: GetMinimumIntegrationStep => get_min_step
        procedure :: SetMaximumIntegrationStep => set_max_step
        procedure :: GetMaximumIntegrationStep => get_max_step
        ! Directions: 0 forward, 1 backward, 2 both. Units of the initial, minimum
        ! and maximum step: 1 length, 2 cell length (default). VTK uses 2 for any
        ! other unit. The maximum propagation is always a length.
        procedure :: GetInitialIntegrationStep => get_initial_integration_step
        procedure :: GetMaximumPropagation => get_maximum_propagation
        procedure :: GetIntegrationDirection => get_integration_direction
        procedure :: SetIntegrationStepUnit => set_integration_step_unit
        procedure :: GetIntegrationStepUnit => get_integration_step_unit
        ! When on (default), VTK adds the point arrays Vorticity, Rotation and
        ! AngularVelocity. They replace input arrays with these names.
        procedure :: SetComputeVorticity => set_compute_vorticity
        procedure :: GetComputeVorticity => get_compute_vorticity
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
        function update_c(p) bind(c, name="vtkStreamTracer_Update") result(ok)
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int) :: ok
        end function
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
        subroutine set_max_steps_c(p, steps) bind(c, name="vtkStreamTracer_SetMaximumNumberOfSteps")
            import :: c_ptr, c_long_long
            type(c_ptr), value :: p
            integer(c_long_long), value :: steps
        end subroutine
        function get_max_steps_c(p) bind(c, name="vtkStreamTracer_GetMaximumNumberOfSteps") result(steps)
            import :: c_ptr, c_long_long
            type(c_ptr), value :: p
            integer(c_long_long) :: steps
        end function
        subroutine set_terminal_speed_c(p, speed) bind(c, name="vtkStreamTracer_SetTerminalSpeed")
            import :: c_ptr, c_double
            type(c_ptr), value :: p
            real(c_double), value :: speed
        end subroutine
        function get_terminal_speed_c(p) bind(c, name="vtkStreamTracer_GetTerminalSpeed") result(speed)
            import :: c_ptr, c_double
            type(c_ptr), value :: p
            real(c_double) :: speed
        end function
        subroutine rk2_c(p) bind(c, name="vtkStreamTracer_SetIntegratorTypeToRungeKutta2")
            import :: c_ptr
            type(c_ptr), value :: p
        end subroutine
        subroutine rk45_c(p) bind(c, name="vtkStreamTracer_SetIntegratorTypeToRungeKutta45")
            import :: c_ptr
            type(c_ptr), value :: p
        end subroutine
        function get_integrator_type_c(p) bind(c, name="vtkStreamTracer_GetIntegratorType") result(kind_id)
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int) :: kind_id
        end function
        subroutine set_max_error_c(p, error) bind(c, name="vtkStreamTracer_SetMaximumError")
            import :: c_ptr, c_double
            type(c_ptr), value :: p
            real(c_double), value :: error
        end subroutine
        function get_max_error_c(p) bind(c, name="vtkStreamTracer_GetMaximumError") result(error)
            import :: c_ptr, c_double
            type(c_ptr), value :: p
            real(c_double) :: error
        end function
        subroutine set_min_step_c(p, step) bind(c, name="vtkStreamTracer_SetMinimumIntegrationStep")
            import :: c_ptr, c_double
            type(c_ptr), value :: p
            real(c_double), value :: step
        end subroutine
        function get_min_step_c(p) bind(c, name="vtkStreamTracer_GetMinimumIntegrationStep") result(step)
            import :: c_ptr, c_double
            type(c_ptr), value :: p
            real(c_double) :: step
        end function
        subroutine set_max_step_c(p, step) bind(c, name="vtkStreamTracer_SetMaximumIntegrationStep")
            import :: c_ptr, c_double
            type(c_ptr), value :: p
            real(c_double), value :: step
        end subroutine
        function get_max_step_c(p) bind(c, name="vtkStreamTracer_GetMaximumIntegrationStep") result(step)
            import :: c_ptr, c_double
            type(c_ptr), value :: p
            real(c_double) :: step
        end function
        function get_initial_integration_step_c(p) bind(c, name="vtkStreamTracer_GetInitialIntegrationStep") result(value)
            import :: c_ptr, c_double
            type(c_ptr), value :: p
            real(c_double) :: value
        end function
        function get_maximum_propagation_c(p) bind(c, name="vtkStreamTracer_GetMaximumPropagation") result(value)
            import :: c_ptr, c_double
            type(c_ptr), value :: p
            real(c_double) :: value
        end function
        function get_integration_direction_c(p) bind(c, name="vtkStreamTracer_GetIntegrationDirection") result(value)
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int) :: value
        end function
        subroutine set_integration_step_unit_c(p, value) bind(c, name="vtkStreamTracer_SetIntegrationStepUnit")
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int), value :: value
        end subroutine
        function get_integration_step_unit_c(p) bind(c, name="vtkStreamTracer_GetIntegrationStepUnit") result(value)
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int) :: value
        end function
        subroutine set_compute_vorticity_c(p, value) bind(c, name="vtkStreamTracer_SetComputeVorticity")
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int), value :: value
        end subroutine
        function get_compute_vorticity_c(p) bind(c, name="vtkStreamTracer_GetComputeVorticity") result(value)
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int) :: value
        end function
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

    subroutine set_input_image(this, data)
        class(vtkStreamTracer), intent(inout) :: this
        type(vtkImageData), intent(in) :: data
        if (c_associated(this%GetInternalHandle()) .and. c_associated(data%GetInternalHandle())) &
            call input_c(this%GetInternalHandle(), data%GetInternalHandle())
    end subroutine

    subroutine set_input_rectilinear(this, data)
        class(vtkStreamTracer), intent(inout) :: this
        type(vtkRectilinearGrid), intent(in) :: data
        if (c_associated(this%GetInternalHandle()) .and. c_associated(data%GetInternalHandle())) &
            call input_c(this%GetInternalHandle(), data%GetInternalHandle())
    end subroutine

    subroutine set_input_structured(this, data)
        class(vtkStreamTracer), intent(inout) :: this
        type(vtkStructuredGrid), intent(in) :: data
        if (c_associated(this%GetInternalHandle()) .and. c_associated(data%GetInternalHandle())) &
            call input_c(this%GetInternalHandle(), data%GetInternalHandle())
    end subroutine

    subroutine filter_update(this, ok)
        class(vtkStreamTracer), intent(inout) :: this
        logical, optional, intent(out) :: ok
        logical :: success
        success = .false.
        if (c_associated(this%GetInternalHandle())) success = update_c(this%GetInternalHandle()) /= 0_c_int
        if (present(ok)) ok = success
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

    subroutine set_max_steps(this, steps)
        class(vtkStreamTracer), intent(inout) :: this
        integer(id), intent(in) :: steps
        if (c_associated(this%GetInternalHandle())) &
            call set_max_steps_c(this%GetInternalHandle(), int(steps,c_long_long))
    end subroutine

    integer(id) function get_max_steps(this) result(steps)
        class(vtkStreamTracer), intent(in) :: this
        steps = int(get_max_steps_c(this%GetInternalHandle()),id)
    end function

    subroutine set_terminal_speed(this, speed)
        class(vtkStreamTracer), intent(inout) :: this
        real(rp), intent(in) :: speed
        if (c_associated(this%GetInternalHandle())) &
            call set_terminal_speed_c(this%GetInternalHandle(), real(speed,c_double))
    end subroutine

    real(rp) function get_terminal_speed(this) result(speed)
        class(vtkStreamTracer), intent(in) :: this
        speed = real(get_terminal_speed_c(this%GetInternalHandle()),rp)
    end function

    subroutine rk2(this)
        class(vtkStreamTracer), intent(inout) :: this
        if (c_associated(this%GetInternalHandle())) call rk2_c(this%GetInternalHandle())
    end subroutine

    subroutine rk45(this)
        class(vtkStreamTracer), intent(inout) :: this
        if (c_associated(this%GetInternalHandle())) call rk45_c(this%GetInternalHandle())
    end subroutine

    integer(ip) function get_integrator_type(this) result(kind_id)
        class(vtkStreamTracer), intent(in) :: this
        kind_id = int(get_integrator_type_c(this%GetInternalHandle()),ip)
    end function

    subroutine set_max_error(this, error)
        class(vtkStreamTracer), intent(inout) :: this
        real(rp), intent(in) :: error
        if (c_associated(this%GetInternalHandle())) &
            call set_max_error_c(this%GetInternalHandle(), real(error,c_double))
    end subroutine

    real(rp) function get_max_error(this) result(error)
        class(vtkStreamTracer), intent(in) :: this
        error = real(get_max_error_c(this%GetInternalHandle()),rp)
    end function

    subroutine set_min_step(this, step)
        class(vtkStreamTracer), intent(inout) :: this
        real(rp), intent(in) :: step
        if (c_associated(this%GetInternalHandle())) &
            call set_min_step_c(this%GetInternalHandle(), real(step,c_double))
    end subroutine

    real(rp) function get_min_step(this) result(step)
        class(vtkStreamTracer), intent(in) :: this
        step = real(get_min_step_c(this%GetInternalHandle()),rp)
    end function

    subroutine set_max_step(this, step)
        class(vtkStreamTracer), intent(inout) :: this
        real(rp), intent(in) :: step
        if (c_associated(this%GetInternalHandle())) &
            call set_max_step_c(this%GetInternalHandle(), real(step,c_double))
    end subroutine

    real(rp) function get_max_step(this) result(step)
        class(vtkStreamTracer), intent(in) :: this
        step = real(get_max_step_c(this%GetInternalHandle()),rp)
    end function

    real(rp) function get_initial_integration_step(this) result(value)
        class(vtkStreamTracer), intent(in) :: this
        value = 0._rp
        if (c_associated(this%GetInternalHandle())) value = real(get_initial_integration_step_c(this%GetInternalHandle()), rp)
    end function

    real(rp) function get_maximum_propagation(this) result(value)
        class(vtkStreamTracer), intent(in) :: this
        value = 0._rp
        if (c_associated(this%GetInternalHandle())) value = real(get_maximum_propagation_c(this%GetInternalHandle()), rp)
    end function

    integer(ip) function get_integration_direction(this) result(value)
        class(vtkStreamTracer), intent(in) :: this
        value = 0_ip
        if (c_associated(this%GetInternalHandle())) value = int(get_integration_direction_c(this%GetInternalHandle()), ip)
    end function

    subroutine set_integration_step_unit(this, value)
        class(vtkStreamTracer), intent(inout) :: this
        integer(ip), intent(in) :: value
        if (c_associated(this%GetInternalHandle())) call set_integration_step_unit_c(this%GetInternalHandle(), int(value, c_int))
    end subroutine

    integer(ip) function get_integration_step_unit(this) result(value)
        class(vtkStreamTracer), intent(in) :: this
        value = 0_ip
        if (c_associated(this%GetInternalHandle())) value = int(get_integration_step_unit_c(this%GetInternalHandle()), ip)
    end function

    subroutine set_compute_vorticity(this, value)
        class(vtkStreamTracer), intent(inout) :: this
        logical, intent(in) :: value
        if (c_associated(this%GetInternalHandle())) &
            call set_compute_vorticity_c(this%GetInternalHandle(), merge(1_c_int, 0_c_int, value))
    end subroutine

    logical function get_compute_vorticity(this) result(value)
        class(vtkStreamTracer), intent(in) :: this
        value = .false.
        if (c_associated(this%GetInternalHandle())) value = get_compute_vorticity_c(this%GetInternalHandle()) /= 0_c_int
    end function
end module
