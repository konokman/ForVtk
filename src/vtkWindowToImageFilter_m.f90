module vtkWindowToImageFilter_m
    use iso_c_binding, only: c_ptr, c_associated, c_int
    use vtk_precision_m, only: ip
    use vtkImageData_m, only: vtkImageData
    use vtkObjectHandle_m, only: vtkObjectHandle
    use vtkRenderWindow_m, only: vtkRenderWindow
    implicit none
    private
    public :: vtkWindowToImageFilter

    ! The picture of a window as an image, for example for vtkPNGWriter.
    !
    ! - Update renders the window and copies its pixels. The optional argument is
    !   false if there is no picture: no window, a minimized window, or an image
    !   that is too large for the memory. The output is then empty.
    ! - The filter does not see changes of the scene. Call Modified before Update
    !   to get a new picture.
    ! - SetScale(n) or SetScale(nx, ny) makes the image larger than the window. The
    !   scene is rendered in parts, so the window needs a Render afterwards. Text,
    !   scalar bars and lines keep their size in pixels and look smaller.
    ! - RGB is the default. With RGBA the background is transparent, unless
    !   vtkRenderer%SetBackgroundAlpha changes it.
    ! - The default reads the front buffer, which is what the screen shows.
    ! - The output changes with the next Update. It stays valid after Delete.
    type, extends(vtkObjectHandle) :: vtkWindowToImageFilter
    contains
        procedure :: New => filter_new
        procedure :: SetInput => set_input
        procedure, private :: set_scale_both
        procedure, private :: set_scale_xy
        generic :: SetScale => set_scale_both, set_scale_xy
        procedure :: GetScale => get_scale
        procedure :: SetFixBoundary => set_fix_boundary
        procedure :: GetFixBoundary => get_fix_boundary
        procedure :: FixBoundaryOn => fix_boundary_on
        procedure :: FixBoundaryOff => fix_boundary_off
        procedure :: SetReadFrontBuffer => set_read_front_buffer
        procedure :: GetReadFrontBuffer => get_read_front_buffer
        procedure :: ReadFrontBufferOn => read_front_buffer_on
        procedure :: ReadFrontBufferOff => read_front_buffer_off
        procedure :: SetShouldRerender => set_should_rerender
        procedure :: GetShouldRerender => get_should_rerender
        procedure :: ShouldRerenderOn => should_rerender_on
        procedure :: ShouldRerenderOff => should_rerender_off
        procedure :: SetInputBufferTypeToRGB => set_rgb
        procedure :: SetInputBufferTypeToRGBA => set_rgba
        procedure :: GetInputBufferType => get_buffer_type
        procedure :: Update => filter_update
        procedure :: GetOutput => get_output
    end type

    interface
        function new_c() bind(c, name="vtkWindowToImageFilter_New") result(p)
            import :: c_ptr
            type(c_ptr) :: p
        end function
        subroutine set_input_c(p, window) bind(c, name="vtkWindowToImageFilter_SetInput")
            import :: c_ptr
            type(c_ptr), value :: p, window
        end subroutine
        subroutine set_scale_c(p, x, y) bind(c, name="vtkWindowToImageFilter_SetScale")
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int), value :: x, y
        end subroutine
        subroutine get_scale_c(p, scale) bind(c, name="vtkWindowToImageFilter_GetScale")
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int), intent(inout) :: scale(2)
        end subroutine
        subroutine set_fix_boundary_c(p, value) bind(c, name="vtkWindowToImageFilter_SetFixBoundary")
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int), value :: value
        end subroutine
        function get_fix_boundary_c(p) bind(c, name="vtkWindowToImageFilter_GetFixBoundary") result(value)
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int) :: value
        end function
        subroutine set_read_front_buffer_c(p, value) bind(c, name="vtkWindowToImageFilter_SetReadFrontBuffer")
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int), value :: value
        end subroutine
        function get_read_front_buffer_c(p) bind(c, name="vtkWindowToImageFilter_GetReadFrontBuffer") result(value)
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int) :: value
        end function
        subroutine set_should_rerender_c(p, value) bind(c, name="vtkWindowToImageFilter_SetShouldRerender")
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int), value :: value
        end subroutine
        function get_should_rerender_c(p) bind(c, name="vtkWindowToImageFilter_GetShouldRerender") result(value)
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int) :: value
        end function
        subroutine set_rgb_c(p) bind(c, name="vtkWindowToImageFilter_SetInputBufferTypeToRGB")
            import :: c_ptr
            type(c_ptr), value :: p
        end subroutine
        subroutine set_rgba_c(p) bind(c, name="vtkWindowToImageFilter_SetInputBufferTypeToRGBA")
            import :: c_ptr
            type(c_ptr), value :: p
        end subroutine
        function get_buffer_type_c(p) bind(c, name="vtkWindowToImageFilter_GetInputBufferType") result(value)
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int) :: value
        end function
        function update_c(p) bind(c, name="vtkWindowToImageFilter_Update") result(ok)
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int) :: ok
        end function
        function output_c(p) bind(c, name="vtkWindowToImageFilter_GetOutput") result(image)
            import :: c_ptr
            type(c_ptr), value :: p
            type(c_ptr) :: image
        end function
    end interface
