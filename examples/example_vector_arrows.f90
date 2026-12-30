! Arrows for a vector field: direction and length from the vector, color from the
! speed. Writes vector_arrows.png without a window on the screen.
program example_vector_arrows
    use vtk_precision_m, only: rp, ip, id
    use vtkActor_m, only: vtkActor
    use vtkArrowSource_m, only: vtkArrowSource
    use vtkCamera_m, only: vtkCamera
    use vtkDataObject_m, only: FIELD_ASSOCIATION_POINTS
    use vtkDoubleArray_m, only: vtkDoubleArray
    use vtkGlyph3D_m, only: vtkGlyph3D
    use vtkImageData_m, only: vtkImageData
    use vtkLookupTable_m, only: vtkLookupTable
    use vtkPNGWriter_m, only: vtkPNGWriter
    use vtkPointData_m, only: vtkPointData
    use vtkPoints_m, only: vtkPoints
    use vtkPolyData_m, only: vtkPolyData
    use vtkPolyDataMapper_m, only: vtkPolyDataMapper
    use vtkRenderer_m, only: vtkRenderer
    use vtkRenderWindow_m, only: vtkRenderWindow
    use vtkScalarBarActor_m, only: vtkScalarBarActor
    use vtkWindowToImageFilter_m, only: vtkWindowToImageFilter
    implicit none
    integer, parameter :: n = 12
    type(vtkPoints) :: points
    type(vtkDoubleArray) :: velocity
    type(vtkPointData) :: fields
    type(vtkPolyData) :: field, shape, arrows
    type(vtkArrowSource) :: arrow
    type(vtkGlyph3D) :: glyph
    type(vtkLookupTable) :: colors
    type(vtkPolyDataMapper) :: mapper
    type(vtkActor) :: actor
    type(vtkScalarBarActor) :: bar
    type(vtkCamera) :: camera
    type(vtkRenderer) :: renderer
    type(vtkRenderWindow) :: window
    type(vtkWindowToImageFilter) :: picture
    type(vtkImageData) :: image
    type(vtkPNGWriter) :: writer
    real(rp) :: x, y, v(3), fastest
    integer :: i, j
    logical :: ok

    ! A vortex that also rises. It is fastest at a distance of 1 from its axis.
    call points%New()
    call velocity%New()
    call velocity%SetName('Velocity')
    call velocity%SetNumberOfComponents(3_ip)
    fastest = 0._rp
    do j = 0, n
        do i = 0, n
            x = -3._rp+6._rp*i/n
            y = -3._rp+6._rp*j/n
            v = [-y,x,0.5_rp]*exp(0.5_rp*(1._rp-x*x-y*y))
            fastest = max(fastest,norm2(v))
            if (points%InsertNextPoint([x,y,0._rp]) < 0_id) error stop 'point'
            if (velocity%InsertNextTuple(v) < 0_id) error stop 'vector'
        end do
    end do
    call field%New()
    call field%SetPoints(points)
    call field%GetPointData(fields)
    if (fields%AddArray(velocity) < 0_ip) error stop 'array'

    call arrow%New()
    call arrow%SetShaftResolution(12_ip)
    call arrow%SetTipResolution(18_ip)
    call arrow%Update()
    call arrow%GetOutput(shape)

    call glyph%New()
    call glyph%SetInputData(field)
    call glyph%SetSourceData(shape)
    call glyph%SetInputArrayToProcess(1_ip,0_ip,0_ip,FIELD_ASSOCIATION_POINTS,'Velocity')
    call glyph%SetScaleModeToScaleByVector()
    call glyph%SetColorModeToColorByVector()
    call glyph%SetScaleFactor(0.9_rp/fastest)     ! length of the longest arrow
    call glyph%Update(ok)
    if (.not. ok) error stop 'arrows'
    call glyph%GetOutput(arrows)

    call colors%New()
    call colors%SetHueRange(0.667_rp,0._rp)       ! blue to red
    call colors%SetRange(0._rp,fastest)
    call colors%Build()
    call mapper%New()
    call mapper%SetInputData(arrows)
    call mapper%SetLookupTable(colors)
    call mapper%SetScalarRange(0._rp,fastest)
    call actor%New()
    call actor%SetMapper(mapper)
    call bar%New()
    call bar%SetLookupTable(colors)
    call bar%SetTitle('Speed')

    call renderer%New()
    call renderer%AddActor(actor)
    call renderer%AddActor2D(bar)
    call renderer%SetBackground(0.12_rp,0.16_rp,0.22_rp)
    call window%New()
    call window%SetOffScreenRendering(.true.)
    call window%SetSize(900_ip,650_ip)
    call window%AddRenderer(renderer)
    call renderer%GetActiveCamera(camera)
    call camera%Elevation(-35._rp)
    call renderer%ResetCamera()

    call picture%New()
    call picture%SetInput(window)
    call picture%Update(ok)
    if (.not. ok) error stop 'no picture'
    call picture%GetOutput(image)
    call writer%New()
    call writer%SetFileName('vector_arrows.png')
    call writer%SetInputData(image)
    if (writer%Write() /= 1_ip) error stop 'cannot write the file'
    print *, 'VECTOR_ARROWS_EXAMPLE_PASS'
end program
