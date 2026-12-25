module vtkVectorFieldTopology_m
    use iso_c_binding, only: c_ptr, c_associated, c_int, c_char, c_null_char, c_double
    use vtkObjectHandle_m, only: vtkObjectHandle
    use vtkUnstructuredGrid_m, only: vtkUnstructuredGrid
    use vtkPolyData_m, only: vtkPolyData
    use vtk_precision_m, only: ip, rp
    implicit none
    private
    public :: vtkVectorFieldTopology

    ! Critical points of a vector field and the lines and surfaces that separate
    ! regions of different flow.
    !
    ! GetOutput(data, port), all vtkPolyData, port 0 when not given:
    !   0 critical points with the point arrays type, typeDetailed and gradient
    !   1 separating lines from saddles, with the point arrays index and iteration
    !   2 separating surfaces from 3D saddles, only with SetComputeSurfaces(.true.)
    !   3, 4 boundary switch points and their lines, always empty here because
    !        VTK keeps this option off by default
    ! type is the number of positive eigenvalues of the gradient. In 2D 0 is a
    ! sink, 1 a saddle, 2 a source and 3 a center. In 3D 0 is a sink, 1 and 2 are
    ! saddles, 3 is a source and 4 a center. -1 is degenerate.
    ! typeDetailed in 2D: 0 attracting node, 1 attracting focus, 2 saddle,
    ! 3 repelling node, 4 repelling focus, 5 center. In 3D: 0 attracting node,
    ! 1 attracting focus, 2 node saddle type 1, 3 focus saddle type 1, 4 node
    ! saddle type 2, 5 focus saddle type 2, 6 repelling node, 7 repelling focus,
    ! 8 center.
    !
    ! - The vectors must be a named point array with three components.
    ! - Use linear cells. 2D input must be flat in z. The z component of the
    !   vectors is ignored there and the last diagonal value of gradient is 1.
    ! - A filter used with 3D cells cannot be used with 2D cells afterwards.
    ! - SetSeparatrixDistance is the distance between a saddle and the start of
    !   its lines, SetIntegrationStepSize the step. Both are in cell lengths and
    !   have the default 1. SetMaxNumSteps has the default 100. All three must be
    !   positive. With large values VTK 9.6 can return a line that goes back to
    !   its saddle, so use values below 1 on coarse grids.
    type, extends(vtkObjectHandle) :: vtkVectorFieldTopology
    contains
        procedure :: New => topology_new
        procedure :: SetInputData => topology_setinputdata
        procedure :: SetInputArrayToProcess => topology_setinputarraytoprocess
        procedure :: SetMaxNumSteps => topology_setmaxnumsteps
        procedure :: SetIntegrationStepSize => topology_setintegrationstepsize
        procedure :: SetSeparatrixDistance => topology_setseparatrixdistance
        procedure :: SetComputeSurfaces => topology_setcomputesurfaces
        procedure :: Update => topology_update
        procedure :: GetOutput => topology_getoutput
    end type

    interface
        function new_c() bind(c, name="vtkVectorFieldTopology_New") result(p)
            import :: c_ptr
            type(c_ptr) :: p
        end function
        subroutine setinputdata_c(p, data) bind(c, name="vtkVectorFieldTopology_SetInputData")
            import :: c_ptr
            type(c_ptr), value :: p, data
        end subroutine
        subroutine setinputarraytoprocess_c(p, idx, port, connection, association, name) &
            bind(c, name="vtkVectorFieldTopology_SetInputArrayToProcess")
            import :: c_ptr, c_int, c_char
            type(c_ptr), value :: p
            integer(c_int), value :: idx, port, connection, association
            character(kind=c_char), intent(in) :: name(*)
        end subroutine
        subroutine setmaxnumsteps_c(p, steps) bind(c, name="vtkVectorFieldTopology_SetMaxNumSteps")
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int), value :: steps
        end subroutine
        subroutine setintegrationstepsize_c(p, size) bind(c, name="vtkVectorFieldTopology_SetIntegrationStepSize")
            import :: c_ptr, c_double
            type(c_ptr), value :: p
            real(c_double), value :: size
        end subroutine
        subroutine setseparatrixdistance_c(p, distance) bind(c, name="vtkVectorFieldTopology_SetSeparatrixDistance")
            import :: c_ptr, c_double
            type(c_ptr), value :: p
            real(c_double), value :: distance
        end subroutine
        subroutine setcomputesurfaces_c(p, enabled) bind(c, name="vtkVectorFieldTopology_SetComputeSurfaces")
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int), value :: enabled
        end subroutine
        subroutine update_c(p) bind(c, name="vtkVectorFieldTopology_Update")
            import :: c_ptr
            type(c_ptr), value :: p
        end subroutine
        function getoutput_c(p, port) bind(c, name="vtkVectorFieldTopology_GetOutput") result(data)
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int), value :: port
            type(c_ptr) :: data
        end function
    end interface
