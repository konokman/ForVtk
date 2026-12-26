module vtkDataSetMapper_m
    use iso_c_binding, only: c_ptr, c_int64_t, c_associated, c_double, c_null_char, c_char, c_int
    use vtk_precision_m, only: rp, ip
    use vtkObjectHandle_m, only: vtkObjectHandle
    use vtkUnstructuredGrid_m, only: vtkUnstructuredGrid
    use vtkPolyData_m, only: vtkPolyData
    use vtkRectilinearGrid_m, only: vtkRectilinearGrid
    use vtkImageData_m, only: vtkImageData
    use vtkStructuredGrid_m, only: vtkStructuredGrid
    use vtkLookupTable_m, only: vtkLookupTable
    implicit none
    private
    public :: vtkDataSetMapper
    type, extends(vtkObjectHandle) :: vtkDataSetMapper
    contains
        procedure :: New => mapper_new
        procedure, private :: mapper_input
        procedure, private :: mapper_input_poly
        procedure, private :: mapper_input_rect
        procedure, private :: mapper_input_struct
        procedure, private :: mapper_input_image
        generic :: SetInputData => mapper_input, mapper_input_poly, mapper_input_rect, mapper_input_struct, mapper_input_image
        procedure :: ForVtkIsColorArraySelected => mapper_color_selected
        procedure :: SetColorModeToMapScalars => mapper_map_scalars
        procedure :: ForVtkGetColorMode => mapper_color_mode
        procedure :: ForVtkGetScalarMode => mapper_scalar_mode
        procedure :: ForVtkGetScalarRange => mapper_get_range
        procedure :: GetScalarVisibility => get_scalar_visibility
        procedure :: ScalarVisibilityOn => scalar_on
        procedure :: ScalarVisibilityOff => scalar_off
        procedure :: SetScalarModeToUsePointFieldData => point_field
        procedure :: SetScalarModeToUseCellFieldData => cell_field
        procedure :: SelectColorArray => select_array
        procedure :: SetLookupTable => mapper_lut
        procedure :: SetScalarRange => scalar_range
        procedure :: ForVtkGetInputNumberOfPoints => mapper_input_points
        procedure :: InterpolateScalarsBeforeMappingOn => interpolate_scalars_before_mapping_on
        procedure :: InterpolateScalarsBeforeMappingOff => interpolate_scalars_before_mapping_off
        procedure :: GetInterpolateScalarsBeforeMapping => get_interpolate_scalars_before_mapping
    end type
    interface
        function visibility_c(m) bind(c, name="vtkDataSetMapper_GetScalarVisibility") result(enabled)
            import :: c_ptr, c_int
            type(c_ptr), value :: m
            integer(c_int) :: enabled
        end function
        function selected_c(m,name) bind(c,name="vtkDataSetMapper_ForVtkIsColorArraySelected") result(ok)
            import c_ptr,c_char,c_int
            type(c_ptr),value :: m
            character(c_char),intent(in) :: name(*)
            integer(c_int) :: ok
        end function
        function new_c() bind(c, name='fv_dataset_mapper_new') result(p)
            import c_ptr
            type(c_ptr) :: p
        end function
        subroutine input_c(m, d) bind(c, name='fv_dataset_mapper_input')
            import c_ptr
            type(c_ptr), value :: m, d
        end subroutine
        function count_c(m) bind(c, name='fv_dataset_mapper_input_points') result(n)
            import c_ptr, c_int64_t
            type(c_ptr), value :: m
            integer(c_int64_t) :: n
        end function
        subroutine scalar_on_c(m) bind(c,name='vtkDataSetMapper_ScalarVisibilityOn')
            import c_ptr
            type(c_ptr), value :: m
        end subroutine
        subroutine scalar_off_c(m) bind(c, name='vtkDataSetMapper_ScalarVisibilityOff')
            import :: c_ptr
            type(c_ptr), value :: m
        end subroutine

        subroutine point_field_c(m) bind(c,name='vtkDataSetMapper_SetScalarModeToUsePointFieldData')
            import c_ptr
            type(c_ptr), value :: m
        end subroutine
        subroutine cell_field_c(m) bind(c,name='vtkDataSetMapper_SetScalarModeToUseCellFieldData')
            import c_ptr
            type(c_ptr), value :: m
        end subroutine
        subroutine select_array_c(m,name) bind(c,name='vtkDataSetMapper_SelectColorArray')
            import c_ptr,c_char
            type(c_ptr), value :: m
            character(c_char), intent(in) :: name(*)
        end subroutine
        subroutine scalar_range_c(m,lo,hi) bind(c,name='vtkDataSetMapper_SetScalarRange')
            import c_ptr,c_double
            type(c_ptr), value :: m
            real(c_double), value :: lo,hi
        end subroutine
        subroutine lut_c(m,l) bind(c,name='fv_c2_mapper_lut')
            import c_ptr
            type(c_ptr),value :: m,l
        end subroutine
        subroutine map_scalars_c(m) bind(c,name='vtkDataSetMapper_SetColorModeToMapScalars')
            import c_ptr
            type(c_ptr),value :: m
        end subroutine
        function color_mode_c(m) bind(c,name='vtkDataSetMapper_GetColorMode') result(v)
            import c_ptr,c_int
            type(c_ptr),value :: m
            integer(c_int) :: v
        end function
        function scalar_mode_c(m) bind(c,name='vtkDataSetMapper_GetScalarMode') result(v)
            import c_ptr,c_int
            type(c_ptr),value :: m
            integer(c_int) :: v
        end function
        subroutine get_range_c(m,rng) bind(c,name='vtkDataSetMapper_GetScalarRange')
            import c_ptr,c_double
            type(c_ptr),value :: m
            real(c_double),intent(out) :: rng(2)
        end subroutine
        subroutine interpolate_scalars_before_mapping_on_c(p) bind(c, name="vtkDataSetMapper_InterpolateScalarsBeforeMappingOn")
            import :: c_ptr
            type(c_ptr), value :: p
        end subroutine
        subroutine interpolate_scalars_before_mapping_off_c(p) bind(c, name="vtkDataSetMapper_InterpolateScalarsBeforeMappingOff")
            import :: c_ptr
            type(c_ptr), value :: p
        end subroutine
        function get_interpolate_scalars_before_mapping_c(p) &
            bind(c, name="vtkDataSetMapper_GetInterpolateScalarsBeforeMapping") result(value)
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int) :: value
        end function
    end interface
