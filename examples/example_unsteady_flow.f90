! Pathlines, streaklines and particles of the flow u = 1, v = cos(2*t).
! The time steps are in memory. No VTU or PVD file is written or read.
program example_unsteady_flow
    use ForVtkTemporalSource_m, only: ForVtkTemporalSource
    use vtk_precision_m, only: ip, rp, id
    use vtkCellType_m, only: VTK_HEXAHEDRON
    use vtkParticlePathFilter_m, only: vtkParticlePathFilter
    use vtkParticleTracerBase_m, only: vtkParticleTracerBase
    use vtkParticleTracer_m, only: vtkParticleTracer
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
    type(vtkPolyData) :: seeds
    type(ForVtkTemporalSource) :: source
    type(vtkParticlePathFilter) :: path
    type(vtkStreaklineFilter) :: streak
    type(vtkParticleTracer) :: tracer
    character(4096) :: prefix
    real(rp) :: velocity(3,8), time
    integer(id) :: i
    integer :: k

    if (command_argument_count() /= 1) error stop 'usage: example_unsteady_flow output_prefix'
    call get_command_argument(1,prefix)

    call points%New()
    do i = 1_id, 8_id
        if (points%InsertNextPoint(corners(:,i)) < 0_id) error stop 'mesh point'
    end do
    call grid%New()
    call grid%SetPoints(points)
    if (grid%InsertNextCell(VTK_HEXAHEDRON,[(i, i = 0_id, 7_id)]) < 0_id) error stop 'mesh cell'
    call source%New()
    call source%SetMesh(grid)
    call grid%Delete()

    ! A solver would add its velocity here after each time step.
    do k = 0, steps
        time = last_time*real(k,rp)/real(steps,rp)
        velocity(1,:) = 1._rp
        velocity(2,:) = cos(2._rp*time)
        velocity(3,:) = 0._rp
        call source%AddTimeStep(time,velocity)
    end do

    call points%New()
    do i = -1_id, 1_id
        if (points%InsertNextPoint([1._rp,0.5_rp*real(i,rp),0.5_rp]) < 0_id) error stop 'seed'
    end do
    call seeds%New()
    call seeds%SetPoints(points)
    call points%Delete()

    call path%New()
    call run(path,'_pathlines.vtp',.false.)
    call path%Delete()
    call streak%New()
    call run(streak,'_streaklines.vtp',.false.)
    call streak%Delete()
    call tracer%New()
    call tracer%SetForceReinjectionEveryNSteps(6_ip)
    call run(tracer,'_particles.vtp',.true.)
    call tracer%Delete()
    call seeds%Delete()
    call source%Delete()
    print *, 'UNSTEADY_FLOW_PASS'
contains
    subroutine run(filter, suffix, add_vertices)
        class(vtkParticleTracerBase), intent(inout) :: filter
        character(*), intent(in) :: suffix
        logical, intent(in) :: add_vertices
        type(vtkPolyData) :: output
        type(vtkXMLPolyDataWriter) :: writer
        integer(id) :: p

        call filter%ForVtkSetInputSource(source)
        call filter%SetInputData(1_ip,seeds)
        call filter%UpdateTimeStep(last_time)
        call filter%GetOutput(output)
        ! vtkParticleTracer gives points without cells.
        if (add_vertices) then
            do p = 0_id, output%GetNumberOfPoints()-1_id
                if (output%ForVtkInsertNextVertex(p) /= p) error stop 'vertex'
            end do
        end if
        print *, suffix, ' points=', output%GetNumberOfPoints(), ' cells=', output%GetNumberOfCells()
        call writer%New()
        call writer%SetFileName(trim(prefix)//suffix)
        call writer%SetInputData(output)
        if (writer%Write() /= 1) error stop 'output write failed'
        call writer%Delete()
        call output%Delete()
    end subroutine
end program
