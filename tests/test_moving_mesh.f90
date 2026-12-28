! Pathlines, streaklines and particles against exact results. The points of the
! mesh move with time, or the solver makes a new mesh with other cells.
program test_moving_mesh
    use, intrinsic :: ieee_arithmetic, only: ieee_value, ieee_quiet_nan, ieee_positive_inf
    use ForVtkTemporalSource_m, only: ForVtkTemporalSource
    use vtk_precision_m, only: ip, rp, id
    use vtkCellType_m, only: VTK_HEXAHEDRON, VTK_TETRA, VTK_WEDGE, VTK_PYRAMID, VTK_QUAD, VTK_POLYGON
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
    case ('cells')
        call check_all_steps('translate',uneven,start,'tetra')
        call check_all_steps('deform',even,start,'tetra')
        call check_all_steps('translate',even,start,'mixed')
        call check_all_steps('deform',uneven,start,'mixed')
        call check_two_steps('deform',uneven,many_seeds(),'tetra')
        call check_two_steps('deform',even,many_seeds(),'mixed')
    case ('remesh')
        call check_all_steps('fixed',even,start,'new')
        call check_all_steps('translate',uneven,start,'new')
        call check_all_steps('deform',even,start,'new')
        call check_all_steps('deform',uneven,start,'new')
        call check_all_steps('deform',uneven,start,'some new')
    case ('remesh_solver')
        call check_two_steps('translate',uneven,start,'new')
        call check_two_steps('deform',uneven,many_seeds(),'new')
        call check_two_steps('deform',even,many_seeds(),'some new')
    case ('remesh_piston')
        call check_layers()
    case ('remesh_limits')
        call check_refused_grids()
        call check_state_after_refusal('new',.false.)
        call check_state_after_refusal('new',.true.)
        call check_state_after_refusal('some new',.false.)
        call check_state_after_refusal('some new',.true.)
        call check_smaller_mesh()
    case default
        error stop 'mode'
    end select
    print *, 'MOVING_MESH_PASS ', trim(mode)
