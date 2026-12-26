program test_vector_field_topology
    use, intrinsic :: ieee_arithmetic, only: ieee_value, ieee_quiet_nan
    use iso_c_binding, only: c_associated
    use vtk_precision_m, only: ip, rp, id
    use vtkVectorFieldTopology_m, only: vtkVectorFieldTopology
    use vtkXMLUnstructuredGridReader_m, only: vtkXMLUnstructuredGridReader
    use vtkUnstructuredGrid_m, only: vtkUnstructuredGrid
    use vtkPolyData_m, only: vtkPolyData
    use vtkPoints_m, only: vtkPoints
    use vtkPointData_m, only: vtkPointData
    use vtkDataArray_m, only: vtkDataArray
    use vtkDoubleArray_m, only: vtkDoubleArray
    use vtkDataObject_m, only: FIELD_ASSOCIATION_POINTS, FIELD_ASSOCIATION_CELLS
    implicit none

    ! Fields are A*(p-center), added to two grids:
    ! stream_planar.vtu, plane z=0, 0<=x<=3, 0<=y<=5, cell diagonal 0.3125
    ! vector_core.vtu, box 0<=x,y<=2.5, 0<=z<=2, hexahedra of size 0.5
    real(rp), parameter :: planar_size(3) = [3._rp,5._rp,0._rp], solid_size(3) = [2.5_rp,2.5_rp,2._rp]
    real(rp), parameter :: planar_center(3) = [1.3_rp,2.2_rp,0._rp], solid_center(3) = [1.1_rp,1.2_rp,0.9_rp]
    ! Step and start distance in cell lengths, and the largest step length
    real(rp), parameter :: step = 0.25_rp, planar_step = step*0.3125_rp, solid_step = step*0.87_rp
    ! Points are stored in single precision.
    real(rp), parameter :: tol = 5.e-6_rp

    type(vtkUnstructuredGrid) :: planar, solid
    character(4096) :: folder
    character(32) :: mode

    call get_command_argument(1,folder)
    call get_command_argument(2,mode)
    call read_grid('stream_planar.vtu', planar)
    call read_grid('vector_core.vtu', solid)
    select case (mode)
    case ('planar')
        call check_planar()
        print *, 'TOPOLOGY_PLANAR_PASS'
    case ('solid')
        call check_solid()
        print *, 'TOPOLOGY_SOLID_PASS'
    case ('contract')
        call check_invalid()
        call check_ownership()
        print *, 'TOPOLOGY_CONTRACT_PASS'
    case default
        error stop 'mode'
    end select
    call planar%Delete()
    call solid%Delete()
