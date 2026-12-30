module vtkArrowSource_m
    use iso_c_binding, only: c_ptr, c_associated, c_int, c_double
    use vtk_precision_m, only: ip, rp
    use vtkObjectHandle_m, only: vtkObjectHandle
    use vtkPolyData_m, only: vtkPolyData
    implicit none
    private
    public :: vtkArrowSource

    ! An arrow of length 1 along +x, for example as the source of vtkGlyph3D.
    !
    ! - It starts at the origin. SetArrowOriginToCenter puts its middle there.
    !   GetArrowOrigin: 0 default, 1 center. InvertOn puts the tip at the origin.
    ! - Limits of VTK: TipLength 0 to 1, TipRadius 0 to 10, ShaftRadius 0 to 5,
    !   TipResolution 1 to 128, ShaftResolution 3 to 128.
    ! - Call Update before GetOutput. Its optional argument is false for a value
    !   that is not finite.
    type, extends(vtkObjectHandle) :: vtkArrowSource
    contains
        procedure :: New => filter_new
        procedure :: Update => filter_update
        procedure :: GetOutput => filter_get_output
        procedure :: SetTipLength => set_tip_length
        procedure :: GetTipLength => get_tip_length
        procedure :: SetTipRadius => set_tip_radius
        procedure :: GetTipRadius => get_tip_radius
        procedure :: SetTipResolution => set_tip_resolution
        procedure :: GetTipResolution => get_tip_resolution
        procedure :: SetShaftRadius => set_shaft_radius
        procedure :: GetShaftRadius => get_shaft_radius
        procedure :: SetShaftResolution => set_shaft_resolution
        procedure :: GetShaftResolution => get_shaft_resolution
        procedure :: SetInvert => set_invert
        procedure :: GetInvert => get_invert
        procedure :: InvertOn => invert_on
        procedure :: InvertOff => invert_off
        procedure :: SetArrowOriginToDefault => set_arrow_origin_default
        procedure :: SetArrowOriginToCenter => set_arrow_origin_center
        procedure :: GetArrowOrigin => get_arrow_origin
    end type

    interface
        function new_c() bind(c, name="vtkArrowSource_New") result(p)
            import :: c_ptr
            type(c_ptr) :: p
        end function
        function update_c(p) bind(c, name="vtkArrowSource_Update") result(ok)
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int) :: ok
        end function
        function output_c(p) bind(c, name="vtkArrowSource_GetOutput") result(data)
            import :: c_ptr
            type(c_ptr), value :: p
            type(c_ptr) :: data
        end function
        subroutine set_tip_length_c(p, value) bind(c, name="vtkArrowSource_SetTipLength")
            import :: c_ptr, c_double
            type(c_ptr), value :: p
            real(c_double), value :: value
        end subroutine
        function get_tip_length_c(p) bind(c, name="vtkArrowSource_GetTipLength") result(value)
            import :: c_ptr, c_double
            type(c_ptr), value :: p
            real(c_double) :: value
        end function
        subroutine set_tip_radius_c(p, value) bind(c, name="vtkArrowSource_SetTipRadius")
            import :: c_ptr, c_double
            type(c_ptr), value :: p
            real(c_double), value :: value
        end subroutine
        function get_tip_radius_c(p) bind(c, name="vtkArrowSource_GetTipRadius") result(value)
            import :: c_ptr, c_double
            type(c_ptr), value :: p
            real(c_double) :: value
        end function
        subroutine set_tip_resolution_c(p, value) bind(c, name="vtkArrowSource_SetTipResolution")
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int), value :: value
        end subroutine
        function get_tip_resolution_c(p) bind(c, name="vtkArrowSource_GetTipResolution") result(value)
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int) :: value
        end function
        subroutine set_shaft_radius_c(p, value) bind(c, name="vtkArrowSource_SetShaftRadius")
            import :: c_ptr, c_double
            type(c_ptr), value :: p
            real(c_double), value :: value
        end subroutine
        function get_shaft_radius_c(p) bind(c, name="vtkArrowSource_GetShaftRadius") result(value)
            import :: c_ptr, c_double
            type(c_ptr), value :: p
            real(c_double) :: value
        end function
        subroutine set_shaft_resolution_c(p, value) bind(c, name="vtkArrowSource_SetShaftResolution")
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int), value :: value
        end subroutine
        function get_shaft_resolution_c(p) bind(c, name="vtkArrowSource_GetShaftResolution") result(value)
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int) :: value
        end function
        subroutine set_invert_c(p, value) bind(c, name="vtkArrowSource_SetInvert")
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int), value :: value
        end subroutine
        function get_invert_c(p) bind(c, name="vtkArrowSource_GetInvert") result(value)
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int) :: value
        end function
        subroutine set_arrow_origin_default_c(p) bind(c, name="vtkArrowSource_SetArrowOriginToDefault")
            import :: c_ptr
            type(c_ptr), value :: p
        end subroutine
        subroutine set_arrow_origin_center_c(p) bind(c, name="vtkArrowSource_SetArrowOriginToCenter")
            import :: c_ptr
            type(c_ptr), value :: p
        end subroutine
        function get_arrow_origin_c(p) bind(c, name="vtkArrowSource_GetArrowOrigin") result(value)
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int) :: value
        end function
    end interface
