! Streaklines of the flow u = 1, v = cos(2*t), tracked while the solver runs.
! The source keeps two time steps in memory, for any number of steps.
program example_solver_tracking
    use ForVtkTemporalSource_m, only: ForVtkTemporalSource
    use vtk_precision_m, only: ip, rp, id
    use vtkCellType_m, only: VTK_HEXAHEDRON
    use vtkPoints_m, only: vtkPoints
    use vtkPolyData_m, only: vtkPolyData
    use vtkStreaklineFilter_m, only: vtkStreaklineFilter
    use vtkUnstructuredGrid_m, only: vtkUnstructuredGrid
    use vtkXMLPolyDataWriter_m, only: vtkXMLPolyDataWriter
    implicit none
    integer, parameter :: steps = 60
    real(rp), parameter :: last_time = 4._rp
    ! Corners of one cell that holds the whole flow
    real(rp), parameter :: corners(3,8) = reshape([ &
        0._rp,-2._rp,0._rp, 6._rp,-2._rp,0._rp, 6._rp,2._rp,0._rp, 0._rp,2._rp,0._rp, &
        0._rp,-2._rp,1._rp, 6._rp,-2._rp,1._rp, 6._rp,2._rp,1._rp, 0._rp,2._rp,1._rp],[3,8])
    type(vtkPoints) :: points
    type(vtkUnstructuredGrid) :: grid
    type(vtkPolyData) :: seeds, lines
    type(ForVtkTemporalSource) :: source
    type(vtkStreaklineFilter) :: streak
    type(vtkXMLPolyDataWriter) :: writer
    character(4096) :: file_name
    real(rp) :: velocity(3,8), time
    integer(id) :: i
    integer :: k

    if (command_argument_count() /= 1) error stop 'usage: example_solver_tracking output.vtp'
    call get_command_argument(1,file_name)

    call points%New()
    do i = 1_id, 8_id
        if (points%InsertNextPoint(corners(:,i)) < 0_id) error stop 'mesh point'
    end do
    call grid%New()
    call grid%SetPoints(points)
    if (grid%InsertNextCell(VTK_HEXAHEDRON,[(i, i = 0_id, 7_id)]) < 0_id) error stop 'mesh cell'
    call points%New()
    do i = -1_id, 1_id
        if (points%InsertNextPoint([1._rp,0.5_rp*real(i,rp),0.5_rp]) < 0_id) error stop 'seed'
    end do
    call seeds%New()
    call seeds%SetPoints(points)
    call points%Delete()

    ! Connect everything before the time loop.
    call source%New()
    call source%SetMesh(grid)
    call source%SetNoPriorTemporalAccessInformationKey()
    call streak%New()
    call streak%ForVtkSetInputSource(source)
    call streak%SetInputData(1_ip,seeds)
    call grid%Delete()
    call seeds%Delete()

    do k = 0, steps
        ! The solver computes the velocity of this time step here.
        time = last_time*real(k,rp)/real(steps,rp)
        velocity(1,:) = 1._rp
        velocity(2,:) = cos(2._rp*time)
        velocity(3,:) = 0._rp
        ! Each step goes to the source and to the filter.
        call source%AddTimeStep(time,velocity)
        call streak%UpdateTimeStep(time)
    end do

    call streak%GetOutput(lines)
    if (lines%GetNumberOfCells() /= 3_id .or. lines%GetNumberOfPoints() /= int(3*(steps+1),id)) error stop 'streaklines'
    call writer%New()
    call writer%SetFileName(trim(file_name))
    call writer%SetInputData(lines)
    if (writer%Write() /= 1) error stop 'output write failed'
    call writer%Delete()
    call lines%Delete()
    call streak%Delete()
    call source%Delete()
    print *, 'SOLVER_TRACKING_PASS'
end program
