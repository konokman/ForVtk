program example_stream_surface
    use vtk_precision_m, only: ip, rp, id
    use vtkStreamSurface_m, only: vtkStreamSurface
    use vtkXMLUnstructuredGridReader_m, only: vtkXMLUnstructuredGridReader
    use vtkXMLPolyDataWriter_m, only: vtkXMLPolyDataWriter
    use vtkUnstructuredGrid_m, only: vtkUnstructuredGrid
    use vtkPolyData_m, only: vtkPolyData
    use vtkDataObject_m, only: FIELD_ASSOCIATION_POINTS
    use vtkPoints_m, only: vtkPoints
    implicit none
    type(vtkXMLUnstructuredGridReader) :: reader
    type(vtkXMLPolyDataWriter) :: writer
    type(vtkUnstructuredGrid) :: grid
    type(vtkPolyData) :: output
    type(vtkStreamSurface) :: flow
    type(vtkPoints) :: points
    type(vtkPolyData) :: seeds
    integer(id) :: k
    character(4096) :: input_file, output_file
    logical :: ok
    if (command_argument_count() /= 2) error stop 'usage: example_stream_surface input.vtu output.vtp'
    call get_command_argument(1,input_file)
    call get_command_argument(2,output_file)
    call reader%New()
    call reader%SetFileName(trim(input_file))
    call reader%Update(ok)
    if (.not. ok) error stop 'input read failed'
    call reader%GetOutput(grid)
    call reader%Delete()
    call flow%New()
    call flow%SetInputData(grid)
    call flow%SetInputArrayToProcess(0_ip,0_ip,0_ip,FIELD_ASSOCIATION_POINTS,'Velocity')
    call flow%SetIntegratorTypeToRungeKutta4()
    call flow%SetIntegrationDirectionToForward()
    call flow%SetInitialIntegrationStep(0.005_rp)
    call flow%SetMaximumPropagation(acos(-1._rp)*0.375_rp)
    call points%New()
    do k = 0_id, 2_id
        if (points%InsertNextPoint([1.375_rp,0.5_rp,0.25_rp+0.25_rp*real(k,rp)]) /= k) &
            error stop 'seed insertion'
    end do
    call seeds%New()
    call seeds%SetPoints(points)
    call points%Delete()
    call flow%SetSourceData(seeds)
    call seeds%Delete()
    call flow%SetMaximumNumberOfSteps(200_id)
    call flow%Update()
    call flow%GetOutput(output)
    if (output%GetNumberOfCells() == 0_id) error stop 'empty output'
    call writer%New()
    call writer%SetFileName(trim(output_file))
    call writer%SetInputData(output)
    if (writer%Write() /= 1) error stop 'output write failed'
    print *, 'points=',output%GetNumberOfPoints(),' cells=',output%GetNumberOfCells()
    call writer%Delete()
    call output%Delete()
    call flow%Delete()
    call grid%Delete()
end program
