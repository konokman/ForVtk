module vtkRenderer_m
    use iso_c_binding, only: c_double, c_ptr, c_int, c_bool, c_associated
    use vtk_precision_m, only: rp, ip
    use vtkObjectHandle_m, only: vtkObjectHandle
    use vtkCamera_m, only: vtkCamera
    use vtkAxisActor2D_m, only: vtkAxisActor2D
    use vtkAxesActor_m, only: vtkAxesActor
    use vtkActor_m, only: vtkActor
    use vtkScalarBarActor_m, only: vtkScalarBarActor
    implicit none
    private
    public :: vtkRenderer
    integer(ip), parameter, public :: VTK_GRADIENT_VERTICAL = 0_ip
    integer(ip), parameter, public :: VTK_GRADIENT_HORIZONTAL = 1_ip
    integer(ip), parameter, public :: VTK_GRADIENT_RADIAL_VIEWPORT_FARTHEST_SIDE = 2_ip
    integer(ip), parameter, public :: VTK_GRADIENT_RADIAL_VIEWPORT_FARTHEST_CORNER = 3_ip
    type, extends(vtkObjectHandle) :: vtkRenderer
    contains
        procedure, private :: set_background
        procedure, private :: set_background_array
        generic, public :: SetBackground => set_background, set_background_array
        procedure :: GetBackground => get_background
        procedure, private :: set_background2
        procedure, private :: set_background2_array
        generic, public :: SetBackground2 => set_background2, set_background2_array
        procedure :: GetBackground2 => get_background2
        procedure :: SetGradientBackground => set_gradient_background
        procedure :: GetGradientBackground => get_gradient_background
        procedure :: GradientBackgroundOn => gradient_background_on
        procedure :: GradientBackgroundOff => gradient_background_off
        procedure :: SetDitherGradient => set_dither_gradient
        procedure :: GetDitherGradient => get_dither_gradient
        procedure :: DitherGradientOn => dither_gradient_on
        procedure :: DitherGradientOff => dither_gradient_off
        procedure :: SetGradientMode => set_gradient_mode
        procedure :: GetGradientMode => get_gradient_mode
        procedure :: SetBackgroundAlpha => set_background_alpha
        procedure :: GetBackgroundAlpha => get_background_alpha
        procedure :: GetBackgroundAlphaMinValue => get_background_alpha_min_value
        procedure :: GetBackgroundAlphaMaxValue => get_background_alpha_max_value
        procedure :: New => make
        procedure, private :: add_bar, add_axis2d
        generic, public :: AddActor2D => add_bar, add_axis2d
        procedure, private :: add
        procedure, private :: add_axes
        generic, public :: AddActor => add, add_axes
        procedure, private :: remove
        procedure, private :: remove_axes
        generic, public :: RemoveActor => remove, remove_axes
        ! Same classes as AddActor2D. An actor that is not in the renderer is ignored.
        procedure, private :: remove_bar, remove_axis2d
        generic, public :: RemoveActor2D => remove_bar, remove_axis2d
        procedure :: SetViewport => set_viewport
        procedure :: GetActiveCamera => get_active_camera
        procedure :: ResetCameraClippingRange => reset_clipping_range
        procedure :: ResetCamera => reset_camera
        procedure :: ForVtkGetActorCount => count
    end type
    interface
        subroutine add_axis2d_c(r,a) bind(c,name="vtkRenderer_AddAxisActor2D")
            import c_ptr
            type(c_ptr), value :: r,a
        end subroutine
        function active_camera_c(p) bind(c, name="vtkRenderer_GetActiveCamera") result(c)
            import c_ptr
            type(c_ptr), value :: p
            type(c_ptr) :: c
        end function
        subroutine viewport_c(p,x0,y0,x1,y1) bind(c,name="vtkRenderer_SetViewport")
            import c_ptr, c_double
            type(c_ptr), value :: p
            real(c_double), value :: x0,y0,x1,y1
        end subroutine
        function make_c() bind(c,name='fv_renderer_new') result(p)
            import c_ptr
            type(c_ptr) :: p
        end function
        subroutine add_axes_c(r,a) bind(c,name='vtkRenderer_AddAxesActor')
            import c_ptr
            type(c_ptr), value :: r,a
        end subroutine
        subroutine add_c(r,a) bind(c,name='fv_renderer_add_actor')
            import c_ptr
            type(c_ptr), value :: r,a
        end subroutine
        function count_c(r) bind(c,name='fv_renderer_actor_count') result(n)
            import c_ptr,c_int
            type(c_ptr), value :: r
            integer(c_int) :: n
        end function
        subroutine reset_camera_c(r) bind(c,name='fv_renderer_reset_camera')
            import c_ptr
            type(c_ptr), value :: r
        end subroutine
        subroutine set_background_c(r,x,y,z) bind(c,name='vtkRenderer_SetBackground')
            import c_ptr,c_double
            type(c_ptr), value :: r
            real(c_double), value :: x,y,z
        end subroutine
        subroutine add_bar_c(r,b) bind(c,name='fv_c2_renderer_bar')
            import c_ptr
            type(c_ptr),value :: r,b
        end subroutine
        subroutine get_background_c(p,rgb) bind(c,name='vtkRenderer_GetBackground')
            import c_ptr, c_double
            type(c_ptr), value :: p
            real(c_double), intent(out) :: rgb(3)
        end subroutine
        subroutine set_background2_c(p,r,g,b) bind(c,name='vtkRenderer_SetBackground2')
            import c_ptr, c_double
            type(c_ptr), value :: p
            real(c_double), value :: r,g,b
        end subroutine
        subroutine get_background2_c(p,rgb) bind(c,name='vtkRenderer_GetBackground2')
            import c_ptr, c_double
            type(c_ptr), value :: p
            real(c_double), intent(out) :: rgb(3)
        end subroutine
        subroutine set_gradient_background_c(p, value) bind(c,name='vtkRenderer_SetGradientBackground_Int')
            import c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int), value :: value
        end subroutine
        function get_gradient_background_c(p) bind(c,name='vtkRenderer_GetGradientBackground') result(value)
            import c_ptr, c_bool
            type(c_ptr), value :: p
            logical(c_bool) :: value
        end function
        subroutine gradient_background_on_c(p) bind(c,name='vtkRenderer_GradientBackgroundOn')
            import c_ptr
            type(c_ptr), value :: p
        end subroutine
        subroutine gradient_background_off_c(p) bind(c,name='vtkRenderer_GradientBackgroundOff')
            import c_ptr
            type(c_ptr), value :: p
        end subroutine
        subroutine set_dither_gradient_c(p, value) bind(c,name='vtkRenderer_SetDitherGradient_Int')
            import c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int), value :: value
        end subroutine
        function get_dither_gradient_c(p) bind(c,name='vtkRenderer_GetDitherGradient') result(value)
            import c_ptr, c_bool
            type(c_ptr), value :: p
            logical(c_bool) :: value
        end function
        subroutine dither_gradient_on_c(p) bind(c,name='vtkRenderer_DitherGradientOn')
            import c_ptr
            type(c_ptr), value :: p
        end subroutine
        subroutine dither_gradient_off_c(p) bind(c,name='vtkRenderer_DitherGradientOff')
            import c_ptr
            type(c_ptr), value :: p
        end subroutine
        subroutine set_gradient_mode_c(p, value) bind(c,name='vtkRenderer_SetGradientMode')
            import c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int), value :: value
        end subroutine
        function get_gradient_mode_c(p) bind(c,name='vtkRenderer_GetGradientMode') result(value)
            import c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int) :: value
        end function
        subroutine set_background_alpha_c(p, value) bind(c,name='vtkRenderer_SetBackgroundAlpha')
            import c_ptr, c_double
            type(c_ptr), value :: p
            real(c_double), value :: value
        end subroutine
        function get_background_alpha_c(p) &
            bind(c,name='vtkRenderer_GetBackgroundAlpha') result(value)
            import c_ptr, c_double
            type(c_ptr), value :: p
            real(c_double) :: value
        end function
        function get_background_alpha_min_value_c(p) &
            bind(c,name='vtkRenderer_GetBackgroundAlphaMinValue') result(value)
            import c_ptr, c_double
            type(c_ptr), value :: p
            real(c_double) :: value
        end function
        function get_background_alpha_max_value_c(p) &
            bind(c,name='vtkRenderer_GetBackgroundAlphaMaxValue') result(value)
            import c_ptr, c_double
            type(c_ptr), value :: p
            real(c_double) :: value
        end function
        subroutine reset_clipping_range_c(p) bind(c,name="vtkRenderer_ResetCameraClippingRange")
            import c_ptr
            type(c_ptr), value :: p
        end subroutine
        subroutine remove_c(r, a) bind(c, name="vtkRenderer_RemoveActor")
            import :: c_ptr
            type(c_ptr), value :: r, a
        end subroutine
        subroutine remove_actor2d_c(r, a) bind(c, name="vtkRenderer_RemoveActor2D")
            import :: c_ptr
            type(c_ptr), value :: r, a
        end subroutine
    end interface