contains
    subroutine read_grid(name, grid)
        character(*), intent(in) :: name
        type(vtkUnstructuredGrid), intent(inout) :: grid
        type(vtkXMLUnstructuredGridReader) :: reader
        logical :: ok
        call reader%New()
        call reader%SetFileName(trim(folder)//'/'//name)
        call reader%Update(ok)
        if (.not. ok) error stop 'read'
        call reader%GetOutput(grid)
        call reader%Delete()
    end subroutine

    ! rows = the matrix A row by row, as in the gradient array
    subroutine add_field(grid, name, rows, center)
        type(vtkUnstructuredGrid), intent(inout) :: grid
        character(*), intent(in) :: name
        real(rp), intent(in) :: rows(9), center(3)
        type(vtkDoubleArray) :: values
        type(vtkPointData) :: fields
        type(vtkPoints) :: points
        real(rp) :: p(3)
        integer(id) :: i
        logical :: ok

        call grid%GetPoints(points)
        call values%New()
        call values%SetNumberOfComponents(3_ip)
        call values%SetName(name)
        do i = 0_id, grid%GetNumberOfPoints()-1_id
            call points%GetPoint(i,p,ok)
            if (.not. ok) error stop 'grid point'
            p = p-center
            if (values%InsertNextTuple([dot_product(rows(1:3),p),dot_product(rows(4:6),p), &
                                        dot_product(rows(7:9),p)]) /= i) error stop 'tuple id'
        end do
        call grid%GetPointData(fields)
        if (fields%AddArray(values) < 0) error stop 'add array'
        call fields%Delete()
        call values%Delete()
        call points%Delete()
    end subroutine

    subroutine start(filter, grid, field)
        type(vtkVectorFieldTopology), intent(inout) :: filter
        type(vtkUnstructuredGrid), intent(in) :: grid
        character(*), intent(in) :: field
        call filter%New()
        call filter%SetInputData(grid)
        call filter%SetInputArrayToProcess(0_ip,0_ip,0_ip,FIELD_ASSOCIATION_POINTS,field)
        call filter%SetIntegrationStepSize(step)
        call filter%SetSeparatrixDistance(step)
    end subroutine

    ! One critical point with the given gradient and types
    subroutine check_critical(filter, rows, center, kind, detailed)
        type(vtkVectorFieldTopology), intent(in) :: filter
        real(rp), intent(in) :: rows(9), center(3)
        integer, intent(in) :: kind, detailed
        type(vtkPolyData) :: mesh
        type(vtkPoints) :: points
        type(vtkPointData) :: fields
        type(vtkDataArray) :: values
        real(rp) :: p(3)
        integer(ip) :: j
        logical :: ok

        call filter%GetOutput(mesh)
        if (mesh%GetNumberOfPoints() /= 1_id .or. mesh%GetNumberOfCells() /= 1_id) error stop 'critical point count'
        call mesh%GetPoints(points)
        call points%GetPoint(0_id,p,ok)
        if (.not. ok) error stop 'critical point'
        if (.not. all(abs(p-center) < tol)) error stop 'critical point position'
        call mesh%GetPointData(fields)
        call fields%GetArray('gradient',values)
        if (values%GetNumberOfTuples() /= 1_id) error stop 'gradient count'
        do j = 0_ip, 8_ip
            if (.not. (abs(values%GetComponent(0_id,j)-rows(j+1)) < 1.e-9_rp)) error stop 'gradient'
        end do
        call values%Delete()
        call fields%GetArray('type',values)
        if (nint(values%GetComponent(0_id,0_ip)) /= kind) error stop 'type'
        call values%Delete()
        call fields%GetArray('typeDetailed',values)
        if (nint(values%GetComponent(0_id,0_ip)) /= detailed) error stop 'detailed type'
        call values%Delete()
        call fields%Delete()
        call points%Delete()
        call mesh%Delete()
    end subroutine

    ! Straight lines from the saddle in the given directions, each once, up to
    ! the boundary of the domain.
    subroutine check_lines(filter, center, directions, size_max, largest_step)
        type(vtkVectorFieldTopology), intent(in) :: filter
        real(rp), intent(in) :: center(3), directions(:,:), size_max(3), largest_step
        type(vtkPolyData) :: mesh
        type(vtkPoints) :: points
        type(vtkPointData) :: fields
        type(vtkDataArray) :: indices
        integer(id), allocatable :: ids(:)
        real(rp) :: p(3), d(3), along, before, room
        integer(id) :: line, k
        integer :: i, j
        logical :: ok, found(size(directions,2))

        call filter%GetOutput(mesh, 1_ip)
        if (mesh%GetNumberOfCells() /= size(directions,2)) error stop 'number of lines'
        call mesh%GetPoints(points)
        call mesh%GetPointData(fields)
        call fields%GetArray('index',indices)
        found = .false.
        do line = 0_id, mesh%GetNumberOfCells()-1_id
            call mesh%GetCellPointIds(line,ids)
            if (size(ids) < 3) error stop 'line size'
            call points%GetPoint(ids(1),p,ok)
            if (.not. all(abs(p-center) < tol)) error stop 'line start'
            call points%GetPoint(ids(size(ids)),p,ok)
            i = maxloc(matmul(p-center,directions),1)
            if (found(i)) error stop 'repeated line'
            found(i) = .true.
            d = directions(:,i)
            before = -tol
            do k = 1_id, size(ids,kind=id)
                call points%GetPoint(ids(k),p,ok)
                if (.not. ok) error stop 'line point'
                along = dot_product(p-center,d)
                if (.not. (norm2(p-center-along*d) < tol)) error stop 'line is not straight'
                if (.not. (along > before)) error stop 'line turns back'
                if (.not. (along-before < largest_step+2*tol)) error stop 'step length'
                before = along
                if (nint(indices%GetComponent(ids(k),0_ip),id) /= line) error stop 'line index'
            end do
            ! Distance to the boundary in this direction
            room = huge(1._rp)
            do j = 1, 3
                if (d(j) > tol) room = min(room,(size_max(j)-center(j))/d(j))
                if (d(j) < -tol) room = min(room,center(j)/(-d(j)))
            end do
            if (.not. (before < room+tol .and. before > room-largest_step-tol)) error stop 'line end'
        end do
        call indices%Delete()
        call fields%Delete()
        call points%Delete()
        call mesh%Delete()
    end subroutine

    subroutine check_empty(filter, port, what)
        type(vtkVectorFieldTopology), intent(in) :: filter
        integer(ip), intent(in) :: port
        character(*), intent(in) :: what
        type(vtkPolyData) :: mesh
        call filter%GetOutput(mesh, port)
        if (.not. c_associated(mesh%GetInternalHandle())) error stop 'no output object'
        if (mesh%GetNumberOfPoints() /= 0_id .or. mesh%GetNumberOfCells() /= 0_id) then
            print *, what, port
            error stop 'output is not empty'
        end if
        call mesh%Delete()
    end subroutine

    subroutine check_planar()
        type(vtkVectorFieldTopology) :: filter
        real(rp), parameter :: r = sqrt(0.5_rp)
        ! Eigenvalues 2 along (1,1) and -1 along (1,-1)
        real(rp), parameter :: saddle(4) = [0.5_rp,1.5_rp,1.5_rp,0.5_rp]
        real(rp), parameter :: directions(3,4) = reshape([r,r,0._rp,-r,-r,0._rp,r,-r,0._rp,-r,r,0._rp],[3,4])
        integer(ip) :: port

        call check_kind([-1._rp,0._rp,0._rp,-2._rp], 0, 0)
        call check_kind([-1._rp,-2._rp,2._rp,-1._rp], 0, 1)
        call check_kind([1._rp,0._rp,0._rp,2._rp], 2, 3)
        call check_kind([1._rp,-2._rp,2._rp,1._rp], 2, 4)
        call check_kind([0._rp,-2._rp,2._rp,0._rp], 3, 5)

        call add_field(planar, 'Saddle', plane(saddle), planar_center)
        call start(filter, planar, 'Saddle')
        call filter%Update()
        call check_critical(filter, gradient(saddle), planar_center, 1, 2)
        call check_lines(filter, planar_center, directions, planar_size, planar_step)
        do port = 2_ip, 4_ip
            call check_empty(filter, port, 'planar saddle')
        end do

        ! No critical point in a constant field
        call filter%SetInputArrayToProcess(0_ip,0_ip,0_ip,FIELD_ASSOCIATION_POINTS,'Uniform')
        call filter%Update()
        do port = 0_ip, 4_ip
            call check_empty(filter, port, 'uniform field')
        end do
        call filter%Delete()
    end subroutine

    ! Fields without a saddle have a critical point and no lines
    subroutine check_kind(a, kind, detailed)
        real(rp), intent(in) :: a(4)
        integer, intent(in) :: kind, detailed
        type(vtkVectorFieldTopology) :: filter
        call add_field(planar, 'Kind', plane(a), planar_center)
        call start(filter, planar, 'Kind')
        call filter%Update()
        call check_critical(filter, gradient(a), planar_center, kind, detailed)
        call check_empty(filter, 1_ip, 'no saddle')
        call filter%Delete()
    end subroutine

    pure function plane(a) result(rows)
        real(rp), intent(in) :: a(4)
        real(rp) :: rows(9)
        rows = [a(1),a(2),0._rp,a(3),a(4),0._rp,0._rp,0._rp,0._rp]
    end function

    ! VTK sets the unused diagonal value to one
    pure function gradient(a) result(rows)
        real(rp), intent(in) :: a(4)
        real(rp) :: rows(9)
        rows = plane(a)
        rows(9) = 1._rp
    end function

    subroutine check_solid()
        real(rp), parameter :: node(9) = [-1._rp,0._rp,0._rp,0._rp,-2._rp,0._rp,0._rp,0._rp,3._rp]
        real(rp), parameter :: focus(9) = [-1._rp,-2._rp,0._rp,2._rp,-1._rp,0._rp,0._rp,0._rp,3._rp]
        call check_saddle(node, 1, 2)
        call check_saddle(focus, 1, 3)
        call check_saddle(-node, 2, 4)
        call check_saddle(-focus, 2, 5)
        call check_no_saddle([-1._rp,0._rp,0._rp,0._rp,-2._rp,0._rp,0._rp,0._rp,-3._rp], 0, 0)
        call check_no_saddle([1._rp,-2._rp,0._rp,2._rp,1._rp,0._rp,0._rp,0._rp,3._rp], 3, 7)
    end subroutine

    ! Two lines along z and, on request, a surface in the plane of the center
    subroutine check_saddle(rows, kind, detailed)
        real(rp), intent(in) :: rows(9)
        integer, intent(in) :: kind, detailed
        type(vtkVectorFieldTopology) :: filter
        real(rp), parameter :: directions(3,2) = reshape([0._rp,0._rp,1._rp,0._rp,0._rp,-1._rp],[3,2])

        call add_field(solid, 'Saddle', rows, solid_center)
        call start(filter, solid, 'Saddle')
        call filter%Update()
        call check_critical(filter, rows, solid_center, kind, detailed)
        call check_lines(filter, solid_center, directions, solid_size, solid_step)
        call check_empty(filter, 2_ip, 'surfaces are off')

        call filter%SetComputeSurfaces(.true.)
        call filter%Update()
        call check_critical(filter, rows, solid_center, kind, detailed)
        call check_lines(filter, solid_center, directions, solid_size, solid_step)
        call check_surface(filter)
        call check_empty(filter, 3_ip, 'boundary switch lines')
        call check_empty(filter, 4_ip, 'boundary switch surfaces')

        call filter%SetComputeSurfaces(.false.)
        call filter%Update()
        call check_empty(filter, 2_ip, 'surfaces are off again')
        call filter%Delete()
    end subroutine

    subroutine check_no_saddle(rows, kind, detailed)
        real(rp), intent(in) :: rows(9)
        integer, intent(in) :: kind, detailed
        type(vtkVectorFieldTopology) :: filter
        call add_field(solid, 'Kind', rows, solid_center)
        call start(filter, solid, 'Kind')
        call filter%SetComputeSurfaces(.true.)
        call filter%Update()
        call check_critical(filter, rows, solid_center, kind, detailed)
        call check_empty(filter, 1_ip, 'no saddle')
        call check_empty(filter, 2_ip, 'no saddle')
        call filter%Delete()
    end subroutine

    ! Cells in the plane z of the center that surround it and come within one
    ! step of a side of the box.
    subroutine check_surface(filter)
        type(vtkVectorFieldTopology), intent(in) :: filter
        type(vtkPolyData) :: mesh
        type(vtkPoints) :: points
        real(rp) :: p(3), low(2), high(2)
        integer(id) :: k
        logical :: ok

        call filter%GetOutput(mesh, 2_ip)
        if (mesh%GetNumberOfPoints() < 3_id .or. mesh%GetNumberOfCells() < 1_id) error stop 'no surface'
        call mesh%GetPoints(points)
        low = huge(1._rp)
        high = -huge(1._rp)
        do k = 0_id, mesh%GetNumberOfPoints()-1_id
            call points%GetPoint(k,p,ok)
            if (.not. ok) error stop 'surface point'
            if (.not. (abs(p(3)-solid_center(3)) < tol)) error stop 'surface is not flat'
            low = min(low,p(1:2))
            high = max(high,p(1:2))
        end do
        if (.not. all(low > -tol .and. high < solid_size(1:2)+tol)) error stop 'surface left the box'
        if (.not. all(low < solid_center(1:2)-solid_step .and. high > solid_center(1:2)+solid_step)) &
            error stop 'surface does not surround the saddle'
        if (.not. (min(minval(low),minval(solid_size(1:2)-high)) < solid_step)) error stop 'surface is too small'
        call points%Delete()
        call mesh%Delete()
    end subroutine

    subroutine expect_empty(filter, what)
        type(vtkVectorFieldTopology), intent(inout) :: filter
        character(*), intent(in) :: what
        integer(ip) :: port
        call filter%Update()
        do port = 0_ip, 4_ip
            call check_empty(filter, port, what)
        end do
    end subroutine

    ! VTK reports an error for each invalid setting and all outputs are empty.
    ! A valid setting afterwards works again.
    subroutine check_invalid()
        type(vtkVectorFieldTopology) :: filter
        type(vtkUnstructuredGrid) :: no_grid
        type(vtkPolyData) :: mesh
        type(vtkDoubleArray) :: values
        type(vtkPointData) :: fields
        real(rp), parameter :: rows(9) = [-1._rp,0._rp,0._rp,0._rp,-2._rp,0._rp,0._rp,0._rp,3._rp]

        ! Null object
        call filter%SetInputData(solid)
        call filter%SetInputArrayToProcess(0_ip,0_ip,0_ip,FIELD_ASSOCIATION_POINTS,'Saddle')
        call filter%SetMaxNumSteps(10_ip)
        call filter%SetIntegrationStepSize(1._rp)
        call filter%SetSeparatrixDistance(1._rp)
        call filter%SetComputeSurfaces(.true.)
        call filter%Update()
        call filter%GetOutput(mesh)
        if (c_associated(mesh%GetInternalHandle())) error stop 'null output'

        call filter%New()
        call filter%SetInputData(no_grid)
        call expect_empty(filter, 'no input')
        call filter%Delete()

        call add_field(solid, 'Saddle', rows, solid_center)
        call add_field(planar, 'Saddle', plane([1._rp,0._rp,0._rp,-2._rp]), planar_center)
        call start(filter, solid, 'Absent')
        call expect_empty(filter, 'missing array')
        call filter%SetInputArrayToProcess(0_ip,0_ip,0_ip,FIELD_ASSOCIATION_CELLS,'CellVectors')
        call expect_empty(filter, 'cell array')
        call values%New()
        call values%SetNumberOfComponents(3_ip)
        call values%SetName('Short')
        if (values%InsertNextTuple([1._rp,1._rp,1._rp]) /= 0_id) error stop 'tuple id'
        call solid%GetPointData(fields)
        if (fields%AddArray(values) < 0) error stop 'add array'
        call values%Delete()
        call fields%Delete()
        call filter%SetInputArrayToProcess(0_ip,0_ip,0_ip,FIELD_ASSOCIATION_POINTS,'Short')
        call expect_empty(filter, 'short array')
        ! Other filters interpolate every point array, so replace the short one
        call add_field(solid, 'Short', rows, solid_center)
        call filter%SetInputArrayToProcess(0_ip,0_ip,0_ip,FIELD_ASSOCIATION_POINTS,'Saddle')

        call filter%SetMaxNumSteps(-1_ip)
        call expect_empty(filter, 'negative steps')
        ! Without steps VTK still returns the critical points
        call filter%SetMaxNumSteps(0_ip)
        call filter%Update()
        call check_critical(filter, rows, solid_center, 1, 2)
        call check_empty(filter, 1_ip, 'lines without steps')
        call filter%SetMaxNumSteps(100_ip)
        call filter%SetIntegrationStepSize(0._rp)
        call expect_empty(filter, 'zero step')
        call filter%SetIntegrationStepSize(ieee_value(1._rp,ieee_quiet_nan))
        call expect_empty(filter, 'undefined step')
        call filter%SetIntegrationStepSize(step)
        call filter%SetSeparatrixDistance(-1._rp)
        call expect_empty(filter, 'negative distance')
        call filter%SetSeparatrixDistance(step)

        call filter%Update()
        call check_critical(filter, rows, solid_center, 1, 2)
        call filter%GetOutput(mesh, -1_ip)
        if (c_associated(mesh%GetInternalHandle())) error stop 'negative port'
        call filter%GetOutput(mesh, 5_ip)
        if (c_associated(mesh%GetInternalHandle())) error stop 'port after the last'

        ! Fewer steps give shorter lines
        call filter%SetMaxNumSteps(2_ip)
        call filter%Update()
        call filter%GetOutput(mesh, 1_ip)
        if (mesh%GetNumberOfCells() /= 2_id .or. mesh%GetNumberOfPoints() > 10_id) error stop 'step limit'
        call mesh%Delete()

        ! From 3D to 2D needs a new filter, from 2D to 3D does not
        call filter%SetInputData(planar)
        call expect_empty(filter, '2D cells after 3D cells')
        call filter%Delete()
        call start(filter, planar, 'Saddle')
        call filter%Update()
        call check_critical(filter, gradient([1._rp,0._rp,0._rp,-2._rp]), planar_center, 1, 2)
        call filter%SetInputData(solid)
        call filter%Update()
        call check_critical(filter, rows, solid_center, 1, 2)

        call no_grid%New()
        call filter%SetInputData(no_grid)
        call expect_empty(filter, 'grid without cells')
        call no_grid%Delete()
        call filter%Delete()
    end subroutine

    subroutine check_ownership()
        type(vtkVectorFieldTopology) :: first, second
        type(vtkPolyData) :: critical, lines
        integer(id) :: np
        real(rp), parameter :: a(4) = [1._rp,0._rp,0._rp,-2._rp]

        call add_field(planar, 'Saddle', plane(a), planar_center)
        call start(first, planar, 'Saddle')
        ! The filter keeps the input after the wrapper releases it
        call planar%Delete()
        ! Assignment shares one VTK object
        second = first
        if (.not. c_associated(second%GetInternalHandle(),first%GetInternalHandle())) error stop 'assignment'
        call first%Delete()
        if (c_associated(first%GetInternalHandle())) error stop 'deleted handle'
        call second%Update()
        call check_critical(second, gradient(a), planar_center, 1, 2)
        ! Outputs of two ports outlive the filter
        call second%GetOutput(critical, 0_ip)
        call second%GetOutput(lines, 1_ip)
        np = lines%GetNumberOfPoints()
        call second%Delete()
        call second%Delete()
        if (critical%GetNumberOfPoints() /= 1_id) error stop 'late critical point'
        if (lines%GetNumberOfPoints() /= np .or. lines%GetNumberOfCells() /= 4_id) error stop 'late lines'
        call lines%Delete()
        call critical%Delete()
    end subroutine
end program
