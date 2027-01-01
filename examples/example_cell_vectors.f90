! Vectors of cells on a curved structured grid: flow around a cylinder. The speed is
! drawn on the cells and an arrow stands at the center of each cell, without averaging
! to the points. Writes cell_vectors.png without a window on the screen.
program example_cell_vectors
    use vtk_precision_m, only: rp, ip, id
    use vtkActor_m, only: vtkActor
    use vtkArrowSource_m, only: vtkArrowSource
    use vtkCellCenters_m, only: vtkCellCenters
    use vtkCellData_m, only: vtkCellData
    use vtkDataObject_m, only: FIELD_ASSOCIATION_POINTS
    use vtkDataSetMapper_m, only: vtkDataSetMapper
    use vtkDoubleArray_m, only: vtkDoubleArray
    use vtkGlyph3D_m, only: vtkGlyph3D
    use vtkImageData_m, only: vtkImageData
    use vtkLookupTable_m, only: vtkLookupTable
    use vtkPNGWriter_m, only: vtkPNGWriter
    use vtkPoints_m, only: vtkPoints
    use vtkPolyData_m, only: vtkPolyData
    use vtkPolyDataMapper_m, only: vtkPolyDataMapper
    use vtkProperty_m, only: vtkProperty
    use vtkRenderer_m, only: vtkRenderer
    use vtkRenderWindow_m, only: vtkRenderWindow
    use vtkScalarBarActor_m, only: vtkScalarBarActor
    use vtkStructuredGrid_m, only: vtkStructuredGrid
    use vtkWindowToImageFilter_m, only: vtkWindowToImageFilter
    implicit none
    integer, parameter :: around = 32, rings = 7
    real(rp), parameter :: pi = acos(-1._rp), radius = 1._rp, step = 0.3_rp
    type(vtkPoints) :: points
    type(vtkDoubleArray) :: velocity, speed
    type(vtkCellData) :: fields
    type(vtkStructuredGrid) :: grid
    type(vtkCellCenters) :: middle
    type(vtkArrowSource) :: arrow
    type(vtkGlyph3D) :: glyph
    type(vtkPolyData) :: centers, shape, arrows
    type(vtkLookupTable) :: colors
    type(vtkDataSetMapper) :: grid_mapper
    type(vtkPolyDataMapper) :: arrow_mapper
    type(vtkActor) :: grid_actor, arrow_actor
    type(vtkProperty) :: property
    type(vtkScalarBarActor) :: bar
    type(vtkRenderer) :: renderer
    type(vtkRenderWindow) :: window
    type(vtkWindowToImageFilter) :: picture
    type(vtkImageData) :: image
    type(vtkPNGWriter) :: writer
    real(rp) :: a, r, v(3)
    integer :: i, j
    logical :: ok

    call points%New()
    do j = 0, rings
        do i = 0, around
            a = 2._rp*pi*i/around
            r = radius+step*j
            if (points%InsertNextPoint([r*cos(a),r*sin(a),0._rp]) < 0_id) error stop 'point'
        end do
    end do
    call grid%New()
    call grid%SetDimensions([around+1_ip,rings+1_ip,1_ip])
    call grid%SetPoints(points)

    ! One value for each cell, as in a finite volume result: ideal flow along +x.
    call velocity%New()
    call velocity%SetName('Velocity')
    call velocity%SetNumberOfComponents(3_ip)
    call speed%New()
    call speed%SetName('Speed')
    do j = 0, rings-1
        do i = 0, around-1
            a = 2._rp*pi*(i+0.5_rp)/around
            r = radius+step*(j+0.5_rp)
            v = [1._rp-(radius/r)**2*cos(2._rp*a),-(radius/r)**2*sin(2._rp*a),0._rp]
            if (velocity%InsertNextTuple(v) < 0_id) error stop 'vector'
            if (speed%InsertNextTuple([norm2(v)]) < 0_id) error stop 'speed'
        end do
    end do
    call grid%GetCellData(fields)
    if (fields%AddArray(velocity) < 0_ip .or. fields%AddArray(speed) < 0_ip) error stop 'array'

    ! Cell centers with the values of the cells, then one arrow on each of them.
    call middle%New()
    call middle%SetInputData(grid)
    call middle%Update(ok)
    if (.not. ok) error stop 'cell centers'
    call middle%GetOutput(centers)
    call arrow%New()
    call arrow%Update()
    call arrow%GetOutput(shape)
    call glyph%New()
    call glyph%SetInputData(centers)
    call glyph%SetSourceData(shape)
    call glyph%SetInputArrayToProcess(1_ip,0_ip,0_ip,FIELD_ASSOCIATION_POINTS,'Velocity')
    call glyph%SetScaleModeToScaleByVector()
    call glyph%SetScaleFactor(0.17_rp)
    call glyph%Update(ok)
    if (.not. ok) error stop 'arrows'
    call glyph%GetOutput(arrows)
    if (arrows%GetNumberOfPoints() /= around*rings*shape%GetNumberOfPoints()) error stop 'number of arrows'

    call colors%New()
    call colors%SetHueRange(0.667_rp,0._rp)       ! blue to red
    call colors%SetRange(0._rp,2._rp)
    call colors%Build()
    call grid_mapper%New()
    call grid_mapper%SetInputData(grid)
    call grid_mapper%SetLookupTable(colors)
    call grid_mapper%SetScalarRange(0._rp,2._rp)
    call grid_mapper%SetScalarModeToUseCellFieldData()
    call grid_mapper%SelectColorArray('Speed')
    call grid_actor%New()
    call grid_actor%SetMapper(grid_mapper)
    call arrow_mapper%New()
    call arrow_mapper%SetInputData(arrows)
    call arrow_mapper%ScalarVisibilityOff()
    call arrow_actor%New()
    call arrow_actor%SetMapper(arrow_mapper)
    call arrow_actor%GetProperty(property)
    call property%SetColor([0._rp,0._rp,0._rp])
    call bar%New()
    call bar%SetLookupTable(colors)
    call bar%SetTitle('Speed')

    call renderer%New()
    call renderer%AddActor(grid_actor)
    call renderer%AddActor(arrow_actor)
    call renderer%AddActor2D(bar)
    call renderer%SetBackground(0.12_rp,0.16_rp,0.22_rp)
    call window%New()
    call window%SetOffScreenRendering(.true.)
    call window%SetSize(1000_ip,800_ip)
    call window%AddRenderer(renderer)
    call renderer%ResetCamera()
    call picture%New()
    call picture%SetInput(window)
    call picture%Update(ok)
    if (.not. ok) error stop 'no picture'
    call picture%GetOutput(image)
    call writer%New()
    call writer%SetFileName('cell_vectors.png')
    call writer%SetInputData(image)
    if (writer%Write() /= 1_ip) error stop 'cannot write the file'
    print *, 'CELL_VECTORS_EXAMPLE_PASS'
end program
