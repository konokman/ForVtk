program test_evenly_spaced_streamlines
    use, intrinsic :: ieee_arithmetic, only: ieee_value, ieee_quiet_nan
    use iso_c_binding, only: c_associated
    use vtk_precision_m, only: ip, rp, id
    use vtkEvenlySpacedStreamlines2D_m, only: vtkEvenlySpacedStreamlines2D
    use vtkXMLUnstructuredGridReader_m, only: vtkXMLUnstructuredGridReader
    use vtkUnstructuredGrid_m, only: vtkUnstructuredGrid
    use vtkPolyData_m, only: vtkPolyData
    use vtkPoints_m, only: vtkPoints
    use vtkPointData_m, only: vtkPointData
    use vtkCellData_m, only: vtkCellData
    use vtkDataArray_m, only: vtkDataArray
    use vtkDoubleArray_m, only: vtkDoubleArray
    use vtkDataObject_m, only: FIELD_ASSOCIATION_POINTS
    implicit none

    ! Plane z=0, 0<=x<=3, 0<=y<=5, quads of 0.1875 by 0.25 (diagonal 0.3125).
    ! Uniform = (2,0,0). Circular = (-2*(y-2.5), 2*(x-1.5), 0).
    real(rp), parameter :: size_x = 3._rp, size_y = 5._rp, diagonal = 0.3125_rp, step = diagonal/2
    real(rp), parameter :: center(2) = [1.5_rp,2.5_rp]
    ! Streamline points are stored in single precision.
    real(rp), parameter :: tol = 2.e-6_rp

    type :: line_set
        real(rp), allocatable :: x(:,:), t(:)
        integer(id), allocatable :: first(:), last(:), seed(:)   ! per line, one-based points
    end type

    type(vtkUnstructuredGrid) :: grid
    character(4096) :: file
    character(32) :: mode

    call get_command_argument(1,file)
    call get_command_argument(2,mode)
    call read_grid()
    select case (mode)
    case ('uniform')
        call check_uniform()
        print *, 'EVENLY_UNIFORM_PASS'
    case ('rotation')
        call check_rotation()
        print *, 'EVENLY_ROTATION_PASS'
    case ('contract')
        call check_invalid()
        call check_ownership()
        print *, 'EVENLY_CONTRACT_PASS'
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

    subroutine start(filter, field, xyz)
        type(vtkEvenlySpacedStreamlines2D), intent(inout) :: filter
        character(*), intent(in) :: field
        real(rp), intent(in) :: xyz(3)
        call filter%New()
        call filter%SetInputData(grid)
        call filter%SetInputArrayToProcess(0_ip,0_ip,0_ip,FIELD_ASSOCIATION_POINTS,field)
        call filter%SetStartPosition(xyz)
    end subroutine

    ! Read the output and check what holds for every field: planar polylines,
    ! each point used by one line, and the first line starting at the seed.
    subroutine store(filter, xyz, lines)
        type(vtkEvenlySpacedStreamlines2D), intent(in) :: filter
        real(rp), intent(in) :: xyz(3)
        type(line_set), intent(out) :: lines
        type(vtkPolyData) :: mesh
        type(vtkPoints) :: points
        type(vtkPointData) :: point_fields
        type(vtkCellData) :: cell_fields
        type(vtkDataArray) :: times, seeds
        integer(id), allocatable :: ids(:)
        integer(id) :: np, nc, i, k, n
        real(rp) :: p(3)
        logical, allocatable :: used(:)
        logical :: ok

        call filter%GetOutput(mesh)
        np = mesh%GetNumberOfPoints()
        allocate(used(np), source=.false.)
        nc = mesh%GetNumberOfCells()
        if (np < 2_id .or. nc < 1_id) error stop 'empty output'
        allocate(lines%x(3,np),lines%t(np),lines%first(nc),lines%last(nc),lines%seed(nc))
        call mesh%GetPoints(points)
        call mesh%GetPointData(point_fields)
        call mesh%GetCellData(cell_fields)
        call point_fields%GetArray('IntegrationTime',times)
        call cell_fields%GetArray('SeedIds',seeds)
        if (times%GetNumberOfTuples() /= np) error stop 'time count'
        if (seeds%GetNumberOfTuples() /= nc) error stop 'seed count'
        n = 0_id
        do i = 1_id, nc
            call mesh%GetCellPointIds(i-1_id,ids)
            if (size(ids) < 2) error stop 'line size'
            ! VTK_LINE for two points, otherwise VTK_POLY_LINE
            if (mesh%GetCellType(i-1_id) /= merge(3_ip,4_ip,size(ids) == 2)) error stop 'not a line'
            lines%first(i) = n+1_id
            do k = 1_id, size(ids,kind=id)
                n = n+1_id
                if (n > np) error stop 'repeated point'
                if (ids(k) < 0_id .or. ids(k) >= np) error stop 'point id'
                if (used(ids(k)+1_id)) error stop 'repeated point'
                used(ids(k)+1_id) = .true.
                call points%GetPoint(ids(k),lines%x(:,n),ok)
                if (.not. ok) error stop 'point'
                lines%t(n) = times%GetComponent(ids(k),0_ip)
            end do
            lines%last(i) = n
            lines%seed(i) = nint(seeds%GetComponent(i-1_id,0_ip),id)
            if (.not. (abs(lines%t(lines%first(i))) < tol)) error stop 'start time'
        end do
        ! A direction without a complete step leaves a copy of the start point
        do k = 1_id, np
            if (used(k)) cycle
            call points%GetPoint(k-1_id,p,ok)
            if (.not. ok) error stop 'point'
            if (.not. any(lines%x(1,lines%first) == p(1) .and. lines%x(2,lines%first) == p(2))) error stop 'unused point'
        end do
        lines%x = lines%x(:,1:n)
        lines%t = lines%t(1:n)
        if (.not. all(abs(lines%x(3,:)) <= 0._rp)) error stop 'left the plane'
        if (.not. all(lines%x(1,:) > -tol .and. lines%x(1,:) < size_x+tol)) error stop 'left the domain in x'
        if (.not. all(lines%x(2,:) > -tol .and. lines%x(2,:) < size_y+tol)) error stop 'left the domain in y'
        if (lines%seed(1) /= 0_id) error stop 'first seed'
        if (.not. all(abs(lines%x(:,1)-xyz) < tol)) error stop 'start position'
        call seeds%Delete()
        call times%Delete()
        call cell_fields%Delete()
        call point_fields%Delete()
        call points%Delete()
        call mesh%Delete()
    end subroutine

    ! Spacing rules of the algorithm for the separating distance d.
    subroutine check_spacing(lines, uniform, d)
        type(line_set), intent(in) :: lines
        logical, intent(in) :: uniform
        real(rp), intent(in) :: d
        integer(id) :: i, j, k, side
        real(rp) :: v(2), p(2), nearest, closest, widest

        ! Every seed starts at least d from the points of earlier seeds, and only
        ! the last point of a line may come closer than d/2.
        closest = huge(1._rp)
        do i = 1_id, size(lines%seed,kind=id)
            do j = 1_id, size(lines%seed,kind=id)
                if (lines%seed(j) >= lines%seed(i)) cycle
                do k = lines%first(i), lines%last(i)-1_id
                    nearest = distance(lines, lines%first(j), lines%last(j), lines%x(1:2,k))
                    if (k == lines%first(i) .and. .not. (nearest > d-tol)) error stop 'seed too close'
                    if (.not. (nearest > d/2-tol)) error stop 'streamlines too close'
                    closest = min(closest,nearest)
                end do
            end do
        end do

        ! No room is left: both points at distance d beside every streamline point
        ! are outside the domain or within d of a streamline.
        widest = 0._rp
        do k = 1_id, size(lines%t,kind=id)
            v = [2._rp,0._rp]
            if (.not. uniform) v = [-2*(lines%x(2,k)-center(2)),2*(lines%x(1,k)-center(1))]
            if (.not. (norm2(v) > 1.e-3_rp)) cycle
            v = [-v(2),v(1)]/norm2(v)
            do side = -1_id, 1_id, 2_id
                p = lines%x(1:2,k)+real(side,rp)*d*v
                if (any(p < tol) .or. p(1) > size_x-tol .or. p(2) > size_y-tol) cycle
                nearest = distance(lines, 1_id, size(lines%t,kind=id), p)
                if (.not. (nearest < d+tol)) error stop 'gap between streamlines'
                widest = max(widest,nearest)
            end do
        end do
        print *, 'd=',d,' lines=',size(lines%seed),' seeds=',maxval(lines%seed)+1_id, &
            ' closest=',closest,' widest=',widest
    end subroutine

    pure real(rp) function distance(lines, first, last, p)
        type(line_set), intent(in) :: lines
        integer(id), intent(in) :: first, last
        real(rp), intent(in) :: p(2)
        distance = sqrt(minval((lines%x(1,first:last)-p(1))**2+(lines%x(2,first:last)-p(2))**2))
    end function

    subroutine check_uniform()
        type(vtkEvenlySpacedStreamlines2D) :: filter
        type(line_set) :: near, far, again
        real(rp), parameter :: seed(3) = [1.5_rp,2.5_rp,0._rp]

        call start(filter, 'Uniform', seed)
        ! The default separating distance is one cell length. The distance divides
        ! the height, so the outer lines run along the edges y=0 and y=5.
        call filter%Update()
        call store(filter, seed, near)
        call check_straight(near, 17, diagonal)
        call check_spacing(near, .true., diagonal)

        call filter%SetSeparatingDistance(2._rp)
        call filter%Update()
        call store(filter, seed, far)
        call check_straight(far, 9, 2*diagonal)
        call check_spacing(far, .true., 2*diagonal)

        call filter%SetSeparatingDistance(1._rp)
        call filter%Update()
        call store(filter, seed, again)
        if (size(again%t) /= size(near%t)) error stop 'repeat size'
        if (.not. all(again%x == near%x)) error stop 'repeat points'

        ! Another start position moves the whole set
        call filter%SetSeparatingDistance(2._rp)
        call filter%SetStartPosition([1.5_rp,2.6875_rp,0._rp])
        call filter%Update()
        call store(filter, [1.5_rp,2.6875_rp,0._rp], far)
        call check_straight(far, 8, 2*diagonal)
        call filter%Delete()
    end subroutine

    ! Horizontal lines through the domain, one per level, d apart.
    subroutine check_straight(lines, levels, d)
        type(line_set), intent(in) :: lines
        integer, intent(in) :: levels
        real(rp), intent(in) :: d
        integer(id) :: i, a, b
        integer :: level, lowest
        real(rp) :: y0, low(levels), high(levels)
        logical :: found(levels)

        y0 = lines%x(2,1)
        lowest = -int((y0+tol)/d)
        found = .false.
        low = huge(1._rp)
        high = -huge(1._rp)
        do i = 1_id, size(lines%seed,kind=id)
            a = lines%first(i)
            b = lines%last(i)
            level = nint((lines%x(2,a)-y0)/d)-lowest+1
            if (level < 1 .or. level > levels) error stop 'line level'
            if (.not. all(abs(lines%x(2,a:b)-y0-real(level-1+lowest,rp)*d) < tol)) error stop 'line is not straight'
            if (.not. all(abs(lines%x(1,a:b)-lines%x(1,a)-2*lines%t(a:b)) < tol)) error stop 'line time'
            found(level) = .true.
            low(level) = min(low(level),minval(lines%x(1,a:b)))
            high(level) = max(high(level),maxval(lines%x(1,a:b)))
        end do
        if (.not. all(found)) error stop 'missing level'
        if (maxval(lines%seed)+1_id /= int(levels,id)) error stop 'number of streamlines'
        ! VTK drops the partial step that would leave the domain
        if (.not. all(low < step .and. high > size_x-step)) error stop 'line length'
    end subroutine

    subroutine check_rotation()
        type(vtkEvenlySpacedStreamlines2D) :: filter
        type(line_set) :: near, far
        real(rp), parameter :: seed(3) = [2.25_rp,2.5_rp,0._rp]

        call start(filter, 'Circular', seed)
        call filter%SetSeparatingDistance(1._rp)
        call filter%Update()
        call store(filter, seed, near)
        call check_circles(near)
        call check_spacing(near, .false., diagonal)

        call filter%SetSeparatingDistance(2._rp)
        call filter%Update()
        call store(filter, seed, far)
        call check_circles(far)
        call check_spacing(far, .false., 2*diagonal)
        if (.not. (maxval(far%seed) < maxval(near%seed))) error stop 'distance has no effect'
        call filter%Delete()
    end subroutine

    ! A Runge-Kutta 2 step of angle a multiplies the radius by sqrt(1+a**4/4).
    ! Steps are never longer than half a cell length.
    subroutine check_circles(lines)
        type(line_set), intent(in) :: lines
        integer(id) :: i, k
        real(rp) :: p(2), q(2), r, s, growth, turn, dt

        do i = 1_id, size(lines%seed,kind=id)
            do k = lines%first(i), lines%last(i)-1_id
                p = lines%x(1:2,k)-center
                q = lines%x(1:2,k+1_id)-center
                r = norm2(p)
                s = norm2(q)
                if (.not. (r > 1.e-3_rp)) cycle
                growth = sqrt(1+(step/r)**4/4)
                if (.not. (s > r-tol .and. s < r*growth+tol)) error stop 'radius'
                dt = lines%t(k+1_id)-lines%t(k)
                turn = p(1)*q(2)-p(2)*q(1)
                if (.not. (turn*dt > 0._rp)) error stop 'flow direction'
                if (.not. (abs(dt) < step/(2*r)+tol)) error stop 'step length'
            end do
        end do
    end subroutine

    subroutine expect_empty(filter, what)
        type(vtkEvenlySpacedStreamlines2D), intent(inout) :: filter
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
        type(vtkEvenlySpacedStreamlines2D) :: filter
        type(vtkUnstructuredGrid) :: no_grid
        type(vtkPolyData) :: mesh
        type(line_set) :: lines, again
        real(rp), parameter :: seed(3) = [2.25_rp,2.5_rp,0._rp]

        ! Null object
        call filter%SetInputData(grid)
        call filter%SetInputArrayToProcess(0_ip,0_ip,0_ip,FIELD_ASSOCIATION_POINTS,'Circular')
        call filter%SetStartPosition(seed)
        call filter%SetSeparatingDistance(2._rp)
        call filter%Update()
        call filter%GetOutput(mesh)
        if (c_associated(mesh%GetInternalHandle())) error stop 'null output'

        call filter%New()
        call filter%SetInputData(no_grid)
        call expect_empty(filter, 'no input')

        call start(filter, 'Circular', seed)
        call filter%SetSeparatingDistance(2._rp)
        call filter%Update()
        call store(filter, seed, lines)

        call filter%SetSeparatingDistance(0._rp)
        call expect_empty(filter, 'zero distance')
        call filter%SetSeparatingDistance(-1._rp)
        call expect_empty(filter, 'negative distance')
        call filter%SetSeparatingDistance(ieee_value(1._rp,ieee_quiet_nan))
        call expect_empty(filter, 'undefined distance')
        call filter%SetSeparatingDistance(2._rp)

        call filter%SetInputArrayToProcess(0_ip,0_ip,0_ip,FIELD_ASSOCIATION_POINTS,'Absent')
        call expect_empty(filter, 'missing array')
        call add_array('Rotation', 3_ip)
        call filter%SetInputArrayToProcess(0_ip,0_ip,0_ip,FIELD_ASSOCIATION_POINTS,'Rotation')
        call expect_empty(filter, 'reserved name')
        call add_array('Pair', 2_ip)
        call filter%SetInputArrayToProcess(0_ip,0_ip,0_ip,FIELD_ASSOCIATION_POINTS,'Pair')
        call expect_empty(filter, 'two components')
        call filter%SetInputArrayToProcess(0_ip,0_ip,0_ip,FIELD_ASSOCIATION_POINTS,'Circular')

        call filter%SetStartPosition([size_x+1._rp,2.5_rp,0._rp])
        call expect_empty(filter, 'start outside')
        call filter%SetStartPosition(seed)

        call filter%Update()
        call store(filter, seed, again)
        if (size(again%t) /= size(lines%t)) error stop 'recovery size'
        if (.not. all(again%x == lines%x)) error stop 'recovery points'
        call filter%Delete()
    end subroutine

    subroutine add_array(name, components)
        character(*), intent(in) :: name
        integer(ip), intent(in) :: components
        type(vtkDoubleArray) :: values
        type(vtkPointData) :: fields
        real(rp) :: tuple(components)
        integer(id) :: i

        tuple = 1._rp
        call values%New()
        call values%SetNumberOfComponents(components)
        call values%SetName(name)
        do i = 0_id, grid%GetNumberOfPoints()-1_id
            if (values%InsertNextTuple(tuple) /= i) error stop 'tuple id'
        end do
        call grid%GetPointData(fields)
        if (fields%AddArray(values) < 0) error stop 'add array'
        call fields%Delete()
        call values%Delete()
    end subroutine

    subroutine check_ownership()
        type(vtkEvenlySpacedStreamlines2D) :: first, second
        type(vtkPolyData) :: mesh
        type(line_set) :: lines
        integer(id) :: np
        real(rp), parameter :: seed(3) = [1.5_rp,2.5_rp,0._rp]

        call start(first, 'Uniform', seed)
        ! The filter keeps the input after the wrapper releases it
        call grid%Delete()
        call first%Update()

        ! Assignment shares one VTK object
        second = first
        if (.not. c_associated(second%GetInternalHandle(),first%GetInternalHandle())) error stop 'assignment'
        call first%Delete()
        if (c_associated(first%GetInternalHandle())) error stop 'deleted handle'
        call second%SetSeparatingDistance(2._rp)
        call second%Update()
        call store(second, seed, lines)
        call check_straight(lines, 9, 2*diagonal)

        ! The output outlives the filter
        call second%GetOutput(mesh)
        np = mesh%GetNumberOfPoints()
        ! Every direction has complete steps here, so all points are in lines
        call second%Delete()
        call second%Delete()
        if (mesh%GetNumberOfPoints() /= np .or. np /= size(lines%t,kind=id)) error stop 'late output'
        call mesh%Delete()
    end subroutine
end program
