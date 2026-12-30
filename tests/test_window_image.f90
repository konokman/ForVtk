! The picture of a window as an image and as a PNG file.
! Without an argument no window is needed. "window" uses a real window and OpenGL.
program test_window_image
    use iso_fortran_env, only: int8
    use vtk_precision_m, only: rp, ip, id
    use vtkDataArray_m, only: vtkDataArray
    use vtkImageData_m, only: vtkImageData
    use vtkPNGWriter_m, only: vtkPNGWriter
    use vtkPointData_m, only: vtkPointData
    use vtkRenderer_m, only: vtkRenderer
    use vtkRenderWindow_m, only: vtkRenderWindow
    use vtkRenderWindowInteractor_m, only: vtkRenderWindowInteractor
    use vtkUnsignedCharArray_m, only: vtkUnsignedCharArray
    use vtkWindowToImageFilter_m, only: vtkWindowToImageFilter
    implicit none
    integer(ip), parameter :: width = 121_ip, height = 83_ip
    character(8) :: option

    option = ''
    if (command_argument_count() > 0) call get_command_argument(1,option)
    if (option == 'window') then
        call check_picture(.true.)
        call check_picture(.false.)
        call check_interactor()
    else
        call check_empty_objects()
        call check_values()
        call check_writer()
    end if
    print *, 'WINDOW_IMAGE_PASS'
