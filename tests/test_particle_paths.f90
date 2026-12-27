! Pathlines, streaklines and particles from velocity fields in memory on a fixed
! mesh, against exact results.
program test_particle_paths
    use, intrinsic :: ieee_arithmetic, only: ieee_value, ieee_quiet_nan, ieee_positive_inf
    use ForVtkTemporalSource_m, only: ForVtkTemporalSource
    use vtk_precision_m, only: ip, rp, id
    use vtkCellType_m, only: VTK_HEXAHEDRON, VTK_VERTEX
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
    real(rp), parameter :: start(3,2) = reshape([0.5_rp,0.5_rp,0.5_rp, 1.25_rp,0.75_rp,0.25_rp],[3,2])
    real(rp), parameter :: even(5) = [0._rp,0.5_rp,1._rp,1.5_rp,2._rp]
    real(rp), parameter :: uneven(6) = [0.5_rp,0.6_rp,1.1_rp,1.15_rp,2._rp,2.5_rp]
    character(32) :: mode

    call get_command_argument(1,mode)
    select case (trim(mode))
    case ('analytic')
        call check_parabola(even)
        call check_parabola(uneven)
        call check_rotation()
        call check_interpolation()
    case ('requests')
        call check_requests()
    case ('ownership')
        call check_ownership()
        call check_shared_source()
    case ('limits')
        call check_refused()
        call check_exit()
        call check_stop()
        call check_many()
    case ('streaklines')
        call check_streaklines()
        call check_streak_exit()
    case ('particles')
        call check_particles()
    case ('solver')
        call check_two_steps()
        call check_solver_loop(even,start)
        call check_solver_loop(uneven,start)
        call check_solver_many()
    case default
        error stop 'mode'
    end select
    print *, 'PARTICLE_PATHS_PASS ', trim(mode)