contains
    ! n by n by 1 boxes on [0,size] in x and y and on [0,1] in z. A box is one
    ! hexahedron or 6 tetrahedra; mixed meshes also have wedges and pyramids. The
    ! points are moved to the positions of the given time.
    subroutine make_mesh(grid, size_xy, n, xyz, cells, motion, time)
        type(vtkUnstructuredGrid), intent(inout) :: grid
        real(rp), intent(in) :: size_xy
        integer(id), intent(in) :: n
        real(rp), allocatable, intent(out) :: xyz(:,:)
        character(*), optional, intent(in) :: cells, motion
        real(rp), optional, intent(in) :: time
        character(8) :: kind
        type(vtkPoints) :: points
        integer(id) :: i, j, k, m, p, v(8)
        integer :: shape_of_box

        kind = 'hexa'
        if (present(cells)) kind = cells
        m = n+1_id
        allocate(xyz(3,2_id*m*m+merge(n*n,0_id,kind == 'mixed')))
        p = 0_id
        do k = 0_id, 1_id
            do j = 0_id, n
                do i = 0_id, n
                    xyz(:,p+1_id) = [size_xy*real(i,rp)/real(n,rp), size_xy*real(j,rp)/real(n,rp), real(k,rp)]
                    p = p+1_id
                end do
            end do
        end do
        if (kind == 'mixed') then
            do j = 1_id, n
                do i = 1_id, n
                    p = p+1_id
                    xyz(:,p) = [size_xy*(real(i,rp)-0.5_rp)/real(n,rp), size_xy*(real(j,rp)-0.5_rp)/real(n,rp), 0.5_rp]
                end do
            end do
        end if
        if (present(motion)) xyz = moved(motion,xyz,time)
        call points%New()
        do p = 1_id, size(xyz,2,kind=id)
            if (points%InsertNextPoint(xyz(:,p)) /= p-1_id) error stop 'mesh point'
        end do
        call grid%New()
        call grid%SetPoints(points)
        call points%Delete()
        do j = 0_id, n-1_id
            do i = 0_id, n-1_id
                p = i+m*j
                v = [p,p+1_id,p+m+1_id,p+m, p+m*m,p+1_id+m*m,p+m+1_id+m*m,p+m+m*m]
                select case (kind)
                case ('hexa')
                    shape_of_box = 0
                case ('tetra')
                    shape_of_box = 1
                case ('mixed')
                    shape_of_box = int(mod(i+2_id*j,4_id))
                case default
                    error stop 'cells'
                end select
                select case (shape_of_box)
                case (0)
                    call add_cell(grid,VTK_HEXAHEDRON,v)
                case (1)
                    call add_cell(grid,VTK_TETRA,v([1,2,3,7]))
                    call add_cell(grid,VTK_TETRA,v([1,3,4,7]))
                    call add_cell(grid,VTK_TETRA,v([1,4,8,7]))
                    call add_cell(grid,VTK_TETRA,v([1,8,5,7]))
                    call add_cell(grid,VTK_TETRA,v([1,5,6,7]))
                    call add_cell(grid,VTK_TETRA,v([1,6,2,7]))
                case (2)
                    call add_cell(grid,VTK_WEDGE,v([1,3,2,5,7,6]))
                    call add_cell(grid,VTK_WEDGE,v([1,4,3,5,8,7]))
                case (3)
                    p = 2_id*m*m+i+n*j
                    call add_cell(grid,VTK_PYRAMID,[v([1,2,3,4]),p])
                    call add_cell(grid,VTK_PYRAMID,[v([5,8,7,6]),p])
                    call add_cell(grid,VTK_PYRAMID,[v([1,5,6,2]),p])
                    call add_cell(grid,VTK_PYRAMID,[v([2,6,7,3]),p])
                    call add_cell(grid,VTK_PYRAMID,[v([3,7,8,4]),p])
                    call add_cell(grid,VTK_PYRAMID,[v([4,8,5,1]),p])
                end select
            end do
        end do
    end subroutine

    subroutine add_cell(grid, cell_type, ids)
        type(vtkUnstructuredGrid), intent(inout) :: grid
        integer(ip), intent(in) :: cell_type
        integer(id), intent(in) :: ids(:)
        if (grid%InsertNextCell(cell_type,ids) < 0_id) error stop 'mesh cell'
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
        case ('fixed')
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

    ! Mesh k of a solver that makes new meshes. The meshes have other numbers of
    ! points and cells and other cell types; the first two differ only in the cells.
    subroutine new_mesh(grid, k, motion, time, xyz)
        type(vtkUnstructuredGrid), intent(inout) :: grid
        integer, intent(in) :: k
        character(*), intent(in) :: motion
        real(rp), intent(in) :: time
        real(rp), allocatable, intent(out) :: xyz(:,:)
        character(5), parameter :: cells(6) = ['hexa ','tetra','mixed','hexa ','tetra','mixed']
        integer(id), parameter :: n(6) = [12_id,12_id,9_id,20_id,5_id,14_id]
        call make_mesh(grid,6._rp,n(k),xyz,trim(cells(k)),motion,time)
    end subroutine

    ! Step k of the flow. mesh is 'new' for a new mesh in each step. 'some new' has
    ! a new mesh in steps 1 and 4 only: in steps 2 and 5 its points move, and in
    ! steps 3 and 6 it does not change.
    subroutine next_step(source, mesh, motion, k, time, xyz)
        type(ForVtkTemporalSource), intent(inout) :: source
        character(*), intent(in) :: mesh, motion
        integer, intent(in) :: k
        real(rp), intent(in) :: time
        real(rp), allocatable, intent(inout) :: xyz(:,:)
        type(vtkUnstructuredGrid) :: grid, start_grid
        real(rp), allocatable :: velocity(:,:)

        if (mesh /= 'new' .and. mesh /= 'some new') then
            call add_step(source,motion,xyz,time)
        else if (mesh == 'new' .or. mod(k,3) == 1) then
            call new_mesh(grid,k,motion,time,xyz)
            velocity = flow(xyz,time)
            call source%AddTimeStep(time,velocity,grid)
            call grid%Initialize()
            call grid%Delete()
        else if (mod(k,3) == 2) then
            call new_mesh(start_grid,k-1,motion,time,xyz)
            call start_grid%Delete()
            velocity = flow(xyz,time)
            call source%AddTimeStep(time,velocity,xyz)
        else
            velocity = flow(xyz,time)
            call source%AddTimeStep(time,velocity)
        end if
    end subroutine

    ! The path of each particle has one point for each time, with the same number.
    subroutine check_history(path, times, seeds)
        type(vtkParticlePathFilter), intent(in) :: path
        real(rp), intent(in) :: times(:), seeds(:,:)
        type(vtkPolyData) :: output
        type(vtkPointData) :: fields
        type(vtkDataArray) :: seed, number_of_particle, age
        integer :: visits(size(times),size(seeds,2)), k, s
        integer(id) :: i

        call path%GetOutput(output)
        if (output%GetNumberOfCells() /= size(seeds,2,kind=id)) error stop 'number of paths'
        call output%GetPointData(fields)
        call fields%GetArray('InjectedPointId',seed)
        call fields%GetArray('ParticleId',number_of_particle)
        call fields%GetArray('ParticleAge',age)
        visits = 0
        do i = 0_id, output%GetNumberOfPoints()-1_id
            s = nint(seed%GetComponent(i,0_ip))
            if (nint(number_of_particle%GetComponent(i,0_ip)) /= s) error stop 'particle number'
            k = minloc(abs(times-times(1)-age%GetComponent(i,0_ip)),1)
            if (abs(times(k)-times(1)-age%GetComponent(i,0_ip)) > tolerance) error stop 'particle age'
            visits(k,s+1) = visits(k,s+1)+1
        end do
        if (any(visits /= 1)) error stop 'particle history'
        call seed%Delete()
        call number_of_particle%Delete()
        call age%Delete()
        call fields%Delete()
        call output%Delete()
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

    subroutine check_all_steps(motion, times, seeds, mesh)
        character(*), intent(in) :: motion
        character(*), optional, intent(in) :: mesh
        real(rp), intent(in) :: times(:), seeds(:,:)
        type(vtkUnstructuredGrid) :: grid
        type(ForVtkTemporalSource) :: source
        type(vtkParticlePathFilter) :: path
        type(vtkStreaklineFilter) :: streak
        type(vtkParticleTracer) :: tracer
        real(rp), allocatable :: xyz(:,:)
        character(8) :: cells
        integer :: k, n

        n = size(times)
        cells = 'hexa'
        if (present(mesh)) cells = mesh
        call source%New()
        if (index(cells,'new') == 0) then
            call make_mesh(grid,6._rp,12_id,xyz,trim(cells))
            call source%SetMesh(grid)
            call grid%Delete()
        end if
        do k = 1, n
            call next_step(source,trim(cells),motion,k,times(k),xyz)
        end do
        call path%New()
        call connect(path,source,seeds)
        call streak%New()
        call connect(streak,source,seeds)
        call tracer%New()
        call connect(tracer,source,seeds)
        call path%UpdateTimeStep(times(n))
        call streak%UpdateTimeStep(times(n))
        call expect(path,times,seeds,n*size(seeds,2),trim(cells)//' '//motion//' paths')
        call check_history(path,times,seeds)
        ! An earlier time starts the tracking again on the first mesh.
        call path%UpdateTimeStep(times(3))
        call expect(path,times,seeds,3*size(seeds,2),motion//' paths, earlier time')
        call check_history(path,times(1:3),seeds)
        call source%Delete()
        call tracer%UpdateTimeStep(times(n))
        call expect(streak,times,seeds,n*size(seeds,2),motion//' streaklines')
        call expect(tracer,times,seeds,size(seeds,2),motion//' particles')
        call path%Delete()
        call streak%Delete()
        call tracer%Delete()
    end subroutine

    ! Two steps in memory. The tracer runs only after every second step.
    subroutine check_two_steps(motion, times, seeds, mesh)
        character(*), intent(in) :: motion
        character(*), optional, intent(in) :: mesh
        real(rp), intent(in) :: times(:), seeds(:,:)
        type(vtkUnstructuredGrid) :: grid
        type(ForVtkTemporalSource) :: source
        type(vtkParticlePathFilter) :: path
        type(vtkStreaklineFilter) :: streak
        type(vtkParticleTracer) :: tracer
        real(rp), allocatable :: xyz(:,:)
        character(8) :: cells
        integer :: k

        cells = 'hexa'
        if (present(mesh)) cells = mesh
        call source%New()
        if (index(cells,'new') == 0) then
            call make_mesh(grid,6._rp,12_id,xyz,trim(cells))
            call source%SetMesh(grid)
            call grid%Delete()
        end if
        call source%SetNoPriorTemporalAccessInformationKey()
        call path%New()
        call connect(path,source,seeds)
        call streak%New()
        call connect(streak,source,seeds)
        call tracer%New()
        call connect(tracer,source,seeds)
        do k = 1, size(times)
            call next_step(source,trim(cells),motion,k,times(k),xyz)
            if (source%GetNumberOfTimeSteps() /= int(k,id)) error stop 'number of added steps'
            call path%UpdateTimeStep(times(k))
            call streak%UpdateTimeStep(times(k))
            call expect(path,times(1:k),seeds,k*size(seeds,2),motion//' two steps, paths')
            call check_history(path,times(1:k),seeds)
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
    ! u = x*l'/l, and a particle stays at the same part of the length. With layers
    ! the solver makes a new mesh in each step: the cells keep their size, and the
    ! longer cylinder gets more of them.
    real(rp) function piston_error(x0, steps, layers) result(error)
        real(rp), intent(in) :: x0
        integer, intent(in) :: steps
        logical, intent(in) :: layers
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

        call source%New()
        call make_mesh(grid,1._rp,10_id,xyz)
        if (.not. layers) call source%SetMesh(grid)
        call grid%Delete()
        position = xyz
        allocate(velocity,mold=xyz)
        velocity = 0._rp
        do k = 0, steps
            length = 1._rp+0.5_rp*last*real(k,rp)/real(steps,rp)
            if (layers) then
                call make_mesh(grid,length,nint(10._rp*length,id),position,merge('tetra','hexa ',mod(k,2) == 0))
                velocity = 0._rp*position
                velocity(1,:) = position(1,:)*0.5_rp/length
                call source%AddTimeStep(last*real(k,rp)/real(steps,rp),velocity,grid)
                call grid%Delete()
                cycle
            end if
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
            inside(i) = piston_error(0.5_rp,4*2**(i-1),.false.)
            wall(i) = piston_error(0.999_rp,4*2**(i-1),.false.)
            print '(1x,a,i3,a,2es10.2)', 'piston, steps', 4*2**(i-1), ', error inside and at the moving wall', &
                inside(i), wall(i)
        end do
        ! Second order inside. At the wall VTK has one of the two meshes only.
        do i = 1, 2
            if (inside(i)/inside(i+1) < 3.5_rp .or. inside(i)/inside(i+1) > 4.5_rp) error stop 'piston order'
            if (wall(i+1) > 0.6_rp*wall(i)) error stop 'wall order'
        end do
    end subroutine

    ! The velocity is linear in space, so the cells must not change the result.
    subroutine check_layers()
        real(rp) :: same, new
        integer :: i, j
        do i = 1, 3
            do j = 1, 2
                same = piston_error(merge(0.5_rp,0.999_rp,j == 1),4*2**(i-1),.false.)
                new = piston_error(merge(0.5_rp,0.999_rp,j == 1),4*2**(i-1),.true.)
                print '(1x,a,i3,a,2es12.4)', 'piston, steps', 4*2**(i-1), ', error with the same and with new cells', same, new
                if (abs(new-same) > tolerance) error stop 'piston with new cells'
            end do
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

    ! A step that must be refused, with a reason that has the given word.
    subroutine refused(source, time, velocity, grid, word, points)
        type(ForVtkTemporalSource), intent(inout) :: source
        real(rp), intent(in) :: time, velocity(:,:)
        type(vtkUnstructuredGrid), intent(in) :: grid
        character(*), intent(in) :: word
        real(rp), optional, intent(in) :: points(:,:)
        character(120) :: message
        integer(id) :: steps
        logical :: ok

        steps = source%GetNumberOfTimeSteps()
        if (present(points)) then
            call source%AddTimeStep(time,velocity,points,ok,message)
        else
            call source%AddTimeStep(time,velocity,grid,ok,message)
        end if
        if (ok) error stop 'accepted: '//word
        print *, 'refused: ', trim(message)
        if (index(message,word) == 0 .or. source%GetNumberOfTimeSteps() /= steps) error stop 'reason: '//word
    end subroutine

    subroutine check_refused_grids()
        type(vtkUnstructuredGrid) :: grid, other, flat, none
        type(vtkPoints) :: points
        type(ForVtkTemporalSource) :: source, fixed, two
        type(vtkParticlePathFilter) :: path
        real(rp), allocatable :: xyz(:,:), far(:,:), away(:,:), velocity(:,:)
        character(120) :: message
        logical :: ok
        integer :: k

        call make_mesh(grid,6._rp,12_id,xyz)
        velocity = flow(xyz,0._rp)
        call refused(source,0._rp,velocity,grid,'not created')
        call source%New()
        call refused(source,0._rp,velocity,none,'no points or no cells')
        call none%New()
        call refused(source,0._rp,velocity,none,'no points or no cells')
        call refused(source,0._rp,velocity(:,2:),grid,'one velocity for each mesh point')
        call refused(source,0._rp,velocity(:2,:),grid,'one velocity for each mesh point')
        call refused(source,ieee_value(0._rp,ieee_quiet_nan),velocity,grid,'time')
        call refused(source,0._rp,velocity,grid,'no mesh',xyz)
        do k = 1, 2
            far = xyz
            far(3,5) = merge(ieee_value(0._rp,ieee_quiet_nan),ieee_value(0._rp,ieee_positive_inf),k == 1)
            call copy_grid(other,far)
            call refused(source,0._rp,velocity,other,'finite')
            call other%Delete()
        end do

        ! SetMesh and grids do not go together.
        call fixed%New()
        call fixed%SetMesh(grid)
        call refused(fixed,0._rp,velocity,grid,'first time step decides')
        call fixed%AddTimeStep(0._rp,velocity,ok,message)
        if (.not. ok .or. message /= ' ') error stop 'accepted step'
        call refused(fixed,1._rp,velocity,grid,'first time step decides')
        call fixed%Delete()
        call new_mesh(other,1,'deform',even(1),far)
        call source%AddTimeStep(even(1),flow(far,even(1)),other,ok,message)
        if (.not. ok .or. message /= ' ') error stop 'first grid'
        call other%Delete()
        call source%SetMesh(grid,ok)
        if (ok) error stop 'SetMesh after a grid'

        do k = 2, size(even)
            call refused(source,even(k-1),velocity,grid,'time')
            ! A mesh at another place, for example with other units.
            far = xyz
            far(1,:) = xyz(1,:)+100._rp
            call copy_grid(other,far)
            call refused(source,even(k),velocity,other,'overlap')
            call other%Delete()
            ! Surface cells in place of volume cells
            call flat%New()
            call grid%GetPoints(points)
            call flat%SetPoints(points)
            call points%Delete()
            call add_cell(flat,VTK_QUAD,[0_id,1_id,14_id,13_id])
            call refused(source,even(k),velocity,flat,'dimension')
            call flat%Delete()
            call next_step(source,'new','deform',k,even(k),far)
            ! The number of points is now that of the last mesh.
            if (size(far,2) /= size(xyz,2)) then
                call source%AddTimeStep(even(k)+0.1_rp,velocity,ok,message)
                if (ok .or. index(message,'one velocity') == 0) error stop 'velocity of an earlier mesh'
                call refused(source,even(k)+0.1_rp,velocity,grid,'one velocity',xyz)
            end if
            away = far
            away(2,:) = far(2,:)-50._rp
            call refused(source,even(k)+0.1_rp,flow(far,0._rp),grid,'overlap',away)
        end do
        call path%New()
        call connect(path,source,start)
        call path%UpdateTimeStep(even(size(even)))
        call expect(path,even,start,size(even)*size(start,2),'after refused grids, paths')
        call path%Delete()
        call source%Delete()

        ! With two steps, a step that a filter still needs is not dropped.
        call two%New()
        call two%SetNoPriorTemporalAccessInformationKey()
        call path%New()
        call connect(path,two,start)
        do k = 1, 2
            call next_step(two,'new','deform',k,even(k),far)
        end do
        call new_mesh(other,3,'deform',even(3),far)
        velocity = flow(far,even(3))
        call refused(two,even(3),velocity,other,'update each filter')
        call path%UpdateTimeStep(even(2))
        call two%AddTimeStep(even(3),velocity,other)
        call other%Delete()
        call path%UpdateTimeStep(even(3))
        call expect(path,even(1:3),start,3*size(start,2),'after a refused third grid, paths')
        call path%Delete()
        call two%Delete()
        call none%Delete()
        call grid%Delete()
    end subroutine

    ! Two sources get the same steps. One of them also gets grids that it must refuse,
    ! before and after each update of its filter, with the time of the next good step.
    ! The paths must stay the same to the last bit, and be exact.
    subroutine check_state_after_refusal(mesh, two_steps)
        character(*), intent(in) :: mesh
        logical, intent(in) :: two_steps
        type(ForVtkTemporalSource) :: source, plain
        type(vtkParticlePathFilter) :: path, plain_path
        real(rp), allocatable :: xyz(:,:), plain_xyz(:,:)
        real(rp) :: later
        character(40) :: label
        integer :: k

        call source%New()
        call plain%New()
        if (two_steps) then
            call source%SetNoPriorTemporalAccessInformationKey()
            call plain%SetNoPriorTemporalAccessInformationKey()
        end if
        call path%New()
        call plain_path%New()
        call connect(path,source,start)
        call connect(plain_path,plain,start)
        do k = 1, size(even)
            call next_step(source,mesh,'deform',k,even(k),xyz)
            call next_step(plain,mesh,'deform',k,even(k),plain_xyz)
            later = even(k)+0.5_rp
            call refuse_bad_grids(source,later)
            call path%UpdateTimeStep(even(k))
            call plain_path%UpdateTimeStep(even(k))
            call refuse_bad_grids(source,later)
            call path%UpdateTimeStep(even(k))
            if (source%GetNumberOfTimeSteps() /= plain%GetNumberOfTimeSteps()) error stop 'steps after a refused grid'
            call compare_paths(path,plain_path)
        end do
        label = mesh//merge(', two steps',', all steps',two_steps)
        call expect(path,even,start,size(even)*size(start,2),'state after refused grids, '//trim(label))
        call check_history(path,even,start)
        call path%Delete()
        call plain_path%Delete()
        call source%Delete()
        call plain%Delete()
    end subroutine

    ! No points, no cells, a cell with a point that the grid does not have, and a cell
    ! with 513 points
    subroutine refuse_bad_grids(source, time)
        type(ForVtkTemporalSource), intent(inout) :: source
        real(rp), intent(in) :: time
        type(vtkUnstructuredGrid) :: grid
        type(vtkPoints) :: points
        real(rp), allocatable :: xyz(:,:)
        integer(id) :: i

        call make_mesh(grid,6._rp,12_id,xyz)
        call add_cell(grid,VTK_POLYGON,[(mod(i,size(xyz,2,kind=id)), i = 0_id, 512_id)])
        call refused(source,time,flow(xyz,time),grid,'more than 512')
        call grid%Delete()

        ! The last point is removed after the cells were made.
        call make_mesh(grid,6._rp,12_id,xyz)
        call points%New()
        do i = 1_id, size(xyz,2,kind=id)-1_id
            if (points%InsertNextPoint(xyz(:,i)) /= i-1_id) error stop 'point'
        end do
        call grid%SetPoints(points)
        call refused(source,time,flow(xyz(:,:size(xyz,2)-1),time),grid,'a point that the grid does not have')
        call grid%Delete()

        call grid%New()
        call refused(source,time,xyz(:,:0),grid,'no points or no cells')
        call grid%SetPoints(points)
        call refused(source,time,flow(xyz(:,:size(xyz,2)-1),time),grid,'no points or no cells')
        call grid%Delete()
        call points%Delete()
    end subroutine

    subroutine compare_paths(path, other)
        type(vtkParticlePathFilter), intent(in) :: path, other
        character(17), parameter :: names(5) = [character(17) :: &
            'Velocity','ParticleId','ParticleAge','InjectedPointId','InjectionStepId']
        type(vtkPolyData) :: output(2)
        type(vtkPoints) :: points(2)
        type(vtkPointData) :: fields(2)
        type(vtkDataArray) :: values(2)
        real(rp) :: x(3), y(3)
        integer(id) :: i
        integer(ip) :: c
        integer :: j, k
        logical :: ok(2)

        call path%GetOutput(output(1))
        call other%GetOutput(output(2))
        if (output(1)%GetNumberOfPoints() < 1_id .or. output(1)%GetNumberOfPoints() /= output(2)%GetNumberOfPoints() .or. &
            output(1)%GetNumberOfCells() /= output(2)%GetNumberOfCells()) error stop 'size of the paths after a refused grid'
        do k = 1, 2
            call output(k)%GetPoints(points(k))
            call output(k)%GetPointData(fields(k))
        end do
        do i = 0_id, output(1)%GetNumberOfPoints()-1_id
            call points(1)%GetPoint(i,x,ok(1))
            call points(2)%GetPoint(i,y,ok(2))
            if (.not. all(ok) .or. any(x /= y)) error stop 'paths after a refused grid'
        end do
        do j = 1, size(names)
            do k = 1, 2
                call fields(k)%GetArray(trim(names(j)),values(k))
            end do
            do i = 0_id, output(1)%GetNumberOfPoints()-1_id
                do c = 0_ip, merge(2_ip,0_ip,j == 1)
                    if (values(1)%GetComponent(i,c) /= values(2)%GetComponent(i,c)) error stop 'fields after a refused grid'
                end do
            end do
            call values(1)%Delete()
            call values(2)%Delete()
        end do
        do k = 1, 2
            call points(k)%Delete()
            call fields(k)%Delete()
            call output(k)%Delete()
        end do
    end subroutine

    ! The mesh of make_mesh(..., 12, ...) with other points
    subroutine copy_grid(grid, xyz)
        type(vtkUnstructuredGrid), intent(inout) :: grid
        real(rp), intent(in) :: xyz(:,:)
        type(vtkPoints) :: points
        real(rp), allocatable :: unused(:,:)
        integer(id) :: i
        call make_mesh(grid,6._rp,12_id,unused)
        call points%New()
        do i = 1_id, size(xyz,2,kind=id)
            if (points%InsertNextPoint(xyz(:,i)) /= i-1_id) error stop 'point'
        end do
        call grid%SetPoints(points)
        call points%Delete()
    end subroutine

    ! The new mesh of step 4 does not have the place of one of the two particles.
    ! VTK keeps this particle to the end of the interval, with the velocity of the
    ! old mesh only, and then removes it. The other particle goes on.
    subroutine check_smaller_mesh()
        type(vtkUnstructuredGrid) :: grid
        type(ForVtkTemporalSource) :: source
        type(vtkParticlePathFilter) :: path
        type(vtkParticleTracer) :: tracer
        type(vtkPolyData) :: output
        type(vtkPointData) :: fields
        type(vtkDataArray) :: seed
        real(rp), allocatable :: xyz(:,:), velocity(:,:)
        integer :: k, points_of(2)
        integer(id) :: i

        call source%New()
        do k = 1, 6
            call make_mesh(grid,merge(4._rp,2._rp,k < 4),merge(8_id,7_id,k < 4),xyz,merge('hexa ','tetra',k < 4))
            velocity = 0._rp*xyz
            velocity(2,:) = 0.01_rp
            call source%AddTimeStep(real(k,rp),velocity,grid)
            call grid%Delete()
        end do
        call path%New()
        call connect(path,source,reshape([0.6_rp,0.5_rp,0.5_rp, 3._rp,0.5_rp,0.5_rp],[3,2]))
        call path%UpdateTimeStep(6._rp)
        call path%GetOutput(output)
        call output%GetPointData(fields)
        call fields%GetArray('InjectedPointId',seed)
        points_of = 0
        do i = 0_id, output%GetNumberOfPoints()-1_id
            k = nint(seed%GetComponent(i,0_ip))+1
            points_of(k) = points_of(k)+1
        end do
        print *, 'smaller mesh from step 4: points of the two paths', points_of
        if (any(points_of /= [6,4])) error stop 'smaller mesh'
        call seed%Delete()
        call fields%Delete()
        call output%Delete()
        call path%Delete()
        call tracer%New()
        call connect(tracer,source,reshape([0.6_rp,0.5_rp,0.5_rp, 3._rp,0.5_rp,0.5_rp],[3,2]))
        call tracer%UpdateTimeStep(6._rp)
        call tracer%GetOutput(output)
        if (output%GetNumberOfPoints() /= 1_id) error stop 'particles in the smaller mesh'
        call output%Delete()
        call tracer%Delete()
        call source%Delete()
    end subroutine
end program