contains
    subroutine check(ok,what)
        logical, intent(in) :: ok
        character(*), intent(in) :: what
        if (ok) return
        print *, 'FAILED: ', what
        error stop 1
    end subroutine

    ! Every call before New is harmless.
    subroutine check_empty_objects()
        type(vtkWindowToImageFilter) :: filter
        type(vtkPNGWriter) :: writer
        type(vtkRenderWindow) :: window
        type(vtkImageData) :: image
        integer(ip) :: scale(2)
        logical :: ok
        call filter%SetInput(window)
        call filter%SetScale(2_ip)
        call filter%GetScale(scale)
        call filter%ReadFrontBufferOff()
        call filter%SetInputBufferTypeToRGBA()
        call filter%Update(ok)
        call check(.not. ok .and. all(scale == 0_ip) .and. filter%GetInputBufferType() == 0_ip, 'empty filter')
        call filter%GetOutput(image)
        call writer%SetFileName('unused.png')
        call writer%SetInputData(image)
        call writer%SetCompressionLevel(3_ip)
        call check(writer%Write() == 0_ip .and. writer%GetErrorCode() == 0_ip, 'empty writer')
        call filter%New()
        call filter%SetInput(window)
        call filter%Update(ok)
        call check(.not. ok, 'filter without a window')
        call filter%Delete()
        call filter%Delete()
    end subroutine

    subroutine check_values()
        type(vtkWindowToImageFilter) :: filter
        integer(ip) :: scale(2)
        call filter%New()
        call filter%GetScale(scale)
        call check(all(scale == 1_ip), 'default scale')
        call check(filter%GetReadFrontBuffer() .and. filter%GetShouldRerender() .and. &
            .not. filter%GetFixBoundary() .and. filter%GetInputBufferType() == 3_ip, 'defaults')
        call filter%SetScale(4_ip)
        call filter%GetScale(scale)
        call check(all(scale == 4_ip), 'one scale')
        call filter%SetScale(2_ip,3_ip)
        call filter%GetScale(scale)
        call check(all(scale == [2_ip,3_ip]), 'two scales')
        call filter%ReadFrontBufferOff()
        call filter%ShouldRerenderOff()
        call filter%FixBoundaryOn()
        call filter%SetInputBufferTypeToRGBA()
        call check(.not. filter%GetReadFrontBuffer() .and. .not. filter%GetShouldRerender() .and. &
            filter%GetFixBoundary() .and. filter%GetInputBufferType() == 4_ip, 'values')
        call filter%ReadFrontBufferOn()
        call filter%ShouldRerenderOn()
        call filter%FixBoundaryOff()
        call filter%SetInputBufferTypeToRGB()
        call check(filter%GetReadFrontBuffer() .and. filter%GetShouldRerender() .and. &
            .not. filter%GetFixBoundary() .and. filter%GetInputBufferType() == 3_ip, 'values back')
        call filter%Delete()
    end subroutine

    ! A gray image of the program itself.
    subroutine check_writer()
        type(vtkImageData) :: image
        type(vtkUnsignedCharArray) :: gray
        type(vtkPointData) :: point_data
        type(vtkPNGWriter) :: writer
        integer(id) :: i
        logical :: ok
        call image%New()
        call image%SetDimensions([3_ip,2_ip,1_ip])
        call gray%New()
        call gray%SetName('Gray')
        call gray%SetNumberOfTuples(6_id)
        do i = 0_id, 5_id
            call gray%SetValue(i,int(40*i,ip))
        end do
        call image%GetPointData(point_data)
        call check(point_data%AddArray(gray) >= 0_ip, 'array')
        call point_data%SetActiveScalars('Gray',ok)
        call check(ok, 'scalars')
        call writer%New()
        call writer%SetInputData(image)
        call check(writer%Write() == 0_ip .and. writer%GetErrorCode() == 20006_ip, 'no file name')
        call writer%SetFileName('window_image_gray.png   ')
        call writer%SetCompressionLevel(9_ip)
        call check(writer%GetCompressionLevel() == 9_ip, 'compression level')
        call gray%Delete()
        call image%Delete()
        call check(writer%Write() == 1_ip .and. writer%GetErrorCode() == 0_ip, 'write')
        call check_png('window_image_gray.png',3,2,0)
        call writer%SetFileName('no/such/directory/image.png')
        call check(writer%Write() == 0_ip .and. writer%GetErrorCode() == 20002_ip, 'no directory')
        call writer%Delete()
    end subroutine

    subroutine check_picture(offscreen)
        logical, intent(in) :: offscreen
        type(vtkRenderer) :: renderer
        type(vtkRenderWindow) :: window
        type(vtkWindowToImageFilter) :: filter
        type(vtkImageData) :: image
        type(vtkPNGWriter) :: writer
        logical :: ok
        call renderer%New()
        call renderer%SetBackground(1._rp,0.2_rp,0._rp)
        call window%New()
        call window%SetSize(width,height)
        call window%SetOffScreenRendering(offscreen)
        call window%AddRenderer(renderer)
        call filter%New()
        call filter%SetInput(window)
        call filter%Update(ok)
        call check(ok, 'first picture')
        call filter%GetOutput(image)
        call check_image(image,1,1,[255,51,0])
        call writer%New()
        call writer%SetInputData(image)
        call writer%SetFileName('window_image_rgb.png')
        call check(writer%Write() == 1_ip, 'write RGB')
        call check_png('window_image_rgb.png',int(width),int(height),2)

        ! A new picture needs Modified.
        call renderer%SetBackground(0._rp,0._rp,1._rp)
        call filter%Update(ok)
        call filter%GetOutput(image)
        call check_image(image,1,1,[255,51,0])
        call filter%Modified()
        call filter%Update(ok)
        call check(ok, 'second picture')
        call filter%GetOutput(image)
        call check_image(image,1,1,[0,0,255])

        call filter%SetInputBufferTypeToRGBA()
        call filter%SetScale(2_ip,3_ip)
        call filter%Update(ok)
        call check(ok, 'RGBA picture')
        call filter%GetOutput(image)
        call check_image(image,2,3,[0,0,255,0])
        call writer%SetInputData(image)
        call writer%SetFileName('window_image_rgba.png')
        call check(writer%Write() == 1_ip, 'write RGBA')
        call check_png('window_image_rgba.png',2*int(width),3*int(height),6)
        call renderer%SetBackgroundAlpha(1._rp)
        call filter%SetScale(1_ip)
        call filter%Update()
        call filter%GetOutput(image)
        call check_image(image,1,1,[0,0,255,255])

        ! The filter holds the window, and the image outlives both.
        call renderer%Delete()
        call window%Delete()
        call filter%Modified()
        call filter%Update(ok)
        call check(ok, 'picture after Delete of the window')
        call filter%GetOutput(image)
        call filter%Delete()
        call check_image(image,1,1,[0,0,255,255])
        call image%Delete()
        call check(writer%Write() == 1_ip, 'write after Delete of the image')
        call writer%Delete()
    end subroutine

    ! VTK itself gives a black picture before Initialize.
    subroutine check_interactor()
        type(vtkRenderer) :: renderer
        type(vtkRenderWindow) :: window
        type(vtkRenderWindowInteractor) :: interactor
        type(vtkWindowToImageFilter) :: filter
        type(vtkImageData) :: image
        logical :: ok
        call renderer%New()
        call renderer%SetBackground(0._rp,1._rp,0._rp)
        call window%New()
        call window%SetSize(width,height)
        call window%AddRenderer(renderer)
        call interactor%New()
        call interactor%SetRenderWindow(window)
        call filter%New()
        call filter%SetInput(window)
        call filter%Update(ok)
        call check(ok, 'before Initialize')
        call filter%GetOutput(image)
        call check_image(image,1,1,[0,255,0])
        call interactor%Initialize()
        call renderer%SetBackground(1._rp,1._rp,0._rp)
        call filter%Modified()
        call filter%Update(ok)
        call check(ok, 'after Initialize')
        call filter%GetOutput(image)
        call check_image(image,1,1,[255,255,0])
        call filter%Delete()
        call interactor%Delete()
        call window%Delete()
        call renderer%Delete()
        call image%Delete()
    end subroutine

    ! All pixels have one color.
    subroutine check_image(image,scale_x,scale_y,color)
        type(vtkImageData), intent(in) :: image
        integer, intent(in) :: scale_x, scale_y, color(:)
        type(vtkPointData) :: point_data
        type(vtkDataArray) :: pixels
        integer(ip) :: extent(6)
        integer(id) :: i, count
        integer :: c
        call image%GetExtent(extent)
        call check(all(extent == [0_ip,scale_x*width-1_ip,0_ip,scale_y*height-1_ip,0_ip,0_ip]), 'image size')
        call image%GetPointData(point_data)
        call point_data%GetArray(0_ip,pixels)
        count = int(scale_x*width,id)*int(scale_y*height,id)
        call check(pixels%GetNumberOfComponents() == size(color) .and. pixels%GetNumberOfTuples() == count, 'pixels')
        do i = 0_id, count-1_id
            do c = 1, size(color)
                call check(nint(pixels%GetComponent(i,int(c-1,ip))) == color(c), 'color')
            end do
        end do
    end subroutine

    ! Size and kind from the first bytes of the file. kind: 0 gray, 2 RGB, 6 RGBA.
    subroutine check_png(name,nx,ny,kind)
        character(*), intent(in) :: name
        integer, intent(in) :: nx, ny, kind
        integer, parameter :: signature(8) = [137,80,78,71,13,10,26,10]
        integer(int8) :: raw(26)
        integer :: b(26), unit, status
        open(newunit=unit,file=name,access='stream',form='unformatted',status='old',action='read',iostat=status)
        call check(status == 0, 'open '//name)
        read(unit,iostat=status) raw
        close(unit)
        b = iand(int(raw),255)
        call check(status == 0 .and. all(b(1:8) == signature), 'signature of '//name)
        call check(b(19)*256+b(20) == nx .and. b(23)*256+b(24) == ny, 'size in '//name)
        call check(b(25) == 8 .and. b(26) == kind, 'kind of '//name)
    end subroutine
end program