contains
    subroutine filter_new(this)
        class(vtkArrowSource), intent(inout) :: this
        call this%AdoptInternalHandle(new_c())
    end subroutine

    subroutine filter_update(this, ok)
        class(vtkArrowSource), intent(inout) :: this
        logical, optional, intent(out) :: ok
        logical :: success
        success = .false.
        if (c_associated(this%GetInternalHandle())) success = update_c(this%GetInternalHandle()) /= 0_c_int
        if (present(ok)) ok = success
    end subroutine

    subroutine filter_get_output(this, data)
        class(vtkArrowSource), intent(in) :: this
        type(vtkPolyData), intent(inout) :: data
        call data%Delete()
        if (c_associated(this%GetInternalHandle())) call data%AdoptInternalHandle(output_c(this%GetInternalHandle()))
    end subroutine

    subroutine set_tip_length(this, value)
        class(vtkArrowSource), intent(inout) :: this
        real(rp), intent(in) :: value
        if (c_associated(this%GetInternalHandle())) call set_tip_length_c(this%GetInternalHandle(), real(value, c_double))
    end subroutine

    real(rp) function get_tip_length(this) result(value)
        class(vtkArrowSource), intent(in) :: this
        value = 0._rp
        if (c_associated(this%GetInternalHandle())) value = real(get_tip_length_c(this%GetInternalHandle()), rp)
    end function

    subroutine set_tip_radius(this, value)
        class(vtkArrowSource), intent(inout) :: this
        real(rp), intent(in) :: value
        if (c_associated(this%GetInternalHandle())) call set_tip_radius_c(this%GetInternalHandle(), real(value, c_double))
    end subroutine

    real(rp) function get_tip_radius(this) result(value)
        class(vtkArrowSource), intent(in) :: this
        value = 0._rp
        if (c_associated(this%GetInternalHandle())) value = real(get_tip_radius_c(this%GetInternalHandle()), rp)
    end function

    subroutine set_tip_resolution(this, value)
        class(vtkArrowSource), intent(inout) :: this
        integer(ip), intent(in) :: value
        if (c_associated(this%GetInternalHandle())) call set_tip_resolution_c(this%GetInternalHandle(), int(value, c_int))
    end subroutine

    integer(ip) function get_tip_resolution(this) result(value)
        class(vtkArrowSource), intent(in) :: this
        value = 0_ip
        if (c_associated(this%GetInternalHandle())) value = int(get_tip_resolution_c(this%GetInternalHandle()), ip)
    end function

    subroutine set_shaft_radius(this, value)
        class(vtkArrowSource), intent(inout) :: this
        real(rp), intent(in) :: value
        if (c_associated(this%GetInternalHandle())) call set_shaft_radius_c(this%GetInternalHandle(), real(value, c_double))
    end subroutine

    real(rp) function get_shaft_radius(this) result(value)
        class(vtkArrowSource), intent(in) :: this
        value = 0._rp
        if (c_associated(this%GetInternalHandle())) value = real(get_shaft_radius_c(this%GetInternalHandle()), rp)
    end function

    subroutine set_shaft_resolution(this, value)
        class(vtkArrowSource), intent(inout) :: this
        integer(ip), intent(in) :: value
        if (c_associated(this%GetInternalHandle())) call set_shaft_resolution_c(this%GetInternalHandle(), int(value, c_int))
    end subroutine

    integer(ip) function get_shaft_resolution(this) result(value)
        class(vtkArrowSource), intent(in) :: this
        value = 0_ip
        if (c_associated(this%GetInternalHandle())) value = int(get_shaft_resolution_c(this%GetInternalHandle()), ip)
    end function

    subroutine set_invert(this, value)
        class(vtkArrowSource), intent(inout) :: this
        logical, intent(in) :: value
        if (c_associated(this%GetInternalHandle())) call set_invert_c(this%GetInternalHandle(), merge(1_c_int, 0_c_int, value))
    end subroutine

    logical function get_invert(this) result(value)
        class(vtkArrowSource), intent(in) :: this
        value = .false.
        if (c_associated(this%GetInternalHandle())) value = get_invert_c(this%GetInternalHandle()) /= 0_c_int
    end function

    subroutine invert_on(this)
        class(vtkArrowSource), intent(inout) :: this
        call this%SetInvert(.true.)
    end subroutine

    subroutine invert_off(this)
        class(vtkArrowSource), intent(inout) :: this
        call this%SetInvert(.false.)
    end subroutine

    subroutine set_arrow_origin_default(this)
        class(vtkArrowSource), intent(inout) :: this
        if (c_associated(this%GetInternalHandle())) call set_arrow_origin_default_c(this%GetInternalHandle())
    end subroutine

    subroutine set_arrow_origin_center(this)
        class(vtkArrowSource), intent(inout) :: this
        if (c_associated(this%GetInternalHandle())) call set_arrow_origin_center_c(this%GetInternalHandle())
    end subroutine

    integer(ip) function get_arrow_origin(this) result(value)
        class(vtkArrowSource), intent(in) :: this
        value = 0_ip
        if (c_associated(this%GetInternalHandle())) value = int(get_arrow_origin_c(this%GetInternalHandle()), ip)
    end function
end module
