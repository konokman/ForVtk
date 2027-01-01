module vtkCompositePolyDataMapper_m
    use iso_c_binding, only: c_ptr, c_int, c_double, c_associated
    use vtk_precision_m, only: rp, ip
    use vtkMultiBlockDataSet_m, only: vtkMultiBlockDataSet
    use vtkPolyDataMapper_m, only: vtkPolyDataMapper
    implicit none
    private
    public :: vtkCompositePolyDataMapper

    ! Draws the surfaces of a vtkMultiBlockDataSet with one actor.
    ! The index counts the data set itself as 0, then each block, with a nested block before its own blocks.
    type, extends(vtkPolyDataMapper) :: vtkCompositePolyDataMapper
    contains
        procedure :: New => mapper_new
        procedure :: SetInputDataObject => mapper_input
        procedure :: SetBlockVisibility => set_block_visibility
        procedure :: GetBlockVisibility => get_block_visibility
        procedure :: RemoveBlockVisibility => remove_block_visibility
        procedure :: RemoveBlockVisibilities => remove_block_visibilities
        procedure :: SetBlockColor => set_block_color
        procedure :: GetBlockColor => get_block_color
        procedure :: RemoveBlockColor => remove_block_color
        procedure :: RemoveBlockColors => remove_block_colors
        procedure :: SetBlockOpacity => set_block_opacity
        procedure :: GetBlockOpacity => get_block_opacity
        procedure :: RemoveBlockOpacity => remove_block_opacity
        procedure :: RemoveBlockOpacities => remove_block_opacities
        procedure :: SetColorMissingArraysWithNanColor => set_missing
        procedure :: GetColorMissingArraysWithNanColor => get_missing
        procedure :: ColorMissingArraysWithNanColorOn => missing_on
        procedure :: ColorMissingArraysWithNanColorOff => missing_off
    end type

    interface
        function new_c() bind(c, name="vtkCompositePolyDataMapper_New") result(p)
            import :: c_ptr
            type(c_ptr) :: p
        end function
        function input_c(p, data) bind(c, name="vtkCompositePolyDataMapper_SetInputDataObject") result(ok)
            import :: c_ptr, c_int
            type(c_ptr), value :: p, data
            integer(c_int) :: ok
        end function
        function set_block_visibility_c(p, index, value) bind(c, name="vtkCompositePolyDataMapper_SetBlockVisibility") result(ok)
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int), value :: index
            integer(c_int), value :: value
            integer(c_int) :: ok
        end function
        subroutine remove_block_visibility_c(p, index) bind(c, name="vtkCompositePolyDataMapper_RemoveBlockVisibility")
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int), value :: index
        end subroutine
        subroutine remove_block_visibilities_c(p) bind(c, name="vtkCompositePolyDataMapper_RemoveBlockVisibilities")
            import :: c_ptr
            type(c_ptr), value :: p
        end subroutine
        function get_block_visibility_c(p, index) bind(c, name="vtkCompositePolyDataMapper_GetBlockVisibility") result(value)
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int), value :: index
            integer(c_int) :: value
        end function
        function set_block_color_c(p, index, r, g, b) bind(c, name="vtkCompositePolyDataMapper_SetBlockColor") result(ok)
            import :: c_ptr, c_int, c_double
            type(c_ptr), value :: p
            integer(c_int), value :: index
            real(c_double), value :: r, g, b
            integer(c_int) :: ok
        end function
        subroutine remove_block_color_c(p, index) bind(c, name="vtkCompositePolyDataMapper_RemoveBlockColor")
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int), value :: index
        end subroutine
        subroutine remove_block_colors_c(p) bind(c, name="vtkCompositePolyDataMapper_RemoveBlockColors")
            import :: c_ptr
            type(c_ptr), value :: p
        end subroutine
        subroutine get_block_color_c(p, index, color) bind(c, name="vtkCompositePolyDataMapper_GetBlockColor")
            import :: c_ptr, c_int, c_double
            type(c_ptr), value :: p
            integer(c_int), value :: index
            real(c_double), intent(out) :: color(3)
        end subroutine
        function set_block_opacity_c(p, index, value) bind(c, name="vtkCompositePolyDataMapper_SetBlockOpacity") result(ok)
            import :: c_ptr, c_int, c_double
            type(c_ptr), value :: p
            integer(c_int), value :: index
            real(c_double), value :: value
            integer(c_int) :: ok
        end function
        subroutine remove_block_opacity_c(p, index) bind(c, name="vtkCompositePolyDataMapper_RemoveBlockOpacity")
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int), value :: index
        end subroutine
        subroutine remove_block_opacities_c(p) bind(c, name="vtkCompositePolyDataMapper_RemoveBlockOpacities")
            import :: c_ptr
            type(c_ptr), value :: p
        end subroutine
        function get_block_opacity_c(p, index) bind(c, name="vtkCompositePolyDataMapper_GetBlockOpacity") result(value)
            import :: c_ptr, c_int, c_double
            type(c_ptr), value :: p
            integer(c_int), value :: index
            real(c_double) :: value
        end function
        subroutine set_missing_c(p, value) bind(c, name="vtkCompositePolyDataMapper_SetColorMissingArraysWithNanColor")
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int), value :: value
        end subroutine
        function get_missing_c(p) bind(c, name="vtkCompositePolyDataMapper_GetColorMissingArraysWithNanColor") result(value)
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int) :: value
        end function
    end interface
