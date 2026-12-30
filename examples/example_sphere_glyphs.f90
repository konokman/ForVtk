! Spheres at points: the size shows one scalar, the color another one.
! Writes sphere_glyphs.png without a window on the screen.
program example_sphere_glyphs
    use vtk_precision_m, only: rp, ip, id
    use vtkActor_m, only: vtkActor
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
    use vtkSphereSource_m, only: vtkSphereSource
    use vtkWindowToImageFilter_m, only: vtkWindowToImageFilter
    implicit none
    integer, parameter :: n = 40
    type(vtkPoints) :: points
    type(vtkDoubleArray) :: diameter, temperature
    type(vtkPointData) :: fields
    type(vtkPolyData) :: field, shape, spheres
    type(vtkSphereSource) :: sphere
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
    real(rp) :: t
    integer :: i
    logical :: ok

    ! Drops on a spiral. They grow on the way up and cool down.
    call points%New()
    call diameter%New()
    call diameter%SetName('Diameter')
    call temperature%New()
    call temperature%SetName('Temperature')
    do i = 0, n
        t = real(i,rp)/n
        if (points%InsertNextPoint([2*cos(12*t),2*sin(12*t),4*t]) < 0_id) error stop 'point'
        if (diameter%InsertNextTuple([0.1_rp+0.5_rp*t]) < 0_id) error stop 'diameter'
        if (temperature%InsertNextTuple([90._rp-70._rp*t]) < 0_id) error stop 'temperature'
    end do
    call field%New()
    call field%SetPoints(points)
    call field%GetPointData(fields)
    if (fields%AddArray(diameter) < 0_ip) error stop 'array'
    if (fields%AddArray(temperature) < 0_ip) error stop 'array'

    call sphere%New()                             ! diameter 1
    call sphere%SetThetaResolution(24_ip)
    call sphere%SetPhiResolution(16_ip)
    call sphere%Update()
    call sphere%GetOutput(shape)

    call glyph%New()
    call glyph%SetInputData(field)
    call glyph%SetSourceData(shape)
    call glyph%SetInputArrayToProcess(0_ip,0_ip,0_ip,FIELD_ASSOCIATION_POINTS,'Diameter')
    call glyph%SetInputArrayToProcess(3_ip,0_ip,0_ip,FIELD_ASSOCIATION_POINTS,'Temperature')
    call glyph%SetColorModeToColorByScalar()
    call glyph%Update(ok)
    if (.not. ok) error stop 'spheres'
    call glyph%GetOutput(spheres)

    call colors%New()
    call colors%SetHueRange(0.667_rp,0._rp)       ! blue to red
    call colors%SetRange(20._rp,90._rp)
    call colors%Build()
    call mapper%New()
    call mapper%SetInputData(spheres)
    call mapper%SetLookupTable(colors)
    call mapper%SetScalarRange(20._rp,90._rp)
    call actor%New()
    call actor%SetMapper(mapper)
    call bar%New()
    call bar%SetLookupTable(colors)
    call bar%SetTitle('Temperature')

    call renderer%New()
    call renderer%AddActor(actor)
    call renderer%AddActor2D(bar)
    call renderer%SetBackground(0.12_rp,0.16_rp,0.22_rp)
    call window%New()
    call window%SetOffScreenRendering(.true.)
    call window%SetSize(900_ip,650_ip)
    call window%AddRenderer(renderer)
    call renderer%GetActiveCamera(camera)
    call camera%Elevation(-60._rp)
    call renderer%ResetCamera()

    call picture%New()
    call picture%SetInput(window)
    call picture%Update(ok)
    if (.not. ok) error stop 'no picture'
    call picture%GetOutput(image)
    call writer%New()
    call writer%SetFileName('sphere_glyphs.png')
    call writer%SetInputData(image)
    if (writer%Write() /= 1_ip) error stop 'cannot write the file'
    print *, 'SPHERE_GLYPHS_EXAMPLE_PASS'
end program