contains
    subroutine topology_new(this)
        class(vtkVectorFieldTopology), intent(inout) :: this
        call this%AdoptInternalHandle(new_c())
    end subroutine

    subroutine topology_setinputdata(this, data)
        class(vtkVectorFieldTopology), intent(inout) :: this
        type(vtkUnstructuredGrid), intent(in) :: data
        if (.not. c_associated(this%GetInternalHandle())) return
        if (.not. c_associated(data%GetInternalHandle())) return
        call setinputdata_c(this%GetInternalHandle(), data%GetInternalHandle())
    end subroutine

    subroutine topology_setinputarraytoprocess(this, idx, port, connection, association, name)
        class(vtkVectorFieldTopology), intent(inout) :: this
        integer(ip), intent(in) :: idx, port, connection, association
        character(*), intent(in) :: name
        if (c_associated(this%GetInternalHandle())) &
            call setinputarraytoprocess_c(this%GetInternalHandle(), int(idx,c_int), int(port,c_int), &
                                          int(connection,c_int), int(association,c_int), trim(name)//c_null_char)
    end subroutine

    subroutine topology_setmaxnumsteps(this, steps)
        class(vtkVectorFieldTopology), intent(inout) :: this
        integer(ip), intent(in) :: steps
        if (c_associated(this%GetInternalHandle())) &
            call setmaxnumsteps_c(this%GetInternalHandle(), int(steps,c_int))
    end subroutine

    subroutine topology_setintegrationstepsize(this, size)
        class(vtkVectorFieldTopology), intent(inout) :: this
        real(rp), intent(in) :: size
        if (c_associated(this%GetInternalHandle())) &
            call setintegrationstepsize_c(this%GetInternalHandle(), real(size,c_double))
    end subroutine

    subroutine topology_setseparatrixdistance(this, distance)
        class(vtkVectorFieldTopology), intent(inout) :: this
        real(rp), intent(in) :: distance
        if (c_associated(this%GetInternalHandle())) &
            call setseparatrixdistance_c(this%GetInternalHandle(), real(distance,c_double))
    end subroutine

    subroutine topology_setcomputesurfaces(this, enabled)
        class(vtkVectorFieldTopology), intent(inout) :: this
        logical, intent(in) :: enabled
        if (c_associated(this%GetInternalHandle())) &
            call setcomputesurfaces_c(this%GetInternalHandle(), merge(1_c_int,0_c_int,enabled))
    end subroutine

    subroutine topology_update(this)
        class(vtkVectorFieldTopology), intent(inout) :: this
        if (c_associated(this%GetInternalHandle())) call update_c(this%GetInternalHandle())
    end subroutine

    subroutine topology_getoutput(this, data, port)
        class(vtkVectorFieldTopology), intent(in) :: this
        type(vtkPolyData), intent(inout) :: data
        integer(ip), intent(in), optional :: port
        integer(c_int) :: output_port
        call data%Delete()
        if (.not. c_associated(this%GetInternalHandle())) return
        output_port = 0_c_int
        if (present(port)) output_port = int(port,c_int)
        call data%AdoptInternalHandle(getoutput_c(this%GetInternalHandle(), output_port))
    end subroutine
end module
