! ForVtk helper module (not part of the original VTK C++ API).
! VTK has no class with this name. The source gives velocity fields in memory to
! the VTK filters that work on a series of time steps.
module ForVtkTemporalSource_m
    use iso_c_binding, only: c_ptr, c_associated, c_int, c_long_long, c_double
    use vtkObjectHandle_m, only: vtkObjectHandle
    use vtkUnstructuredGrid_m, only: vtkUnstructuredGrid
    use vtk_precision_m, only: rp, id
    implicit none
    private
    public :: ForVtkTemporalSource

    ! Reasons for a refused time step; the bridge has the others.
    integer(c_int), parameter :: no_source = -1_c_int, bad_velocity = 3_c_int, bad_points = 4_c_int, empty_mesh = 7_c_int

    ! A fixed, moving or changing mesh and a velocity field for each time step.
    !
    ! - SetMesh copies the points and the cells, one time for all steps. Point
    !   and cell arrays of the mesh are not used. A second call is refused.
    ! - AddTimeStep copies velocity(3,points). Later changes to the array of the
    !   solver have no effect. The array is named Velocity in VTK.
    ! - AddTimeStep(time,velocity,points) is for a moving mesh. It also copies
    !   points(3,points), the positions of the mesh points at this time. Cells
    !   and the order of the points stay as in SetMesh. The positions of SetMesh
    !   are then not used. The first step decides: all steps have points or none.
    ! - AddTimeStep(time,velocity,grid) is for a solver that makes a new mesh: the
    !   number of points, the cells and their types can change. Do not call
    !   SetMesh. The first step has a grid. A later step has a new grid, or it
    !   keeps the cells of the step before it: with points if the mesh moved, or
    !   with the velocity only. The grid is copied, without its arrays.
    !   velocity(:,i) belongs to point i-1 of this grid.
    ! - velocity is always the velocity of the flow in the fixed frame of the
    !   positions, also on a moving mesh. An ALE solver that has the velocity
    !   relative to the mesh must add the velocity of the mesh.
    ! - The time must be finite and larger than the time of the last step. A
    !   refused call changes nothing. Without ok it stops the program. message
    !   gets the reason, or is blank after an accepted step.
    ! - All steps stay in memory until the source and its filters are deleted,
    !   if SetNoPriorTemporalAccessInformationKey is not used.
    ! - SetNoPriorTemporalAccessInformationKey is for tracking while the solver
    !   runs. Call it before the first step. The source then keeps two steps, and
    !   the filters go on from their last step. Update each filter after each
    !   AddTimeStep. A step that a connected filter still needs is not dropped:
    !   AddTimeStep is refused then. Connect the filters before the third step.
    ! - GetNumberOfTimeSteps counts all added steps, also the dropped ones.
    type, extends(vtkObjectHandle) :: ForVtkTemporalSource
    contains
        procedure :: New => source_new
        procedure :: SetMesh => set_mesh
        procedure :: SetNoPriorTemporalAccessInformationKey => keep_two_steps
        procedure, private :: add_time_step
        procedure, private :: add_moving_time_step
        procedure, private :: add_new_mesh_time_step
        generic :: AddTimeStep => add_time_step, add_moving_time_step, add_new_mesh_time_step
        procedure :: GetNumberOfTimeSteps => number_of_time_steps
    end type

    interface
        function new_c() bind(c, name="ForVtkTemporalSource_New") result(p)
            import :: c_ptr
            type(c_ptr) :: p
        end function
        function set_mesh_c(p, grid) bind(c, name="ForVtkTemporalSource_SetMesh") result(status)
            import :: c_ptr, c_int
            type(c_ptr), value :: p, grid
            integer(c_int) :: status
        end function
        function keep_two_steps_c(p) &
                bind(c, name="ForVtkTemporalSource_SetNoPriorTemporalAccessInformationKey") result(status)
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int) :: status
        end function
        function add_time_step_c(p, time, velocity, points) &
                bind(c, name="ForVtkTemporalSource_AddTimeStep") result(status)
            import :: c_ptr, c_int, c_long_long, c_double
            type(c_ptr), value :: p
            real(c_double), value :: time
            real(c_double), intent(in) :: velocity(*)
            integer(c_long_long), value :: points
            integer(c_int) :: status
        end function
        function add_moving_time_step_c(p, time, velocity, coordinates, points) &
                bind(c, name="ForVtkTemporalSource_AddTimeStepWithPoints") result(status)
            import :: c_ptr, c_int, c_long_long, c_double
            type(c_ptr), value :: p
            real(c_double), value :: time
            real(c_double), intent(in) :: velocity(*), coordinates(*)
            integer(c_long_long), value :: points
            integer(c_int) :: status
        end function
        function add_new_mesh_time_step_c(p, time, velocity, grid, points) &
                bind(c, name="ForVtkTemporalSource_AddTimeStepWithMesh") result(status)
            import :: c_ptr, c_int, c_long_long, c_double
            type(c_ptr), value :: p, grid
            real(c_double), value :: time
            real(c_double), intent(in) :: velocity(*)
            integer(c_long_long), value :: points
            integer(c_int) :: status
        end function
        function refusal_c(p) bind(c, name="ForVtkTemporalSource_GetRefusal") result(reason)
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int) :: reason
        end function
        function number_of_time_steps_c(p) &
                bind(c, name="ForVtkTemporalSource_GetNumberOfTimeSteps") result(n)
            import :: c_ptr, c_long_long
            type(c_ptr), value :: p
            integer(c_long_long) :: n
        end function
    end interface