contains
    logical function get_scalar_visibility(this) result(enabled)
        class(vtkDataSetMapper), intent(in) :: this

        enabled = .false.
        if (.not. c_associated(this%GetInternalHandle())) return
        enabled = visibility_c(this%GetInternalHandle()) /= 0
    end function

    subroutine mapper_new(this)
        class(vtkDataSetMapper), intent(inout) :: this
        call this%AdoptInternalHandle(new_c())
    end subroutine
    subroutine mapper_input(this, data)
        class(vtkDataSetMapper), intent(inout) :: this
        type(vtkUnstructuredGrid), intent(in) :: data
        if (c_associated(this%GetInternalHandle()) .and. c_associated(data%GetInternalHandle())) &
            call input_c(this%GetInternalHandle(), data%GetInternalHandle())
    end subroutine
    subroutine mapper_input_poly(this,data)
        class(vtkDataSetMapper),intent(inout) :: this
        type(vtkPolyData),intent(in) :: data
        if(c_associated(this%GetInternalHandle()).and.c_associated(data%GetInternalHandle())) &
            call input_c(this%GetInternalHandle(),data%GetInternalHandle())
    end subroutine
    subroutine mapper_input_rect(this,data)
        class(vtkDataSetMapper),intent(inout) :: this
        type(vtkRectilinearGrid),intent(in) :: data
        if(c_associated(this%GetInternalHandle()).and.c_associated(data%GetInternalHandle())) &
            call input_c(this%GetInternalHandle(),data%GetInternalHandle())
    end subroutine
    subroutine mapper_input_struct(this,data)
        class(vtkDataSetMapper),intent(inout) :: this
        type(vtkStructuredGrid),intent(in) :: data
        if(c_associated(this%GetInternalHandle()).and.c_associated(data%GetInternalHandle())) &
            call input_c(this%GetInternalHandle(),data%GetInternalHandle())
    end subroutine
    subroutine mapper_input_image(this,data)
        class(vtkDataSetMapper),intent(inout) :: this
        type(vtkImageData),intent(in) :: data
        if(c_associated(this%GetInternalHandle()).and.c_associated(data%GetInternalHandle())) &
            call input_c(this%GetInternalHandle(),data%GetInternalHandle())
    end subroutine
    logical function mapper_color_selected(this,name) result(ok)
        class(vtkDataSetMapper),intent(in) :: this
        character(*),intent(in) :: name
        ok=.false.
        if(c_associated(this%GetInternalHandle())) ok=selected_c(this%GetInternalHandle(),trim(name)//c_null_char)/=0
    end function
    function mapper_input_points(this) result(n)
        class(vtkDataSetMapper), intent(in) :: this
        integer(c_int64_t) :: n
        n = -1
        if (c_associated(this%GetInternalHandle())) n = count_c(this%GetInternalHandle())
    end function
    subroutine scalar_off(this)
        class(vtkDataSetMapper), intent(inout) :: this

        if (c_associated(this%GetInternalHandle())) then
            call scalar_off_c(this%GetInternalHandle())
        end if
    end subroutine scalar_off

    subroutine scalar_on(this)
        class(vtkDataSetMapper), intent(inout) :: this
        if(c_associated(this%GetInternalHandle())) call scalar_on_c(this%GetInternalHandle())
    end subroutine
    subroutine point_field(this)
        class(vtkDataSetMapper), intent(inout) :: this
        if(c_associated(this%GetInternalHandle())) call point_field_c(this%GetInternalHandle())
    end subroutine
    subroutine cell_field(this)
        class(vtkDataSetMapper), intent(inout) :: this
        if(c_associated(this%GetInternalHandle())) call cell_field_c(this%GetInternalHandle())
    end subroutine
    subroutine select_array(this,name)
        class(vtkDataSetMapper), intent(inout) :: this
        character(*), intent(in) :: name
        if(c_associated(this%GetInternalHandle())) call select_array_c(this%GetInternalHandle(),trim(name)//c_null_char)
    end subroutine
    subroutine scalar_range(this,lo,hi)
        class(vtkDataSetMapper), intent(inout) :: this
        real(rp), intent(in) :: lo,hi
        if(c_associated(this%GetInternalHandle())) call scalar_range_c(this%GetInternalHandle(),real(lo,c_double),real(hi,c_double))
    end subroutine
    subroutine mapper_lut(this,lut)
        class(vtkDataSetMapper),intent(inout) :: this
        type(vtkLookupTable),intent(in) :: lut
        if(c_associated(this%GetInternalHandle())) call lut_c(this%GetInternalHandle(),lut%GetInternalHandle())
    end subroutine
    subroutine mapper_map_scalars(this)
        class(vtkDataSetMapper),intent(inout) :: this
        if(c_associated(this%GetInternalHandle())) call map_scalars_c(this%GetInternalHandle())
    end subroutine
    integer(ip) function mapper_color_mode(this) result(v)
        class(vtkDataSetMapper),intent(in) :: this
        v=-1
        if(c_associated(this%GetInternalHandle())) v=int(color_mode_c(this%GetInternalHandle()), ip)
    end function
    integer(ip) function mapper_scalar_mode(this) result(v)
        class(vtkDataSetMapper),intent(in) :: this
        v=-1
        if(c_associated(this%GetInternalHandle())) v=int(scalar_mode_c(this%GetInternalHandle()), ip)
    end function
    subroutine mapper_get_range(this,rng)
        class(vtkDataSetMapper),intent(in) :: this
        real(rp), intent(out) :: rng(2)
        real(c_double) :: native_range(2)

        rng = -huge(1.0_rp)
        if (c_associated(this%GetInternalHandle())) then
            call get_range_c(this%GetInternalHandle(), native_range)
            rng = real(native_range, rp)
        end if
    end subroutine

    subroutine interpolate_scalars_before_mapping_on(this)
        class(vtkDataSetMapper), intent(inout) :: this
        if (c_associated(this%GetInternalHandle())) call interpolate_scalars_before_mapping_on_c(this%GetInternalHandle())
    end subroutine

    subroutine interpolate_scalars_before_mapping_off(this)
        class(vtkDataSetMapper), intent(inout) :: this
        if (c_associated(this%GetInternalHandle())) call interpolate_scalars_before_mapping_off_c(this%GetInternalHandle())
    end subroutine

    logical function get_interpolate_scalars_before_mapping(this) result(value)
        class(vtkDataSetMapper), intent(in) :: this
        value = .false.
        if (c_associated(this%GetInternalHandle())) &
            value = get_interpolate_scalars_before_mapping_c(this%GetInternalHandle()) /= 0_c_int
    end function
end module
