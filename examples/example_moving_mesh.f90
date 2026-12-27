! Particles in a cylinder with a moving piston. The solver works on a moving mesh
! (ALE), so the points of the mesh have other positions in each time step.
program example_moving_mesh
    use ForVtkTemporalSource_m, only: ForVtkTemporalSource
    use vtk_precision_m, only: ip, rp, id
    use vtkCellType_m, only: VTK_HEXAHEDRON
    use vtkParticlePathFilter_m, only: vtkParticlePathFilter
    use vtkPoints_m, only: vtkPoints
    use vtkPolyData_m, only: vtkPolyData
    use vtkUnstructuredGrid_m, only: vtkUnstructuredGrid
    use vtkXMLPolyDataWriter_m, only: vtkXMLPolyDataWriter
    implicit none
    integer, parameter :: cells = 20, steps = 80
    integer(id), parameter :: layer = 2_id*(cells+1)
    real(rp), parameter :: pi = acos(-1._rp), last_time = 2._rp
    type(vtkPoints) :: points
    type(vtkUnstructuredGrid) :: grid
    type(vtkPolyData) :: seeds, lines
    type(ForVtkTemporalSource) :: source
    type(vtkParticlePathFilter) :: path
    type(vtkXMLPolyDataWriter) :: writer
    character(4096) :: file_name
    real(rp), dimension(3,2*layer) :: start, position, velocity, mesh_velocity, relative_velocity
    real(rp) :: time, length, speed
    integer(id) :: i, j, k, p
    integer :: step

    if (command_argument_count() /= 1) error stop 'usage: example_moving_mesh output.vtp'
    call get_command_argument(1,file_name)

    ! A row of cells along the cylinder, for its length 1
    call points%New()
    p = 0_id
    do k = 0_id, 1_id
        do j = 0_id, 1_id
            do i = 0_id, int(cells,id)
                p = p+1_id
                start(:,p) = [real(i,rp)/real(cells,rp), 0.3_rp*real(j,rp), 0.3_rp*real(k,rp)]
                if (points%InsertNextPoint(start(:,p)) < 0_id) error stop 'mesh point'
            end do
        end do
    end do
    call grid%New()
    call grid%SetPoints(points)
    j = int(cells+1,id)
    do i = 0_id, int(cells-1,id)
        if (grid%InsertNextCell(VTK_HEXAHEDRON,[i,i+1_id,i+j+1_id,i+j, &
            i+layer,i+1_id+layer,i+j+1_id+layer,i+j+layer]) < 0_id) error stop 'mesh cell'
    end do
    call points%New()
    do i = 1_id, 5_id
        if (points%InsertNextPoint([0.18_rp*real(i,rp),0.05_rp*real(i,rp),0.15_rp]) < 0_id) error stop 'seed'
    end do
    call seeds%New()
    call seeds%SetPoints(points)
    call points%Delete()

    ! SetMesh gives the cells. They are the same in all time steps.
    call source%New()
    call source%SetMesh(grid)
    call source%SetNoPriorTemporalAccessInformationKey()
    call path%New()
    call path%ForVtkSetInputSource(source)
    call path%SetInputData(1_ip,seeds)
    call grid%Delete()
    call seeds%Delete()

    do step = 0, steps
        ! The piston moves with the given speed. The mesh is finer near it, and
        ! its points do not follow the gas.
        time = last_time*real(step,rp)/real(steps,rp)
        length = 1._rp-0.3_rp*sin(pi*time)
        speed = -0.3_rp*pi*cos(pi*time)
        position = start
        position(1,:) = start(1,:)*(1.4_rp-0.4_rp*start(1,:))*length
        mesh_velocity = 0._rp
        mesh_velocity(1,:) = start(1,:)*(1.4_rp-0.4_rp*start(1,:))*speed
        ! An ALE solver often has the velocity relative to the mesh:
        ! relative_velocity = velocity of the gas - mesh_velocity
        relative_velocity = 0._rp
        relative_velocity(1,:) = position(1,:)*speed/length-mesh_velocity(1,:)
        relative_velocity(2,:) = 0.02_rp
        ! Particles need the velocity of the gas in space, so add the velocity of
        ! the mesh again.
        velocity = relative_velocity+mesh_velocity
        call source%AddTimeStep(time,velocity,position)
        call path%UpdateTimeStep(time)
    end do

    call path%GetOutput(lines)
    if (lines%GetNumberOfCells() /= 5_id .or. lines%GetNumberOfPoints() /= int(5*(steps+1),id)) error stop 'paths'
    call writer%New()
    call writer%SetFileName(trim(file_name))
    call writer%SetInputData(lines)
    if (writer%Write() /= 1) error stop 'output write failed'
    call writer%Delete()
    call lines%Delete()
    call path%Delete()
    call source%Delete()
    print *, 'MOVING_MESH_EXAMPLE_PASS'
end program
