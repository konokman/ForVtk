program example_streamlines
    use vtk_precision_m, only: ip, rp, id
    use vtkStreamTracer_m, only: vtkStreamTracer
    use vtkXMLUnstructuredGridReader_m, only: vtkXMLUnstructuredGridReader
    use vtkXMLPolyDataWriter_m, only: vtkXMLPolyDataWriter
    use vtkUnstructuredGrid_m, only: vtkUnstructuredGrid
    use vtkPolyData_m, only: vtkPolyData
    use vtkDataObject_m, only: FIELD_ASSOCIATION_POINTS
    implicit none
    type(vtkXMLUnstructuredGridReader) :: reader
    type(vtkXMLPolyDataWriter) :: writer
    type(vtkUnstructuredGrid) :: grid
    type(vtkPolyData) :: output
    type(vtkStreamTracer) :: flow
    character(4096) :: input_file, output_file
    logical :: ok
    if (command_argument_count() /= 2) error stop 'usage: example_streamlines input.vtu output.vtp'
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
    call flow%SetStartPosition([1.375_rp,0.5_rp,0.5_rp])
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
