module vtkTubeFilter_m
    use iso_c_binding, only: c_ptr, c_associated, c_int, c_char, c_double, c_null_char
    use vtkObjectHandle_m, only: vtkObjectHandle
    use vtkPolyData_m, only: vtkPolyData
    use vtk_precision_m, only: ip, rp
    implicit none
    private
    public :: vtkTubeFilter

    ! A tube around each line of the input.
    !
    ! - The radius is a length (default 0.5). A tube has at least three sides.
    ! - The radius can follow the active point scalars or the array chosen with
    !   SetInputArrayToProcess. ByScalar maps the scalar range to the radii from
    !   Radius to Radius*RadiusFactor. ByAbsoluteScalar uses the scalar as the
    !   radius and does not read Radius. VTK skips lines with a negative scalar in
    !   that mode.
    ! - VTK keeps the constant radius when the scalar array does not exist.
    ! - GetVaryRadius: 0 off, 1 by scalar, 3 by absolute scalar.
    type, extends(vtkObjectHandle) :: vtkTubeFilter
    contains
        procedure :: New => tube_new
        procedure :: SetInputData => tube_setinputdata
        procedure :: SetInputArrayToProcess => tube_setinputarraytoprocess
        procedure :: Update => tube_update
        procedure :: GetOutput => tube_getoutput
        procedure :: SetRadius => set_radius
        procedure :: GetRadius => get_radius
        procedure :: SetNumberOfSides => set_number_of_sides
        procedure :: GetNumberOfSides => get_number_of_sides
        procedure :: SetRadiusFactor => set_radius_factor
        procedure :: GetRadiusFactor => get_radius_factor
        procedure :: SetVaryRadiusToVaryRadiusOff => set_vary_radius_off
        procedure :: SetVaryRadiusToVaryRadiusByScalar => set_vary_radius_by_scalar
        procedure :: SetVaryRadiusToVaryRadiusByAbsoluteScalar => set_vary_radius_by_absolute_scalar
        procedure :: GetVaryRadius => get_vary_radius
        procedure :: CappingOn => capping_on
        procedure :: CappingOff => capping_off
        procedure :: GetCapping => get_capping
    end type

    interface
        function new_c() bind(c, name="vtkTubeFilter_New") result(p)
            import :: c_ptr
            type(c_ptr) :: p
        end function
        subroutine setinputdata_c(p, data) bind(c, name="vtkTubeFilter_SetInputData")
            import :: c_ptr
            type(c_ptr), value :: p, data
        end subroutine
        subroutine setinputarraytoprocess_c(p, idx, port, connection, association, name) &
            bind(c, name="vtkTubeFilter_SetInputArrayToProcess")
            import :: c_ptr, c_int, c_char
            type(c_ptr), value :: p
            integer(c_int), value :: idx, port, connection, association
            character(kind=c_char), intent(in) :: name(*)
        end subroutine
        subroutine update_c(p) bind(c, name="vtkTubeFilter_Update")
            import :: c_ptr
            type(c_ptr), value :: p
        end subroutine
        function getoutput_c(p) bind(c, name="vtkTubeFilter_GetOutput") result(data)
            import :: c_ptr
            type(c_ptr), value :: p
            type(c_ptr) :: data
        end function
        subroutine set_radius_c(p, value) bind(c, name="vtkTubeFilter_SetRadius")
            import :: c_ptr, c_double
            type(c_ptr), value :: p
            real(c_double), value :: value
        end subroutine
        function get_radius_c(p) bind(c, name="vtkTubeFilter_GetRadius") result(value)
            import :: c_ptr, c_double
            type(c_ptr), value :: p
            real(c_double) :: value
        end function
        subroutine set_number_of_sides_c(p, value) bind(c, name="vtkTubeFilter_SetNumberOfSides")
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int), value :: value
        end subroutine
        function get_number_of_sides_c(p) bind(c, name="vtkTubeFilter_GetNumberOfSides") result(value)
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int) :: value
        end function
        subroutine set_radius_factor_c(p, value) bind(c, name="vtkTubeFilter_SetRadiusFactor")
            import :: c_ptr, c_double
            type(c_ptr), value :: p
            real(c_double), value :: value
        end subroutine
        function get_radius_factor_c(p) bind(c, name="vtkTubeFilter_GetRadiusFactor") result(value)
            import :: c_ptr, c_double
            type(c_ptr), value :: p
            real(c_double) :: value
        end function
        subroutine set_vary_radius_off_c(p) bind(c, name="vtkTubeFilter_SetVaryRadiusToVaryRadiusOff")
            import :: c_ptr
            type(c_ptr), value :: p
        end subroutine
        subroutine set_vary_radius_by_scalar_c(p) bind(c, name="vtkTubeFilter_SetVaryRadiusToVaryRadiusByScalar")
            import :: c_ptr
            type(c_ptr), value :: p
        end subroutine
        subroutine set_vary_radius_by_absolute_scalar_c(p) bind(c, name="vtkTubeFilter_SetVaryRadiusToVaryRadiusByAbsoluteScalar")
            import :: c_ptr
            type(c_ptr), value :: p
        end subroutine
        function get_vary_radius_c(p) bind(c, name="vtkTubeFilter_GetVaryRadius") result(value)
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int) :: value
        end function
        subroutine capping_on_c(p) bind(c, name="vtkTubeFilter_CappingOn")
            import :: c_ptr
            type(c_ptr), value :: p
        end subroutine
        subroutine capping_off_c(p) bind(c, name="vtkTubeFilter_CappingOff")
            import :: c_ptr
            type(c_ptr), value :: p
        end subroutine
        function get_capping_c(p) bind(c, name="vtkTubeFilter_GetCapping") result(value)
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int) :: value
        end function
    end interface
