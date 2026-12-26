! Native-style vtkPolyDataMapper OOP API.
! SetInputConnection currently accepts a vtkContourFilter producer.
module vtkPolyDataMapper_m
    use iso_c_binding, only: c_ptr, c_char, c_double, c_int, c_null_char, c_associated
    use vtk_precision_m, only: rp, ip
    use vtkObjectHandle_m, only: vtkObjectHandle
    use vtkContourFilter_m, only: vtkContourFilter
    use vtkPolyData_m, only: vtkPolyData
    use vtkLookupTable_m, only: vtkLookupTable
    implicit none
    private
    public :: vtkPolyDataMapper

    type, extends(vtkObjectHandle) :: vtkPolyDataMapper
    contains
        procedure :: New => mapper_new
        procedure :: SetInputConnection => mapper_connection
        procedure :: SetInputData => mapper_data
        procedure :: SetScalarModeToUsePointFieldData => mapper_point_field
        procedure :: SelectColorArray => mapper_select_array
        procedure :: SetLookupTable => mapper_lut
        procedure :: SetScalarRange => mapper_scalar_range
        procedure :: UseLookupTableScalarRangeOn => mapper_use_lut_range
        procedure :: ScalarVisibilityOn => mapper_scalar_visibility
        procedure :: ScalarVisibilityOff => scalar_visibility_off
        procedure :: GetScalarVisibility => get_scalar_visibility
        procedure :: SetScalarModeToUseCellFieldData => set_scalar_mode_to_use_cell_field_data
        procedure :: GetScalarMode => get_scalar_mode
        procedure :: GetArrayName => get_array_name
        procedure :: InterpolateScalarsBeforeMappingOn => interpolate_scalars_before_mapping_on
        procedure :: InterpolateScalarsBeforeMappingOff => interpolate_scalars_before_mapping_off
        procedure :: GetInterpolateScalarsBeforeMapping => get_interpolate_scalars_before_mapping
    end type

    interface
        function new_c() bind(c, name="vtkPolyDataMapper_New") result(p)
            import :: c_ptr
            type(c_ptr) :: p
        end function
        subroutine connection_c(p, producer) bind(c, name="vtkPolyDataMapper_SetInputConnection")
            import :: c_ptr
            type(c_ptr), value :: p, producer
        end subroutine
        subroutine data_c(p, data) bind(c, name="vtkPolyDataMapper_SetInputData")
            import :: c_ptr
            type(c_ptr), value :: p, data
        end subroutine
        subroutine point_field_c(p) bind(c, name="vtkPolyDataMapper_SetScalarModeToUsePointFieldData")
            import :: c_ptr
            type(c_ptr), value :: p
        end subroutine
        subroutine select_c(p, name) bind(c, name="vtkPolyDataMapper_SelectColorArray")
            import :: c_ptr, c_char
            type(c_ptr), value :: p
            character(c_char), intent(in) :: name(*)
        end subroutine
        subroutine lut_c(p, lut) bind(c, name="vtkPolyDataMapper_SetLookupTable")
            import :: c_ptr
            type(c_ptr), value :: p, lut
        end subroutine
        subroutine scalar_range_c(p, lo, hi) bind(c, name="vtkPolyDataMapper_SetScalarRange")
            import :: c_ptr, c_double
            type(c_ptr), value :: p
            real(c_double), value :: lo, hi
        end subroutine
        subroutine use_lut_range_c(p) bind(c, name="vtkPolyDataMapper_UseLookupTableScalarRangeOn")
            import :: c_ptr
            type(c_ptr), value :: p
        end subroutine
        subroutine visibility_c(p) bind(c, name="vtkPolyDataMapper_ScalarVisibilityOn")
            import :: c_ptr
            type(c_ptr), value :: p
        end subroutine
        subroutine scalar_visibility_off_c(p) bind(c, name="vtkPolyDataMapper_ScalarVisibilityOff")
            import :: c_ptr
            type(c_ptr), value :: p
        end subroutine
        function get_scalar_visibility_c(p) bind(c, name="vtkPolyDataMapper_GetScalarVisibility") result(value)
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int) :: value
        end function
        subroutine set_scalar_mode_to_use_cell_field_data_c(p) bind(c, name="vtkPolyDataMapper_SetScalarModeToUseCellFieldData")
            import :: c_ptr
            type(c_ptr), value :: p
        end subroutine
        function get_scalar_mode_c(p) bind(c, name="vtkPolyDataMapper_GetScalarMode") result(value)
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int) :: value
        end function
        function get_array_name_c(p, text, capacity) bind(c, name="vtkPolyDataMapper_GetArrayName") result(length)
            import :: c_ptr, c_int, c_char
            type(c_ptr), value :: p
            character(kind=c_char), intent(inout) :: text(*)
            integer(c_int), value :: capacity
            integer(c_int) :: length
        end function
        subroutine interpolate_scalars_before_mapping_on_c(p) bind(c, name="vtkPolyDataMapper_InterpolateScalarsBeforeMappingOn")
            import :: c_ptr
            type(c_ptr), value :: p
        end subroutine
        subroutine interpolate_scalars_before_mapping_off_c(p) bind(c, name="vtkPolyDataMapper_InterpolateScalarsBeforeMappingOff")
            import :: c_ptr
            type(c_ptr), value :: p
        end subroutine
        function get_interpolate_scalars_before_mapping_c(p) &
            bind(c, name="vtkPolyDataMapper_GetInterpolateScalarsBeforeMapping") result(value)
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int) :: value
        end function
    end interface
