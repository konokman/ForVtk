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
