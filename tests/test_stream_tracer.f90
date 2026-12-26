program test_stream
    use iso_c_binding, only: c_associated
    use vtk_precision_m, only: ip, rp, id
    use vtkStreamTracer_m, only: vtkStreamTracer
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

    type(vtkXMLUnstructuredGridReader) :: reader
    type(vtkUnstructuredGrid) :: grid
    type(vtkStreamTracer) :: tracer
    type(vtkPolyData) :: path
    type(vtkPoints) :: points
    type(vtkPointData) :: fields
    type(vtkDataArray) :: times
    character(4096) :: file
    character(16) :: direction
    logical :: ok, rotating
    real(rp), parameter :: pi = acos(-1._rp), radius = 0.375_rp
    real(rp), parameter :: center(3) = [1._rp, 0.5_rp, 0.5_rp]
    integer(id) :: i, n
    real(rp) :: xyz(3), seed(3), sense, t, previous
    real(rp), parameter :: tol = 1.e-5_rp

    call get_command_argument(1,file)
    call get_command_argument(2,direction)
    rotating = index(direction,'rot_') == 1
    call reader%New()
    call reader%SetFileName(trim(file))
    call reader%Update(ok)
    if (.not. ok) error stop 'read'
    call reader%GetOutput(grid)
    call reader%Delete()
    if (grid%GetNumberOfCells() /= 2_id) error stop 'input cells'

    if (direction == 'rk45' .or. direction == 'rk45_limits') then
        call prepare_ellipse()
        if (direction == 'rk45') call verify_rk45()
        if (direction == 'rk45_limits') call verify_rk45_limits()
        stop
    end if

    if (direction == 'units') then
        call verify_units()
        stop
    end if
    if (direction == 'vorticity') then
        call verify_vorticity()
        stop
    end if

    if (direction == 'steps' .or. direction == 'stagnation') then
        call prepare_limits()
        if (direction == 'steps') call verify_steps()
        if (direction == 'stagnation') call verify_stagnation()
        stop
    end if

    call tracer%New()
    call tracer%SetInputData(grid)
    call grid%Delete()
    call tracer%SetInputArrayToProcess(0_ip,0_ip,0_ip,FIELD_ASSOCIATION_POINTS,'Velocity')
    select case (direction)
    case ('forward', 'multi', 'rot_forward')
        sense = 1._rp
        call tracer%SetIntegrationDirectionToForward()
    case ('backward', 'rot_backward')
        sense = -1._rp
        call tracer%SetIntegrationDirectionToBackward()
    case ('both')
        call tracer%SetIntegrationDirectionToBoth()
    case default
        error stop 'direction'
    end select

    if (direction == 'both') then
        seed = [0.75_rp, 0.5_rp, 0.5_rp]
    else
        seed = [1._rp - sense*0.5_rp, 0.5_rp, 0.5_rp]
    end if
    if (rotating) seed = center + [radius, 0._rp, 0._rp]
    if (direction == 'multi') then
        call set_seeds()
    else
        call tracer%SetStartPosition(seed)
    end if
    call tracer%SetIntegratorTypeToRungeKutta4()
    if (rotating) then
        call tracer%SetInitialIntegrationStep(0.005_rp)
        call tracer%SetMaximumPropagation(pi*radius)
    else
        call tracer%SetInitialIntegrationStep(0.1_rp)
        call tracer%SetMaximumPropagation(merge(0.5_rp, 1._rp, direction == 'both'))
    end if
    call tracer%Update()
    call tracer%GetOutput(path)
    call tracer%Delete()

    n = path%GetNumberOfPoints()
    call path%GetPoints(points)
    call path%GetPointData(fields)
    call fields%GetArray('IntegrationTime',times)
    if (times%GetNumberOfTuples() /= n) error stop 'time count'

    if (direction == 'multi') then
        call verify_lines()
    else if (direction == 'both') then
        call verify_both()
    else if (rotating) then
        call verify_rotation()
    else
        call verify_single()
    end if
    call times%Delete()
    call fields%Delete()
    call points%Delete()
    call path%Delete()
