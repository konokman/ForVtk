program test_vortex_core
    use iso_c_binding, only: c_associated
    use vtk_precision_m, only: ip, rp, id
    use vtkVortexCore_m, only: vtkVortexCore
    use vtkXMLUnstructuredGridReader_m, only: vtkXMLUnstructuredGridReader
    use vtkUnstructuredGrid_m, only: vtkUnstructuredGrid
    use vtkPolyData_m, only: vtkPolyData
    use vtkPoints_m, only: vtkPoints
    use vtkPointData_m, only: vtkPointData
    use vtkDataArray_m, only: vtkDataArray
    use vtkDoubleArray_m, only: vtkDoubleArray
    use vtkDataObject_m, only: FIELD_ASSOCIATION_POINTS, FIELD_ASSOCIATION_CELLS
    implicit none

    ! Box 0<=x,y<=2.5, 0<=z<=2, hexahedra of size 0.5. Both fields are linear, so
    ! VTK gets the exact gradient.
    ! Velocity = (-2*(y-1.2), 2*(x-1.1), 1+z/2), rotation about x=1.1, y=1.2 with
    ! angular velocity 2 and axial strain rate 1/2.
    ! Tilted (single precision) = w x (p-p0) + w/2 with w = (0.6,-0.24,2) and
    ! p0 = (1.1,1.2,0), rigid rotation about the line p0+z*(0.3,-0.12,1).
    real(rp), parameter :: tol = 2.e-6_rp

    type(vtkUnstructuredGrid) :: grid
    character(4096) :: file
    character(32) :: mode

    call get_command_argument(1,file)
    call get_command_argument(2,mode)
    call read_grid()
    select case (mode)
    case ('axis')
        call check_field('Velocity')
        call check_field('Tilted')
        call check_no_vortex()
        print *, 'VORTEX_AXIS_PASS'
    case ('contract')
        call check_invalid()
        call check_ownership()
        print *, 'VORTEX_CONTRACT_PASS'
    case default
        error stop 'mode'
    end select
    call grid%Delete()
