program test_stream_surface
    use iso_c_binding, only: c_associated
    use vtk_precision_m, only: ip, rp, id
    use vtkStreamTracer_m, only: vtkStreamTracer
    use vtkStreamSurface_m, only: vtkStreamSurface
    use vtkXMLUnstructuredGridReader_m, only: vtkXMLUnstructuredGridReader
    use vtkUnstructuredGrid_m, only: vtkUnstructuredGrid
    use vtkPolyData_m, only: vtkPolyData
    use vtkPoints_m, only: vtkPoints
    use vtkPointData_m, only: vtkPointData
    use vtkDataArray_m, only: vtkDataArray
    use vtkDataObject_m, only: FIELD_ASSOCIATION_POINTS
    implicit none

    ! Velocity = (-2*(y-0.5), 2*(x-1), 0): rotation about x=1, y=0.5 with
    ! angular speed 2. Seeds on a line parallel to z sweep a cylinder.
    real(rp), parameter :: pi = acos(-1._rp), radius = 0.375_rp, height = 0.5_rp
    type(vtkUnstructuredGrid) :: grid
    character(4096) :: file
    character(32) :: mode

    call get_command_argument(1,file)
    call get_command_argument(2,mode)
    call read_grid()
    select case (mode)
    case ('cylinder')
        call check_cylinder(1._rp)
        call check_cylinder(-1._rp)
        print *, 'SURFACE_CYLINDER_PASS'
    case ('contract')
        call check_guard()
        call check_controls()
        call check_ownership()
        print *, 'SURFACE_CONTRACT_PASS'
    case ('refine')
        call check_refine()
        print *, 'SURFACE_REFINE_PASS'
    case ('iterative_cylinder')
        call check_iterative_cylinder(.true.,.false.)
        call check_iterative_cylinder(.false.,.true.)
        call check_iterative_cylinder(.true.,.true.)
        print *, 'SURFACE_ITERATIVE_CYLINDER_PASS'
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

    subroutine add_field(surface)
        type(vtkStreamSurface), intent(inout) :: surface
        call surface%SetInputData(grid)
        call surface%SetInputArrayToProcess(0_ip,0_ip,0_ip,FIELD_ASSOCIATION_POINTS,'Velocity')
        call surface%SetIntegratorTypeToRungeKutta4()
        call surface%SetMaximumPropagation(pi*radius)
    end subroutine

    subroutine add_seeds(surface, count)
        type(vtkStreamSurface), intent(inout) :: surface
        integer(id), intent(in) :: count
        type(vtkPoints) :: points
        type(vtkPolyData) :: seeds
        integer(id) :: k

        call points%New()
        do k = 0_id, count-1_id
            if (points%InsertNextPoint([1._rp+radius,0.5_rp,0.25_rp+height*real(k,rp)/real(count-1_id,rp)]) /= k) &
                error stop 'seed id'
        end do
        call seeds%New()
        call seeds%SetPoints(points)
        call points%Delete()
        call surface%SetSourceData(seeds)
        call seeds%Delete()
    end subroutine

    subroutine check_cylinder(sense)
        real(rp), intent(in) :: sense
        integer(id), parameter :: n = 200_id, lanes = 2_id
        type(vtkStreamSurface) :: surface
        type(vtkPolyData) :: mesh
        type(vtkPoints) :: points
        type(vtkPointData) :: fields
        type(vtkDataArray) :: times
        integer(id), allocatable :: ids(:)
        integer(id) :: cell, k, lane
        integer :: i, j
        real(rp) :: p(3,4), t(4), angle(4), area, part, cross(3), facing, orientation
        real(rp) :: radius_error, angle_error, exact
        logical :: ok, seen(n,lanes)

        call surface%New()
        call add_field(surface)
        call add_seeds(surface, lanes+1_id)
        call surface%SetInitialIntegrationStep(0.005_rp)
        call surface%SetMaximumNumberOfSteps(n)
        if (sense < 0._rp) call surface%SetIntegrationDirectionToBackward()
        call surface%Update()
        call surface%GetOutput(mesh)
        call surface%Delete()

        if (mesh%GetNumberOfCells() /= n*lanes) error stop 'strip count'
        if (mesh%GetNumberOfPoints() /= 2_id*(n+1_id)*lanes) error stop 'point count'
        call mesh%GetPoints(points)
        call mesh%GetPointData(fields)
        call fields%GetArray('IntegrationTime',times)
        if (times%GetNumberOfTuples() /= mesh%GetNumberOfPoints()) error stop 'time count'

        seen = .false.
        area = 0._rp
        radius_error = 0._rp
        angle_error = 0._rp
        orientation = 0._rp
        do cell = 0_id, n*lanes-1_id
            if (mesh%GetCellType(cell) /= 6_ip) error stop 'not a triangle strip'
            call mesh%GetCellPointIds(cell,ids)
            if (size(ids) /= 4) error stop 'strip size'
            do i = 1, 4
                if (ids(i) < 0_id .or. ids(i) >= mesh%GetNumberOfPoints()) error stop 'strip point id'
                do j = 1, i-1
                    if (ids(i) == ids(j)) error stop 'repeated point'
                end do
                call points%GetPoint(ids(i),p(:,i),ok)
                if (.not. ok) error stop 'strip point'
                t(i) = times%GetComponent(ids(i),0_ip)
                radius_error = max(radius_error,abs(hypot(p(1,i)-1._rp,p(2,i)-0.5_rp)-radius))
                ! Signed flow angle. The half turn may round to the other side.
                angle(i) = sense*atan2(p(2,i)-0.5_rp,p(1,i)-1._rp)
                if (angle(i) < -pi/2) angle(i) = angle(i)+2*pi
                angle_error = max(angle_error,abs(angle(i)-2*sense*t(i)))
            end do

            ! Triangles (1,2,3) and (3,2,4) of the strip share one orientation.
            do i = 1, 2
                if (i == 1) cross = cross_product(p(:,2)-p(:,1),p(:,3)-p(:,1))
                if (i == 2) cross = cross_product(p(:,2)-p(:,3),p(:,4)-p(:,3))
                part = norm2(cross)/2
                if (.not. (part > 1.e-6_rp)) error stop 'degenerate triangle'
                area = area+part
                facing = dot_product(cross/norm2(cross),[sum(p(1,:))/4-1._rp,sum(p(2,:))/4-0.5_rp,0._rp]/radius)
                if (.not. (abs(facing) > 0.999_rp)) error stop 'normal is not radial'
                if (orientation == 0._rp) orientation = sign(1._rp,facing)
                if (.not. (facing*orientation > 0._rp)) error stop 'mixed orientation'
            end do

            ! Unrolled, the strips must tile an n by lanes grid exactly once.
            k = int(sum(angle)/4/(pi/real(n,rp)),id)+1_id
            lane = int((sum(p(3,:))/4-0.25_rp)/(height/real(lanes,rp)),id)+1_id
            if (k < 1_id .or. k > n .or. lane < 1_id .or. lane > lanes) error stop 'strip position'
            if (seen(k,lane)) error stop 'overlapping strips'
            seen(k,lane) = .true.
            if (.not. (abs(minval(angle)-pi*real(k-1_id,rp)/real(n,rp)) < 1.e-4_rp)) error stop 'strip start'
            if (.not. (abs(maxval(angle)-pi*real(k,rp)/real(n,rp)) < 1.e-4_rp)) error stop 'strip end'
            if (.not. (abs(minval(p(3,:))-0.25_rp-height*real(lane-1_id,rp)/real(lanes,rp)) < 1.e-5_rp)) &
                error stop 'strip bottom'
            if (.not. (abs(maxval(p(3,:))-0.25_rp-height*real(lane,rp)/real(lanes,rp)) < 1.e-5_rp)) &
                error stop 'strip top'
        end do
        if (.not. all(seen)) error stop 'surface gap'

        exact = pi*radius*height
        print *, 'sense=',sense,' area=',area,' exact=',exact
        print *, 'radius error=',radius_error,' angle-time error=',angle_error
        if (.not. (radius_error < 1.e-4_rp)) error stop 'cylinder radius'
        if (.not. (angle_error < 1.e-4_rp)) error stop 'flow direction or time'
        if (.not. (abs(area-exact) < 2.e-4_rp*exact)) error stop 'cylinder area'
        call times%Delete()
        call fields%Delete()
        call points%Delete()
        call mesh%Delete()
    end subroutine

    pure function cross_product(a, b) result(c)
        real(rp), intent(in) :: a(3), b(3)
        real(rp) :: c(3)
        c = [a(2)*b(3)-a(3)*b(2), a(3)*b(1)-a(1)*b(3), a(1)*b(2)-a(2)*b(1)]
    end function

    ! Update through the parent interface must still select the override.
    subroutine update_as_tracer(tracer)
        class(vtkStreamTracer), intent(inout) :: tracer
        call tracer%Update()
    end subroutine

    subroutine check_guard()
        type(vtkStreamSurface) :: surface
        type(vtkPolyData) :: mesh, no_seeds

        ! Null object
        call surface%Update()
        call update_as_tracer(surface)
        call surface%GetOutput(mesh)
        if (c_associated(mesh%GetInternalHandle())) error stop 'null output'

        ! No input and no seeds, then input without seeds
        call surface%New()
        call surface%Update()
        call add_field(surface)
        call surface%SetInitialIntegrationStep(0.05_rp)
        call surface%SetMaximumNumberOfSteps(20_id)
        call surface%SetStartPosition([1._rp+radius,0.5_rp,0.5_rp])
        call surface%Update()
        call update_as_tracer(surface)
        call expect(surface, 0_id, 0_id)

        ! Seed data without points
        call no_seeds%New()
        call surface%SetSourceData(no_seeds)
        call no_seeds%Delete()
        call surface%Update()
        call expect(surface, 0_id, 0_id)

        ! Two seeds give one lane
        call add_seeds(surface, 2_id)
        call update_as_tracer(surface)
        call expect(surface, 42_id, 20_id)

        ! A null seed object is ignored, so the connected seeds stay in use
        call surface%SetSourceData(no_seeds)
        call surface%Update()
        call expect(surface, 42_id, 20_id)
        call surface%Delete()
    end subroutine

    subroutine check_controls()
        type(vtkStreamSurface) :: surface
        real(rp), allocatable :: rk4(:,:), rk2(:,:), rk45(:,:), again(:,:)
        real(rp), parameter :: step_angle = 0.05_rp*sqrt(3._rp)/radius
        real(rp) :: end_angle

        call surface%New()
        if (surface%GetIntegratorType() /= 0_ip) error stop 'default solver'
        if (surface%GetMaximumNumberOfSteps() /= 2000_id) error stop 'default steps'
        call add_field(surface)
        call add_seeds(surface, 3_id)
        call surface%SetInitialIntegrationStep(0.05_rp)
        call surface%SetMaximumNumberOfSteps(20_id)

        call surface%Update()
        call expect(surface, 84_id, 40_id)
        call store(surface, rk4)
        if (.not. (abs(last_angle(rk4)-pi) < 1.e-4_rp)) error stop 'full length'

        call surface%SetIntegratorTypeToRungeKutta2()
        call surface%Update()
        call store(surface, rk2)
        call surface%SetIntegratorTypeToRungeKutta45()
        if (surface%GetIntegratorType() /= 2_ip) error stop 'solver type'
        call surface%Update()
        call store(surface, rk45)
        if (all(rk2 == rk4) .or. all(rk45 == rk4)) error stop 'solver has no effect'
        call surface%SetIntegratorTypeToRungeKutta4()
        call surface%Update()
        call store(surface, again)
        if (.not. all(again == rk4)) error stop 'solver switch'

        ! Ten strips per lane. The tracer takes eleven steps, but rounding in the
        ! VTK resampling may leave the surface end at the start of the last one.
        call surface%SetMaximumNumberOfSteps(10_id)
        call surface%Update()
        call expect(surface, 44_id, 20_id)
        call store(surface, again)
        end_angle = last_angle(again)
        print *, 'end angle=',end_angle,' steps=',end_angle/step_angle
        if (.not. (end_angle > 10*step_angle-1.e-4_rp)) error stop 'step limit too short'
        if (.not. (end_angle < 11*step_angle+1.e-4_rp)) error stop 'step limit exceeded'
        call surface%Delete()
    end subroutine

    subroutine check_ownership()
        type(vtkStreamSurface) :: first, second
        type(vtkPolyData) :: early, late

        call first%New()
        call add_field(first)
        call add_seeds(first, 3_id)
        call first%SetInitialIntegrationStep(0.05_rp)
        call first%SetMaximumNumberOfSteps(20_id)
        ! The filter keeps the field and seeds after the wrappers release them
        call grid%Delete()
        call first%Update()
        call first%GetOutput(early)

        ! Assignment shares one VTK object and adds one reference
        second = first
        if (.not. c_associated(second%GetInternalHandle(),first%GetInternalHandle())) error stop 'assignment'
        call first%Delete()
        if (c_associated(first%GetInternalHandle())) error stop 'deleted handle'
        call second%SetMaximumNumberOfSteps(10_id)
        call second%Update()
        call expect(second, 44_id, 20_id)

        ! GetOutput returns the filter's own output object, so a mesh taken
        ! earlier shows the latest execution
        call second%GetOutput(late)
        if (.not. c_associated(early%GetInternalHandle(),late%GetInternalHandle())) error stop 'output object'

        ! New on a used object releases the old filter
        call second%New()
        if (second%GetMaximumNumberOfSteps() /= 2000_id) error stop 'renewed filter'
        call second%Delete()
        call second%Delete()

        ! Outputs outlive every filter
        if (late%GetNumberOfPoints() /= 44_id) error stop 'late output'
        call early%Delete()
        if (late%GetNumberOfCells() /= 20_id) error stop 'output after first release'
        call late%Delete()
    end subroutine

    ! Uniform velocity (2,0,0). Two seeds 0.5 apart and five steps of 0.1 cell
    ! lengths. New seeds halve the spacing until it is below one step.
    subroutine check_refine()
        integer(id), parameter :: lanes(5) = [1_id,2_id,4_id,4_id,4_id]
        real(rp), parameter :: step = 0.1_rp*sqrt(3._rp), width = 0.5_rp
        type(vtkStreamSurface) :: surface
        type(vtkPolyData) :: mesh, seeds
        type(vtkPoints) :: points
        real(rp), allocatable :: x(:,:), again(:,:), t(:)
        real(rp) :: area

        call surface%SetUseIterativeSeeding(.true.)
        if (surface%GetUseIterativeSeeding()) error stop 'null object'
        call surface%New()
        if (surface%GetUseIterativeSeeding()) error stop 'default method'
        call add_field(surface)
        call points%New()
        if (points%InsertNextPoint([0.5_rp,0.25_rp,0.5_rp]) /= 0_id) error stop 'seed id'
        if (points%InsertNextPoint([0.5_rp,0.25_rp+width,0.5_rp]) /= 1_id) error stop 'seed id'
        call seeds%New()
        call seeds%SetPoints(points)
        call points%Delete()
        call surface%SetSourceData(seeds)
        call seeds%Delete()
        call surface%SetInitialIntegrationStep(0.1_rp)
        call surface%SetMaximumNumberOfSteps(5_id)

        call surface%SetUseIterativeSeeding(.true.)
        if (.not. surface%GetUseIterativeSeeding()) error stop 'iterative method'
        call surface%Update()
        call expect(surface, 40_id, 30_id)
        call store(surface, x)
        call surface%GetOutput(mesh)
        call read_times(mesh, t)
        if (.not. all(abs(x(3,:)-0.5_rp) < 1.e-6_rp)) error stop 'plane'
        if (.not. all(abs(t-(x(1,:)-0.5_rp)/2) < 1.e-6_rp)) error stop 'plane time'
        if (.not. (abs(maxval(x(1,:))-0.5_rp-5*step) < 1.e-6_rp)) error stop 'plane length'
        call check_tiles(mesh, (x(1,:)-0.5_rp)/step, (x(2,:)-0.25_rp)/width, lanes, .true., .false.)
        call measure(mesh, x, area)
        print *, 'area=',area,' exact=',5*step*width
        if (.not. (abs(area-5*step*width) < 1.e-6_rp)) error stop 'plane area'
        call mesh%Delete()

        ! Changing the method recomputes the surface in both directions
        call surface%SetUseIterativeSeeding(.false.)
        if (surface%GetUseIterativeSeeding()) error stop 'simple method'
        call surface%Update()
        call expect(surface, 12_id, 5_id)
        call surface%SetUseIterativeSeeding(.true.)
        call surface%Update()
        call expect(surface, 40_id, 30_id)
        call store(surface, again)
        if (.not. all(again == x)) error stop 'method switch'
        call surface%Delete()
    end subroutine

    ! Three seeds 0.25 apart and thirty steps of 0.02 cell lengths each way.
    subroutine check_iterative_cylinder(forward, backward)
        logical, intent(in) :: forward, backward
        integer(id), parameter :: n = 30_id
        real(rp), parameter :: arc = 0.02_rp*sqrt(3._rp), theta = arc/radius
        type(vtkStreamSurface) :: surface
        type(vtkPolyData) :: mesh
        real(rp), allocatable :: x(:,:), t(:), angle(:)
        integer(id) :: lanes(n), sides
        real(rp) :: area, exact, radius_error, time_error

        lanes = 16_id
        lanes(1:3) = [2_id,4_id,8_id]
        sides = count([forward,backward],kind=id)
        call surface%New()
        call add_field(surface)
        call add_seeds(surface, 3_id)
        call surface%SetInitialIntegrationStep(0.02_rp)
        call surface%SetMaximumNumberOfSteps(n)
        call surface%SetUseIterativeSeeding(.true.)
        if (backward) call surface%SetIntegrationDirectionToBackward()
        if (forward .and. backward) call surface%SetIntegrationDirectionToBoth()
        call surface%Update()
        call expect(surface, sides*2_id*sum(lanes+1_id), sides*2_id*sum(lanes))
        call store(surface, x)
        call surface%GetOutput(mesh)
        call surface%Delete()
        call read_times(mesh, t)

        angle = atan2(x(2,:)-0.5_rp,x(1,:)-1._rp)
        radius_error = maxval(abs(hypot(x(1,:)-1._rp,x(2,:)-0.5_rp)-radius))
        time_error = maxval(abs(angle-2*t))
        call check_tiles(mesh, angle/theta, (x(3,:)-0.25_rp)/height, lanes, forward, backward)
        call measure(mesh, x, area, [1._rp,0.5_rp])
        ! Flat facets between exact points on the circle
        exact = real(sides*n,rp)*2*radius*sin(theta/2)*height
        print *, 'forward=',forward,' backward=',backward,' area=',area,' exact=',exact
        print *, 'radius error=',radius_error,' angle-time error=',time_error
        if (.not. (radius_error < 1.e-5_rp)) error stop 'iterative radius'
        if (.not. (time_error < 1.e-5_rp)) error stop 'iterative time'
        if (.not. (abs(area-exact) < 1.e-5_rp*exact)) error stop 'iterative area'
        call mesh%Delete()
    end subroutine

    ! Every step and lane must hold two complementary triangles, exactly once.
    ! s counts steps from the seeds (negative backward), w runs from 0 to 1
    ! along the seed curve and lanes gives the expected refinement per step.
    subroutine check_tiles(mesh, s, w, lanes, forward, backward)
        type(vtkPolyData), intent(in) :: mesh
        real(rp), intent(in) :: s(:), w(:)
        integer(id), intent(in) :: lanes(:)
        logical, intent(in) :: forward, backward
        type(vtkPointData) :: fields
        type(vtkDataArray) :: rows
        integer(id), allocatable :: ids(:)
        logical, allocatable :: seen(:,:,:)
        real(rp), allocatable :: across(:,:)
        integer(id) :: n, cell, k, row, lane, expected
        integer :: half, i
        real(rp) :: a(3), b(3)

        n = size(lanes,kind=id)
        allocate(seen(-n:n-1_id,maxval(lanes),2), across(-n:n-1_id,maxval(lanes)))
        seen = .false.
        across = 0._rp
        call mesh%GetPointData(fields)
        call fields%GetArray('iteration',rows)
        if (rows%GetNumberOfTuples() /= mesh%GetNumberOfPoints()) error stop 'iteration count'
        if (.not. all(abs(s-anint(s)) < 1.e-4_rp)) error stop 'point between steps'
        do cell = 0_id, mesh%GetNumberOfCells()-1_id
            if (mesh%GetCellType(cell) /= 5_ip) error stop 'not a triangle'
            call mesh%GetCellPointIds(cell,ids)
            if (size(ids) /= 3) error stop 'triangle size'
            if (any(ids < 0_id) .or. any(ids >= mesh%GetNumberOfPoints())) error stop 'triangle point id'
            a = s(ids+1_id)
            k = floor(sum(a)/3,id)
            if (k < -n .or. k >= n) error stop 'step range'
            row = merge(k,-k-1_id,k >= 0_id)
            do i = 1, 3
                if (nint(rows%GetComponent(ids(i),0_ip),id) /= row) error stop 'iteration value'
            end do
            b = w(ids+1_id)*real(lanes(row+1_id),rp)
            lane = floor(sum(b)/3,id)+1_id
            if (lane < 1_id .or. lane > lanes(row+1_id)) error stop 'lane range'
            if (.not. (abs(minval(a)-real(k,rp)) < 1.e-4_rp .and. abs(maxval(a)-real(k+1_id,rp)) < 1.e-4_rp)) &
                error stop 'triangle step'
            if (.not. (abs(minval(b)-real(lane-1_id,rp)) < 1.e-4_rp .and. abs(maxval(b)-real(lane,rp)) < 1.e-4_rp)) &
                error stop 'triangle lane'
            half = merge(1,2,sum(a)/3-real(k,rp) < 0.5_rp)
            if (seen(k,lane,half)) error stop 'overlapping triangles'
            seen(k,lane,half) = .true.
            across(k,lane) = across(k,lane)+sum(b)/3-real(lane-1_id,rp)
        end do
        do k = -n, n-1_id
            row = merge(k,-k-1_id,k >= 0_id)
            expected = merge(lanes(row+1_id),0_id,merge(forward,backward,k >= 0_id))
            if (.not. all(seen(k,:expected,:)) .or. any(seen(k,expected+1_id:,:))) error stop 'surface gap'
            if (.not. all(abs(across(k,:expected)-1._rp) < 1.e-3_rp)) error stop 'triangles share a side'
        end do
        call rows%Delete()
        call fields%Delete()
    end subroutine

    ! Total area. Normals must be consistent on each side of the seeds: along z
    ! for a plane, or radial when the axis of a cylinder is given.
    subroutine measure(mesh, x, area, axis)
        type(vtkPolyData), intent(in) :: mesh
        real(rp), intent(in) :: x(:,:)
        real(rp), intent(out) :: area
        real(rp), intent(in), optional :: axis(2)
        integer(id), allocatable :: ids(:)
        integer(id) :: cell
        integer :: side
        real(rp) :: p(3,3), normal(3), outward(3), facing, orientation(2)

        area = 0._rp
        orientation = 0._rp
        do cell = 0_id, mesh%GetNumberOfCells()-1_id
            call mesh%GetCellPointIds(cell,ids)
            p = x(:,ids+1_id)
            normal = cross_product(p(:,2)-p(:,1),p(:,3)-p(:,1))
            if (.not. (norm2(normal) > 1.e-6_rp)) error stop 'degenerate triangle'
            area = area+norm2(normal)/2
            outward = [0._rp,0._rp,1._rp]
            side = 1
            if (present(axis)) then
                outward = [sum(p(1,:))/3-axis(1),sum(p(2,:))/3-axis(2),0._rp]
                if (outward(2) < 0._rp) side = 2
            end if
            facing = dot_product(normal,outward)/(norm2(normal)*norm2(outward))
            if (.not. (abs(facing) > 0.999_rp)) error stop 'triangle normal'
            if (orientation(side) == 0._rp) orientation(side) = sign(1._rp,facing)
            if (.not. (facing*orientation(side) > 0._rp)) error stop 'triangle orientation'
        end do
    end subroutine

    subroutine read_times(mesh, t)
        type(vtkPolyData), intent(in) :: mesh
        real(rp), allocatable, intent(out) :: t(:)
        type(vtkPointData) :: fields
        type(vtkDataArray) :: times
        integer(id) :: k
        call mesh%GetPointData(fields)
        call fields%GetArray('IntegrationTime',times)
        if (times%GetNumberOfTuples() /= mesh%GetNumberOfPoints()) error stop 'time count'
        allocate(t(mesh%GetNumberOfPoints()))
        do k = 1_id, size(t,kind=id)
            t(k) = times%GetComponent(k-1_id,0_ip)
        end do
        call times%Delete()
        call fields%Delete()
    end subroutine

    subroutine expect(surface, points, cells)
        type(vtkStreamSurface), intent(in) :: surface
        integer(id), intent(in) :: points, cells
        type(vtkPolyData) :: mesh
        call surface%GetOutput(mesh)
        if (mesh%GetNumberOfPoints() /= points .or. mesh%GetNumberOfCells() /= cells) then
            print *, 'points=',mesh%GetNumberOfPoints(),' cells=',mesh%GetNumberOfCells()
            error stop 'surface size'
        end if
        call mesh%Delete()
    end subroutine

    subroutine store(surface, coords)
        type(vtkStreamSurface), intent(in) :: surface
        real(rp), allocatable, intent(out) :: coords(:,:)
        type(vtkPolyData) :: mesh
        type(vtkPoints) :: points
        integer(id) :: k
        logical :: ok
        call surface%GetOutput(mesh)
        call mesh%GetPoints(points)
        allocate(coords(3,mesh%GetNumberOfPoints()))
        do k = 1_id, size(coords,2,kind=id)
            call points%GetPoint(k-1_id,coords(:,k),ok)
            if (.not. ok) error stop 'store'
        end do
        call points%Delete()
        call mesh%Delete()
    end subroutine

    real(rp) function last_angle(coords)
        real(rp), intent(in) :: coords(:,:)
        integer :: last
        last = size(coords,2)
        last_angle = atan2(coords(2,last)-0.5_rp,coords(1,last)-1._rp)
        if (last_angle < -pi/2) last_angle = last_angle+2*pi
    end function
end program
