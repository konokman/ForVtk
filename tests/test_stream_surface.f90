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
    character(16) :: mode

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