contains
    subroutine read_grid()
        type(vtkXMLUnstructuredGridReader) :: reader
        logical :: ok
        call reader%New()
        call reader%SetFileName(trim(file))
        call reader%Update(ok)
        if (.not. ok) error stop 'read'
        call reader%GetOutput(grid)
        call reader%Delete()
    end subroutine

    subroutine start(filter, field)
        type(vtkVortexCore), intent(inout) :: filter
        character(*), intent(in) :: field
        call filter%New()
        call filter%SetInputData(grid)
        call filter%SetInputArrayToProcess(0_ip,0_ip,0_ip,FIELD_ASSOCIATION_POINTS,field)
    end subroutine

    subroutine check_field(field)
        character(*), intent(in) :: field
        type(vtkVortexCore) :: filter
        type(vtkPolyData) :: mesh
        call start(filter, field)
        call filter%Update()
        call filter%GetOutput(mesh)
        call check_mesh(mesh, field)
        call mesh%Delete()
        call filter%Delete()
    end subroutine

    ! One polyline along the axis through all faces, with the exact criteria.
    subroutine check_mesh(mesh, field)
        type(vtkPolyData), intent(in) :: mesh
        character(*), intent(in) :: field
        type(vtkPoints) :: points
        type(vtkPointData) :: fields
        integer(id), allocatable :: ids(:)
        integer(id) :: k, n
        real(rp) :: p(3), slope(2), rate, q, determinant
        real(rp), allocatable :: z(:)
        logical :: ok
        logical, allocatable :: used(:)

        if (field == 'Velocity') then
            ! Strain diag(0,0,1/2), rotation rate 2. Five planes in z.
            slope = 0._rp
            rate = 2._rp
            n = 5_id
            q = (rate-0.5_rp)/2
            ! VTK uses half the velocity gradient here
            determinant = rate**2*0.5_rp/8
        else
            ! No strain. Five planes in z and the planes x=1.5 and y=1.
            slope = [0.3_rp,-0.12_rp]
            rate = norm2([0.6_rp,0.24_rp,2._rp])
            n = 7_id
            q = rate/2
            determinant = 0._rp
        end if
        if (mesh%GetNumberOfPoints() /= n) error stop 'point count'
        if (mesh%GetNumberOfCells() /= 1_id) error stop 'line count'
        call mesh%GetCellPointIds(0_id,ids)
        if (size(ids,kind=id) /= n) error stop 'line size'
        call mesh%GetPoints(points)
        call mesh%GetPointData(fields)
        allocate(z(n),used(n))
        used = .false.
        do k = 1_id, n
            if (ids(k) < 0_id .or. ids(k) >= n) error stop 'point id'
            if (used(ids(k)+1_id)) error stop 'repeated point'
            used(ids(k)+1_id) = .true.
            call points%GetPoint(ids(k),p,ok)
            if (.not. ok) error stop 'point'
            z(k) = p(3)
            if (.not. all(abs(p(1:2)-[1.1_rp,1.2_rp]-slope*p(3)) < tol)) error stop 'point is not on the axis'
        end do
        if (z(1) > z(n)) z = z(n:1_id:-1_id)
        if (.not. all(z(2:) > z(:n-1_id)+tol)) error stop 'line order'
        if (.not. (abs(z(1)) < tol .and. abs(z(n)-2._rp) < tol)) error stop 'line ends'

        call check_values(fields, 'q-criterion', n, q)
        call check_values(fields, 'delta-criterion', n, (q/3)**3+(determinant/2)**2)
        call check_values(fields, 'lambda_2-criterion', n, -rate**2)
        call check_values(fields, 'lambda_ci-criterion', n, rate/2)
        call check_values(fields, 'vorticity_magnitude', n, 2*rate)
        call fields%Delete()
        call points%Delete()
    end subroutine

    subroutine check_values(fields, name, n, expected)
        type(vtkPointData), intent(in) :: fields
        character(*), intent(in) :: name
        integer(id), intent(in) :: n
        real(rp), intent(in) :: expected
        type(vtkDataArray) :: values
        integer(id) :: k
        call fields%GetArray(name,values)
        if (values%GetNumberOfTuples() /= n) error stop 'criterion count'
        do k = 0_id, n-1_id
            if (.not. (abs(values%GetComponent(k,0_ip)-expected) < 5*tol)) then
                print *, name, values%GetComponent(k,0_ip), expected
                error stop 'criterion value'
            end if
        end do
        call values%Delete()
    end subroutine

    ! A constant field has no rotation. Guide = (z/2,0,1) is a shear, where strain
    ! and rotation are equal.
    subroutine check_no_vortex()
        type(vtkVortexCore) :: filter
        call add_array('Constant', 3_ip, grid%GetNumberOfPoints())
        call start(filter, 'Constant')
        call expect_empty(filter, 'constant field')
        call filter%SetInputArrayToProcess(0_ip,0_ip,0_ip,FIELD_ASSOCIATION_POINTS,'Guide')
        call expect_empty(filter, 'shear field')
        call filter%Delete()
    end subroutine

    subroutine expect_empty(filter, what)
        type(vtkVortexCore), intent(inout) :: filter
        character(*), intent(in) :: what
        type(vtkPolyData) :: mesh
        call filter%Update()
        call filter%GetOutput(mesh)
        if (.not. c_associated(mesh%GetInternalHandle())) error stop 'no output object'
        if (mesh%GetNumberOfPoints() /= 0_id .or. mesh%GetNumberOfCells() /= 0_id) then
            print *, what
            error stop 'output is not empty'
        end if
        call mesh%Delete()
    end subroutine

    ! VTK reports an error for each invalid setting and the output is empty.
    ! A valid setting afterwards works again.
    subroutine check_invalid()
        type(vtkVortexCore) :: filter
        type(vtkUnstructuredGrid) :: no_grid
        type(vtkPolyData) :: mesh
        character(12), parameter :: reserved(3) = [character(12) :: 'jacobian','vorticity','acceleration']
        integer :: i

        ! Null object
        call filter%SetInputData(grid)
        call filter%SetInputArrayToProcess(0_ip,0_ip,0_ip,FIELD_ASSOCIATION_POINTS,'Velocity')
        call filter%Update()
        call filter%GetOutput(mesh)
        if (c_associated(mesh%GetInternalHandle())) error stop 'null output'

        call filter%New()
        call filter%SetInputData(no_grid)
        call expect_empty(filter, 'no input')
        call filter%SetInputData(grid)
        call filter%SetInputArrayToProcess(0_ip,0_ip,0_ip,FIELD_ASSOCIATION_POINTS,'Absent')
        call expect_empty(filter, 'missing array')
        call filter%SetInputArrayToProcess(0_ip,0_ip,0_ip,FIELD_ASSOCIATION_CELLS,'CellVectors')
        call expect_empty(filter, 'cell array')
        call add_array('Pair', 2_ip, grid%GetNumberOfPoints())
        call filter%SetInputArrayToProcess(0_ip,0_ip,0_ip,FIELD_ASSOCIATION_POINTS,'Pair')
        call expect_empty(filter, 'two components')
        call add_array('Short', 3_ip, 3_id)
        call filter%SetInputArrayToProcess(0_ip,0_ip,0_ip,FIELD_ASSOCIATION_POINTS,'Short')
        call expect_empty(filter, 'short array')
        ! VTK interpolates every point array, so replace the short one
        call add_array('Short', 3_ip, grid%GetNumberOfPoints())
        do i = 1, size(reserved)
            call add_array(trim(reserved(i)), 3_ip, grid%GetNumberOfPoints())
            call filter%SetInputArrayToProcess(0_ip,0_ip,0_ip,FIELD_ASSOCIATION_POINTS,trim(reserved(i)))
            call expect_empty(filter, 'reserved name')
        end do

        ! Other input arrays may have these names
        call filter%SetInputArrayToProcess(0_ip,0_ip,0_ip,FIELD_ASSOCIATION_POINTS,'Velocity')
        call filter%Update()
        call filter%GetOutput(mesh)
        call check_mesh(mesh, 'Velocity')

        call no_grid%New()
        call filter%SetInputData(no_grid)
        call expect_empty(filter, 'grid without cells')
        call no_grid%Delete()
        call mesh%Delete()
        call filter%Delete()
    end subroutine

    subroutine add_array(name, components, count)
        character(*), intent(in) :: name
        integer(ip), intent(in) :: components
        integer(id), intent(in) :: count
        type(vtkDoubleArray) :: values
        type(vtkPointData) :: fields
        real(rp) :: tuple(components)
        integer(id) :: i

        tuple = 1._rp
        call values%New()
        call values%SetNumberOfComponents(components)
        call values%SetName(name)
        do i = 0_id, count-1_id
            if (values%InsertNextTuple(tuple) /= i) error stop 'tuple id'
        end do
        call grid%GetPointData(fields)
        if (fields%AddArray(values) < 0) error stop 'add array'
        call fields%Delete()
        call values%Delete()
    end subroutine

    subroutine check_ownership()
        type(vtkVortexCore) :: first, second
        type(vtkPolyData) :: mesh

        call start(first, 'Tilted')
        ! The filter keeps the input after the wrapper releases it
        call grid%Delete()
        ! Assignment shares one VTK object
        second = first
        if (.not. c_associated(second%GetInternalHandle(),first%GetInternalHandle())) error stop 'assignment'
        call first%Delete()
        if (c_associated(first%GetInternalHandle())) error stop 'deleted handle'
        call second%Update()
        ! The output outlives the filter
        call second%GetOutput(mesh)
        call second%Delete()
        call second%Delete()
        call check_mesh(mesh, 'Tilted')
        call mesh%Delete()
    end subroutine
end program
