module vtkEvenlySpacedStreamlines2D_m
    use iso_c_binding, only: c_ptr, c_associated, c_int, c_char, c_null_char, c_double
    use vtkObjectHandle_m, only: vtkObjectHandle
    use vtkUnstructuredGrid_m, only: vtkUnstructuredGrid
    use vtkPolyData_m, only: vtkPolyData
    use vtk_precision_m, only: ip, rp
    implicit none
    private
    public :: vtkEvenlySpacedStreamlines2D

    ! Evenly spaced streamlines of a vector field on a plane of constant z.
    !
    ! - The input must be flat in z, otherwise VTK reports an error and the
    !   output is empty. The same holds for a start position outside the input.
    ! - The vector array must have three components. The names IntegrationTime,
    !   Vorticity, Rotation and AngularVelocity are reserved for the output.
    ! - SetStartPosition is the seed of the first streamline. The other seeds are
    !   placed by VTK. The default is (0,0,0).
    ! - SetSeparatingDistance is in cell lengths (the diagonal of the cell at the
    !   start position) and must be positive. The default is 1. New seeds keep
    !   this distance. A streamline ends at half this distance from another one.
    ! - VTK uses Runge-Kutta 2 with a step of half a cell length. Distances are
    !   measured between streamline points, so use a separating distance of at
    !   least one cell length.
    ! - Lines stop at the last complete step inside the input.
    ! - Each seed gives up to two lines, forward and backward. Lines of one seed
    !   share the value of the SeedIds cell array. VTK 9.6 drops all cell arrays
    !   when one of its seeds gives no line, so check that the array exists. A
    !   direction without a complete step leaves a point that is in no line.
    type, extends(vtkObjectHandle) :: vtkEvenlySpacedStreamlines2D
    contains
        procedure :: New => evenly_new
        procedure :: SetInputData => evenly_setinputdata
        procedure :: SetInputArrayToProcess => evenly_setinputarraytoprocess
        procedure :: SetStartPosition => evenly_setstartposition
        procedure :: SetSeparatingDistance => evenly_setseparatingdistance
        procedure :: Update => evenly_update
        procedure :: GetOutput => evenly_getoutput
    end type

    interface
        function new_c() bind(c, name="vtkEvenlySpacedStreamlines2D_New") result(p)
            import :: c_ptr
            type(c_ptr) :: p
        end function
        subroutine setinputdata_c(p, data) bind(c, name="vtkEvenlySpacedStreamlines2D_SetInputData")
            import :: c_ptr
            type(c_ptr), value :: p, data
        end subroutine
        subroutine setinputarraytoprocess_c(p, idx, port, connection, association, name) &
            bind(c, name="vtkEvenlySpacedStreamlines2D_SetInputArrayToProcess")
            import :: c_ptr, c_int, c_char
            type(c_ptr), value :: p
            integer(c_int), value :: idx, port, connection, association
            character(kind=c_char), intent(in) :: name(*)
        end subroutine
        subroutine setstartposition_c(p, xyz) bind(c, name="vtkEvenlySpacedStreamlines2D_SetStartPosition")
            import :: c_ptr, c_double
            type(c_ptr), value :: p
            real(c_double), intent(in) :: xyz(3)
        end subroutine
        subroutine setseparatingdistance_c(p, distance) &
            bind(c, name="vtkEvenlySpacedStreamlines2D_SetSeparatingDistance")
            import :: c_ptr, c_double
            type(c_ptr), value :: p
            real(c_double), value :: distance
        end subroutine
        subroutine update_c(p) bind(c, name="vtkEvenlySpacedStreamlines2D_Update")
            import :: c_ptr
            type(c_ptr), value :: p
        end subroutine
        function getoutput_c(p) bind(c, name="vtkEvenlySpacedStreamlines2D_GetOutput") result(data)
            import :: c_ptr
            type(c_ptr), value :: p
            type(c_ptr) :: data
        end function
    end interface
contains
    subroutine evenly_new(this)
        class(vtkEvenlySpacedStreamlines2D), intent(inout) :: this
        call this%AdoptInternalHandle(new_c())
    end subroutine

    subroutine evenly_setinputdata(this, data)
        class(vtkEvenlySpacedStreamlines2D), intent(inout) :: this
        type(vtkUnstructuredGrid), intent(in) :: data
        if (.not. c_associated(this%GetInternalHandle())) return
        if (.not. c_associated(data%GetInternalHandle())) return
        call setinputdata_c(this%GetInternalHandle(), data%GetInternalHandle())
    end subroutine

    subroutine evenly_setinputarraytoprocess(this, idx, port, connection, association, name)
        class(vtkEvenlySpacedStreamlines2D), intent(inout) :: this
        integer(ip), intent(in) :: idx, port, connection, association
        character(*), intent(in) :: name
        if (c_associated(this%GetInternalHandle())) &
            call setinputarraytoprocess_c(this%GetInternalHandle(), int(idx,c_int), int(port,c_int), &
                                          int(connection,c_int), int(association,c_int), trim(name)//c_null_char)
    end subroutine

    subroutine evenly_setstartposition(this, xyz)
        class(vtkEvenlySpacedStreamlines2D), intent(inout) :: this
        real(rp), intent(in) :: xyz(3)
        if (c_associated(this%GetInternalHandle())) &
            call setstartposition_c(this%GetInternalHandle(), real(xyz,c_double))
    end subroutine

    subroutine evenly_setseparatingdistance(this, distance)
        class(vtkEvenlySpacedStreamlines2D), intent(inout) :: this
        real(rp), intent(in) :: distance
        if (c_associated(this%GetInternalHandle())) &
            call setseparatingdistance_c(this%GetInternalHandle(), real(distance,c_double))
    end subroutine

    subroutine evenly_update(this)
        class(vtkEvenlySpacedStreamlines2D), intent(inout) :: this
        if (c_associated(this%GetInternalHandle())) call update_c(this%GetInternalHandle())
    end subroutine

    subroutine evenly_getoutput(this, data)
        class(vtkEvenlySpacedStreamlines2D), intent(in) :: this
        type(vtkPolyData), intent(inout) :: data
        call data%Delete()
        if (.not. c_associated(this%GetInternalHandle())) return
        call data%AdoptInternalHandle(getoutput_c(this%GetInternalHandle()))
    end subroutine
end module
