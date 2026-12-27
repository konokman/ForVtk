module vtkRenderWindow_m
    use vtk_precision_m, only: ip
    use iso_c_binding, only: c_ptr, c_int, c_char, c_null_char, c_associated
    use vtkObjectHandle_m, only: vtkObjectHandle
    use vtkRenderer_m, only: vtkRenderer
    implicit none
    private
    public :: vtkRenderWindow
    type, extends(vtkObjectHandle) :: vtkRenderWindow
    contains
        procedure :: New => make
        procedure :: AddRenderer => add
        procedure :: ForVtkGetRendererCount => count
        procedure :: SetOffScreenRendering => offscreen
        procedure :: Render => render
        procedure :: SetSize => set_size
        ! Width and height of the drawing area in pixels, without the frame. If
        ! the window is open, this is its present size. 0 if it is minimized.
        procedure :: GetSize => get_size
        procedure :: SetWindowName => set_window_name
    end type
    interface
        function make_c() bind(c,name='fv_render_window_new') result(p)
            import c_ptr
            type(c_ptr) :: p
        end function
        subroutine add_c(w,r) bind(c,name='fv_render_window_add_renderer')
            import c_ptr
            type(c_ptr), value :: w,r
        end subroutine
        function count_c(w) bind(c,name='fv_render_window_renderer_count') result(n)
            import c_ptr,c_int
            type(c_ptr), value :: w
            integer(c_int) :: n
        end function
        subroutine offscreen_c(w,on) bind(c,name='fv_render_window_offscreen')
            import c_ptr,c_int
            type(c_ptr), value :: w
            integer(c_int), value :: on
        end subroutine
        subroutine render_c(w) bind(c,name='fv_render_window_render')
            import c_ptr
            type(c_ptr), value :: w
        end subroutine
        subroutine set_size_c(w,x,y) bind(c,name='vtkRenderWindow_SetSize')
            import c_ptr,c_int
            type(c_ptr), value :: w
            integer(c_int), value :: x,y
        end subroutine
        subroutine get_size_c(w,size) bind(c,name='vtkRenderWindow_GetSize')
            import c_ptr,c_int
            type(c_ptr), value :: w
            integer(c_int), intent(out) :: size(2)
        end subroutine
        subroutine set_window_name_c(w,s) bind(c,name='vtkRenderWindow_SetWindowName')
            import c_ptr,c_char
            type(c_ptr), value :: w
            character(c_char), intent(in) :: s(*)
        end subroutine
    end interface
contains
    subroutine make(this)
        class(vtkRenderWindow), intent(inout) :: this
        call this%AdoptInternalHandle(make_c())
    end subroutine
    subroutine add(this, renderer)
        class(vtkRenderWindow), intent(inout) :: this
        type(vtkRenderer), intent(in) :: renderer
        if (c_associated(this%GetInternalHandle()) .and. c_associated(renderer%GetInternalHandle())) &
            call add_c(this%GetInternalHandle(), renderer%GetInternalHandle())
    end subroutine
    integer(ip) function count(this)
        class(vtkRenderWindow), intent(in) :: this
        count = -1
        if (c_associated(this%GetInternalHandle())) count = int(count_c(this%GetInternalHandle()), ip)
    end function
    subroutine offscreen(this, enabled)
        class(vtkRenderWindow), intent(inout) :: this
        logical, intent(in) :: enabled
        if (c_associated(this%GetInternalHandle())) call offscreen_c(this%GetInternalHandle(), merge(1,0,enabled))
    end subroutine
    subroutine render(this)
        class(vtkRenderWindow), intent(inout) :: this
        if (c_associated(this%GetInternalHandle())) call render_c(this%GetInternalHandle())
    end subroutine
    subroutine set_size(this,width,height)
        class(vtkRenderWindow), intent(inout) :: this
        integer(ip), intent(in) :: width,height
        if (c_associated(this%GetInternalHandle())) call set_size_c(this%GetInternalHandle(),int(width,c_int),int(height,c_int))
    end subroutine
    subroutine get_size(this,size)
        class(vtkRenderWindow), intent(in) :: this
        integer(ip), intent(out) :: size(2)
        integer(c_int) :: tmp(2)
        call get_size_c(this%GetInternalHandle(),tmp)
        size = int(tmp,ip)
    end subroutine
    subroutine set_window_name(this,name)
        class(vtkRenderWindow), intent(inout) :: this
        character(*), intent(in) :: name
        if (c_associated(this%GetInternalHandle())) call set_window_name_c(this%GetInternalHandle(),name//c_null_char)
    end subroutine
end module