contains
    subroutine filter_new(this)
        class(vtkWindowToImageFilter), intent(inout) :: this
        call this%AdoptInternalHandle(new_c())
    end subroutine

    subroutine set_input(this, window)
        class(vtkWindowToImageFilter), intent(inout) :: this
        class(vtkRenderWindow), intent(in) :: window
        if (c_associated(this%GetInternalHandle()) .and. c_associated(window%GetInternalHandle())) &
            call set_input_c(this%GetInternalHandle(), window%GetInternalHandle())
    end subroutine

    subroutine set_scale_both(this, scale)
        class(vtkWindowToImageFilter), intent(inout) :: this
        integer(ip), intent(in) :: scale
        call this%SetScale(scale, scale)
    end subroutine

    subroutine set_scale_xy(this, x, y)
        class(vtkWindowToImageFilter), intent(inout) :: this
        integer(ip), intent(in) :: x, y
        if (c_associated(this%GetInternalHandle())) &
            call set_scale_c(this%GetInternalHandle(), int(x, c_int), int(y, c_int))
    end subroutine

    subroutine get_scale(this, scale)
        class(vtkWindowToImageFilter), intent(in) :: this
        integer(ip), intent(out) :: scale(2)
        integer(c_int) :: current(2)
        current = 0_c_int
        if (c_associated(this%GetInternalHandle())) call get_scale_c(this%GetInternalHandle(), current)
        scale = int(current, ip)
    end subroutine

    subroutine set_fix_boundary(this, value)
        class(vtkWindowToImageFilter), intent(inout) :: this
        logical, intent(in) :: value
        if (c_associated(this%GetInternalHandle())) &
            call set_fix_boundary_c(this%GetInternalHandle(), merge(1_c_int, 0_c_int, value))
    end subroutine

    logical function get_fix_boundary(this) result(value)
        class(vtkWindowToImageFilter), intent(in) :: this
        value = .false.
        if (c_associated(this%GetInternalHandle())) value = get_fix_boundary_c(this%GetInternalHandle()) /= 0_c_int
    end function

    subroutine fix_boundary_on(this)
        class(vtkWindowToImageFilter), intent(inout) :: this
        call this%SetFixBoundary(.true.)
    end subroutine

    subroutine fix_boundary_off(this)
        class(vtkWindowToImageFilter), intent(inout) :: this
        call this%SetFixBoundary(.false.)
    end subroutine

    subroutine set_read_front_buffer(this, value)
        class(vtkWindowToImageFilter), intent(inout) :: this
        logical, intent(in) :: value
        if (c_associated(this%GetInternalHandle())) &
            call set_read_front_buffer_c(this%GetInternalHandle(), merge(1_c_int, 0_c_int, value))
    end subroutine

    logical function get_read_front_buffer(this) result(value)
        class(vtkWindowToImageFilter), intent(in) :: this
        value = .false.
        if (c_associated(this%GetInternalHandle())) value = get_read_front_buffer_c(this%GetInternalHandle()) /= 0_c_int
    end function

    subroutine read_front_buffer_on(this)
        class(vtkWindowToImageFilter), intent(inout) :: this
        call this%SetReadFrontBuffer(.true.)
    end subroutine

    subroutine read_front_buffer_off(this)
        class(vtkWindowToImageFilter), intent(inout) :: this
        call this%SetReadFrontBuffer(.false.)
    end subroutine

    subroutine set_should_rerender(this, value)
        class(vtkWindowToImageFilter), intent(inout) :: this
        logical, intent(in) :: value
        if (c_associated(this%GetInternalHandle())) &
            call set_should_rerender_c(this%GetInternalHandle(), merge(1_c_int, 0_c_int, value))
    end subroutine

    logical function get_should_rerender(this) result(value)
        class(vtkWindowToImageFilter), intent(in) :: this
        value = .false.
        if (c_associated(this%GetInternalHandle())) value = get_should_rerender_c(this%GetInternalHandle()) /= 0_c_int
    end function

    subroutine should_rerender_on(this)
        class(vtkWindowToImageFilter), intent(inout) :: this
        call this%SetShouldRerender(.true.)
    end subroutine

    subroutine should_rerender_off(this)
        class(vtkWindowToImageFilter), intent(inout) :: this
        call this%SetShouldRerender(.false.)
    end subroutine

    subroutine set_rgb(this)
        class(vtkWindowToImageFilter), intent(inout) :: this
        if (c_associated(this%GetInternalHandle())) call set_rgb_c(this%GetInternalHandle())
    end subroutine

    subroutine set_rgba(this)
        class(vtkWindowToImageFilter), intent(inout) :: this
        if (c_associated(this%GetInternalHandle())) call set_rgba_c(this%GetInternalHandle())
    end subroutine

    ! 3 is RGB and 4 is RGBA.
    integer(ip) function get_buffer_type(this) result(value)
        class(vtkWindowToImageFilter), intent(in) :: this
        value = 0_ip
        if (c_associated(this%GetInternalHandle())) value = int(get_buffer_type_c(this%GetInternalHandle()), ip)
    end function

    subroutine filter_update(this, ok)
        class(vtkWindowToImageFilter), intent(inout) :: this
        logical, optional, intent(out) :: ok
        logical :: success
        success = .false.
        if (c_associated(this%GetInternalHandle())) success = update_c(this%GetInternalHandle()) /= 0_c_int
        if (present(ok)) ok = success
    end subroutine

    subroutine get_output(this, image)
        class(vtkWindowToImageFilter), intent(in) :: this
        type(vtkImageData), intent(inout) :: image
        call image%Delete()
        image%kind = 1_c_int
        if (c_associated(this%GetInternalHandle())) call image%AdoptInternalHandle(output_c(this%GetInternalHandle()))
    end subroutine
end module