contains
    subroutine tube_new(this)
        class(vtkTubeFilter), intent(inout) :: this
        call this%AdoptInternalHandle(new_c())
    end subroutine

    subroutine tube_setinputdata(this, data)
        class(vtkTubeFilter), intent(inout) :: this
        type(vtkPolyData), intent(in) :: data
        if (.not. c_associated(this%GetInternalHandle())) return
        if (.not. c_associated(data%GetInternalHandle())) return
        call setinputdata_c(this%GetInternalHandle(), data%GetInternalHandle())
    end subroutine

    subroutine tube_setinputarraytoprocess(this, idx, port, connection, association, name)
        class(vtkTubeFilter), intent(inout) :: this
        integer(ip), intent(in) :: idx, port, connection, association
        character(*), intent(in) :: name
        if (c_associated(this%GetInternalHandle())) &
            call setinputarraytoprocess_c(this%GetInternalHandle(), int(idx,c_int), int(port,c_int), &
                                          int(connection,c_int), int(association,c_int), trim(name)//c_null_char)
    end subroutine

    subroutine tube_update(this)
        class(vtkTubeFilter), intent(inout) :: this
        if (c_associated(this%GetInternalHandle())) call update_c(this%GetInternalHandle())
    end subroutine

    subroutine tube_getoutput(this, data)
        class(vtkTubeFilter), intent(in) :: this
        type(vtkPolyData), intent(inout) :: data
        call data%Delete()
        if (.not. c_associated(this%GetInternalHandle())) return
        call data%AdoptInternalHandle(getoutput_c(this%GetInternalHandle()))
    end subroutine

    subroutine set_radius(this, value)
        class(vtkTubeFilter), intent(inout) :: this
        real(rp), intent(in) :: value
        if (c_associated(this%GetInternalHandle())) call set_radius_c(this%GetInternalHandle(), real(value, c_double))
    end subroutine

    real(rp) function get_radius(this) result(value)
        class(vtkTubeFilter), intent(in) :: this
        value = 0._rp
        if (c_associated(this%GetInternalHandle())) value = real(get_radius_c(this%GetInternalHandle()), rp)
    end function

    subroutine set_number_of_sides(this, value)
        class(vtkTubeFilter), intent(inout) :: this
        integer(ip), intent(in) :: value
        if (c_associated(this%GetInternalHandle())) call set_number_of_sides_c(this%GetInternalHandle(), int(value, c_int))
    end subroutine

    integer(ip) function get_number_of_sides(this) result(value)
        class(vtkTubeFilter), intent(in) :: this
        value = 0_ip
        if (c_associated(this%GetInternalHandle())) value = int(get_number_of_sides_c(this%GetInternalHandle()), ip)
    end function

    subroutine set_radius_factor(this, value)
        class(vtkTubeFilter), intent(inout) :: this
        real(rp), intent(in) :: value
        if (c_associated(this%GetInternalHandle())) call set_radius_factor_c(this%GetInternalHandle(), real(value, c_double))
    end subroutine

    real(rp) function get_radius_factor(this) result(value)
        class(vtkTubeFilter), intent(in) :: this
        value = 0._rp
        if (c_associated(this%GetInternalHandle())) value = real(get_radius_factor_c(this%GetInternalHandle()), rp)
    end function

    subroutine set_vary_radius_off(this)
        class(vtkTubeFilter), intent(inout) :: this
        if (c_associated(this%GetInternalHandle())) call set_vary_radius_off_c(this%GetInternalHandle())
    end subroutine

    subroutine set_vary_radius_by_scalar(this)
        class(vtkTubeFilter), intent(inout) :: this
        if (c_associated(this%GetInternalHandle())) call set_vary_radius_by_scalar_c(this%GetInternalHandle())
    end subroutine

    subroutine set_vary_radius_by_absolute_scalar(this)
        class(vtkTubeFilter), intent(inout) :: this
        if (c_associated(this%GetInternalHandle())) call set_vary_radius_by_absolute_scalar_c(this%GetInternalHandle())
    end subroutine

    integer(ip) function get_vary_radius(this) result(value)
        class(vtkTubeFilter), intent(in) :: this
        value = 0_ip
        if (c_associated(this%GetInternalHandle())) value = int(get_vary_radius_c(this%GetInternalHandle()), ip)
    end function

    subroutine capping_on(this)
        class(vtkTubeFilter), intent(inout) :: this
        if (c_associated(this%GetInternalHandle())) call capping_on_c(this%GetInternalHandle())
    end subroutine

    subroutine capping_off(this)
        class(vtkTubeFilter), intent(inout) :: this
        if (c_associated(this%GetInternalHandle())) call capping_off_c(this%GetInternalHandle())
    end subroutine

    logical function get_capping(this) result(value)
        class(vtkTubeFilter), intent(in) :: this
        value = .false.
        if (c_associated(this%GetInternalHandle())) value = get_capping_c(this%GetInternalHandle()) /= 0_c_int
    end function
end module
