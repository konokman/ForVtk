! Saves a scene as PNG files without a window on the screen:
! scene.png        the size of the window, RGB
! scene_large.png  two times larger, RGBA with a transparent background
! For a visible window leave out SetOffScreenRendering.
program example_save_png
    use vtk_precision_m, only: rp, ip, id
    use vtkActor_m, only: vtkActor
    use vtkCellType_m, only: VTK_HEXAHEDRON
    use vtkDataSetMapper_m, only: vtkDataSetMapper
    use vtkImageData_m, only: vtkImageData
    use vtkPNGWriter_m, only: vtkPNGWriter
    use vtkPoints_m, only: vtkPoints
    use vtkProperty_m, only: vtkProperty
    use vtkRenderer_m, only: vtkRenderer
    use vtkRenderWindow_m, only: vtkRenderWindow
    use vtkUnstructuredGrid_m, only: vtkUnstructuredGrid
    use vtkWindowToImageFilter_m, only: vtkWindowToImageFilter
    implicit none
    ! A box, turned so that three sides are visible.
    real(rp), parameter :: x(3) = [0.8_rp,-0.3_rp,0.52_rp], y(3) = [0._rp,0.87_rp,0.5_rp], z(3) = [-0.6_rp,-0.4_rp,0.69_rp]
    integer, parameter :: i(8) = [0,1,1,0,0,1,1,0], j(8) = [0,0,1,1,0,0,1,1], k(8) = [0,0,0,0,1,1,1,1]
    type(vtkPoints) :: points
    type(vtkUnstructuredGrid) :: grid
    type(vtkDataSetMapper) :: mapper
    type(vtkActor) :: actor
    type(vtkProperty) :: property
    type(vtkRenderer) :: renderer
    type(vtkRenderWindow) :: window
    type(vtkWindowToImageFilter) :: picture
    integer :: n

    call points%New()
    do n = 1, 8
        if (points%InsertNextPoint(i(n)*x+j(n)*y+k(n)*z) < 0_id) error stop 'point'
    end do
    call grid%New()
    call grid%SetPoints(points)
    if (grid%InsertNextCell(VTK_HEXAHEDRON,[0_id,1_id,2_id,3_id,4_id,5_id,6_id,7_id]) < 0_id) error stop 'cell'
    call mapper%New()
    call mapper%SetInputData(grid)
    call actor%New()
    call actor%SetMapper(mapper)
    call actor%GetProperty(property)
    call property%SetEdgeVisibility(.true.)
    call renderer%New()
    call renderer%AddActor(actor)
    call renderer%SetBackground(0.12_rp,0.16_rp,0.22_rp)
    call window%New()
    call window%SetOffScreenRendering(.true.)
    call window%SetSize(700_ip,500_ip)
    call window%AddRenderer(renderer)

    call picture%New()
    call picture%SetInput(window)
    call save('scene.png')

    call picture%SetScale(2_ip)                   ! a changed setting makes a new picture
    call picture%SetInputBufferTypeToRGBA()
    call save('scene_large.png')

    call property%SetEdgeVisibility(.false.)
    call picture%Modified()                       ! needed after a change of the scene
    call save('scene_large.png')                  ! replaces the file
    print *, 'SAVE_PNG_EXAMPLE_PASS'

    call picture%Delete()
    call window%Delete()
    call renderer%Delete()
    call property%Delete()
    call actor%Delete()
    call mapper%Delete()
    call grid%Delete()
    call points%Delete()
contains
    subroutine save(name)
        character(*), intent(in) :: name
        type(vtkImageData) :: image
        type(vtkPNGWriter) :: writer
        logical :: ok
        call picture%Update(ok)
        if (.not. ok) error stop 'no picture'
        call picture%GetOutput(image)
        call writer%New()
        call writer%SetFileName(name)
        call writer%SetInputData(image)
        if (writer%Write() /= 1_ip) then
            print *, 'Cannot write ', name, ', error ', writer%GetErrorCode()
            error stop 1
        end if
        call writer%Delete()
        call image%Delete()
    end subroutine
end program
