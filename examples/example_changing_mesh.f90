! Particles in a cylinder with a moving piston. The mesh moves with the piston
! (ALE). The solver makes a new mesh when the cells become too long or too short.
program example_changing_mesh
    use ForVtkTemporalSource_m, only: ForVtkTemporalSource
    use vtk_precision_m, only: ip, rp, id
    use vtkCellType_m, only: VTK_HEXAHEDRON, VTK_WEDGE
    use vtkParticlePathFilter_m, only: vtkParticlePathFilter
    use vtkPoints_m, only: vtkPoints
    use vtkPolyData_m, only: vtkPolyData
    use vtkUnstructuredGrid_m, only: vtkUnstructuredGrid
    use vtkXMLPolyDataWriter_m, only: vtkXMLPolyDataWriter
    implicit none
    integer, parameter :: steps = 160
    real(rp), parameter :: pi = acos(-1._rp), last_time = 2._rp, cell_length = 0.05_rp
    type(vtkPoints) :: points
    type(vtkUnstructuredGrid) :: grid
    type(vtkPolyData) :: seeds, lines
    type(ForVtkTemporalSource) :: source
    type(vtkParticlePathFilter) :: path
    type(vtkXMLPolyDataWriter) :: writer
    character(4096) :: file_name
    character(120) :: message
    real(rp), allocatable :: position(:,:), velocity(:,:), mesh_velocity(:,:), relative_velocity(:,:)
    real(rp) :: time, length, speed, mesh_length
    integer(id) :: i
    integer :: step, cells, meshes
    logical :: ok

    if (command_argument_count() /= 1) error stop 'usage: example_changing_mesh output.vtp'
    call get_command_argument(1,file_name)
    call points%New()
    do i = 1_id, 5_id
        if (points%InsertNextPoint([0.18_rp*real(i,rp),0.05_rp*real(i,rp),0.15_rp]) < 0_id) error stop 'seed'
    end do
    call seeds%New()
    call seeds%SetPoints(points)
    call points%Delete()

    ! No SetMesh: the time steps bring the mesh.
    call source%New()
    call source%SetNoPriorTemporalAccessInformationKey()
    call path%New()
    call path%ForVtkSetInputSource(source)
    call path%SetInputData(1_ip,seeds)
    call seeds%Delete()

    meshes = 0
    cells = 0
    mesh_length = 0._rp
    do step = 0, steps
        time = last_time*real(step,rp)/real(steps,rp)
        length = 1._rp-0.5_rp*sin(pi*time)
        speed = -0.5_rp*pi*cos(pi*time)
        if (cells == 0 .or. abs(length-real(cells,rp)*cell_length) > 0.2_rp*length) then
            ! A new mesh: other points and other cells.
            cells = nint(length/cell_length)
            call new_mesh(length)
            velocity = position
            velocity(1,:) = position(1,:)*speed/length
            velocity(2,:) = 0.01_rp
            velocity(3,:) = 0._rp
            call source%AddTimeStep(time,velocity,grid,ok,message)
            call grid%Delete()
            meshes = meshes+1
        else
            ! The cells of the last mesh with new positions. Here the points of the
            ! mesh follow the piston, so the relative velocity is small.
            position(1,:) = position(1,:)*length/mesh_length
            mesh_velocity = 0._rp*position
            mesh_velocity(1,:) = position(1,:)*speed/length
            relative_velocity = 0._rp*position
            relative_velocity(2,:) = 0.01_rp
            ! Particles need the velocity of the gas in space.
            velocity = relative_velocity+mesh_velocity
            call source%AddTimeStep(time,velocity,position,ok,message)
        end if
        if (.not. ok) then
            print *, 'step ', step, ' refused: ', trim(message)
            error stop 1
        end if
        mesh_length = length
        call path%UpdateTimeStep(time)
    end do

    call path%GetOutput(lines)
    print *, 'meshes', meshes, ', paths', lines%GetNumberOfCells(), ', points', lines%GetNumberOfPoints()
    if (meshes < 3 .or. lines%GetNumberOfCells() /= 5_id .or. lines%GetNumberOfPoints() /= int(5*(steps+1),id)) &
        error stop 'paths'
    call writer%New()
    call writer%SetFileName(trim(file_name))
    call writer%SetInputData(lines)
    if (writer%Write() /= 1) error stop 'output write failed'
    call writer%Delete()
    call lines%Delete()
    call path%Delete()
    call source%Delete()
    print *, 'CHANGING_MESH_EXAMPLE_PASS'
contains
    ! A row of hexahedra; two wedges for each box in every second mesh.
    subroutine new_mesh(x_max)
        real(rp), intent(in) :: x_max
        integer(id) :: a, j, k, p, layer, v(8)

        layer = 2_id*int(cells+1,id)
        if (allocated(position)) deallocate(position)
        allocate(position(3,2_id*layer))
        call points%New()
        p = 0_id
        do k = 0_id, 1_id
            do j = 0_id, 1_id
                do a = 0_id, int(cells,id)
                    p = p+1_id
                    position(:,p) = [x_max*real(a,rp)/real(cells,rp), 0.3_rp*real(j,rp), 0.3_rp*real(k,rp)]
                    if (points%InsertNextPoint(position(:,p)) < 0_id) error stop 'mesh point'
                end do
            end do
        end do
        call grid%New()
        call grid%SetPoints(points)
        call points%Delete()
        j = int(cells+1,id)
        do a = 0_id, int(cells-1,id)
            v = [a,a+1_id,a+j+1_id,a+j, a+layer,a+1_id+layer,a+j+1_id+layer,a+j+layer]
            if (mod(meshes,2) == 0) then
                if (grid%InsertNextCell(VTK_HEXAHEDRON,v) < 0_id) error stop 'mesh cell'
            else
                if (grid%InsertNextCell(VTK_WEDGE,v([1,3,2,5,7,6])) < 0_id) error stop 'mesh cell'
                if (grid%InsertNextCell(VTK_WEDGE,v([1,4,3,5,8,7])) < 0_id) error stop 'mesh cell'
            end if
        end do
    end subroutine
end program