contains
    subroutine mapper_new(this)
        class(vtkPolyDataMapper), intent(inout) :: this
        call this%AdoptInternalHandle(new_c())
    end subroutine

    subroutine mapper_connection(this, producer)
        class(vtkPolyDataMapper), intent(inout) :: this
        type(vtkContourFilter), intent(in) :: producer
        if (.not. c_associated(this%GetInternalHandle())) return
        if (.not. c_associated(producer%GetInternalHandle())) return
        call connection_c(this%GetInternalHandle(), producer%GetInternalHandle())
    end subroutine

    subroutine mapper_data(this, data)
        class(vtkPolyDataMapper), intent(inout) :: this
        type(vtkPolyData), intent(in) :: data
        if (.not. c_associated(this%GetInternalHandle())) return
        if (.not. c_associated(data%GetInternalHandle())) return
        call data_c(this%GetInternalHandle(), data%GetInternalHandle())
    end subroutine

    subroutine mapper_point_field(this)
        class(vtkPolyDataMapper), intent(inout) :: this
        if (c_associated(this%GetInternalHandle())) call point_field_c(this%GetInternalHandle())
    end subroutine

    subroutine mapper_select_array(this, name)
        class(vtkPolyDataMapper), intent(inout) :: this
        character(*), intent(in) :: name
        if (c_associated(this%GetInternalHandle())) call select_c(this%GetInternalHandle(), name // c_null_char)
    end subroutine

    subroutine mapper_lut(this, lut)
        class(vtkPolyDataMapper), intent(inout) :: this
        type(vtkLookupTable), intent(in) :: lut
        if (.not. c_associated(this%GetInternalHandle())) return
        if (.not. c_associated(lut%GetInternalHandle())) return
        call lut_c(this%GetInternalHandle(), lut%GetInternalHandle())
    end subroutine
    subroutine mapper_scalar_range(this, lo, hi)
        class(vtkPolyDataMapper), intent(inout) :: this
        real(rp), intent(in) :: lo, hi
        if (c_associated(this%GetInternalHandle())) &
            call scalar_range_c(this%GetInternalHandle(), real(lo,c_double), real(hi,c_double))
    end subroutine

    subroutine mapper_use_lut_range(this)
        class(vtkPolyDataMapper), intent(inout) :: this
        if (c_associated(this%GetInternalHandle())) call use_lut_range_c(this%GetInternalHandle())
    end subroutine

    subroutine mapper_scalar_visibility(this)
        class(vtkPolyDataMapper), intent(inout) :: this
        if (c_associated(this%GetInternalHandle())) call visibility_c(this%GetInternalHandle())
    end subroutine

    subroutine scalar_visibility_off(this)
        class(vtkPolyDataMapper), intent(inout) :: this
        if (c_associated(this%GetInternalHandle())) call scalar_visibility_off_c(this%GetInternalHandle())
    end subroutine

    logical function get_scalar_visibility(this) result(value)
        class(vtkPolyDataMapper), intent(in) :: this
        value = .false.
        if (c_associated(this%GetInternalHandle())) value = get_scalar_visibility_c(this%GetInternalHandle()) /= 0_c_int
    end function

    subroutine set_scalar_mode_to_use_cell_field_data(this)
        class(vtkPolyDataMapper), intent(inout) :: this
        if (c_associated(this%GetInternalHandle())) call set_scalar_mode_to_use_cell_field_data_c(this%GetInternalHandle())
    end subroutine

    integer(ip) function get_scalar_mode(this) result(value)
        class(vtkPolyDataMapper), intent(in) :: this
        value = 0_ip
        if (c_associated(this%GetInternalHandle())) value = int(get_scalar_mode_c(this%GetInternalHandle()), ip)
    end function

    subroutine get_array_name(this, text)
        class(vtkPolyDataMapper), intent(in) :: this
        character(:), allocatable, intent(out) :: text
        character(kind=c_char), allocatable :: buffer(:)
        integer(c_int) :: length, i

        allocate(buffer(1))
        length = get_array_name_c(this%GetInternalHandle(), buffer, 0_c_int)
        allocate(character(len=length) :: text)
        if (length < 1) return
        deallocate(buffer)
        allocate(buffer(length))
        length = get_array_name_c(this%GetInternalHandle(), buffer, length)
        do i = 1, length
            text(i:i) = buffer(i)
        end do
    end subroutine

    subroutine interpolate_scalars_before_mapping_on(this)
        class(vtkPolyDataMapper), intent(inout) :: this
        if (c_associated(this%GetInternalHandle())) call interpolate_scalars_before_mapping_on_c(this%GetInternalHandle())
    end subroutine

    subroutine interpolate_scalars_before_mapping_off(this)
        class(vtkPolyDataMapper), intent(inout) :: this
        if (c_associated(this%GetInternalHandle())) call interpolate_scalars_before_mapping_off_c(this%GetInternalHandle())
    end subroutine

    logical function get_interpolate_scalars_before_mapping(this) result(value)
        class(vtkPolyDataMapper), intent(in) :: this
        value = .false.
        if (c_associated(this%GetInternalHandle())) &
            value = get_interpolate_scalars_before_mapping_c(this%GetInternalHandle()) /= 0_c_int
    end function
end module
