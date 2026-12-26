! Vortex core lines of a velocity field, written as tubes.
program example_vortex_core
    use vtk_precision_m, only: ip, rp, id
    use vtkDataObject_m, only: FIELD_ASSOCIATION_POINTS
    use vtkPolyData_m, only: vtkPolyData
    use vtkTubeFilter_m, only: vtkTubeFilter
    use vtkUnstructuredGrid_m, only: vtkUnstructuredGrid
    use vtkVortexCore_m, only: vtkVortexCore
    use vtkXMLPolyDataWriter_m, only: vtkXMLPolyDataWriter
    use vtkXMLUnstructuredGridReader_m, only: vtkXMLUnstructuredGridReader
    implicit none
    type(vtkXMLUnstructuredGridReader) :: reader
    type(vtkUnstructuredGrid) :: grid
    type(vtkVortexCore) :: core
    type(vtkPolyData) :: lines, tubes
    type(vtkTubeFilter) :: tube
    type(vtkXMLPolyDataWriter) :: writer
    character(4096) :: input_file, output_file
    logical :: ok

    if (command_argument_count() /= 2) error stop 'usage: example_vortex_core input.vtu output.vtp'
    call get_command_argument(1,input_file)
    call get_command_argument(2,output_file)

    call reader%New()
    call reader%SetFileName(trim(input_file))
    call reader%Update(ok)
    if (.not. ok) error stop 'input read failed'
    call reader%GetOutput(grid)
    call reader%Delete()

    call core%New()
    call core%SetInputData(grid)
    call core%SetInputArrayToProcess(0_ip,0_ip,0_ip,FIELD_ASSOCIATION_POINTS,'Velocity')
    call core%Update()
    call core%GetOutput(lines)
    if (lines%GetNumberOfCells() == 0_id) error stop 'no vortex core line'

    call tube%New()
    call tube%SetInputData(lines)
    call tube%SetRadius(0.05_rp)
    call tube%SetNumberOfSides(12_ip)
    call tube%CappingOn()
    call tube%Update()
    call tube%GetOutput(tubes)
    if (tubes%GetNumberOfCells() == 0_id) error stop 'empty output'

    call writer%New()
    call writer%SetFileName(trim(output_file))
    call writer%SetInputData(tubes)
    if (writer%Write() /= 1) error stop 'output write failed'
    print *, 'core lines=',lines%GetNumberOfCells(),' tube points=',tubes%GetNumberOfPoints()

    call writer%Delete()
    call tubes%Delete()
    call tube%Delete()
    call lines%Delete()
    call core%Delete()
    call grid%Delete()
end program
