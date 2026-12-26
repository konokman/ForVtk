module vtkScalarBarActor_m
    use vtk_precision_m, only: ip, rp
    use iso_c_binding, only: c_ptr,c_int,c_char,c_double,c_null_char,c_associated
    use vtkTextProperty_m, only: vtkTextProperty
    use vtkObjectHandle_m, only: vtkObjectHandle
    use vtkLookupTable_m, only: vtkLookupTable
    use vtkDoubleArray_m, only: vtkDoubleArray
    use iso_c_binding, only: c_null_ptr
    implicit none
    private
    public :: vtkScalarBarActor
    type, extends(vtkObjectHandle) :: vtkScalarBarActor
    contains
        procedure :: New => bar_new
        procedure :: SetLookupTable => bar_lut
        ! The table of the bar itself, not a copy. The result is empty without a
        ! table and for a VTK color class other than vtkLookupTable.
        procedure :: GetLookupTable => get_lookup_table
        procedure :: SetTitle => bar_title
        procedure :: SetNumberOfLabels => bar_labels
        procedure :: SetCustomLabels => set_custom
        procedure :: GetCustomLabels => get_custom
        procedure :: SetUseCustomLabels => set_use
        procedure :: GetUseCustomLabels => get_use
        procedure :: UseCustomLabelsOn => use_on
        procedure :: UseCustomLabelsOff => use_off
        procedure :: SetMaximumNumberOfColors => set_max_colors
        procedure :: GetMaximumNumberOfColors => get_max_colors
        ! Position, width and height are fractions of the viewport.
        ! Orientation: 0 horizontal, 1 vertical (default).
        procedure :: SetVisibility => set_visibility
        procedure :: GetVisibility => get_visibility
        procedure :: SetOrientationToHorizontal => set_orientation_to_horizontal
        procedure :: SetOrientationToVertical => set_orientation_to_vertical
        procedure :: GetOrientation => get_orientation
        procedure :: SetPosition => set_position
        procedure :: GetPosition => get_position
        procedure :: SetWidth => set_width
        procedure :: GetWidth => get_width
        procedure :: SetHeight => set_height
        procedure :: GetHeight => get_height
        procedure :: SetTextPad => set_text_pad
        procedure :: GetTextPad => get_text_pad
        procedure :: UnconstrainedFontSizeOn => unconstrained_font_size_on
        procedure :: UnconstrainedFontSizeOff => unconstrained_font_size_off
        procedure :: GetUnconstrainedFontSize => get_unconstrained_font_size
        procedure :: GetTitle => get_title
        ! One number in the printf form (%.2f) or the std::format form ({:.2f}).
        ! Another format is refused with a VTK error and the format is not changed.
        procedure :: SetLabelFormat => set_label_format
        procedure :: GetLabelFormat => get_label_format
        procedure :: GetTitleTextProperty => get_title_text_property
        procedure :: GetLabelTextProperty => get_label_text_property
    end type
    interface
        function new_c() bind(c,name='fv_c2_bar_new') result(p)
            import c_ptr
            type(c_ptr) :: p
        end function
        subroutine lut_c(b,l) bind(c,name='fv_c2_bar_lut')
            import c_ptr
            type(c_ptr),value :: b,l
        end subroutine
        function get_lookup_table_c(p) bind(c, name="vtkScalarBarActor_GetLookupTable") result(table)
            import :: c_ptr
            type(c_ptr), value :: p
            type(c_ptr) :: table
        end function
        subroutine title_c(b,s) bind(c,name='fv_c2_bar_title')
            import c_ptr,c_char
            type(c_ptr),value :: b
            character(c_char),intent(in) :: s(*)
        end subroutine
        subroutine labels_c(b,n) bind(c,name='fv_c2_bar_labels')
            import c_ptr,c_int
            type(c_ptr),value :: b
            integer(c_int),value :: n
        end subroutine

        subroutine set_custom_c(p, labels) bind(c, name="vtkScalarBarActor_SetCustomLabels")
            import :: c_ptr
            type(c_ptr), value :: p, labels
        end subroutine

        function get_custom_c(p) bind(c, name="vtkScalarBarActor_GetCustomLabels") result(value)
            import :: c_ptr
            type(c_ptr), value :: p
            type(c_ptr) :: value
        end function

        subroutine set_use_c(p, enabled) bind(c, name="vtkScalarBarActor_SetUseCustomLabels")
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int), value :: enabled
        end subroutine

        function get_use_c(p) bind(c, name="vtkScalarBarActor_GetUseCustomLabels") result(value)
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int) :: value
        end function

        subroutine use_on_c(p) bind(c, name="vtkScalarBarActor_UseCustomLabelsOn")
            import :: c_ptr
            type(c_ptr), value :: p
        end subroutine

        subroutine use_off_c(p) bind(c, name="vtkScalarBarActor_UseCustomLabelsOff")
            import :: c_ptr
            type(c_ptr), value :: p
        end subroutine

        subroutine set_max_colors_c(p, count) bind(c, name="vtkScalarBarActor_SetMaximumNumberOfColors")
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int), value :: count
        end subroutine

        function get_max_colors_c(p) bind(c, name="vtkScalarBarActor_GetMaximumNumberOfColors") result(value)
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int) :: value
        end function
        subroutine set_visibility_c(p, value) bind(c, name="vtkScalarBarActor_SetVisibility")
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int), value :: value
        end subroutine
        function get_visibility_c(p) bind(c, name="vtkScalarBarActor_GetVisibility") result(value)
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int) :: value
        end function
        subroutine set_orientation_to_horizontal_c(p) bind(c, name="vtkScalarBarActor_SetOrientationToHorizontal")
            import :: c_ptr
            type(c_ptr), value :: p
        end subroutine
        subroutine set_orientation_to_vertical_c(p) bind(c, name="vtkScalarBarActor_SetOrientationToVertical")
            import :: c_ptr
            type(c_ptr), value :: p
        end subroutine
        function get_orientation_c(p) bind(c, name="vtkScalarBarActor_GetOrientation") result(value)
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int) :: value
        end function
        subroutine set_position_c(p, value) bind(c, name="vtkScalarBarActor_SetPosition")
            import :: c_ptr, c_double
            type(c_ptr), value :: p
            real(c_double), intent(in) :: value(2)
        end subroutine
        subroutine get_position_c(p, value) bind(c, name="vtkScalarBarActor_GetPosition")
            import :: c_ptr, c_double
            type(c_ptr), value :: p
            real(c_double), intent(out) :: value(2)
        end subroutine
        subroutine set_width_c(p, value) bind(c, name="vtkScalarBarActor_SetWidth")
            import :: c_ptr, c_double
            type(c_ptr), value :: p
            real(c_double), value :: value
        end subroutine
        function get_width_c(p) bind(c, name="vtkScalarBarActor_GetWidth") result(value)
            import :: c_ptr, c_double
            type(c_ptr), value :: p
            real(c_double) :: value
        end function
        subroutine set_height_c(p, value) bind(c, name="vtkScalarBarActor_SetHeight")
            import :: c_ptr, c_double
            type(c_ptr), value :: p
            real(c_double), value :: value
        end subroutine
        function get_height_c(p) bind(c, name="vtkScalarBarActor_GetHeight") result(value)
            import :: c_ptr, c_double
            type(c_ptr), value :: p
            real(c_double) :: value
        end function
        subroutine set_text_pad_c(p, value) bind(c, name="vtkScalarBarActor_SetTextPad")
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int), value :: value
        end subroutine
        function get_text_pad_c(p) bind(c, name="vtkScalarBarActor_GetTextPad") result(value)
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int) :: value
        end function
        subroutine unconstrained_font_size_on_c(p) bind(c, name="vtkScalarBarActor_UnconstrainedFontSizeOn")
            import :: c_ptr
            type(c_ptr), value :: p
        end subroutine
        subroutine unconstrained_font_size_off_c(p) bind(c, name="vtkScalarBarActor_UnconstrainedFontSizeOff")
            import :: c_ptr
            type(c_ptr), value :: p
        end subroutine
        function get_unconstrained_font_size_c(p) bind(c, name="vtkScalarBarActor_GetUnconstrainedFontSize") result(value)
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int) :: value
        end function
        function get_title_c(p, text, capacity) bind(c, name="vtkScalarBarActor_GetTitle") result(length)
            import :: c_ptr, c_int, c_char
            type(c_ptr), value :: p
            character(kind=c_char), intent(inout) :: text(*)
            integer(c_int), value :: capacity
            integer(c_int) :: length
        end function
        function get_label_format_c(p, text, capacity) bind(c, name="vtkScalarBarActor_GetLabelFormat") result(length)
            import :: c_ptr, c_int, c_char
            type(c_ptr), value :: p
            character(kind=c_char), intent(inout) :: text(*)
            integer(c_int), value :: capacity
            integer(c_int) :: length
        end function
        function get_title_text_property_c(p) bind(c, name="vtkScalarBarActor_GetTitleTextProperty") result(object)
            import :: c_ptr
            type(c_ptr), value :: p
            type(c_ptr) :: object
        end function
        function get_label_text_property_c(p) bind(c, name="vtkScalarBarActor_GetLabelTextProperty") result(object)
            import :: c_ptr
            type(c_ptr), value :: p
            type(c_ptr) :: object
        end function
        subroutine set_label_format_c(p, text) bind(c, name="vtkScalarBarActor_SetLabelFormat")
            import :: c_ptr, c_char
            type(c_ptr), value :: p
            character(kind=c_char), intent(in) :: text(*)
        end subroutine
    end interface
