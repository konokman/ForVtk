module vtkParticleTracerBase_m
    use iso_c_binding, only: c_ptr, c_associated, c_int, c_double
    use ForVtkTemporalSource_m, only: ForVtkTemporalSource
    use vtkObjectHandle_m, only: vtkObjectHandle
    use vtkPolyData_m, only: vtkPolyData
    use vtk_precision_m, only: ip, rp
    implicit none
    private
    public :: vtkParticleTracerBase

    ! Common part of the filters that move particles through time steps.
    !
    ! - ForVtkSetInputSource is a ForVtk helper that connects the time steps. A
    !   filter keeps its first source; use a new filter for another source.
    ! - SetInputData takes the seeds on port 1. The filter gets a copy.
    ! - UpdateTimeStep moves the particles from the first time step to the last
    !   step at or before the given time. A time before the first step gives the
    !   start points. A time after the last step gives the last step. NaN and
    !   infinity are refused.
    ! - An earlier time starts the forward tracking again. The filters cannot
    !   track particles backward in time.
    ! - If the source keeps two steps (SetNoPriorTemporalAccessInformationKey), a
    !   call uses only the new steps. An earlier time and other seeds are refused
    !   after the first call.
    ! - Point arrays of the output: Velocity, ParticleAge (time since the start of
    !   the particle), InjectedPointId (number of the seed) and InjectionStepId
    !   (time step in which the particle started), with other VTK arrays.
    type, abstract, extends(vtkObjectHandle) :: vtkParticleTracerBase
    contains
        procedure :: ForVtkSetInputSource => set_input_source
        procedure :: SetInputData => set_input_data
        procedure :: UpdateTimeStep => update_time_step
        procedure :: GetOutput => get_output
    end type

    interface
        function set_input_source_c(p, source) &
                bind(c, name="vtkParticleTracerBase_ForVtkSetInputSource") result(status)
            import :: c_ptr, c_int
            type(c_ptr), value :: p, source
            integer(c_int) :: status
        end function
        function set_input_data_c(p, port, seeds) bind(c, name="vtkParticleTracerBase_SetInputData") result(status)
            import :: c_ptr, c_int
            type(c_ptr), value :: p, seeds
            integer(c_int), value :: port
            integer(c_int) :: status
        end function
        function update_time_step_c(p, time) bind(c, name="vtkParticleTracerBase_UpdateTimeStep") result(status)
            import :: c_ptr, c_int, c_double
            type(c_ptr), value :: p
            real(c_double), value :: time
            integer(c_int) :: status
        end function
        function get_output_c(p) bind(c, name="vtkParticleTracerBase_GetOutput") result(output)
            import :: c_ptr
            type(c_ptr), value :: p
            type(c_ptr) :: output
        end function
    end interface
contains
    subroutine set_input_source(this, source, ok)
        class(vtkParticleTracerBase), intent(inout) :: this
        type(ForVtkTemporalSource), intent(in) :: source
        logical, optional, intent(out) :: ok
        logical :: success

        success = c_associated(this%GetInternalHandle()) .and. c_associated(source%GetInternalHandle())
        if (success) success = set_input_source_c(this%GetInternalHandle(), source%GetInternalHandle()) == 1_c_int
        if (present(ok)) then
            ok = success
        else if (.not. success) then
            error stop 'ForVtkSetInputSource failed: the filter has another source, or the source dropped its first step'
        end if
    end subroutine

    subroutine set_input_data(this, port, seeds, ok)
        class(vtkParticleTracerBase), intent(inout) :: this
        integer(ip), intent(in) :: port
        type(vtkPolyData), intent(in) :: seeds
        logical, optional, intent(out) :: ok
        logical :: success

        success = c_associated(this%GetInternalHandle()) .and. c_associated(seeds%GetInternalHandle())
        if (success) success = set_input_data_c(this%GetInternalHandle(), int(port, c_int), &
            seeds%GetInternalHandle()) == 1_c_int
        if (present(ok)) then
            ok = success
        else if (.not. success) then
            error stop 'SetInputData failed: use port 1 and seeds with a point, before the tracking if the source keeps two steps'
        end if
    end subroutine

    subroutine update_time_step(this, time, ok)
        class(vtkParticleTracerBase), intent(inout) :: this
        real(rp), intent(in) :: time
        logical, optional, intent(out) :: ok
        logical :: success

        success = c_associated(this%GetInternalHandle())
        if (success) success = update_time_step_c(this%GetInternalHandle(), real(time, c_double)) == 1_c_int
        if (present(ok)) then
            ok = success
        else if (.not. success) then
            error stop 'UpdateTimeStep failed: check the source, its time steps, the seeds and the time'
        end if
    end subroutine

    subroutine get_output(this, data)
        class(vtkParticleTracerBase), intent(in) :: this
        type(vtkPolyData), intent(inout) :: data
        call data%Delete()
        if (c_associated(this%GetInternalHandle())) call data%AdoptInternalHandle(get_output_c(this%GetInternalHandle()))
    end subroutine
end module
