module vtkVortexCore_m
    use iso_c_binding, only: c_ptr, c_associated, c_int, c_char, c_null_char
    use vtkObjectHandle_m, only: vtkObjectHandle
    use vtkUnstructuredGrid_m, only: vtkUnstructuredGrid
    use vtkPolyData_m, only: vtkPolyData
    use vtk_precision_m, only: ip
    implicit none
    private
    public :: vtkVortexCore

    ! Vortex core lines: velocity parallel to the acceleration J*v, where J is the
    ! velocity gradient, at points that also pass the vortex criteria of VTK.
    !
    ! - The velocity must be a named point array with three components. The names
    !   jacobian, vorticity and acceleration are reserved for the output.
    ! - Only linear 3D cells are used. An input without them gives an empty output.
    ! - The lines have the point arrays q-criterion, delta-criterion,
    !   lambda_2-criterion, lambda_ci-criterion and vorticity_magnitude.
    ! - The criteria have the scaling of VTK 9.6, not of the literature. The
    !   q-criterion is half the difference of the spectral norms (not squared) of
    !   the vorticity and strain tensors, and the lambda_ci-criterion is half the
    !   swirling strength.
    ! - The limits of vtkParallelVectors on diagonals, edges and singular faces
    !   apply here too.
    ! - HigherOrderMethod is not available. VTK 9.6 reads the wrong components of
    !   the second derivatives and returns wrong lines.
    type, extends(vtkObjectHandle) :: vtkVortexCore
    contains
        procedure :: New => core_new
        procedure :: SetInputData => core_setinputdata
        procedure :: SetInputArrayToProcess => core_setinputarraytoprocess
        procedure :: Update => core_update
        procedure :: GetOutput => core_getoutput
    end type

    interface
        function new_c() bind(c, name="vtkVortexCore_New") result(p)
            import :: c_ptr
            type(c_ptr) :: p
        end function
        subroutine setinputdata_c(p, data) bind(c, name="vtkVortexCore_SetInputData")
            import :: c_ptr
            type(c_ptr), value :: p, data
        end subroutine
        subroutine setinputarraytoprocess_c(p, idx, port, connection, association, name) &
            bind(c, name="vtkVortexCore_SetInputArrayToProcess")
            import :: c_ptr, c_int, c_char
            type(c_ptr), value :: p
            integer(c_int), value :: idx, port, connection, association
            character(kind=c_char), intent(in) :: name(*)
        end subroutine
        subroutine update_c(p) bind(c, name="vtkVortexCore_Update")
            import :: c_ptr
            type(c_ptr), value :: p
        end subroutine
        function getoutput_c(p) bind(c, name="vtkVortexCore_GetOutput") result(data)
            import :: c_ptr
            type(c_ptr), value :: p
            type(c_ptr) :: data
        end function
    end interface
contains
    subroutine core_new(this)
        class(vtkVortexCore), intent(inout) :: this
        call this%AdoptInternalHandle(new_c())
    end subroutine

    subroutine core_setinputdata(this, data)
        class(vtkVortexCore), intent(inout) :: this
        type(vtkUnstructuredGrid), intent(in) :: data
        if (.not. c_associated(this%GetInternalHandle())) return
        if (.not. c_associated(data%GetInternalHandle())) return
        call setinputdata_c(this%GetInternalHandle(), data%GetInternalHandle())
    end subroutine

    subroutine core_setinputarraytoprocess(this, idx, port, connection, association, name)
        class(vtkVortexCore), intent(inout) :: this
        integer(ip), intent(in) :: idx, port, connection, association
        character(*), intent(in) :: name
        if (c_associated(this%GetInternalHandle())) &
            call setinputarraytoprocess_c(this%GetInternalHandle(), int(idx,c_int), int(port,c_int), &
                                          int(connection,c_int), int(association,c_int), trim(name)//c_null_char)
    end subroutine

    subroutine core_update(this)
        class(vtkVortexCore), intent(inout) :: this
        if (c_associated(this%GetInternalHandle())) call update_c(this%GetInternalHandle())
    end subroutine

    subroutine core_getoutput(this, data)
        class(vtkVortexCore), intent(in) :: this
        type(vtkPolyData), intent(inout) :: data
        call data%Delete()
        if (.not. c_associated(this%GetInternalHandle())) return
        call data%AdoptInternalHandle(getoutput_c(this%GetInternalHandle()))
    end subroutine
end module
