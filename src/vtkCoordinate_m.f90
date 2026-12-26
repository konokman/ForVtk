module vtkCoordinate_m
    use iso_c_binding, only: c_ptr, c_associated, c_int, c_double
    use vtkObjectHandle_m, only: vtkObjectHandle
    use vtk_precision_m, only: ip, rp
    implicit none
    private
    public :: vtkCoordinate

    ! A position and the coordinate system it is given in.
    !
    ! - In the normalized viewport system, (0,0) is the lower left and (1,1) the
    !   upper right corner of the renderer. The position follows the window size.
    ! - GetCoordinateSystem: 0 display, 1 normalized display, 2 viewport,
    !   3 normalized viewport, 4 view, 5 pose, 6 world. The default is 6.
    ! - VTK does not convert the value when the system changes. Set the system
    !   first and then the value.
    type, extends(vtkObjectHandle) :: vtkCoordinate
    contains
        procedure :: New => coordinate_new
        procedure :: SetCoordinateSystemToNormalizedViewport => set_system_to_normalized_viewport
        procedure :: GetCoordinateSystem => get_system
        procedure :: SetValue => set_value
        procedure :: GetValue => get_value
    end type

    interface
        function new_c() bind(c, name="vtkCoordinate_New") result(p)
            import :: c_ptr
            type(c_ptr) :: p
        end function
        subroutine set_system_c(p) bind(c, name="vtkCoordinate_SetCoordinateSystemToNormalizedViewport")
            import :: c_ptr
            type(c_ptr), value :: p
        end subroutine
        function get_system_c(p) bind(c, name="vtkCoordinate_GetCoordinateSystem") result(value)
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int) :: value
        end function
        subroutine set_value_c(p, value) bind(c, name="vtkCoordinate_SetValue")
            import :: c_ptr, c_double
            type(c_ptr), value :: p
            real(c_double), intent(in) :: value(3)
        end subroutine
        subroutine get_value_c(p, value) bind(c, name="vtkCoordinate_GetValue")
            import :: c_ptr, c_double
            type(c_ptr), value :: p
            real(c_double), intent(inout) :: value(3)
        end subroutine
    end interface
contains
    subroutine coordinate_new(this)
        class(vtkCoordinate), intent(inout) :: this
        call this%AdoptInternalHandle(new_c())
    end subroutine

    subroutine set_system_to_normalized_viewport(this)
        class(vtkCoordinate), intent(inout) :: this
        if (c_associated(this%GetInternalHandle())) call set_system_c(this%GetInternalHandle())
    end subroutine

    integer(ip) function get_system(this) result(value)
        class(vtkCoordinate), intent(in) :: this
        value = 0_ip
        if (c_associated(this%GetInternalHandle())) value = int(get_system_c(this%GetInternalHandle()), ip)
    end function

    subroutine set_value(this, value)
        class(vtkCoordinate), intent(inout) :: this
        real(rp), intent(in) :: value(3)
        if (c_associated(this%GetInternalHandle())) call set_value_c(this%GetInternalHandle(), real(value, c_double))
    end subroutine

    subroutine get_value(this, value)
        class(vtkCoordinate), intent(in) :: this
        real(rp), intent(out) :: value(3)
        real(c_double) :: current(3)
        current = 0.0_c_double
        if (c_associated(this%GetInternalHandle())) call get_value_c(this%GetInternalHandle(), current)
        value = real(current, rp)
    end subroutine
end module