contains
    subroutine set_viewport(this,x0,y0,x1,y1)
        class(vtkRenderer), intent(inout) :: this
        real(rp), intent(in) :: x0,y0,x1,y1

        if (c_associated(this%GetInternalHandle())) then
            call viewport_c(this%GetInternalHandle(),real(x0,c_double),real(y0,c_double), &
                            real(x1,c_double),real(y1,c_double))
        end if
    end subroutine
    subroutine make(this)
        class(vtkRenderer), intent(inout) :: this
        call this%AdoptInternalHandle(make_c())
    end subroutine
    subroutine add_axes(this, actor)
        class(vtkRenderer), intent(inout) :: this
        type(vtkAxesActor), intent(in) :: actor
        if (c_associated(this%GetInternalHandle()) .and. c_associated(actor%GetInternalHandle())) &
            call add_axes_c(this%GetInternalHandle(),actor%GetInternalHandle())
    end subroutine
    subroutine add(this, actor)
        class(vtkRenderer), intent(inout) :: this
        class(vtkActor), intent(in) :: actor
        if (c_associated(this%GetInternalHandle()) .and. c_associated(actor%GetInternalHandle())) &
            call add_c(this%GetInternalHandle(), actor%GetInternalHandle())
    end subroutine
    integer function count(this)
        class(vtkRenderer), intent(in) :: this
        count = -1
        if (c_associated(this%GetInternalHandle())) count = count_c(this%GetInternalHandle())
    end function
    subroutine reset_camera(this)
        class(vtkRenderer), intent(inout) :: this
        if (c_associated(this%GetInternalHandle())) call reset_camera_c(this%GetInternalHandle())
    end subroutine
    subroutine set_background(this,r,g,b)
        class(vtkRenderer), intent(inout) :: this
        real(rp), intent(in) :: r,g,b

        if (c_associated(this%GetInternalHandle())) then
            call set_background_c(this%GetInternalHandle(), &
                real(r,c_double), real(g,c_double), real(b,c_double))
        end if
    end subroutine

    subroutine set_background_array(this,rgb)
        class(vtkRenderer), intent(inout) :: this
        real(rp), intent(in) :: rgb(3)

        call this%set_background(rgb(1),rgb(2),rgb(3))
    end subroutine

    function get_background(this) result(rgb)
        class(vtkRenderer), intent(in) :: this
        real(rp) :: rgb(3)
        real(c_double) :: native_rgb(3)

        native_rgb = 0.0_c_double
        if (c_associated(this%GetInternalHandle())) then
            call get_background_c(this%GetInternalHandle(),native_rgb)
        end if
        rgb = real(native_rgb,rp)
    end function

    subroutine set_background2(this,r,g,b)
        class(vtkRenderer), intent(inout) :: this
        real(rp), intent(in) :: r,g,b

        if (c_associated(this%GetInternalHandle())) then
            call set_background2_c(this%GetInternalHandle(), &
                real(r,c_double), real(g,c_double), real(b,c_double))
        end if
    end subroutine

    subroutine set_background2_array(this,rgb)
        class(vtkRenderer), intent(inout) :: this
        real(rp), intent(in) :: rgb(3)

        call this%set_background2(rgb(1),rgb(2),rgb(3))
    end subroutine

    function get_background2(this) result(rgb)
        class(vtkRenderer), intent(in) :: this
        real(rp) :: rgb(3)
        real(c_double) :: native_rgb(3)

        native_rgb = 0.0_c_double
        if (c_associated(this%GetInternalHandle())) then
            call get_background2_c(this%GetInternalHandle(),native_rgb)
        end if
        rgb = real(native_rgb,rp)
    end function

    subroutine set_gradient_background(this, value)
        class(vtkRenderer), intent(inout) :: this
        logical, intent(in) :: value

        if (c_associated(this%GetInternalHandle())) then
            call set_gradient_background_c(this%GetInternalHandle(), merge(1_c_int, 0_c_int, value))
        end if
    end subroutine

    function get_gradient_background(this) result(value)
        class(vtkRenderer), intent(in) :: this
        logical :: value

        value = .false.
        if (c_associated(this%GetInternalHandle())) then
            value = logical(get_gradient_background_c(this%GetInternalHandle()))
        end if
    end function

    subroutine gradient_background_on(this)
        class(vtkRenderer), intent(inout) :: this

        if (c_associated(this%GetInternalHandle())) then
            call gradient_background_on_c(this%GetInternalHandle())
        end if
    end subroutine

    subroutine gradient_background_off(this)
        class(vtkRenderer), intent(inout) :: this

        if (c_associated(this%GetInternalHandle())) then
            call gradient_background_off_c(this%GetInternalHandle())
        end if
    end subroutine

    subroutine set_dither_gradient(this, value)
        class(vtkRenderer), intent(inout) :: this
        logical, intent(in) :: value

        if (c_associated(this%GetInternalHandle())) then
            call set_dither_gradient_c(this%GetInternalHandle(), merge(1_c_int, 0_c_int, value))
        end if
    end subroutine

    function get_dither_gradient(this) result(value)
        class(vtkRenderer), intent(in) :: this
        logical :: value

        value = .false.
        if (c_associated(this%GetInternalHandle())) then
            value = logical(get_dither_gradient_c(this%GetInternalHandle()))
        end if
    end function

    subroutine dither_gradient_on(this)
        class(vtkRenderer), intent(inout) :: this

        if (c_associated(this%GetInternalHandle())) then
            call dither_gradient_on_c(this%GetInternalHandle())
        end if
    end subroutine

    subroutine dither_gradient_off(this)
        class(vtkRenderer), intent(inout) :: this

        if (c_associated(this%GetInternalHandle())) then
            call dither_gradient_off_c(this%GetInternalHandle())
        end if
    end subroutine

    subroutine set_gradient_mode(this, value)
        class(vtkRenderer), intent(inout) :: this
        integer(ip), intent(in) :: value

        if (value < 0_ip .or. value > 3_ip) return
        if (c_associated(this%GetInternalHandle())) then
            call set_gradient_mode_c(this%GetInternalHandle(), int(value,c_int))
        end if
    end subroutine

    function get_gradient_mode(this) result(value)
        class(vtkRenderer), intent(in) :: this
        integer(ip) :: value

        value = -1_ip
        if (c_associated(this%GetInternalHandle())) then
            value = int(get_gradient_mode_c(this%GetInternalHandle()),ip)
        end if
    end function

    subroutine set_background_alpha(this, value)
        class(vtkRenderer), intent(inout) :: this
        real(rp), intent(in) :: value

        if (c_associated(this%GetInternalHandle())) then
            call set_background_alpha_c(this%GetInternalHandle(), real(value,c_double))
        end if
    end subroutine

    function get_background_alpha(this) result(value)
        class(vtkRenderer), intent(in) :: this
        real(rp) :: value

        value = 0.0_rp
        if (c_associated(this%GetInternalHandle())) then
            value = real(get_background_alpha_c(this%GetInternalHandle()),rp)
        end if
    end function

    function get_background_alpha_min_value(this) result(value)
        class(vtkRenderer), intent(in) :: this
        real(rp) :: value

        value = 0.0_rp
        if (c_associated(this%GetInternalHandle())) then
            value = real(get_background_alpha_min_value_c(this%GetInternalHandle()),rp)
        end if
    end function

    function get_background_alpha_max_value(this) result(value)
        class(vtkRenderer), intent(in) :: this
        real(rp) :: value

        value = 0.0_rp
        if (c_associated(this%GetInternalHandle())) then
            value = real(get_background_alpha_max_value_c(this%GetInternalHandle()),rp)
        end if
    end function

    subroutine add_bar(this,bar)
        class(vtkRenderer),intent(inout) :: this
        type(vtkScalarBarActor),intent(in) :: bar
        if(c_associated(this%GetInternalHandle())) call add_bar_c(this%GetInternalHandle(),bar%GetInternalHandle())
    end subroutine
    subroutine get_active_camera(this,camera)
        class(vtkRenderer), intent(in) :: this
        type(vtkCamera), intent(inout) :: camera
        call camera%Delete()
        if (c_associated(this%GetInternalHandle())) &
            call camera%AdoptInternalHandle(active_camera_c(this%GetInternalHandle()))
    end subroutine
    subroutine add_axis2d(this,axis)
        class(vtkRenderer), intent(inout) :: this
        type(vtkAxisActor2D), intent(in) :: axis
        if (c_associated(this%GetInternalHandle())) &
            call add_axis2d_c(this%GetInternalHandle(),axis%GetInternalHandle())
    end subroutine
    subroutine reset_clipping_range(this)
        class(vtkRenderer), intent(inout) :: this
        if (c_associated(this%GetInternalHandle())) &
            call reset_clipping_range_c(this%GetInternalHandle())
    end subroutine

    subroutine remove(this, actor)
        class(vtkRenderer), intent(inout) :: this
        class(vtkActor), intent(in) :: actor
        if (c_associated(this%GetInternalHandle()) .and. c_associated(actor%GetInternalHandle())) &
            call remove_c(this%GetInternalHandle(), actor%GetInternalHandle())
    end subroutine

    subroutine remove_bar(this, bar)
        class(vtkRenderer), intent(inout) :: this
        type(vtkScalarBarActor), intent(in) :: bar
        if (c_associated(this%GetInternalHandle()) .and. c_associated(bar%GetInternalHandle())) &
            call remove_actor2d_c(this%GetInternalHandle(), bar%GetInternalHandle())
    end subroutine

    subroutine remove_axis2d(this, axis)
        class(vtkRenderer), intent(inout) :: this
        type(vtkAxisActor2D), intent(in) :: axis
        if (c_associated(this%GetInternalHandle()) .and. c_associated(axis%GetInternalHandle())) &
            call remove_actor2d_c(this%GetInternalHandle(), axis%GetInternalHandle())
    end subroutine

    subroutine remove_axes(this, actor)
        class(vtkRenderer), intent(inout) :: this
        type(vtkAxesActor), intent(in) :: actor
        if (c_associated(this%GetInternalHandle()) .and. c_associated(actor%GetInternalHandle())) &
            call remove_c(this%GetInternalHandle(), actor%GetInternalHandle())
    end subroutine
end module