contains
    subroutine mapper_new(this)
        class(vtkCompositePolyDataMapper), intent(inout) :: this
        call this%AdoptInternalHandle(new_c())
    end subroutine

    ! ok is false if a block is not a vtkPolyData. The earlier input then stays.
    subroutine mapper_input(this, data, ok)
        class(vtkCompositePolyDataMapper), intent(inout) :: this
        type(vtkMultiBlockDataSet), intent(in) :: data
        logical, intent(out), optional :: ok
        integer(c_int) :: done
        done = 0
        if (c_associated(this%GetInternalHandle()) .and. c_associated(data%GetInternalHandle())) &
            done = input_c(this%GetInternalHandle(), data%GetInternalHandle())
        if (present(ok)) ok = done /= 0
    end subroutine

    subroutine set_block_visibility(this, index, value, ok)
        class(vtkCompositePolyDataMapper), intent(inout) :: this
        integer(ip), intent(in) :: index
        logical, intent(in) :: value
        logical, intent(out), optional :: ok
        integer(c_int) :: done
        done = 0
        if (c_associated(this%GetInternalHandle())) done = set_block_visibility_c(this%GetInternalHandle(), int(index, c_int), &
            merge(1_c_int, 0_c_int, value))
        if (present(ok)) ok = done /= 0
    end subroutine

    function get_block_visibility(this, index) result(value)
        class(vtkCompositePolyDataMapper), intent(in) :: this
        integer(ip), intent(in) :: index
        logical :: value
        value = .true.
        if (c_associated(this%GetInternalHandle())) value = get_block_visibility_c(this%GetInternalHandle(), int(index, c_int)) /= 0
    end function

    subroutine remove_block_visibility(this, index)
        class(vtkCompositePolyDataMapper), intent(inout) :: this
        integer(ip), intent(in) :: index
        if (c_associated(this%GetInternalHandle())) call remove_block_visibility_c(this%GetInternalHandle(), int(index, c_int))
    end subroutine

    subroutine remove_block_visibilities(this)
        class(vtkCompositePolyDataMapper), intent(inout) :: this
        if (c_associated(this%GetInternalHandle())) call remove_block_visibilities_c(this%GetInternalHandle())
    end subroutine

    subroutine set_block_color(this, index, r, g, b, ok)
        class(vtkCompositePolyDataMapper), intent(inout) :: this
        integer(ip), intent(in) :: index
        real(rp), intent(in) :: r, g, b
        logical, intent(out), optional :: ok
        integer(c_int) :: done
        done = 0
        if (c_associated(this%GetInternalHandle())) done = set_block_color_c(this%GetInternalHandle(), int(index, c_int), &
            real(r, c_double), real(g, c_double), real(b, c_double))
        if (present(ok)) ok = done /= 0
    end subroutine

    ! White if the block has no color of its own.
    subroutine get_block_color(this, index, color)
        class(vtkCompositePolyDataMapper), intent(in) :: this
        integer(ip), intent(in) :: index
        real(rp), intent(out) :: color(3)
        real(c_double) :: values(3)
        values = 1
        if (c_associated(this%GetInternalHandle())) call get_block_color_c(this%GetInternalHandle(), int(index, c_int), values)
        color = real(values, rp)
    end subroutine

    subroutine remove_block_color(this, index)
        class(vtkCompositePolyDataMapper), intent(inout) :: this
        integer(ip), intent(in) :: index
        if (c_associated(this%GetInternalHandle())) call remove_block_color_c(this%GetInternalHandle(), int(index, c_int))
    end subroutine

    subroutine remove_block_colors(this)
        class(vtkCompositePolyDataMapper), intent(inout) :: this
        if (c_associated(this%GetInternalHandle())) call remove_block_colors_c(this%GetInternalHandle())
    end subroutine

    subroutine set_block_opacity(this, index, value, ok)
        class(vtkCompositePolyDataMapper), intent(inout) :: this
        integer(ip), intent(in) :: index
        real(rp), intent(in) :: value
        logical, intent(out), optional :: ok
        integer(c_int) :: done
        done = 0
        if (c_associated(this%GetInternalHandle())) done = set_block_opacity_c(this%GetInternalHandle(), int(index, c_int), &
            real(value, c_double))
        if (present(ok)) ok = done /= 0
    end subroutine

    ! As in VTK, 0 if the block has no opacity of its own.
    function get_block_opacity(this, index) result(value)
        class(vtkCompositePolyDataMapper), intent(in) :: this
        integer(ip), intent(in) :: index
        real(rp) :: value
        value = 0
        if (c_associated(this%GetInternalHandle())) &
            value = real(get_block_opacity_c(this%GetInternalHandle(), int(index, c_int)), rp)
    end function

    subroutine remove_block_opacity(this, index)
        class(vtkCompositePolyDataMapper), intent(inout) :: this
        integer(ip), intent(in) :: index
        if (c_associated(this%GetInternalHandle())) call remove_block_opacity_c(this%GetInternalHandle(), int(index, c_int))
    end subroutine

    subroutine remove_block_opacities(this)
        class(vtkCompositePolyDataMapper), intent(inout) :: this
        if (c_associated(this%GetInternalHandle())) call remove_block_opacities_c(this%GetInternalHandle())
    end subroutine

    subroutine set_missing(this, value)
        class(vtkCompositePolyDataMapper), intent(inout) :: this
        logical, intent(in) :: value
        if (c_associated(this%GetInternalHandle())) call set_missing_c(this%GetInternalHandle(), merge(1_c_int, 0_c_int, value))
    end subroutine

    function get_missing(this) result(value)
        class(vtkCompositePolyDataMapper), intent(in) :: this
        logical :: value
        value = .false.
        if (c_associated(this%GetInternalHandle())) value = get_missing_c(this%GetInternalHandle()) /= 0
    end function

    subroutine missing_on(this)
        class(vtkCompositePolyDataMapper), intent(inout) :: this
        call this%SetColorMissingArraysWithNanColor(.true.)
    end subroutine

    subroutine missing_off(this)
        class(vtkCompositePolyDataMapper), intent(inout) :: this
        call this%SetColorMissingArraysWithNanColor(.false.)
    end subroutine
end module
