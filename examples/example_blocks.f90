! One multi-block data set with one mapper: each block has its own color, one is
! transparent and one is hidden. Writes blocks.png without a window on the screen.
program example_blocks
    use vtk_precision_m, only: rp, ip
    use vtkActor_m, only: vtkActor
    use vtkCompositePolyDataMapper_m, only: vtkCompositePolyDataMapper
    use vtkImageData_m, only: vtkImageData
    use vtkMultiBlockDataSet_m, only: vtkMultiBlockDataSet
    use vtkPNGWriter_m, only: vtkPNGWriter
    use vtkPolyData_m, only: vtkPolyData
    use vtkRenderer_m, only: vtkRenderer
    use vtkRenderWindow_m, only: vtkRenderWindow
    use vtkSphereSource_m, only: vtkSphereSource
    use vtkWindowToImageFilter_m, only: vtkWindowToImageFilter
    implicit none
    type(vtkMultiBlockDataSet) :: blocks
    type(vtkSphereSource) :: sphere
    type(vtkPolyData) :: surface
    type(vtkCompositePolyDataMapper) :: mapper
    type(vtkActor) :: actor
    type(vtkRenderer) :: renderer
    type(vtkRenderWindow) :: window
    type(vtkWindowToImageFilter) :: picture
    type(vtkImageData) :: image
    type(vtkPNGWriter) :: writer
    integer(ip) :: i
    logical :: ok

    call blocks%New()
    call blocks%SetNumberOfBlocks(5_ip)
    do i = 0_ip, 4_ip
        call sphere%New()
        call sphere%SetCenter([0.7_rp*i,0._rp,0._rp])
        call sphere%SetThetaResolution(48_ip)
        call sphere%SetPhiResolution(32_ip)
        call sphere%Update()
        call sphere%GetOutput(surface)
        call blocks%SetBlock(i, surface, ok)
        if (.not. ok) error stop 'block'
    end do

    call mapper%New()
    call mapper%SetInputDataObject(blocks, ok)
    if (.not. ok) error stop 'input'
    ! Number 0 is the whole data set, so block i has the number i+1.
    call mapper%SetBlockColor(1_ip, 0.85_rp, 0.25_rp, 0.20_rp)
    call mapper%SetBlockColor(2_ip, 0.95_rp, 0.75_rp, 0.20_rp)
    call mapper%SetBlockOpacity(2_ip, 0.35_rp)
    call mapper%SetBlockColor(3_ip, 0.25_rp, 0.65_rp, 0.35_rp)
    call mapper%SetBlockVisibility(4_ip, .false.)
    call mapper%SetBlockColor(5_ip, 0.25_rp, 0.45_rp, 0.85_rp)

    call actor%New()
    call actor%SetMapper(mapper)
    call renderer%New()
    call renderer%AddActor(actor)
    call renderer%SetBackground(0.12_rp, 0.16_rp, 0.22_rp)
    call window%New()
    call window%SetOffScreenRendering(.true.)
    call window%SetSize(900_ip, 400_ip)
    call window%AddRenderer(renderer)
    call renderer%ResetCamera()
    call picture%New()
    call picture%SetInput(window)
    call picture%Update(ok)
    if (.not. ok) error stop 'no picture'
    call picture%GetOutput(image)
    call writer%New()
    call writer%SetFileName('blocks.png')
    call writer%SetInputData(image)
    if (writer%Write() /= 1_ip) error stop 'cannot write the file'
    print *, 'BLOCKS_EXAMPLE_PASS'
end program