contains
    subroutine bar_new(this)
        class(vtkScalarBarActor),intent(inout) :: this
        call this%AdoptInternalHandle(new_c())
    end subroutine
    subroutine bar_lut(this,lut)
        class(vtkScalarBarActor),intent(inout) :: this
        type(vtkLookupTable),intent(in) :: lut
        if(c_associated(this%GetInternalHandle())) call lut_c(this%GetInternalHandle(),lut%GetInternalHandle())
    end subroutine
    subroutine get_lookup_table(this, table)
        class(vtkScalarBarActor), intent(in) :: this
        type(vtkLookupTable), intent(inout) :: table
        call table%Delete()
        call table%AdoptInternalHandle(get_lookup_table_c(this%GetInternalHandle()))
    end subroutine
    subroutine bar_title(this,title)
        class(vtkScalarBarActor),intent(inout) :: this
        character(*),intent(in) :: title
        if(c_associated(this%GetInternalHandle())) call title_c(this%GetInternalHandle(),trim(title)//c_null_char)
    end subroutine
    subroutine bar_labels(this,n)
        class(vtkScalarBarActor),intent(inout) :: this
        integer(ip),intent(in) :: n
        if(c_associated(this%GetInternalHandle())) call labels_c(this%GetInternalHandle(),int(n,c_int))
    end subroutine

    subroutine set_custom(this, labels)
        class(vtkScalarBarActor), intent(inout) :: this
        type(vtkDoubleArray), optional, intent(in) :: labels
        type(c_ptr) :: data

        data = c_null_ptr
        if (present(labels)) data = labels%GetInternalHandle()
        call set_custom_c(this%GetInternalHandle(), data)
        ! VTK keeps the enable flag independent of the array pointer.
        if (.not. c_associated(data)) call this%UseCustomLabelsOff()
    end subroutine

    subroutine get_custom(this, labels_out)
        class(vtkScalarBarActor), intent(in) :: this
        type(vtkDoubleArray), intent(inout) :: labels_out
        type(c_ptr) :: retained

        retained = get_custom_c(this%GetInternalHandle())
        call labels_out%AdoptInternalHandle(retained)
    end subroutine

    subroutine set_use(this, enabled)
        class(vtkScalarBarActor), intent(inout) :: this
        logical, intent(in) :: enabled

        call set_use_c(this%GetInternalHandle(), int(merge(1, 0, enabled), c_int))
    end subroutine

    function get_use(this) result(value)
        class(vtkScalarBarActor), intent(in) :: this
        logical :: value

        value = get_use_c(this%GetInternalHandle()) /= 0
    end function

    subroutine use_on(this)
        class(vtkScalarBarActor), intent(inout) :: this

        call use_on_c(this%GetInternalHandle())
    end subroutine

    subroutine use_off(this)
        class(vtkScalarBarActor), intent(inout) :: this

        call use_off_c(this%GetInternalHandle())
    end subroutine

    subroutine set_max_colors(this, count)
        class(vtkScalarBarActor), intent(inout) :: this
        integer(ip), intent(in) :: count

        call set_max_colors_c(this%GetInternalHandle(), int(count, c_int))
    end subroutine

    function get_max_colors(this) result(value)
        class(vtkScalarBarActor), intent(in) :: this
        integer(ip) :: value

        value = int(get_max_colors_c(this%GetInternalHandle()), ip)
    end function

    subroutine set_visibility(this, value)
        class(vtkScalarBarActor), intent(inout) :: this
        logical, intent(in) :: value
        if (c_associated(this%GetInternalHandle())) call set_visibility_c(this%GetInternalHandle(), merge(1_c_int, 0_c_int, value))
    end subroutine

    logical function get_visibility(this) result(value)
        class(vtkScalarBarActor), intent(in) :: this
        value = .false.
        if (c_associated(this%GetInternalHandle())) value = get_visibility_c(this%GetInternalHandle()) /= 0_c_int
    end function

    subroutine set_orientation_to_horizontal(this)
        class(vtkScalarBarActor), intent(inout) :: this
        if (c_associated(this%GetInternalHandle())) call set_orientation_to_horizontal_c(this%GetInternalHandle())
    end subroutine

    subroutine set_orientation_to_vertical(this)
        class(vtkScalarBarActor), intent(inout) :: this
        if (c_associated(this%GetInternalHandle())) call set_orientation_to_vertical_c(this%GetInternalHandle())
    end subroutine

    integer(ip) function get_orientation(this) result(value)
        class(vtkScalarBarActor), intent(in) :: this
        value = 0_ip
        if (c_associated(this%GetInternalHandle())) value = int(get_orientation_c(this%GetInternalHandle()), ip)
    end function

    subroutine set_position(this, value)
        class(vtkScalarBarActor), intent(inout) :: this
        real(rp), intent(in) :: value(2)
        if (c_associated(this%GetInternalHandle())) call set_position_c(this%GetInternalHandle(), real(value, c_double))
    end subroutine

    subroutine get_position(this, value)
        class(vtkScalarBarActor), intent(in) :: this
        real(rp), intent(out) :: value(2)
        real(c_double) :: current(2)

        call get_position_c(this%GetInternalHandle(), current)
        value = real(current, rp)
    end subroutine

    subroutine set_width(this, value)
        class(vtkScalarBarActor), intent(inout) :: this
        real(rp), intent(in) :: value
        if (c_associated(this%GetInternalHandle())) call set_width_c(this%GetInternalHandle(), real(value, c_double))
    end subroutine

    real(rp) function get_width(this) result(value)
        class(vtkScalarBarActor), intent(in) :: this
        value = 0._rp
        if (c_associated(this%GetInternalHandle())) value = real(get_width_c(this%GetInternalHandle()), rp)
    end function

    subroutine set_height(this, value)
        class(vtkScalarBarActor), intent(inout) :: this
        real(rp), intent(in) :: value
        if (c_associated(this%GetInternalHandle())) call set_height_c(this%GetInternalHandle(), real(value, c_double))
    end subroutine

    real(rp) function get_height(this) result(value)
        class(vtkScalarBarActor), intent(in) :: this
        value = 0._rp
        if (c_associated(this%GetInternalHandle())) value = real(get_height_c(this%GetInternalHandle()), rp)
    end function

    subroutine set_text_pad(this, value)
        class(vtkScalarBarActor), intent(inout) :: this
        integer(ip), intent(in) :: value
        if (c_associated(this%GetInternalHandle())) call set_text_pad_c(this%GetInternalHandle(), int(value, c_int))
    end subroutine

    integer(ip) function get_text_pad(this) result(value)
        class(vtkScalarBarActor), intent(in) :: this
        value = 0_ip
        if (c_associated(this%GetInternalHandle())) value = int(get_text_pad_c(this%GetInternalHandle()), ip)
    end function

    subroutine unconstrained_font_size_on(this)
        class(vtkScalarBarActor), intent(inout) :: this
        if (c_associated(this%GetInternalHandle())) call unconstrained_font_size_on_c(this%GetInternalHandle())
    end subroutine

    subroutine unconstrained_font_size_off(this)
        class(vtkScalarBarActor), intent(inout) :: this
        if (c_associated(this%GetInternalHandle())) call unconstrained_font_size_off_c(this%GetInternalHandle())
    end subroutine

    logical function get_unconstrained_font_size(this) result(value)
        class(vtkScalarBarActor), intent(in) :: this
        value = .false.
        if (c_associated(this%GetInternalHandle())) value = get_unconstrained_font_size_c(this%GetInternalHandle()) /= 0_c_int
    end function

    subroutine get_title(this, text)
        class(vtkScalarBarActor), intent(in) :: this
        character(:), allocatable, intent(out) :: text
        character(kind=c_char), allocatable :: buffer(:)
        integer(c_int) :: length, i

        allocate(buffer(1))
        length = get_title_c(this%GetInternalHandle(), buffer, 0_c_int)
        allocate(character(len=length) :: text)
        if (length < 1) return
        deallocate(buffer)
        allocate(buffer(length))
        length = get_title_c(this%GetInternalHandle(), buffer, length)
        do i = 1, length
            text(i:i) = buffer(i)
        end do
    end subroutine

    subroutine get_label_format(this, text)
        class(vtkScalarBarActor), intent(in) :: this
        character(:), allocatable, intent(out) :: text
        character(kind=c_char), allocatable :: buffer(:)
        integer(c_int) :: length, i

        allocate(buffer(1))
        length = get_label_format_c(this%GetInternalHandle(), buffer, 0_c_int)
        allocate(character(len=length) :: text)
        if (length < 1) return
        deallocate(buffer)
        allocate(buffer(length))
        length = get_label_format_c(this%GetInternalHandle(), buffer, length)
        do i = 1, length
            text(i:i) = buffer(i)
        end do
    end subroutine

    subroutine get_title_text_property(this, object)
        class(vtkScalarBarActor), intent(in) :: this
        type(vtkTextProperty), intent(inout) :: object
        call object%Delete()
        call object%AdoptInternalHandle(get_title_text_property_c(this%GetInternalHandle()))
    end subroutine

    subroutine get_label_text_property(this, object)
        class(vtkScalarBarActor), intent(in) :: this
        type(vtkTextProperty), intent(inout) :: object
        call object%Delete()
        call object%AdoptInternalHandle(get_label_text_property_c(this%GetInternalHandle()))
    end subroutine

    subroutine set_label_format(this, text)
        class(vtkScalarBarActor), intent(inout) :: this
        character(*), intent(in) :: text
        if (c_associated(this%GetInternalHandle())) call set_label_format_c(this%GetInternalHandle(), trim(text)//c_null_char)
    end subroutine
end module
