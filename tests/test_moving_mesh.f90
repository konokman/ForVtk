! Pathlines, streaklines and particles on a mesh whose points move with time,
! against exact results. The cells of the mesh stay the same.
program test_moving_mesh
    use, intrinsic :: ieee_arithmetic, only: ieee_value, ieee_quiet_nan, ieee_positive_inf
    use ForVtkTemporalSource_m, only: ForVtkTemporalSource
    use vtk_precision_m, only: ip, rp, id
    use vtkCellType_m, only: VTK_HEXAHEDRON
    use vtkDataArray_m, only: vtkDataArray
    use vtkParticlePathFilter_m, only: vtkParticlePathFilter
    use vtkParticleTracerBase_m, only: vtkParticleTracerBase
    use vtkParticleTracer_m, only: vtkParticleTracer
    use vtkPointData_m, only: vtkPointData
    use vtkPoints_m, only: vtkPoints
    use vtkPolyData_m, only: vtkPolyData
    use vtkStreaklineFilter_m, only: vtkStreaklineFilter
    use vtkUnstructuredGrid_m, only: vtkUnstructuredGrid
    implicit none
    real(rp), parameter :: tolerance = 1.e-5_rp
    real(rp), parameter :: start(3,2) = reshape([0.6_rp,0.5_rp,0.5_rp, 1.25_rp,0.75_rp,0.25_rp],[3,2])
    real(rp), parameter :: even(5) = [0._rp,0.5_rp,1._rp,1.5_rp,2._rp]
    real(rp), parameter :: uneven(6) = [0.5_rp,0.6_rp,1.1_rp,1.15_rp,2._rp,2.5_rp]
    character(32) :: mode

    call get_command_argument(1,mode)
    select case (trim(mode))
    case ('analytic')
        call check_all_steps('translate',even,start)
        call check_all_steps('translate',uneven,start)
        call check_all_steps('deform',even,start)
        call check_all_steps('deform',uneven,start)
    case ('piston')
        call check_piston()
    case ('limits')
        call check_refused()
        call check_mesh_leaves()
    case ('solver')
        call check_two_steps('translate',uneven,start)
        call check_two_steps('deform',even,start)
        call check_two_steps('deform',uneven,many_seeds())
    case default
        error stop 'mode'
    end select
    print *, 'MOVING_MESH_PASS ', trim(mode)