contains
    ! Uniform flow along x in unit cubes. The cell length is the diagonal, sqrt(3).
    subroutine verify_units()
        type(vtkStreamTracer) :: unset

        call unset%SetIntegrationStepUnit(1_ip)
        call unset%SetComputeVorticity(.true.)
        if (unset%GetIntegrationStepUnit() /= 0_ip .or. unset%GetComputeVorticity()) error stop 'unset settings'
        call tracer%New()
        if (tracer%GetIntegrationStepUnit() /= 2_ip) error stop 'default unit'
        if (.not. close_to(tracer%GetInitialIntegrationStep(),0.5_rp)) error stop 'default step'
        if (.not. close_to(tracer%GetMaximumPropagation(),1._rp)) error stop 'default propagation'
        if (tracer%GetIntegrationDirection() /= 0_ip) error stop 'default direction'
        call tracer%SetIntegrationDirectionToBackward()
        if (tracer%GetIntegrationDirection() /= 1_ip) error stop 'backward value'
        call tracer%SetIntegrationDirectionToBoth()
        if (tracer%GetIntegrationDirection() /= 2_ip) error stop 'both value'
        call tracer%SetIntegrationDirectionToForward()
        if (tracer%GetIntegrationDirection() /= 0_ip) error stop 'forward value'

        call tracer%SetInputData(grid)
        call grid%Delete()
        call tracer%SetInputArrayToProcess(0_ip,0_ip,0_ip,FIELD_ASSOCIATION_POINTS,'Velocity')
        call tracer%SetIntegratorTypeToRungeKutta4()
        call tracer%SetStartPosition([0.25_rp,0.5_rp,0.5_rp])
        call tracer%SetInitialIntegrationStep(0.125_rp)
        call tracer%SetMaximumPropagation(1.25_rp)
        if (.not. close_to(tracer%GetInitialIntegrationStep(),0.125_rp)) error stop 'step value'
        if (.not. close_to(tracer%GetMaximumPropagation(),1.25_rp)) error stop 'propagation value'
        call check_spacing(0.125_rp*sqrt(3._rp))
        call tracer%SetIntegrationStepUnit(1_ip)
        if (tracer%GetIntegrationStepUnit() /= 1_ip) error stop 'length unit'
        call check_spacing(0.125_rp)
        ! VTK replaces an unknown unit by the cell length
        call tracer%SetIntegrationStepUnit(7_ip)
        if (tracer%GetIntegrationStepUnit() /= 2_ip) error stop 'unknown unit'
        call check_spacing(0.125_rp*sqrt(3._rp))
        call tracer%Delete()
        print *, 'STREAM_UNITS_PASS'
    end subroutine

    subroutine check_spacing(step)
        real(rp), intent(in) :: step
        real(rp) :: a(3), b(3)
        call tracer%Update()
        call tracer%GetOutput(path)
        if (path%GetNumberOfPoints() < 4_id) error stop 'spacing points'
        call path%GetPoints(points)
        call points%GetPoint(1_id,a,ok)
        if (.not. ok) error stop 'spacing first'
        call points%GetPoint(2_id,b,ok)
        if (.not. ok) error stop 'spacing second'
        call points%GetPoint(path%GetNumberOfPoints()-1_id,xyz,ok)
        if (.not. ok) error stop 'spacing end'
        call points%Delete()
        call path%Delete()
        if (abs(b(1)-a(1)-step) > tol) error stop 'step length'
        ! The propagation is a length in both units
        if (abs(xyz(1)-1.5_rp) > tol) error stop 'propagation length'
    end subroutine

    ! Rotation about z with the angular speed 2: the vorticity is (0,0,4). The input
    ! has an own array with the name Vorticity.
    subroutine verify_vorticity()
        type(vtkPointData) :: input_fields
        type(vtkDoubleArray) :: own
        integer(id) :: k

        call own%New()
        call own%SetNumberOfComponents(3_ip)
        call own%SetName('Vorticity')
        do k = 0_id, grid%GetNumberOfPoints()-1_id
            if (own%InsertNextTuple([7._rp,8._rp,9._rp]) /= k) error stop 'own tuple'
        end do
        call grid%GetPointData(input_fields)
        if (input_fields%AddArray(own) < 0) error stop 'own array'
        call input_fields%Delete()
        call own%Delete()

        call tracer%New()
        if (.not. tracer%GetComputeVorticity()) error stop 'default vorticity'
        call tracer%SetInputData(grid)
        call grid%Delete()
        call tracer%SetInputArrayToProcess(0_ip,0_ip,0_ip,FIELD_ASSOCIATION_POINTS,'Velocity')
        call tracer%SetIntegratorTypeToRungeKutta4()
        call tracer%SetStartPosition(center+[radius,0._rp,0._rp])
        call tracer%SetInitialIntegrationStep(0.01_rp)
        call check_vorticity([0._rp,0._rp,4._rp], 3)
        call tracer%SetComputeVorticity(.false.)
        if (tracer%GetComputeVorticity()) error stop 'vorticity off'
        call check_vorticity([7._rp,8._rp,9._rp], 0)
        call tracer%SetComputeVorticity(.true.)
        call check_vorticity([0._rp,0._rp,4._rp], 3)
        call tracer%Delete()
        print *, 'STREAM_VORTICITY_PASS'
    end subroutine

    subroutine check_vorticity(expected, added)
        real(rp), intent(in) :: expected(3)
        integer, intent(in) :: added
        type(vtkDataArray) :: values
        integer :: k, names
        integer(ip) :: j

        call tracer%Update()
        call tracer%GetOutput(path)
        if (path%GetNumberOfPoints() < 10_id) error stop 'vorticity points'
        call path%GetPointData(fields)
        names = 0
        do k = 0, int(fields%GetNumberOfArrays())-1
            select case (fields%GetArrayName(int(k,ip)))
            case ('Rotation','AngularVelocity')
                names = names+1
            case ('Vorticity')
                if (added > 0) names = names+1
            end select
        end do
        if (names /= added) error stop 'vorticity arrays'
        call fields%GetArray('Vorticity',values)
        if (values%GetNumberOfTuples() /= path%GetNumberOfPoints()) error stop 'vorticity size'
        do i = 0_id, values%GetNumberOfTuples()-1_id
            do j = 0_ip, 2_ip
                if (abs(values%GetComponent(i,j)-expected(j+1)) > tol*10) error stop 'vorticity value'
            end do
        end do
        call values%Delete()
        call fields%Delete()
        call path%Delete()
    end subroutine

    subroutine prepare_ellipse()
        type(vtkStreamTracer) :: unset
        type(vtkPointData) :: input_fields
        type(vtkDataArray) :: velocity
        integer(id) :: k

        call unset%SetIntegratorTypeToRungeKutta45()
        call unset%SetIntegratorTypeToRungeKutta2()
        call unset%SetMaximumError(1._rp)
        call unset%SetMinimumIntegrationStep(1._rp)
        call unset%SetMaximumIntegrationStep(1._rp)
        if (unset%GetIntegratorType() /= 0_ip) error stop 'null type'
        if (unset%GetMaximumError() /= 0._rp) error stop 'null error'
        if (unset%GetMinimumIntegrationStep() /= 0._rp) error stop 'null minimum'
        if (unset%GetMaximumIntegrationStep() /= 0._rp) error stop 'null maximum'

        ! Linear field, exact in the trilinear cells. Streamlines are ellipses:
        ! ((x-1)/0.9)**2 + ((y-0.5)/0.3)**2 = constant.
        call grid%GetPointData(input_fields)
        call input_fields%GetArray('Velocity',velocity)
        call grid%GetPoints(points)
        do k = 0_id, grid%GetNumberOfPoints()-1_id
            call points%GetPoint(k,xyz,ok)
            if (.not. ok) error stop 'ellipse point'
            call velocity%SetTuple(k,[-3*(xyz(2)-0.5_rp),(xyz(1)-1._rp)/3,0._rp],ok)
            if (.not. ok) error stop 'ellipse velocity'
        end do
        call points%Delete()
        call velocity%Delete()
        call input_fields%Delete()

        call tracer%New()
        if (tracer%GetIntegratorType() /= 0_ip) error stop 'default type'
        if (.not. close_to(tracer%GetMaximumError(),1.e-6_rp)) error stop 'default error'
        if (.not. close_to(tracer%GetMinimumIntegrationStep(),0.01_rp)) error stop 'default minimum'
        if (.not. close_to(tracer%GetMaximumIntegrationStep(),1._rp)) error stop 'default maximum'
        call tracer%SetInputData(grid)
        call grid%Delete()
        call tracer%SetInputArrayToProcess(0_ip,0_ip,0_ip,FIELD_ASSOCIATION_POINTS,'Velocity')
        seed = [1.9_rp,0.5_rp,0.5_rp]
        call tracer%SetStartPosition(seed)
        call tracer%SetInitialIntegrationStep(0.02_rp)
        call tracer%SetMaximumPropagation(4._rp)
    end subroutine

    subroutine verify_rk45()
        real(rp) :: loose, tight, fixed, back, twin, gaps(2), length, unused
        integer(id) :: n_loose, n_tight, n_fixed, n_back, n_twin

        call tracer%SetIntegratorTypeToRungeKutta45()
        if (tracer%GetIntegratorType() /= 2_ip) error stop 'rk45 type'
        call set_control(1.e-4_rp, 1.e-4_rp, 0.1_rp)
        call trace_ellipse(1_id, n_loose, loose, gaps, unused)
        call set_control(1.e-7_rp, 1.e-4_rp, 0.1_rp)
        call trace_ellipse(1_id, n_tight, tight, gaps, length)
        print *, 'RK45 tolerance 1e-4: points=',n_loose,' error=',loose
        print *, 'RK45 tolerance 1e-7: points=',n_tight,' error=',tight
        print *, 'interior gaps min/max=',gaps
        if (.not. (loose < 1.e-3_rp)) error stop 'loose accuracy'
        if (.not. (tight < 5.e-6_rp)) error stop 'tight accuracy'
        if (.not. (loose > 20*tight)) error stop 'tolerance has no effect'
        if (n_tight <= n_loose) error stop 'tolerance has no cost'
        if (.not. (gaps(2) > 2*gaps(1))) error stop 'steps do not adapt'

        call tracer%SetIntegrationDirectionToBackward()
        call trace_ellipse(1_id, n_back, back, gaps, unused)
        if (.not. (back < 5.e-6_rp)) error stop 'backward accuracy'
        call tracer%SetIntegrationDirectionToBoth()
        call trace_ellipse(2_id, n_twin, twin, gaps, unused)
        if (.not. (twin < 5.e-6_rp)) error stop 'both accuracy'
        if (n_twin /= n_tight+n_back) error stop 'both point count'

        ! Fixed RK4 steps with the mean adaptive step length.
        call tracer%SetIntegrationDirectionToForward()
        call tracer%SetIntegratorTypeToRungeKutta4()
        call tracer%SetInitialIntegrationStep(length/real(n_tight-1_id,rp)/sqrt(3._rp))
        call trace_ellipse(1_id, n_fixed, fixed, gaps, unused)
        print *, 'RK4 mean step:        points=',n_fixed,' error=',fixed
        if (.not. (fixed > 10*tight)) error stop 'no gain over fixed steps'

        call tracer%GetOutput(path)
        call tracer%Delete()
        if (path%GetNumberOfPoints() /= n_fixed) error stop 'released rk45 filter'
        call path%Delete()
        print *, 'STREAM_RK45_PASS'
    end subroutine

    subroutine verify_rk45_limits()
        real(rp), allocatable :: rk2_path(:,:), rk4_path(:,:), rk45_path(:,:), again(:,:)
        real(rp) :: e2, e4, fine, coarse, gaps(2), wide_gap, repeat_error, unused
        integer(id) :: count
        type(vtkCellData) :: cells
        type(vtkDataArray) :: reasons

        ! A new filter uses RK2. Switch the same object through every solver.
        call set_control(1.e-7_rp, 1.e-4_rp, 0.1_rp)
        call trace_ellipse(1_id, count, e2, gaps, unused)
        call store(rk2_path)
        call tracer%SetIntegratorTypeToRungeKutta4()
        if (tracer%GetIntegratorType() /= 1_ip) error stop 'switch rk4'
        call trace_ellipse(1_id, count, e4, gaps, unused)
        call store(rk4_path)
        call tracer%SetIntegratorTypeToRungeKutta45()
        if (tracer%GetIntegratorType() /= 2_ip) error stop 'switch rk45'
        call trace_ellipse(1_id, count, fine, gaps, unused)
        call store(rk45_path)
        print *, 'step 0.02: RK2 error=',e2,' RK4 error=',e4,' RK45 error=',fine
        if (.not. (e4 < e2/10)) error stop 'solver order'
        if (same(rk2_path,rk4_path) .or. same(rk4_path,rk45_path)) error stop 'solver unchanged'

        ! Returning to each solver reproduces its path. RK2 and RK4 ignore the
        ! adaptive controls.
        call set_control(1.e-2_rp, 0.03_rp, 0.05_rp)
        call tracer%SetIntegratorTypeToRungeKutta2()
        if (tracer%GetIntegratorType() /= 0_ip) error stop 'switch rk2'
        call trace_ellipse(1_id, count, repeat_error, gaps, unused)
        call store(again)
        if (.not. same(rk2_path,again)) error stop 'rk2 changed'
        call tracer%SetIntegratorTypeToRungeKutta4()
        call trace_ellipse(1_id, count, repeat_error, gaps, unused)
        call store(again)
        if (.not. same(rk4_path,again)) error stop 'rk4 changed'
        call tracer%SetIntegratorTypeToRungeKutta45()
        call set_control(1.e-7_rp, 1.e-4_rp, 0.1_rp)
        call trace_ellipse(1_id, count, repeat_error, gaps, unused)
        call store(again)
        if (.not. same(rk45_path,again)) error stop 'rk45 changed'

        ! The maximum step bounds the point spacing.
        call set_control(1.e-4_rp, 1.e-4_rp, 0.1_rp)
        call trace_ellipse(1_id, count, repeat_error, gaps, unused)
        wide_gap = gaps(2)
        call set_control(1.e-4_rp, 1.e-4_rp, 0.05_rp)
        call trace_ellipse(1_id, count, repeat_error, gaps, unused)
        print *, 'largest gaps for maximum 0.1/0.05=',wide_gap,gaps(2)
        if (.not. (gaps(2) <= 0.05_rp*sqrt(3._rp)+tol)) error stop 'maximum exceeded'
        if (.not. (wide_gap > 0.05_rp*sqrt(3._rp)+tol)) error stop 'maximum has no effect'
        if (.not. (wide_gap <= 0.1_rp*sqrt(3._rp)+tol)) error stop 'wide maximum exceeded'

        ! A coarse minimum step overrides the requested tolerance.
        call set_control(1.e-7_rp, 0.05_rp, 0.1_rp)
        call trace_ellipse(1_id, count, coarse, gaps, unused)
        print *, 'error for minimum 0.0001/0.05=',fine,coarse
        if (.not. (coarse > fine)) error stop 'minimum has no effect'

        ! The step limit also applies to accepted RK45 steps.
        call set_control(1.e-7_rp, 1.e-4_rp, 0.1_rp)
        call set_steps(3_id)
        call tracer%Update()
        call check_output(5_id, 1_id)
        call path%GetCellData(cells)
        call cells%GetArray('ReasonForTermination',reasons)
        if (nint(reasons%GetComponent(0_id,0_ip),ip) /= 5_ip) error stop 'rk45 step reason'
        call reasons%Delete()
        call cells%Delete()
        call set_steps(2000_id)

        call set_control(1.e-7_rp, 0.2_rp, 0.1_rp)
        call tracer%Update()
        call check_output(1_id, 0_id)
        call path%Delete()
        call tracer%Delete()
        print *, 'STREAM_RK45_LIMITS_PASS'
    end subroutine

    subroutine set_control(error, minimum, maximum)
        real(rp), intent(in) :: error, minimum, maximum
        call tracer%SetMaximumError(error)
        call tracer%SetMinimumIntegrationStep(minimum)
        call tracer%SetMaximumIntegrationStep(maximum)
        if (.not. close_to(tracer%GetMaximumError(),error)) error stop 'error value'
        if (.not. close_to(tracer%GetMinimumIntegrationStep(),minimum)) error stop 'minimum value'
        if (.not. close_to(tracer%GetMaximumIntegrationStep(),maximum)) error stop 'maximum value'
    end subroutine

    logical function close_to(a, b)
        real(rp), intent(in) :: a, b
        close_to = abs(a-b) <= spacing(b)
    end function

    subroutine store(coords)
        real(rp), allocatable, intent(out) :: coords(:,:)
        integer(id) :: k
        allocate(coords(3,path%GetNumberOfPoints()))
        call path%GetPoints(points)
        do k = 1_id, size(coords,2,kind=id)
            call points%GetPoint(k-1_id,coords(:,k),ok)
            if (.not. ok) error stop 'store point'
        end do
        call points%Delete()
    end subroutine

    logical function same(a, b)
        real(rp), intent(in) :: a(:,:), b(:,:)
        same = size(a,2) == size(b,2)
        if (same) same = all(a == b)
    end function

    ! Update, then check seed, time order and flow sense of every line.
    ! gaps holds the spacing range without the first and last step.
    subroutine trace_ellipse(expected_lines, count, max_error, gaps, length)
        integer(id), intent(in) :: expected_lines
        integer(id), intent(out) :: count
        real(rp), intent(out) :: max_error, gaps(2), length
        integer(id), allocatable :: ids(:)
        integer(id) :: cell, j, last
        real(rp) :: before(3), gap, heading, last_time, time
        logical :: seen(2)

        call tracer%Update()
        call tracer%GetOutput(path)
        if (path%GetNumberOfCells() /= expected_lines) error stop 'ellipse lines'
        count = path%GetNumberOfPoints()
        call path%GetPoints(points)
        call path%GetPointData(fields)
        call fields%GetArray('IntegrationTime',times)
        max_error = 0._rp
        gaps = [huge(1._rp),0._rp]
        length = 0._rp
        seen = .false.
        do cell = 0_id, expected_lines-1_id
            call path%GetCellPointIds(cell,ids)
            last = size(ids,kind=id)
            if (last < 5_id) error stop 'ellipse sampling'
            heading = sign(1._rp,times%GetComponent(ids(2),0_ip))
            seen(merge(1,2,heading > 0._rp)) = .true.
            do j = 1_id, last
                call points%GetPoint(ids(j),xyz,ok)
                if (.not. ok) error stop 'ellipse output point'
                time = times%GetComponent(ids(j),0_ip)
                if (j == 1_id) then
                    if (.not. (norm2(xyz-seed) < tol .and. abs(time) < tol)) error stop 'ellipse seed'
                else
                    if (.not. (heading*(time-last_time) > 0._rp)) error stop 'ellipse time'
                    if (j == 2_id .and. .not. (heading*(xyz(2)-0.5_rp) > 0._rp)) error stop 'ellipse sense'
                    gap = norm2(xyz-before)
                    length = length+gap
                    if (j > 2_id .and. j < last) gaps = [min(gaps(1),gap),max(gaps(2),gap)]
                end if
                if (.not. (abs(xyz(3)-0.5_rp) < tol)) error stop 'ellipse plane'
                max_error = max(max_error,abs(((xyz(1)-1._rp)/0.9_rp)**2+((xyz(2)-0.5_rp)/0.3_rp)**2-1._rp))
                before = xyz
                last_time = time
            end do
        end do
        if (expected_lines == 2_id .and. .not. all(seen)) error stop 'ellipse directions'
        call times%Delete()
        call fields%Delete()
        call points%Delete()
    end subroutine

    subroutine prepare_limits()
        type(vtkStreamTracer) :: unset
        type(vtkPointData) :: input_fields
        type(vtkDataArray) :: velocity
        integer(id) :: k

        call unset%SetMaximumNumberOfSteps(5_id)
        call unset%SetTerminalSpeed(5._rp)
        if (unset%GetMaximumNumberOfSteps() /= 0_id) error stop 'null steps'
        if (unset%GetTerminalSpeed() /= 0._rp) error stop 'null speed'

        if (direction == 'stagnation') then
            ! u = 2-x is reproduced exactly by the trilinear cells.
            call grid%GetPointData(input_fields)
            call input_fields%GetArray('Velocity',velocity)
            call grid%GetPoints(points)
            do k = 0_id, grid%GetNumberOfPoints()-1_id
                call points%GetPoint(k,xyz,ok)
                if (.not. ok) error stop 'grid point'
                call velocity%SetTuple(k,[2._rp-xyz(1),0._rp,0._rp],ok)
                if (.not. ok) error stop 'velocity'
            end do
            call points%Delete()
            call velocity%Delete()
            call input_fields%Delete()
        end if

        call tracer%New()
        if (tracer%GetMaximumNumberOfSteps() /= 2000_id) error stop 'default steps'
        if (.not. (abs(tracer%GetTerminalSpeed()-1.e-12_rp) < 1.e-20_rp)) error stop 'default speed'
        call tracer%SetInputData(grid)
        call grid%Delete()
        call tracer%SetInputArrayToProcess(0_ip,0_ip,0_ip,FIELD_ASSOCIATION_POINTS,'Velocity')
        call tracer%SetIntegratorTypeToRungeKutta4()
        call tracer%SetIntegrationDirectionToForward()
        call tracer%SetStartPosition([0.5_rp,0.5_rp,0.5_rp])
        call tracer%SetInitialIntegrationStep(0.1_rp)
        call tracer%SetMaximumPropagation(10._rp)
    end subroutine

    subroutine verify_steps()
        ! Default step unit is the cell length, here the unit cube diagonal.
        real(rp), parameter :: h = 0.1_rp*sqrt(3._rp)

        call set_steps(5000000000_id)
        call set_steps(0_id)
        call tracer%Update()
        call check_output(2_id, 1_id)
        call check_line(0_id, 2_id, 5_ip, 0.5_rp+h, h/2)

        ! A changed limit must re-execute the same filter.
        call set_steps(3_id)
        call tracer%Update()
        call check_output(5_id, 1_id)
        call check_line(0_id, 5_id, 5_ip, 0.5_rp+4*h, 2*h)

        call set_steps(-1_id)
        call tracer%Update()
        call check_output(0_id, 0_id)

        call set_steps(2000_id)
        call tracer%Update()
        call check_output(9_id, 1_id)
        call check_line(0_id, 9_id, 1_ip, 0.5_rp+8*h, 4*h)

        call tracer%SetMaximumPropagation(0.5_rp)
        call tracer%Update()
        call check_output(4_id, 1_id)
        call check_line(0_id, 4_id, 4_ip, 1._rp, 0.25_rp)

        ! Each direction has its own step count.
        call tracer%SetMaximumPropagation(10._rp)
        call tracer%SetStartPosition([0.75_rp,0.5_rp,0.5_rp])
        call tracer%SetIntegrationDirectionToBoth()
        call set_steps(0_id)
        call check_both_steps(0_id, h)
        call set_steps(2_id)
        call check_both_steps(2_id, h)
        call set_steps(-1_id)
        call tracer%Update()
        call check_output(0_id, 0_id)

        ! Output remains usable after the filter is released.
        call set_steps(0_id)
        call tracer%Update()
        call tracer%GetOutput(path)
        call tracer%Delete()
        if (path%GetNumberOfPoints() /= 4_id) error stop 'released filter'
        call check_line(0_id, 2_id, 5_ip)
        call check_line(1_id, 2_id, 5_ip)
        call path%Delete()
        print *, 'STREAM_STEPS_PASS'
    end subroutine

    subroutine verify_stagnation()
        ! Unit-direction integration gives x = 0.5+k*h and speed 2-x.
        real(rp), parameter :: h = 0.1_rp*sqrt(3._rp)

        ! The last inserted point is itself below the threshold.
        call set_speed(0.5_rp)
        call tracer%Update()
        call check_output(7_id, 1_id)
        call check_line(0_id, 7_id, 6_ip, 0.5_rp+6*h)

        ! The mean speed of the next step is below the threshold.
        call set_speed(0.6_rp)
        call tracer%Update()
        call check_output(6_id, 1_id)
        call check_line(0_id, 6_id, 6_ip, 0.5_rp+5*h)

        ! The seed itself is too slow: one point and no line or cell array.
        call set_speed(2.5_rp)
        call tracer%Update()
        call tracer%GetOutput(path)
        call tracer%Delete()
        if (path%GetNumberOfPoints() /= 1_id) error stop 'slow seed points'
        if (path%GetNumberOfCells() /= 0_id) error stop 'slow seed line'
        if (has_reason()) error stop 'slow seed reason'
        call path%Delete()
        print *, 'STREAM_STAGNATION_PASS'
    end subroutine

    subroutine set_steps(steps)
        integer(id), intent(in) :: steps
        call tracer%SetMaximumNumberOfSteps(steps)
        if (tracer%GetMaximumNumberOfSteps() /= steps) error stop 'steps value'
    end subroutine

    subroutine set_speed(speed)
        real(rp), intent(in) :: speed
        call tracer%SetTerminalSpeed(speed)
        if (.not. (abs(tracer%GetTerminalSpeed()-speed) <= spacing(speed))) error stop 'speed value'
    end subroutine

    subroutine check_output(expected_points, expected_cells)
        integer(id), intent(in) :: expected_points, expected_cells
        call tracer%GetOutput(path)
        if (path%GetNumberOfPoints() /= expected_points .or. path%GetNumberOfCells() /= expected_cells) then
            print *, 'points=',path%GetNumberOfPoints(),' cells=',path%GetNumberOfCells()
            error stop 'output size'
        end if
    end subroutine

    subroutine check_both_steps(limit, h)
        integer(id), intent(in) :: limit
        real(rp), intent(in) :: h
        integer(id), allocatable :: ids(:)
        integer(id) :: cell
        real(rp) :: heading
        logical :: seen(2)

        call tracer%Update()
        call check_output(2*(limit+2), 2_id)
        seen = .false.
        do cell = 0_id, 1_id
            call path%GetCellPointIds(cell,ids)
            call path%GetPoints(points)
            call points%GetPoint(ids(size(ids)),xyz,ok)
            call points%Delete()
            if (.not. ok) error stop 'both steps end'
            heading = sign(1._rp,xyz(1)-0.75_rp)
            seen(merge(1,2,heading > 0._rp)) = .true.
            call check_line(cell, limit+2, 5_ip, 0.75_rp+heading*real(limit+1,rp)*h, heading*real(limit+1,rp)*h/2)
        end do
        if (.not. all(seen)) error stop 'both steps direction'
    end subroutine

    logical function has_reason()
        type(vtkCellData) :: cells
        type(vtkDataArray) :: reasons
        call path%GetCellData(cells)
        call cells%GetArray('ReasonForTermination',reasons)
        has_reason = c_associated(reasons%GetInternalHandle())
        call reasons%Delete()
        call cells%Delete()
    end function

    ! Reason values: 1 domain, 4 length, 5 steps, 6 stagnation.
    subroutine check_line(cell, expected_points, expected_reason, end_x, end_time)
        integer(id), intent(in) :: cell, expected_points
        integer(ip), intent(in) :: expected_reason
        real(rp), optional, intent(in) :: end_x, end_time
        integer(id), allocatable :: ids(:)
        type(vtkCellData) :: cells
        type(vtkDataArray) :: reasons

        call path%GetCellPointIds(cell,ids)
        if (size(ids,kind=id) /= expected_points) error stop 'line size'
        if (.not. has_reason()) error stop 'missing reason'
        call path%GetCellData(cells)
        call cells%GetArray('ReasonForTermination',reasons)
        if (nint(reasons%GetComponent(cell,0_ip),ip) /= expected_reason) then
            print *, 'reason=',reasons%GetComponent(cell,0_ip)
            error stop 'reason'
        end if
        call reasons%Delete()
        call cells%Delete()

        call path%GetPoints(points)
        call points%GetPoint(ids(size(ids)),xyz,ok)
        call points%Delete()
        if (.not. ok) error stop 'line end'
        if (.not. all(abs(xyz(2:3)-0.5_rp) < tol)) error stop 'line offset'
        if (present(end_x)) then
            if (.not. (abs(xyz(1)-end_x) < tol)) then
                print *, 'x=',xyz(1),' expected=',end_x
                error stop 'line endpoint'
            end if
        end if
        if (present(end_time)) then
            call path%GetPointData(fields)
            call fields%GetArray('IntegrationTime',times)
            t = times%GetComponent(ids(size(ids)),0_ip)
            call times%Delete()
            call fields%Delete()
            if (.not. (abs(t-end_time) < tol)) error stop 'line time'
        end if
    end subroutine

    subroutine verify_both()
        integer(id), allocatable :: ids(:)
        integer(id) :: cell, j, point
        real(rp) :: sign_of_time, last_time, pos(3), time
        logical :: forward_seen, backward_seen

        if (path%GetNumberOfCells() /= 2_id) error stop 'both line count'
        forward_seen = .false.
        backward_seen = .false.
        do cell = 0_id, 1_id
            call path%GetCellPointIds(cell,ids)
            if (size(ids) < 2) error stop 'both short line'
            ! Determine the direction from the line, independent of cell order.
            do j = 1_id, size(ids,kind=id)
                point = ids(j)
                if (point < 0_id .or. point >= n) error stop 'both point id'
                call points%GetPoint(point,pos,ok)
                if (.not. ok) error stop 'both position'
                time = times%GetComponent(point,0_ip)
                if (j == 1_id) then
                    if (.not. (abs(time) < tol .and. norm2(pos-seed) < tol)) error stop 'both seed'
                else
                    if (j == 2_id) sign_of_time = sign(1._rp,time)
                    if (.not. (sign_of_time*(time-last_time) > 0._rp)) error stop 'both time order'
                end if
                if (.not. all(abs(pos-seed-[2._rp*time,0._rp,0._rp]) < tol)) error stop 'both trajectory'
                last_time = time
            end do
            if (.not. (abs(time-sign_of_time*0.25_rp) < tol)) error stop 'both end time'
            if (.not. (abs(pos(1)-seed(1)-sign_of_time*0.5_rp) < tol)) error stop 'both endpoint'
            if (time > 0._rp) forward_seen = .true.
            if (time < 0._rp) backward_seen = .true.
        end do
        if (.not. (forward_seen .and. backward_seen)) error stop 'both missing direction'
        print *, 'STREAM_BOTH_PASS lines=2 points=',n
    end subroutine

    subroutine verify_rotation()
        integer(id), allocatable :: ids(:)
        integer(id) :: j, point
        real(rp) :: expected(3), dr, err, max_dr, max_err
        logical :: crossed_mid_arc

        ! Velocity = (-2*(y-0.5), 2*(x-1), 0). Angular speed is 2.
        if (path%GetNumberOfCells() /= 1_id) error stop 'rotation cell count'
        call path%GetCellPointIds(0_id,ids)
        if (size(ids,kind=id) /= n .or. n < 20_id) error stop 'rotation sampling'
        max_dr = 0._rp
        max_err = 0._rp
        previous = -1._rp
        crossed_mid_arc = .false.

        do j = 1_id, n
            point = ids(j)
            if (point < 0_id .or. point >= n) error stop 'rotation point id'
            call points%GetPoint(point,xyz,ok)
            if (.not. ok) error stop 'rotation coordinates'
            t = times%GetComponent(point,0_ip)
            if (.not. (sense*t > previous)) error stop 'rotation time order'
            if (j == 1_id .and. abs(t) > tol) error stop 'rotation start'
            previous = sense*t

            expected = center + radius*[cos(2*t), sin(2*t), 0._rp]
            err = norm2(xyz-expected)
            dr = abs(norm2(xyz(1:2)-center(1:2))-radius)
            if (.not. (err <= tol .and. dr <= tol)) error stop 'rotation geometry'
            max_err = max(max_err,err)
            max_dr = max(max_dr,dr)
            if (sense*(xyz(2)-center(2)) > 0.99_rp*radius) crossed_mid_arc = .true.
        end do

        if (.not. crossed_mid_arc) error stop 'wrong semicircle'
        if (.not. (abs(t-sense*pi/2) <= tol)) error stop 'rotation duration'
        if (.not. (norm2(xyz-[0.625_rp,0.5_rp,0.5_rp]) <= tol)) error stop 'rotation endpoint'
        print *, 'max_position_error=',max_err,' max_radius_error=',max_dr
        print *, 'STREAM03_PASS ',trim(direction),' points=',n,' time=',t
    end subroutine

    subroutine verify_single()
        if (path%GetNumberOfCells() /= 1_id .or. n < 3_id) error stop 'path'
        previous = -1._rp
        do i = 0_id, n-1_id
            call points%GetPoint(i,xyz,ok)
            if (.not. ok) error stop 'position'
            t = times%GetComponent(i,0_ip)
            if (i == 0_id .and. abs(t) > tol) error stop 'seed'
            if (.not. (sense*t > previous)) error stop 'direction'
            previous = sense*t
            if (.not. all(abs(xyz - seed - [2._rp*t,0._rp,0._rp]) < tol)) error stop 'trajectory'
        end do
        if (.not. (abs(t-sense*0.5_rp) < tol)) error stop 'time'
        print *, 'STREAM01_PASS ',trim(direction),' points=',n,' x=',xyz(1),' time=',t
    end subroutine

    subroutine set_seeds()
        type(vtkPoints) :: starts
        type(vtkPolyData) :: source
        integer(id) :: k

        call starts%New()
        do k = 1_id, 3_id
            if (starts%InsertNextPoint([0.5_rp, real(k,rp)/4, 0.5_rp]) /= k-1_id) error stop 'seed id'
        end do
        call source%New()
        call source%SetPoints(starts)
        call starts%Delete()
        call tracer%SetSourceData(source)
        call source%Delete()
    end subroutine

    subroutine verify_lines()
        integer(id), allocatable :: ids(:)
        integer(id) :: cell, j, point
        integer :: lane
        logical :: seen(3)

        seen = .false.
        if (path%GetNumberOfCells() /= 3_id) error stop 'line count'
        do cell = 0_id, 2_id
            call path%GetCellPointIds(cell,ids)
            if (size(ids) < 3) error stop 'short line'
            previous = -1._rp
            do j = 1_id, size(ids,kind=id)
                point = ids(j)
                if (point < 0_id .or. point >= n) error stop 'point id'
                call points%GetPoint(point,xyz,ok)
                if (.not. ok) error stop 'get point'
                t = times%GetComponent(point,0_ip)
                if (j == 1_id) then
                    if (.not. (abs(t) < tol)) error stop 'seed time'
                    lane = nint(4*xyz(2))
                    if (lane < 1 .or. lane > 3) error stop 'seed position'
                    if (seen(lane)) error stop 'duplicate seed'
                    seen(lane) = .true.
                end if
                if (.not. (t > previous)) error stop 'time order'
                previous = t
                seed = [0.5_rp, real(lane,rp)/4, 0.5_rp]
                if (.not. all(abs(xyz-seed-[2*t,0._rp,0._rp]) < tol)) error stop 'line geometry'
            end do
            if (.not. (abs(t-0.5_rp) < tol)) error stop 'end time'
        end do
        if (.not. all(seen)) error stop 'missing seed'
        print *, 'STREAM02_PASS seeds=3 lines=3 points=',n
    end subroutine
end program