contains
    ! Hexahedra on [low,high] in x and y and on [0,1] in z.
    subroutine make_mesh(grid, low, high, n, xyz)
        type(vtkUnstructuredGrid), intent(inout) :: grid
        real(rp), intent(in) :: low, high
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
                    xyz(:,p+1_id) = [low+(high-low)*real(i,rp)/real(n,rp), low+(high-low)*real(j,rp)/real(n,rp), real(k,rp)]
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

    subroutine make_seeds(seeds, xyz)
        type(vtkPolyData), intent(inout) :: seeds
        real(rp), intent(in) :: xyz(:,:)
        type(vtkPoints) :: points
        integer :: i
        call points%New()
        do i = 1, size(xyz,2)
            if (points%InsertNextPoint(xyz(:,i)) /= int(i-1,id)) error stop 'seed'
        end do
        call seeds%New()
        call seeds%SetPoints(points)
        call points%Delete()
    end subroutine

    ! u = 1, v = t
    subroutine add_parabola(source, times, n)
        type(ForVtkTemporalSource), intent(inout) :: source
        real(rp), intent(in) :: times(:)
        integer(id), intent(in) :: n
        real(rp), allocatable :: velocity(:,:)
        integer :: k
        allocate(velocity(3,n))
        do k = 1, size(times)
            velocity(1,:) = 1._rp
            velocity(2,:) = times(k)
            velocity(3,:) = 0._rp
            call source%AddTimeStep(times(k),velocity)
        end do
        ! The source must not refer to this array.
        velocity = -1.e30_rp
    end subroutine

    subroutine make_parabola(source, times)
        type(ForVtkTemporalSource), intent(inout) :: source
        real(rp), intent(in) :: times(:)
        type(vtkUnstructuredGrid) :: grid
        real(rp), allocatable :: xyz(:,:)
        call make_mesh(grid,0._rp,6._rp,6_id,xyz)
        call source%New()
        call source%SetMesh(grid)
        call grid%Delete()
        call add_parabola(source,times,size(xyz,2,kind=id))
    end subroutine

    subroutine connect(path, source, xyz)
        class(vtkParticleTracerBase), intent(inout) :: path
        type(ForVtkTemporalSource), intent(in) :: source
        real(rp), intent(in) :: xyz(:,:)
        type(vtkPolyData) :: seeds
        call make_seeds(seeds,xyz)
        call path%ForVtkSetInputSource(source)
        call path%SetInputData(1_ip,seeds)
        call seeds%Delete()
    end subroutine

    subroutine get_line(path, cell, xyz, age)
        class(vtkParticleTracerBase), intent(in) :: path
        integer(id), intent(in) :: cell
        real(rp), allocatable, intent(out) :: xyz(:,:), age(:)
        type(vtkPolyData) :: lines
        type(vtkPoints) :: points
        type(vtkPointData) :: fields
        type(vtkDataArray) :: ages
        integer(id), allocatable :: ids(:)
        integer :: i
        logical :: ok

        call path%GetOutput(lines)
        call lines%GetCellPointIds(cell,ids)
        call lines%GetPoints(points)
        call lines%GetPointData(fields)
        call fields%GetArray('ParticleAge',ages)
        allocate(xyz(3,size(ids)),age(size(ids)))
        do i = 1, size(ids)
            call points%GetPoint(ids(i),xyz(:,i),ok)
            if (.not. ok) error stop 'path point'
            age(i) = ages%GetComponent(ids(i),0_ip)
        end do
        call ages%Delete()
        call fields%Delete()
        call points%Delete()
        call lines%Delete()
    end subroutine

    subroutine expect_parabola(path, times, seeds)
        type(vtkParticlePathFilter), intent(in) :: path
        real(rp), intent(in) :: times(:), seeds(:,:)
        type(vtkPolyData) :: lines
        real(rp), allocatable :: xyz(:,:), age(:)
        real(rp) :: exact(3), error
        integer :: i, k

        call path%GetOutput(lines)
        if (lines%GetNumberOfCells() /= size(seeds,2,kind=id)) error stop 'number of paths'
        if (lines%GetNumberOfPoints() /= size(seeds,2,kind=id)*size(times,kind=id)) error stop 'number of path points'
        call lines%Delete()
        error = 0._rp
        do i = 1, size(seeds,2)
            call get_line(path,int(i-1,id),xyz,age)
            if (size(age) /= size(times)) error stop 'path length'
            do k = 1, size(times)
                exact = seeds(:,i)+[times(k)-times(1),0.5_rp*(times(k)**2-times(1)**2),0._rp]
                error = max(error,norm2(xyz(:,k)-exact)/norm2(exact))
                if (abs(age(k)-(times(k)-times(1))) > tolerance) error stop 'particle age'
            end do
        end do
        print *, 'parabola: largest relative error', error
        if (error > tolerance) error stop 'parabola'
    end subroutine

    subroutine check_parabola(times)
        real(rp), intent(in) :: times(:)
        type(ForVtkTemporalSource) :: source
        type(vtkParticlePathFilter) :: path
        call make_parabola(source,times)
        call path%New()
        call connect(path,source,start)
        call path%UpdateTimeStep(times(size(times)))
        call expect_parabola(path,times,start)
        call path%Delete()
        call source%Delete()
    end subroutine

    ! Largest error at the end of a run with n equal steps. Rotation: steady,
    ! angular velocity 2, to time 3. Otherwise u = cos(t), to time 1.2.
    real(rp) function end_error(rotation, n) result(error)
        logical, intent(in) :: rotation
        integer, intent(in) :: n
        type(ForVtkTemporalSource) :: source
        type(vtkParticlePathFilter) :: path
        type(vtkUnstructuredGrid) :: grid
        real(rp), allocatable :: mesh(:,:), velocity(:,:), xyz(:,:), age(:)
        real(rp) :: t, last, exact(3)
        integer :: k

        last = merge(3._rp,1.2_rp,rotation)
        call make_mesh(grid,-2._rp,2._rp,4_id,mesh)
        call source%New()
        call source%SetMesh(grid)
        call grid%Delete()
        allocate(velocity(3,size(mesh,2)),source=0._rp)
        do k = 0, n
            t = last*real(k,rp)/real(n,rp)
            if (rotation) then
                velocity(1,:) = -2._rp*mesh(2,:)
                velocity(2,:) = 2._rp*mesh(1,:)
            else
                velocity(1,:) = cos(t)
            end if
            call source%AddTimeStep(t,velocity)
        end do
        call path%New()
        call connect(path,source,reshape([1._rp,0._rp,0.5_rp],[3,1]))
        call path%UpdateTimeStep(last)
        call get_line(path,0_id,xyz,age)
        if (size(age) /= n+1) error stop 'length of a converging path'
        exact = [1._rp+sin(last),0._rp,0.5_rp]
        if (rotation) exact = [cos(2._rp*last),sin(2._rp*last),0.5_rp]
        error = norm2(xyz(:,n+1)-exact)
        call path%Delete()
        call source%Delete()
    end function

    ! The steps limit the step size of the fourth order integration.
    subroutine check_rotation()
        real(rp) :: error(3)
        error = [end_error(.true.,6),end_error(.true.,12),end_error(.true.,96)]
        print *, 'rotation: errors for 6, 12 and 96 steps', error
        if (error(1)/error(2) < 12._rp .or. error(1)/error(2) > 20._rp) error stop 'order of the integration'
        if (error(3) > tolerance) error stop 'rotation'
    end subroutine

    ! VTK interpolates linearly between two time steps.
    subroutine check_interpolation()
        real(rp) :: error(3)
        error = [end_error(.false.,4),end_error(.false.,8),end_error(.false.,128)]
        print *, 'interpolation: errors for 4, 8 and 128 steps', error
        if (error(1)/error(2) < 3.8_rp .or. error(1)/error(2) > 4.2_rp) error stop 'order of the interpolation'
        if (error(3) > tolerance) error stop 'interpolation'
    end subroutine

    subroutine check_requests()
        type(ForVtkTemporalSource) :: source
        type(vtkParticlePathFilter) :: path
        type(vtkPolyData) :: lines
        real(rp) :: other(3,1)
        real(rp), allocatable :: velocity(:,:)
        logical :: ok

        call make_parabola(source,uneven)
        call path%New()
        call connect(path,source,start)
        call path%UpdateTimeStep(1.1_rp)
        call expect_parabola(path,uneven(1:3),start)
        ! Later, earlier, the same time again and between two steps
        call path%UpdateTimeStep(2.5_rp)
        call expect_parabola(path,uneven,start)
        call path%UpdateTimeStep(0.6_rp)
        call expect_parabola(path,uneven(1:2),start)
        call path%UpdateTimeStep(2._rp)
        call expect_parabola(path,uneven(1:5),start)
        call path%UpdateTimeStep(2._rp)
        call expect_parabola(path,uneven(1:5),start)
        call path%UpdateTimeStep(2.4_rp)
        call expect_parabola(path,uneven(1:5),start)
        call path%UpdateTimeStep(1.9_rp)
        call expect_parabola(path,uneven(1:4),start)
        ! After the last and before the first step
        call path%UpdateTimeStep(100._rp)
        call expect_parabola(path,uneven,start)
        call path%UpdateTimeStep(-100._rp)
        call expect_parabola(path,uneven(1:1),start)
        call path%GetOutput(lines)
        if (lines%GetCellType(0_id) /= VTK_VERTEX) error stop 'start point'
        call lines%Delete()
        ! Refused requests keep the output.
        call path%UpdateTimeStep(ieee_value(1._rp,ieee_quiet_nan),ok)
        if (ok) error stop 'NaN request'
        call path%UpdateTimeStep(ieee_value(1._rp,ieee_positive_inf),ok)
        if (ok) error stop 'infinite request'
        call expect_parabola(path,uneven(1:1),start)

        ! A step that is added later, then other seeds
        call path%UpdateTimeStep(2.5_rp)
        allocate(velocity(3,98))
        velocity(1,:) = 1._rp
        velocity(2,:) = 3._rp
        velocity(3,:) = 0._rp
        call source%AddTimeStep(3._rp,velocity)
        call path%UpdateTimeStep(3._rp)
        call expect_parabola(path,[uneven,3._rp],start)
        other(:,1) = [2._rp,1._rp,0.5_rp]
        call make_seeds(lines,other)
        call path%SetInputData(1_ip,lines)
        call lines%Delete()
        call path%UpdateTimeStep(3._rp)
        call expect_parabola(path,[uneven,3._rp],other)
        call path%Delete()
        call source%Delete()
    end subroutine

    subroutine check_ownership()
        type(ForVtkTemporalSource) :: source
        type(vtkParticlePathFilter) :: path
        type(vtkUnstructuredGrid) :: grid
        type(vtkPolyData) :: seeds, lines
        type(vtkPoints) :: points
        type(vtkPointData) :: fields
        real(rp), allocatable :: xyz(:,:)
        integer(id) :: i
        logical :: ok

        call make_mesh(grid,0._rp,6._rp,6_id,xyz)
        call source%New()
        call source%SetMesh(grid)
        ! Changes to the mesh of the solver after SetMesh
        call grid%GetPoints(points)
        do i = 0_id, points%GetNumberOfPoints()-1_id
            call points%SetPoint(i,[-9._rp,-9._rp,-9._rp],ok)
            if (.not. ok) error stop 'move a point'
        end do
        call points%Modified()
        call points%Delete()
        call grid%Initialize()
        call grid%Delete()
        call add_parabola(source,even,size(xyz,2,kind=id))

        call make_seeds(seeds,start)
        call path%New()
        call path%SetInputData(1_ip,seeds)
        call path%ForVtkSetInputSource(source)
        call seeds%GetPoints(points)
        call points%SetPoint(0_id,[3._rp,3._rp,0.5_rp],ok)
        if (.not. ok) error stop 'move a point'
        call points%Modified()
        call points%Delete()
        call path%UpdateTimeStep(1._rp)
        call seeds%GetPointData(fields)
        if (fields%GetNumberOfArrays() /= 0) error stop 'the seeds changed'
        call fields%Delete()
        call seeds%Delete()
        ! The filter keeps the source, and the output needs neither of them.
        call source%Delete()
        call path%UpdateTimeStep(2._rp)
        call expect_parabola(path,even,start)
        call path%GetOutput(lines)
        call path%Delete()
        if (lines%GetNumberOfPoints() /= 10_id) error stop 'output after the filter'
        call lines%Delete()

        ! The source can also be deleted last.
        call make_parabola(source,even)
        call path%New()
        call connect(path,source,start)
        call path%UpdateTimeStep(2._rp)
        call path%Delete()
        if (source%GetNumberOfTimeSteps() /= 5_id) error stop 'source after the filter'
        call path%New()
        call connect(path,source,start)
        call path%UpdateTimeStep(2._rp)
        call expect_parabola(path,even,start)
        call source%Delete()
        call path%Delete()
    end subroutine

    ! Two filters at different times: a request of one must not change the
    ! previous time step that the other one holds.
    subroutine check_shared_source()
        type(ForVtkTemporalSource) :: source
        type(vtkParticlePathFilter) :: first, second
        call make_parabola(source,uneven)
        call first%New()
        call connect(first,source,start)
        call second%New()
        call connect(second,source,start(:,2:2))
        call first%UpdateTimeStep(1.1_rp)
        call second%UpdateTimeStep(2.5_rp)
        call first%UpdateTimeStep(2._rp)
        call second%UpdateTimeStep(0.5_rp)
        call first%UpdateTimeStep(2.5_rp)
        call second%UpdateTimeStep(1.15_rp)
        call expect_parabola(first,uneven,start)
        call expect_parabola(second,uneven(1:4),start(:,2:2))
        call first%Delete()
        call second%Delete()
        call source%Delete()
    end subroutine

    subroutine check_refused()
        type(ForVtkTemporalSource) :: source, other, unused
        type(vtkParticlePathFilter) :: path
        type(vtkUnstructuredGrid) :: grid
        type(vtkPolyData) :: seeds
        real(rp), allocatable :: xyz(:,:), velocity(:,:)
        logical :: ok

        call unused%AddTimeStep(0._rp,reshape([1._rp,0._rp,0._rp],[3,1]),ok)
        if (ok .or. unused%GetNumberOfTimeSteps() /= 0_id) error stop 'source without New'
        call source%New()
        call grid%New()
        call source%SetMesh(grid,ok)
        if (ok) error stop 'empty mesh'
        call grid%Delete()
        call make_mesh(grid,0._rp,6._rp,6_id,xyz)
        allocate(velocity(3,size(xyz,2)))
        velocity(1,:) = 1._rp
        velocity(2,:) = 0._rp
        velocity(3,:) = 0._rp
        call source%AddTimeStep(0._rp,velocity,ok)
        if (ok) error stop 'time step without a mesh'
        call source%SetMesh(grid,ok)
        if (.not. ok) error stop 'mesh'
        call source%SetMesh(grid,ok)
        if (ok) error stop 'second mesh'

        call make_seeds(seeds,start)
        call path%New()
        call path%UpdateTimeStep(0._rp,ok)
        if (ok) error stop 'update without input'
        call path%SetInputData(0_ip,seeds,ok)
        if (ok) error stop 'seeds on port 0'
        call path%SetInputData(1_ip,seeds)
        call path%ForVtkSetInputSource(source)
        call path%UpdateTimeStep(0._rp,ok)
        if (ok) error stop 'update without time steps'

        call source%AddTimeStep(1._rp,velocity)
        ! One step gives the start points.
        call path%UpdateTimeStep(1._rp)
        call expect_parabola(path,[1._rp],start)
        call source%AddTimeStep(1._rp,velocity,ok)
        if (ok) error stop 'repeated time'
        call source%AddTimeStep(0.5_rp,velocity,ok)
        if (ok) error stop 'earlier time'
        call source%AddTimeStep(ieee_value(1._rp,ieee_quiet_nan),velocity,ok)
        if (ok) error stop 'NaN time'
        call source%AddTimeStep(ieee_value(1._rp,ieee_positive_inf),velocity,ok)
        if (ok) error stop 'infinite time'
        call source%AddTimeStep(2._rp,velocity(:,2:),ok)
        if (ok) error stop 'missing point'
        call source%AddTimeStep(2._rp,velocity(1:2,:),ok)
        if (ok) error stop 'two components'
        if (source%GetNumberOfTimeSteps() /= 1_id) error stop 'refused steps were added'

        call other%New()
        call path%ForVtkSetInputSource(other,ok)
        if (ok) error stop 'second source'
        call path%ForVtkSetInputSource(source,ok)
        if (.not. ok) error stop 'same source'
        call other%Delete()
        call path%Delete()
        call seeds%Delete()
        call grid%Delete()
        call source%Delete()
    end subroutine

    ! The first particle leaves in the first interval, the third one later. The
    ! last seed is outside. The cells must still have the right points.
    subroutine check_exit()
        type(ForVtkTemporalSource) :: source
        type(vtkParticlePathFilter) :: path
        type(vtkPolyData) :: lines
        real(rp), allocatable :: xyz(:,:), age(:)
        real(rp), parameter :: seeds(3,4) = reshape([5.9_rp,1._rp,0.5_rp, 0.5_rp,0.5_rp,0.5_rp, &
            4.75_rp,2._rp,0.5_rp, 9._rp,9._rp,9._rp],[3,4])

        call make_parabola(source,even)
        call path%New()
        call connect(path,source,seeds)
        call path%UpdateTimeStep(2._rp)
        call path%GetOutput(lines)
        if (lines%GetNumberOfCells() /= 3_id .or. lines%GetNumberOfPoints() /= 9_id) error stop 'cells after an exit'
        if (lines%GetCellType(0_id) /= VTK_VERTEX) error stop 'vertex after an exit'
        call lines%Delete()
        call get_line(path,0_id,xyz,age)
        if (size(age) /= 1 .or. any(abs(xyz(:,1)-seeds(:,1)) > tolerance)) error stop 'path with one point'
        call get_line(path,1_id,xyz,age)
        if (size(age) /= 5) error stop 'full path'
        if (any(abs(xyz(:,1)-seeds(:,2)) > tolerance)) error stop 'start of the full path'
        if (any(abs(xyz(:,5)-[2.5_rp,2.5_rp,0.5_rp]) > tolerance)) error stop 'end of the full path'
        call get_line(path,2_id,xyz,age)
        if (size(age) /= 3) error stop 'path that ends early'
        if (any(abs(xyz(:,3)-[5.75_rp,2.5_rp,0.5_rp]) > tolerance)) error stop 'last point inside'
        call path%Delete()
        call source%Delete()
    end subroutine

    ! Two equal seeds give one path. It ends before the step without flow.
    subroutine check_stop()
        type(ForVtkTemporalSource) :: source
        type(vtkParticlePathFilter) :: path
        type(vtkUnstructuredGrid) :: grid
        type(vtkPolyData) :: lines
        real(rp), allocatable :: mesh(:,:), velocity(:,:), xyz(:,:), age(:)
        integer :: k

        call make_mesh(grid,0._rp,6._rp,6_id,mesh)
        call source%New()
        call source%SetMesh(grid)
        call grid%Delete()
        allocate(velocity(3,size(mesh,2)),source=0._rp)
        do k = 0, 3
            velocity(1,:) = merge(1._rp,0._rp,k < 2)
            call source%AddTimeStep(real(k,rp),velocity)
        end do
        call path%New()
        call connect(path,source,start(:,[1,1]))
        call path%UpdateTimeStep(3._rp)
        call path%GetOutput(lines)
        if (lines%GetNumberOfCells() /= 1_id) error stop 'equal seeds'
        call lines%Delete()
        call get_line(path,0_id,xyz,age)
        if (size(age) /= 2) error stop 'path without flow'
        if (any(abs(xyz(:,2)-[1.5_rp,0.5_rp,0.5_rp]) > tolerance)) error stop 'end without flow'
        call path%Delete()
        call source%Delete()
    end subroutine

    subroutine many_seeds(seeds)
        real(rp), intent(out) :: seeds(3,400)
        integer :: i
        do i = 1, 400
            seeds(:,i) = [0.1_rp+0.15_rp*real(mod(i-1,20),rp),0.1_rp+0.15_rp*real((i-1)/20,rp),0.5_rp]
        end do
    end subroutine

    ! VTK can use threads from 100 particles. Some tests run with a threaded backend.
    subroutine check_many()
        type(ForVtkTemporalSource) :: source
        type(vtkParticlePathFilter) :: path
        real(rp) :: seeds(3,400)
        call many_seeds(seeds)
        call make_parabola(source,even)
        call path%New()
        call connect(path,source,seeds)
        call path%UpdateTimeStep(2._rp)
        call expect_parabola(path,even,seeds)
        call path%Delete()
        call source%Delete()
    end subroutine

    ! The particle that starts at time s is at T-s, (T^2-s^2)/2 from its seed.
    subroutine expect_streaks(streak, times, seeds)
        type(vtkStreaklineFilter), intent(in) :: streak
        real(rp), intent(in) :: times(:), seeds(:,:)
        type(vtkPolyData) :: lines
        real(rp), allocatable :: xyz(:,:), age(:)
        real(rp) :: exact(3), error, last
        integer :: i, k

        call streak%GetOutput(lines)
        if (lines%GetNumberOfCells() /= size(seeds,2,kind=id)) error stop 'number of streaklines'
        if (lines%GetNumberOfPoints() /= size(seeds,2,kind=id)*size(times,kind=id)) error stop 'number of streak points'
        call lines%Delete()
        last = times(size(times))
        error = 0._rp
        do i = 1, size(seeds,2)
            call get_line(streak,int(i-1,id),xyz,age)
            if (size(age) /= size(times)) error stop 'streakline length'
            do k = 1, size(times)
                exact = seeds(:,i)+[last-times(k),0.5_rp*(last**2-times(k)**2),0._rp]
                error = max(error,norm2(xyz(:,k)-exact)/norm2(exact))
                if (abs(age(k)-(last-times(k))) > tolerance) error stop 'age in a streakline'
            end do
        end do
        print *, 'streaklines: largest relative error', error
        if (error > tolerance) error stop 'streaklines'
    end subroutine

    subroutine check_streaklines()
        ! The distance of these steps is larger than 1.
        real(rp), parameter :: wide(3) = [0._rp,1.5_rp,3._rp]
        type(ForVtkTemporalSource) :: source
        type(vtkStreaklineFilter) :: streak
        type(vtkPolyData) :: lines
        real(rp) :: seeds(3,400)

        call make_parabola(source,wide)
        call streak%New()
        call connect(streak,source,start)
        call streak%UpdateTimeStep(3._rp)
        call expect_streaks(streak,wide,start)
        call source%Delete()
        call streak%Delete()

        call make_parabola(source,uneven)
        call streak%New()
        call connect(streak,source,start)
        call streak%UpdateTimeStep(1.1_rp)
        call expect_streaks(streak,uneven(1:3),start)
        call streak%UpdateTimeStep(100._rp)
        call expect_streaks(streak,uneven,start)
        ! An earlier time, also before the first step
        call streak%UpdateTimeStep(1.9_rp)
        call expect_streaks(streak,uneven(1:4),start)
        call streak%UpdateTimeStep(-1._rp)
        call expect_streaks(streak,uneven(1:1),start)
        call streak%GetOutput(lines)
        if (lines%GetCellType(0_id) /= VTK_VERTEX) error stop 'first streak point'
        call lines%Delete()
        ! The filter keeps the source.
        call source%Delete()
        call streak%UpdateTimeStep(2.5_rp)
        call expect_streaks(streak,uneven,start)
        call streak%Delete()

        call many_seeds(seeds)
        call make_parabola(source,even)
        call streak%New()
        call connect(streak,source,seeds)
        call streak%UpdateTimeStep(2._rp)
        call expect_streaks(streak,even,seeds)
        call streak%Delete()
        call source%Delete()
    end subroutine

    ! Particles of the first seed leave before the next step. The third seed
    ! keeps two particles.
    subroutine check_streak_exit()
        type(ForVtkTemporalSource) :: source
        type(vtkStreaklineFilter) :: streak
        type(vtkPolyData) :: lines
        real(rp), allocatable :: xyz(:,:), age(:)
        real(rp), parameter :: seeds(3,4) = reshape([5.9_rp,1._rp,0.5_rp, 0.5_rp,0.5_rp,0.5_rp, &
            5.25_rp,2._rp,0.5_rp, 9._rp,9._rp,9._rp],[3,4])

        call make_parabola(source,even)
        call streak%New()
        call connect(streak,source,seeds)
        call streak%UpdateTimeStep(2._rp)
        call streak%GetOutput(lines)
        if (lines%GetNumberOfCells() /= 3_id .or. lines%GetNumberOfPoints() /= 8_id) error stop 'streaklines after an exit'
        if (lines%GetCellType(0_id) /= VTK_VERTEX) error stop 'streak vertex'
        call lines%Delete()
        call get_line(streak,0_id,xyz,age)
        if (size(age) /= 1 .or. any(abs(xyz(:,1)-seeds(:,1)) > tolerance)) error stop 'particle at the seed'
        call get_line(streak,1_id,xyz,age)
        if (size(age) /= 5) error stop 'full streakline'
        if (any(abs(xyz(:,1)-[2.5_rp,2.5_rp,0.5_rp]) > tolerance)) error stop 'oldest particle'
        if (any(abs(xyz(:,5)-seeds(:,2)) > tolerance)) error stop 'newest particle'
        call get_line(streak,2_id,xyz,age)
        if (size(age) /= 2) error stop 'shorter streakline'
        if (any(abs(xyz(:,1)-[5.75_rp,2.875_rp,0.5_rp]) > tolerance)) error stop 'last particle inside'
        call streak%Delete()
        call source%Delete()
    end subroutine

    ! All particles at time times(size(times)), released in the steps 0, every, ...
    subroutine expect_particles(tracer, times, seeds, every)
        type(vtkParticleTracer), intent(in) :: tracer
        real(rp), intent(in) :: times(:), seeds(:,:)
        integer, intent(in) :: every
        type(vtkPolyData) :: output
        type(vtkPoints) :: points
        type(vtkPointData) :: fields
        type(vtkDataArray) :: seed, step, age
        logical, allocatable :: found(:,:)
        real(rp) :: xyz(3), exact(3), last
        integer :: i, k, releases
        integer(id) :: p
        logical :: ok

        releases = 1
        if (every > 0) releases = (size(times)-1)/every+1
        last = times(size(times))
        call tracer%GetOutput(output)
        if (output%GetNumberOfPoints() /= size(seeds,2,kind=id)*int(releases,id)) error stop 'number of particles'
        if (output%GetNumberOfCells() /= 0_id) error stop 'cells of the particles'
        call output%GetPoints(points)
        call output%GetPointData(fields)
        call fields%GetArray('InjectedPointId',seed)
        call fields%GetArray('InjectionStepId',step)
        call fields%GetArray('ParticleAge',age)
        allocate(found(size(seeds,2),size(times)),source=.false.)
        do p = 0_id, output%GetNumberOfPoints()-1_id
            i = nint(seed%GetComponent(p,0_ip))+1
            k = nint(step%GetComponent(p,0_ip))+1
            if (found(i,k)) error stop 'repeated particle'
            found(i,k) = .true.
            if (k > 1 .and. mod(k-1,max(every,1)) /= 0) error stop 'release step'
            call points%GetPoint(p,xyz,ok)
            exact = seeds(:,i)+[last-times(k),0.5_rp*(last**2-times(k)**2),0._rp]
            if (.not. ok .or. norm2(xyz-exact) > tolerance*norm2(exact)) error stop 'particle position'
            if (abs(age%GetComponent(p,0_ip)-(last-times(k))) > tolerance) error stop 'age of a particle'
        end do
        call age%Delete()
        call step%Delete()
        call seed%Delete()
        call fields%Delete()
        call points%Delete()
        call output%Delete()
    end subroutine

    subroutine check_particles()
        type(ForVtkTemporalSource) :: source
        type(vtkParticleTracer) :: tracer
        real(rp) :: seeds(3,400)

        call make_parabola(source,uneven)
        call tracer%New()
        if (tracer%GetForceReinjectionEveryNSteps() /= 0_ip) error stop 'default release'
        call connect(tracer,source,start)
        call tracer%UpdateTimeStep(2.5_rp)
        call expect_particles(tracer,uneven,start,0)
        call tracer%UpdateTimeStep(0.7_rp)
        call expect_particles(tracer,uneven(1:2),start,0)
        call tracer%SetForceReinjectionEveryNSteps(2_ip)
        if (tracer%GetForceReinjectionEveryNSteps() /= 2_ip) error stop 'release'
        call tracer%UpdateTimeStep(2.5_rp)
        call expect_particles(tracer,uneven,start,2)
        call tracer%SetForceReinjectionEveryNSteps(0_ip)
        call tracer%UpdateTimeStep(2.5_rp)
        call expect_particles(tracer,uneven,start,0)
        call source%Delete()
        call tracer%UpdateTimeStep(2._rp)
        call expect_particles(tracer,uneven(1:5),start,0)
        call tracer%Delete()

        call many_seeds(seeds)
        call make_parabola(source,even)
        call tracer%New()
        call connect(tracer,source,seeds)
        call tracer%SetForceReinjectionEveryNSteps(1_ip)
        call tracer%UpdateTimeStep(2._rp)
        call expect_particles(tracer,even,seeds,1)
        call tracer%Delete()
        call source%Delete()
    end subroutine

    ! The source keeps two steps, and all filters follow the solver.
    subroutine check_solver_loop(times, seeds)
        real(rp), intent(in) :: times(:), seeds(:,:)
        type(ForVtkTemporalSource) :: source
        type(vtkParticlePathFilter) :: path
        type(vtkStreaklineFilter) :: streak
        type(vtkParticleTracer) :: tracer
        integer :: k

        call make_parabola(source,times(1:0))
        call source%SetNoPriorTemporalAccessInformationKey()
        call path%New()
        call connect(path,source,seeds)
        call streak%New()
        call connect(streak,source,seeds)
        call tracer%New()
        call connect(tracer,source,seeds)
        call tracer%SetForceReinjectionEveryNSteps(2_ip)
        do k = 1, size(times)
            call add_parabola(source,times(k:k),98_id)
            if (source%GetNumberOfTimeSteps() /= int(k,id)) error stop 'number of added steps'
            call path%UpdateTimeStep(times(k))
            call streak%UpdateTimeStep(times(k))
            call tracer%UpdateTimeStep(times(k))
            call expect_parabola(path,times(1:k),seeds)
            call expect_streaks(streak,times(1:k),seeds)
            call expect_particles(tracer,times(1:k),seeds,2)
        end do
        call source%Delete()
        call path%Delete()
        call streak%Delete()
        call tracer%Delete()
    end subroutine

    subroutine check_solver_many()
        real(rp) :: seeds(3,400)
        call many_seeds(seeds)
        call check_solver_loop(even,seeds)
    end subroutine

    subroutine check_two_steps()
        type(ForVtkTemporalSource) :: source
        type(vtkParticlePathFilter) :: path, late
        type(vtkStreaklineFilter) :: streak
        type(vtkPolyData) :: seeds
        real(rp) :: velocity(3,98)
        logical :: ok

        call source%SetNoPriorTemporalAccessInformationKey(ok)
        if (ok) error stop 'two steps without New'
        velocity = 1._rp
        call make_parabola(source,uneven(1:0))
        call source%SetNoPriorTemporalAccessInformationKey()
        call source%SetNoPriorTemporalAccessInformationKey(ok)
        if (.not. ok) error stop 'two steps again before the first step'
        call path%New()
        call connect(path,source,start)
        call path%UpdateTimeStep(0.5_rp,ok)
        if (ok) error stop 'update before the first step'
        call add_parabola(source,uneven(1:2),98_id)
        call source%SetNoPriorTemporalAccessInformationKey(ok)
        if (ok) error stop 'two steps after the first step'

        ! The path needs the first step, which a third one would replace.
        call source%AddTimeStep(uneven(3),velocity,ok)
        if (ok .or. source%GetNumberOfTimeSteps() /= 2_id) error stop 'lost step'
        ! Before the first step, again, and two steps in one call
        call path%UpdateTimeStep(-1._rp)
        call path%UpdateTimeStep(0.55_rp)
        call expect_parabola(path,uneven(1:1),start)
        call add_parabola(source,uneven(3:3),98_id)
        call path%UpdateTimeStep(100._rp)
        call expect_parabola(path,uneven(1:3),start)
        ! The same step again, also between two steps
        call path%UpdateTimeStep(uneven(3))
        call path%UpdateTimeStep(1.12_rp)
        call expect_parabola(path,uneven(1:3),start)

        ! Refused calls change nothing.
        call path%UpdateTimeStep(uneven(2),ok)
        if (ok) error stop 'earlier time with two steps'
        call make_seeds(seeds,start)
        call path%SetInputData(1_ip,seeds,ok)
        if (ok) error stop 'other seeds with two steps'
        call late%New()
        call late%SetInputData(1_ip,seeds)
        call late%ForVtkSetInputSource(source,ok)
        if (ok) error stop 'filter after the first step was dropped'
        call late%UpdateTimeStep(uneven(3),ok)
        if (ok) error stop 'update without a source'
        call late%Delete()
        call seeds%Delete()
        call add_parabola(source,uneven(4:4),98_id)
        call path%UpdateTimeStep(uneven(4))
        call expect_parabola(path,uneven(1:4),start)
        call path%Delete()
        ! No filter is left that needs a step.
        call add_parabola(source,uneven(5:6),98_id)
        if (source%GetNumberOfTimeSteps() /= 6_id) error stop 'steps after the filter'
        call source%Delete()

        ! A deleted filter does not stop the solver, a filter that waits does.
        call make_parabola(source,uneven(1:0))
        call source%SetNoPriorTemporalAccessInformationKey()
        call path%New()
        call connect(path,source,start)
        call streak%New()
        call connect(streak,source,start)
        call add_parabola(source,uneven(1:2),98_id)
        call streak%UpdateTimeStep(uneven(2))
        call source%AddTimeStep(uneven(3),velocity,ok)
        if (ok) error stop 'step of the second filter'
        call path%Delete()
        call add_parabola(source,uneven(3:3),98_id)
        call source%Delete()
        call streak%UpdateTimeStep(uneven(3))
        call expect_streaks(streak,uneven(1:3),start)
        call streak%Delete()
    end subroutine
end program