contains
    subroutine source_new(this)
        class(ForVtkTemporalSource), intent(inout) :: this
        call this%AdoptInternalHandle(new_c())
    end subroutine

    subroutine set_mesh(this, grid, ok)
        class(ForVtkTemporalSource), intent(inout) :: this
        type(vtkUnstructuredGrid), intent(in) :: grid
        logical, optional, intent(out) :: ok
        logical :: success

        success = c_associated(this%GetInternalHandle()) .and. c_associated(grid%GetInternalHandle())
        if (success) success = set_mesh_c(this%GetInternalHandle(), grid%GetInternalHandle()) == 1_c_int
        if (present(ok)) then
            ok = success
        else if (.not. success) then
            error stop 'SetMesh failed: the mesh needs points and cells and can be set once'
        end if
    end subroutine

    subroutine keep_two_steps(this, ok)
        class(ForVtkTemporalSource), intent(inout) :: this
        logical, optional, intent(out) :: ok
        logical :: success

        success = c_associated(this%GetInternalHandle())
        if (success) success = keep_two_steps_c(this%GetInternalHandle()) == 1_c_int
        if (present(ok)) then
            ok = success
        else if (.not. success) then
            error stop 'SetNoPriorTemporalAccessInformationKey failed: call it before the first time step'
        end if
    end subroutine

    subroutine add_time_step(this, time, velocity, ok, message)
        class(ForVtkTemporalSource), intent(inout) :: this
        real(rp), intent(in) :: time
        real(rp), contiguous, intent(in) :: velocity(:,:)
        logical, optional, intent(out) :: ok
        character(*), optional, intent(out) :: message
        integer(c_int) :: reason

        if (.not. c_associated(this%GetInternalHandle())) then
            reason = no_source
        else if (size(velocity, 1) /= 3) then
            reason = bad_velocity
        else
            reason = 0_c_int
            if (add_time_step_c(this%GetInternalHandle(), real(time, c_double), velocity, &
                size(velocity, 2, kind=c_long_long)) /= 1_c_int) &
                reason = refusal_c(this%GetInternalHandle())
        end if
        call finish_step(reason,ok,message)
    end subroutine

    subroutine add_moving_time_step(this, time, velocity, points, ok, message)
        class(ForVtkTemporalSource), intent(inout) :: this
        real(rp), intent(in) :: time
        real(rp), contiguous, intent(in) :: velocity(:,:)
        real(rp), contiguous, intent(in) :: points(:,:)
        logical, optional, intent(out) :: ok
        character(*), optional, intent(out) :: message
        integer(c_int) :: reason

        if (.not. c_associated(this%GetInternalHandle())) then
            reason = no_source
        else if (size(velocity, 1) /= 3) then
            reason = bad_velocity
        else if (any(shape(points) /= shape(velocity))) then
            reason = bad_points
        else
            reason = 0_c_int
            if (add_moving_time_step_c(this%GetInternalHandle(), real(time, c_double), velocity, &
                points, size(velocity, 2, kind=c_long_long)) /= 1_c_int) &
                reason = refusal_c(this%GetInternalHandle())
        end if
        call finish_step(reason,ok,message)
    end subroutine

    subroutine add_new_mesh_time_step(this, time, velocity, grid, ok, message)
        class(ForVtkTemporalSource), intent(inout) :: this
        real(rp), intent(in) :: time
        real(rp), contiguous, intent(in) :: velocity(:,:)
        type(vtkUnstructuredGrid), intent(in) :: grid
        logical, optional, intent(out) :: ok
        character(*), optional, intent(out) :: message
        integer(c_int) :: reason

        if (.not. c_associated(this%GetInternalHandle())) then
            reason = no_source
        else if (size(velocity, 1) /= 3) then
            reason = bad_velocity
        else if (.not. c_associated(grid%GetInternalHandle())) then
            reason = empty_mesh
        else
            reason = 0_c_int
            if (add_new_mesh_time_step_c(this%GetInternalHandle(), real(time, c_double), velocity, &
                grid%GetInternalHandle(), size(velocity, 2, kind=c_long_long)) /= 1_c_int) &
                reason = refusal_c(this%GetInternalHandle())
        end if
        call finish_step(reason,ok,message)
    end subroutine

    subroutine finish_step(reason, ok, message)
        integer(c_int), intent(in) :: reason
        logical, optional, intent(out) :: ok
        character(*), optional, intent(out) :: message
        character(:), allocatable :: text

        text = ''
        if (reason /= 0_c_int) text = refusal_text(reason)
        if (present(message)) message = text
        if (present(ok)) then
            ok = reason == 0_c_int
        else if (reason /= 0_c_int) then
            error stop 'AddTimeStep failed: '//text
        end if
    end subroutine

    function refusal_text(reason) result(text)
        integer(c_int), intent(in) :: reason
        character(:), allocatable :: text

        select case (reason)
        case (no_source)
            text = 'the source is not created'
        case (1_c_int)
            text = 'no mesh: call SetMesh, or give a grid with the first time step'
        case (2_c_int)
            text = 'the time must be finite and larger than the time of the last step'
        case (bad_velocity)
            text = 'velocity(3,points) needs one velocity for each mesh point'
        case (bad_points)
            text = 'the positions must be finite, and points must have the shape of velocity'
        case (5_c_int)
            text = 'a filter still needs the oldest time step: update each filter after each step'
        case (6_c_int)
            text = 'the first time step decides: with or without points after SetMesh, or a grid without SetMesh'
        case (empty_mesh)
            text = 'the grid has no points or no cells'
        case (8_c_int)
            text = 'a cell refers to a point that the grid does not have'
        case (9_c_int)
            text = 'the cells have another dimension than in the first time step'
        case (10_c_int)
            text = 'a cell has more than 512 points'
        case (11_c_int)
            text = 'the mesh does not overlap the mesh of the step before it'
        case (12_c_int)
            text = 'not enough memory'
        case default
            text = 'unknown reason'
        end select
    end function

    integer(id) function number_of_time_steps(this) result(n)
        class(ForVtkTemporalSource), intent(in) :: this
        n = 0_id
        if (c_associated(this%GetInternalHandle())) n = int(number_of_time_steps_c(this%GetInternalHandle()), id)
    end function
end module