contains
    ! n by n by 1 hexahedra on [0,size] in x and y and on [0,1] in z.
    subroutine make_mesh(grid, size_xy, n, xyz)
        type(vtkUnstructuredGrid), intent(inout) :: grid
        real(rp), intent(in) :: size_xy
        integer(id), intent(in) :: n
        real(rp), allocatable, intent(out) :: xyz(:,:)
        type(vtkPoints) :: points
        integer(id) :: i, j, k, m, p

        m = n+1_id
        allocate(xyz(3,2_id*m*m))
        call points%New()
        p = 0_id
        do k = 0_id, 1_id
            do j = 0_id, n
                do i = 0_id, n
                    xyz(:,p+1_id) = [size_xy*real(i,rp)/real(n,rp), size_xy*real(j,rp)/real(n,rp), real(k,rp)]
                    if (points%InsertNextPoint(xyz(:,p+1_id)) /= p) error stop 'mesh point'
                    p = p+1_id
                end do
            end do
        end do
        call grid%New()
        call grid%SetPoints(points)
        call points%Delete()
        do j = 0_id, n-1_id
            do i = 0_id, n-1_id
                p = i+m*j
                if (grid%InsertNextCell(VTK_HEXAHEDRON,[p,p+1_id,p+m+1_id,p+m, &
                    p+m*m,p+1_id+m*m,p+m+1_id+m*m,p+m+m*m]) < 0_id) error stop 'mesh cell'
            end do
        end do
    end subroutine

    function many_seeds() result(seeds)
        real(rp) :: seeds(3,300)
        integer :: i
        do i = 1, 300
            seeds(:,i) = [0.6_rp+0.05_rp*real(mod(i-1,20),rp), 0.5_rp+0.05_rp*real((i-1)/20,rp), 0.5_rp]
        end do
    end function

    subroutine connect(filter, source, xyz)
        class(vtkParticleTracerBase), intent(inout) :: filter
        type(ForVtkTemporalSource), intent(in) :: source
        real(rp), intent(in) :: xyz(:,:)
        type(vtkPoints) :: points
        type(vtkPolyData) :: seeds
        integer :: i
        call points%New()
        do i = 1, size(xyz,2)
            if (points%InsertNextPoint(xyz(:,i)) /= int(i-1,id)) error stop 'seed'
        end do
        call seeds%New()
        call seeds%SetPoints(points)
        call points%Delete()
        call filter%ForVtkSetInputSource(source)
        call filter%SetInputData(1_ip,seeds)
        call seeds%Delete()
    end subroutine

    ! Points of the mesh at a time. Both motions differ from the flow. The seeds stay
    ! inside, also for the particles that start later.
    function moved(motion, xyz, time) result(points)
        character(*), intent(in) :: motion
        real(rp), intent(in) :: xyz(:,:), time
        real(rp) :: points(3,size(xyz,2))
        points = xyz
        select case (motion)
        case ('translate')
            points(1,:) = xyz(1,:)-0.5_rp*time
            points(2,:) = xyz(2,:)-0.2_rp*time
        case ('deform')
            points(1,:) = xyz(1,:)+0.2_rp*sin(2._rp*xyz(1,:))*sin(3._rp*time)
            points(2,:) = xyz(2,:)-0.2_rp*sin(3._rp*xyz(2,:))*sin(2._rp*time)
        case default
            error stop 'motion'
        end select
    end function

    ! The flow does not depend on the mesh. It is linear in space and time, so
    ! the interpolation has no error on any of the meshes.
    function flow(xyz, time) result(velocity)
        real(rp), intent(in) :: xyz(:,:), time
        real(rp) :: velocity(3,size(xyz,2))
        velocity(1,:) = 0.5_rp+0.4_rp*time
        velocity(2,:) = 0.3_rp*xyz(1,:)
        velocity(3,:) = 0._rp
    end function

    function exact(x0, t0, t) result(x)
        real(rp), intent(in) :: x0(3), t0, t
        real(rp) :: x(3), s
        s = t-t0
        x(1) = x0(1)+0.5_rp*s+0.2_rp*(t**2-t0**2)
        x(2) = x0(2)+0.3_rp*(x0(1)*s+0.25_rp*s**2+0.2_rp*((t**3-t0**3)/3._rp-t0**2*s))
        x(3) = x0(3)
    end function

    subroutine add_step(source, motion, xyz, time)
        type(ForVtkTemporalSource), intent(inout) :: source
        character(*), intent(in) :: motion
        real(rp), intent(in) :: xyz(:,:), time
        real(rp), allocatable :: points(:,:), velocity(:,:)
        allocate(points(3,size(xyz,2)),velocity(3,size(xyz,2)))
        points = moved(motion,xyz,time)
        velocity = flow(points,time)
        call source%AddTimeStep(time,velocity,points)
        ! The source must not refer to these arrays.
        points = -1.e30_rp
        velocity = -1.e30_rp
    end subroutine

    ! Position, time and velocity of each output point. A particle that started at
    ! time t0 with the age s must be at the exact position for the time t0+s.
    subroutine expect(filter, times, seeds, count, label)
        class(vtkParticleTracerBase), intent(in) :: filter
        real(rp), intent(in) :: times(:), seeds(:,:)
        integer, intent(in) :: count
        character(*), intent(in) :: label
        type(vtkPolyData) :: output
        type(vtkPoints) :: points
        type(vtkPointData) :: fields
        type(vtkDataArray) :: seed, step, age, velocity
        real(rp) :: x(3), t0, t, position_error, velocity_error
        real(rp) :: u(3,1), v(3)
        integer(id) :: i
        integer(ip) :: c
        logical :: ok

        call filter%GetOutput(output)
        if (output%GetNumberOfPoints() /= int(count,id)) error stop 'number of output points'
        call output%GetPoints(points)
        call output%GetPointData(fields)
        call fields%GetArray('InjectedPointId',seed)
        call fields%GetArray('InjectionStepId',step)
        call fields%GetArray('ParticleAge',age)
        call fields%GetArray('Velocity',velocity)
        position_error = 0._rp
        velocity_error = 0._rp
        do i = 0_id, int(count-1,id)
            call points%GetPoint(i,x,ok)
            if (.not. ok) error stop 'output point'
            t0 = times(nint(step%GetComponent(i,0_ip))+1)
            t = t0+age%GetComponent(i,0_ip)
            position_error = max(position_error, &
                norm2(x-exact(seeds(:,nint(seed%GetComponent(i,0_ip))+1),t0,t)))
            u = flow(reshape(x,[3,1]),t)
            do c = 0_ip, 2_ip
                v(c+1) = velocity%GetComponent(i,c)
            end do
            velocity_error = max(velocity_error,norm2(v-u(:,1)))
        end do
        print '(1x,a,i0,a,2es10.2)', label//': points ', count, ', largest position and velocity error', &
            position_error, velocity_error
        if (position_error > tolerance .or. velocity_error > tolerance) error stop 'moving mesh'
        call seed%Delete()
        call step%Delete()
        call age%Delete()
        call velocity%Delete()
        call fields%Delete()
        call points%Delete()
        call output%Delete()
    end subroutine

    subroutine check_all_steps(motion, times, seeds)
        character(*), intent(in) :: motion
        real(rp), intent(in) :: times(:), seeds(:,:)
        type(vtkUnstructuredGrid) :: grid
        type(ForVtkTemporalSource) :: source
        type(vtkParticlePathFilter) :: path
        type(vtkStreaklineFilter) :: streak
        type(vtkParticleTracer) :: tracer
        real(rp), allocatable :: xyz(:,:)
        integer :: k, n

        n = size(times)
        call make_mesh(grid,6._rp,12_id,xyz)
        call source%New()
        call source%SetMesh(grid)
        call grid%Delete()
        do k = 1, n
            call add_step(source,motion,xyz,times(k))
        end do
        call path%New()
        call connect(path,source,seeds)
        call streak%New()
        call connect(streak,source,seeds)
        call tracer%New()
        call connect(tracer,source,seeds)
        call path%UpdateTimeStep(times(n))
        call streak%UpdateTimeStep(times(n))
        call expect(path,times,seeds,n*size(seeds,2),motion//' paths')
        ! An earlier time starts the tracking again on the first mesh.
        call path%UpdateTimeStep(times(3))
        call expect(path,times,seeds,3*size(seeds,2),motion//' paths, earlier time')
        call source%Delete()
        call tracer%UpdateTimeStep(times(n))
        call expect(streak,times,seeds,n*size(seeds,2),motion//' streaklines')
        call expect(tracer,times,seeds,size(seeds,2),motion//' particles')
        call path%Delete()
        call streak%Delete()
        call tracer%Delete()
    end subroutine

    ! Two steps in memory. The tracer runs only after every second step.
    subroutine check_two_steps(motion, times, seeds)
        character(*), intent(in) :: motion
        real(rp), intent(in) :: times(:), seeds(:,:)
        type(vtkUnstructuredGrid) :: grid
        type(ForVtkTemporalSource) :: source
        type(vtkParticlePathFilter) :: path
        type(vtkStreaklineFilter) :: streak
        type(vtkParticleTracer) :: tracer
        real(rp), allocatable :: xyz(:,:)
        integer :: k

        call make_mesh(grid,6._rp,12_id,xyz)
        call source%New()
        call source%SetMesh(grid)
        call source%SetNoPriorTemporalAccessInformationKey()
        call grid%Delete()
        call path%New()
        call connect(path,source,seeds)
        call streak%New()
        call connect(streak,source,seeds)
        call tracer%New()
        call connect(tracer,source,seeds)
        do k = 1, size(times)
            call add_step(source,motion,xyz,times(k))
            if (source%GetNumberOfTimeSteps() /= int(k,id)) error stop 'number of added steps'
            call path%UpdateTimeStep(times(k))
            call streak%UpdateTimeStep(times(k))
            call expect(path,times(1:k),seeds,k*size(seeds,2),motion//' two steps, paths')
            call expect(streak,times(1:k),seeds,k*size(seeds,2),motion//' two steps, streaklines')
            if (mod(k,2) == 0) then
                call tracer%UpdateTimeStep(times(k))
                call expect(tracer,times(1:k),seeds,size(seeds,2),motion//' two steps, particles')
            end if
        end do
        call source%Delete()
        call path%Delete()
        call streak%Delete()
        call tracer%Delete()
    end subroutine

    ! A gas in a cylinder with the length l = 1+t/2. The mesh moves with the gas,
    ! u = x*l'/l, and a particle stays at the same part of the length.
    real(rp) function piston_error(x0, steps) result(error)
        real(rp), intent(in) :: x0
        integer, intent(in) :: steps
        real(rp), parameter :: last = 1.2_rp
        type(vtkUnstructuredGrid) :: grid
        type(ForVtkTemporalSource) :: source
        type(vtkParticleTracer) :: tracer
        type(vtkPolyData) :: output
        type(vtkPoints) :: points
        real(rp), allocatable :: xyz(:,:), position(:,:), velocity(:,:)
        real(rp) :: length, x(3)
        logical :: ok
        integer :: k

        call make_mesh(grid,1._rp,10_id,xyz)
        call source%New()
        call source%SetMesh(grid)
        call grid%Delete()
        position = xyz
        allocate(velocity,mold=xyz)
        velocity = 0._rp
        do k = 0, steps
            length = 1._rp+0.5_rp*last*real(k,rp)/real(steps,rp)
            position(1,:) = xyz(1,:)*length
            velocity(1,:) = position(1,:)*0.5_rp/length
            call source%AddTimeStep(last*real(k,rp)/real(steps,rp),velocity,position)
        end do
        call tracer%New()
        call connect(tracer,source,reshape([x0,0.5_rp,0.5_rp],[3,1]))
        call tracer%UpdateTimeStep(last)
        call tracer%GetOutput(output)
        if (output%GetNumberOfPoints() /= 1_id) error stop 'piston particle'
        call output%GetPoints(points)
        call points%GetPoint(0_id,x,ok)
        if (.not. ok) error stop 'piston point'
        error = abs(x(1)-x0*(1._rp+0.5_rp*last))
        call points%Delete()
        call output%Delete()
        call tracer%Delete()
        call source%Delete()
    end function

    subroutine check_piston()
        real(rp) :: inside(3), wall(3)
        integer :: i
        do i = 1, 3
            inside(i) = piston_error(0.5_rp,4*2**(i-1))
            wall(i) = piston_error(0.999_rp,4*2**(i-1))
            print '(1x,a,i3,a,2es10.2)', 'piston, steps', 4*2**(i-1), ', error inside and at the moving wall', &
                inside(i), wall(i)
        end do
        ! Second order inside. At the wall VTK has one of the two meshes only.
        do i = 1, 2
            if (inside(i)/inside(i+1) < 3.5_rp .or. inside(i)/inside(i+1) > 4.5_rp) error stop 'piston order'
            if (wall(i+1) > 0.6_rp*wall(i)) error stop 'wall order'
        end do
    end subroutine

    ! Refused steps change nothing.
    subroutine check_refused()
        type(vtkUnstructuredGrid) :: grid
        type(ForVtkTemporalSource) :: source, fixed
        type(vtkParticlePathFilter) :: path
        real(rp), allocatable :: xyz(:,:), points(:,:), velocity(:,:)
        logical :: ok
        integer :: k

        call make_mesh(grid,6._rp,12_id,xyz)
        points = xyz
        velocity = flow(points,0._rp)
        call source%AddTimeStep(0._rp,velocity,points,ok)
        if (ok) error stop 'step without a source'
        call source%New()
        call source%AddTimeStep(0._rp,velocity,points,ok)
        if (ok) error stop 'step without a mesh'
        call source%SetMesh(grid)
        call source%AddTimeStep(0._rp,velocity,points(:,2:),ok)
        if (ok) error stop 'wrong number of points'
        call source%AddTimeStep(0._rp,velocity(:,2:),points(:,2:),ok)
        if (ok) error stop 'wrong number of points and velocities'
        call source%AddTimeStep(0._rp,velocity,points(:2,:),ok)
        if (ok) error stop 'wrong number of components'
        do k = 1, 2
            points(2,7) = merge(ieee_value(0._rp,ieee_quiet_nan),ieee_value(0._rp,ieee_positive_inf),k == 1)
            call source%AddTimeStep(0._rp,velocity,points,ok)
            if (ok) error stop 'position not finite'
        end do
        if (source%GetNumberOfTimeSteps() /= 0_id) error stop 'steps after refused calls'

        ! A refused first step with points does not stop the use as a fixed mesh.
        call fixed%New()
        call fixed%SetMesh(grid)
        call fixed%AddTimeStep(0._rp,velocity,points,ok)
        if (ok) error stop 'position not finite, second source'
        call fixed%AddTimeStep(0._rp,velocity)
        call fixed%AddTimeStep(1._rp,velocity,xyz,ok)
        if (ok .or. fixed%GetNumberOfTimeSteps() /= 1_id) error stop 'points after a step without points'
        call fixed%Delete()

        do k = 1, size(even)
            call add_step(source,'deform',xyz,even(k))
            points = moved('deform',xyz,even(k))
            call source%AddTimeStep(even(k)+0.1_rp,velocity,ok)
            if (ok) error stop 'step without points'
            call source%AddTimeStep(even(k),velocity,points,ok)
            if (ok) error stop 'repeated time'
        end do
        if (source%GetNumberOfTimeSteps() /= size(even,kind=id)) error stop 'number of steps'
        call path%New()
        call connect(path,source,start)
        call path%UpdateTimeStep(even(size(even)))
        call expect(path,even,start,size(even)*size(start,2),'after refused steps, paths')
        call grid%Delete()
        call source%Delete()
        call path%Delete()
    end subroutine

    ! The mesh moves away from a slow particle. VTK keeps the particle while it is
    ! in one of the two meshes of an interval, so one point can be outside the
    ! mesh of its own time.
    subroutine check_mesh_leaves()
        type(vtkUnstructuredGrid) :: grid
        type(ForVtkTemporalSource) :: source
        type(vtkParticlePathFilter) :: path
        type(vtkPolyData) :: output
        real(rp), allocatable :: xyz(:,:), points(:,:), velocity(:,:)
        integer :: k

        call make_mesh(grid,2._rp,4_id,xyz)
        call source%New()
        call source%SetMesh(grid)
        points = xyz
        allocate(velocity,mold=xyz)
        velocity = 0._rp
        velocity(2,:) = 0.01_rp
        do k = 0, 6
            points(1,:) = xyz(1,:)+0.25_rp*real(k,rp)
            call source%AddTimeStep(0.25_rp*real(k,rp),velocity,points)
        end do
        call path%New()
        call connect(path,source,reshape([0.6_rp,0.5_rp,0.5_rp],[3,1]))
        call path%UpdateTimeStep(1.5_rp)
        call path%GetOutput(output)
        ! In the meshes of 0, 0.25 and 0.5; at 0.75 only in the mesh before it.
        print *, 'mesh leaves the particle: points', output%GetNumberOfPoints()
        if (output%GetNumberOfPoints() /= 4_id) error stop 'end of the path'
        call output%Delete()
        call path%Delete()
        call source%Delete()
        call grid%Delete()
    end subroutine
end program
