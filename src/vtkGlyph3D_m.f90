module vtkGlyph3D_m
    use iso_c_binding, only: c_ptr, c_associated, c_int, c_double, c_char, c_null_char
    use vtk_precision_m, only: ip, rp
    use vtkObjectHandle_m, only: vtkObjectHandle
    use vtkPolyData_m, only: vtkPolyData
    use vtkDataSet_m, only: vtkDataSet
    use vtkImageData_m, only: vtkImageData
    use vtkRectilinearGrid_m, only: vtkRectilinearGrid
    use vtkStructuredGrid_m, only: vtkStructuredGrid
    use vtkUnstructuredGrid_m, only: vtkUnstructuredGrid
    implicit none
    private
    public :: vtkGlyph3D

    ! Puts a copy of the source, for example an arrow, on each point of the input.
    !
    ! - Point arrays: SetInputArrayToProcess(k,0,0,FIELD_ASSOCIATION_POINTS,name).
    !   k: 0 scalars for the size and SetIndexMode, 1 vectors, 2 normals, 3 scalars
    !   for the color. Without this call the active arrays are used.
    ! - The default size is the scalar times ScaleFactor. For arrows use
    !   SetScaleModeToScaleByVector and SetColorModeToColorByVector.
    ! - Clamping maps the size from Range to 0...1. The source is along +x.
    ! - A zero vector does not turn the source. Scaled by the vector, it is a point.
    ! - A point whose vector or size is not finite gets no copy.
    ! - The optional argument of Update is false, and the output empty, for a cell
    !   array, a named array that does not exist, a vector with more than 3
    !   components, a source without points and settings that are not finite.
    ! - GetScaleMode: 0 scalar, 1 vector, 2 components, 3 off. GetColorMode: 0 scale,
    !   1 scalar, 2 vector. GetVectorMode: 0 vector, 1 normal, 2 off. GetIndexMode:
    !   0 off, 1 scalar, 2 vector. OutputPointsPrecision: 0 single, 1 double,
    !   2 default (single).
    type, extends(vtkObjectHandle) :: vtkGlyph3D
    contains
        procedure :: New => filter_new
        procedure, private :: input_0
        procedure, private :: input_1
        procedure, private :: input_2
        procedure, private :: input_3
        procedure, private :: input_4
        procedure, private :: input_5
        generic :: SetInputData => input_0, input_1, input_2, input_3, input_4, input_5
        procedure, private :: source_first
        procedure, private :: source_at
        generic :: SetSourceData => source_first, source_at
        procedure :: SetInputArrayToProcess => set_input_array
        procedure :: Update => filter_update
        procedure :: GetOutput => filter_get_output
        procedure :: SetScaling => set_scaling
        procedure :: GetScaling => get_scaling
        procedure :: ScalingOn => scaling_on
        procedure :: ScalingOff => scaling_off
        procedure :: SetScaleFactor => set_scale_factor
        procedure :: GetScaleFactor => get_scale_factor
        procedure :: SetOrient => set_orient
        procedure :: GetOrient => get_orient
        procedure :: OrientOn => orient_on
        procedure :: OrientOff => orient_off
        procedure :: SetClamping => set_clamping
        procedure :: GetClamping => get_clamping
        procedure :: ClampingOn => clamping_on
        procedure :: ClampingOff => clamping_off
        procedure :: SetGeneratePointIds => set_generate_point_ids
        procedure :: GetGeneratePointIds => get_generate_point_ids
        procedure :: GeneratePointIdsOn => generate_point_ids_on
        procedure :: GeneratePointIdsOff => generate_point_ids_off
        procedure :: SetFillCellData => set_fill_cell_data
        procedure :: GetFillCellData => get_fill_cell_data
        procedure :: FillCellDataOn => fill_cell_data_on
        procedure :: FillCellDataOff => fill_cell_data_off
        procedure :: SetOutputPointsPrecision => set_output_points_precision
        procedure :: GetOutputPointsPrecision => get_output_points_precision
        procedure :: SetScaleModeToScaleByScalar => set_scale_mode_scalar
        procedure :: SetScaleModeToScaleByVector => set_scale_mode_vector
        procedure :: SetScaleModeToScaleByVectorComponents => set_scale_mode_components
        procedure :: SetScaleModeToDataScalingOff => set_scale_mode_off
        procedure :: GetScaleMode => get_scale_mode
        procedure :: SetColorModeToColorByScale => set_color_mode_scale
        procedure :: SetColorModeToColorByScalar => set_color_mode_scalar
        procedure :: SetColorModeToColorByVector => set_color_mode_vector
        procedure :: GetColorMode => get_color_mode
        procedure :: SetVectorModeToUseVector => set_vector_mode_vector
        procedure :: SetVectorModeToUseNormal => set_vector_mode_normal
        procedure :: SetVectorModeToVectorRotationOff => set_vector_mode_off
        procedure :: GetVectorMode => get_vector_mode
        procedure :: SetIndexModeToScalar => set_index_mode_scalar
        procedure :: SetIndexModeToVector => set_index_mode_vector
        procedure :: SetIndexModeToOff => set_index_mode_off
        procedure :: GetIndexMode => get_index_mode
        procedure, private :: set_range_values
        procedure, private :: set_range_array
        generic :: SetRange => set_range_values, set_range_array
        procedure :: GetRange => get_range
    end type

    interface
        function new_c() bind(c, name="vtkGlyph3D_New") result(p)
            import :: c_ptr
            type(c_ptr) :: p
        end function
        function update_c(p) bind(c, name="vtkGlyph3D_Update") result(ok)
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int) :: ok
        end function
        function output_c(p) bind(c, name="vtkGlyph3D_GetOutput") result(data)
            import :: c_ptr
            type(c_ptr), value :: p
            type(c_ptr) :: data
        end function
        subroutine input_c(p, data) bind(c, name="vtkGlyph3D_SetInputData")
            import :: c_ptr
            type(c_ptr), value :: p, data
        end subroutine
        subroutine source_c(p, id, data) bind(c, name="vtkGlyph3D_SetSourceData")
            import :: c_ptr, c_int
            type(c_ptr), value :: p, data
            integer(c_int), value :: id
        end subroutine
        subroutine input_array_c(p, idx, port, connection, association, name) &
            bind(c, name="vtkGlyph3D_SetInputArrayToProcess")
            import :: c_ptr, c_int, c_char
            type(c_ptr), value :: p
            integer(c_int), value :: idx, port, connection, association
            character(kind=c_char), intent(in) :: name(*)
        end subroutine
        subroutine set_scaling_c(p, value) bind(c, name="vtkGlyph3D_SetScaling")
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int), value :: value
        end subroutine
        function get_scaling_c(p) bind(c, name="vtkGlyph3D_GetScaling") result(value)
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int) :: value
        end function
        subroutine set_scale_factor_c(p, value) bind(c, name="vtkGlyph3D_SetScaleFactor")
            import :: c_ptr, c_double
            type(c_ptr), value :: p
            real(c_double), value :: value
        end subroutine
        function get_scale_factor_c(p) bind(c, name="vtkGlyph3D_GetScaleFactor") result(value)
            import :: c_ptr, c_double
            type(c_ptr), value :: p
            real(c_double) :: value
        end function
        subroutine set_orient_c(p, value) bind(c, name="vtkGlyph3D_SetOrient")
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int), value :: value
        end subroutine
        function get_orient_c(p) bind(c, name="vtkGlyph3D_GetOrient") result(value)
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int) :: value
        end function
        subroutine set_clamping_c(p, value) bind(c, name="vtkGlyph3D_SetClamping")
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int), value :: value
        end subroutine
        function get_clamping_c(p) bind(c, name="vtkGlyph3D_GetClamping") result(value)
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int) :: value
        end function
        subroutine set_generate_point_ids_c(p, value) bind(c, name="vtkGlyph3D_SetGeneratePointIds")
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int), value :: value
        end subroutine
        function get_generate_point_ids_c(p) bind(c, name="vtkGlyph3D_GetGeneratePointIds") result(value)
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int) :: value
        end function
        subroutine set_fill_cell_data_c(p, value) bind(c, name="vtkGlyph3D_SetFillCellData")
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int), value :: value
        end subroutine
        function get_fill_cell_data_c(p) bind(c, name="vtkGlyph3D_GetFillCellData") result(value)
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int) :: value
        end function
        subroutine set_output_points_precision_c(p, value) bind(c, name="vtkGlyph3D_SetOutputPointsPrecision")
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int), value :: value
        end subroutine
        function get_output_points_precision_c(p) bind(c, name="vtkGlyph3D_GetOutputPointsPrecision") result(value)
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int) :: value
        end function
        subroutine set_scale_mode_scalar_c(p) bind(c, name="vtkGlyph3D_SetScaleModeToScaleByScalar")
            import :: c_ptr
            type(c_ptr), value :: p
        end subroutine
        subroutine set_scale_mode_vector_c(p) bind(c, name="vtkGlyph3D_SetScaleModeToScaleByVector")
            import :: c_ptr
            type(c_ptr), value :: p
        end subroutine
        subroutine set_scale_mode_components_c(p) bind(c, name="vtkGlyph3D_SetScaleModeToScaleByVectorComponents")
            import :: c_ptr
            type(c_ptr), value :: p
        end subroutine
        subroutine set_scale_mode_off_c(p) bind(c, name="vtkGlyph3D_SetScaleModeToDataScalingOff")
            import :: c_ptr
            type(c_ptr), value :: p
        end subroutine
        function get_scale_mode_c(p) bind(c, name="vtkGlyph3D_GetScaleMode") result(value)
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int) :: value
        end function
        subroutine set_color_mode_scale_c(p) bind(c, name="vtkGlyph3D_SetColorModeToColorByScale")
            import :: c_ptr
            type(c_ptr), value :: p
        end subroutine
        subroutine set_color_mode_scalar_c(p) bind(c, name="vtkGlyph3D_SetColorModeToColorByScalar")
            import :: c_ptr
            type(c_ptr), value :: p
        end subroutine
        subroutine set_color_mode_vector_c(p) bind(c, name="vtkGlyph3D_SetColorModeToColorByVector")
            import :: c_ptr
            type(c_ptr), value :: p
        end subroutine
        function get_color_mode_c(p) bind(c, name="vtkGlyph3D_GetColorMode") result(value)
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int) :: value
        end function
        subroutine set_vector_mode_vector_c(p) bind(c, name="vtkGlyph3D_SetVectorModeToUseVector")
            import :: c_ptr
            type(c_ptr), value :: p
        end subroutine
        subroutine set_vector_mode_normal_c(p) bind(c, name="vtkGlyph3D_SetVectorModeToUseNormal")
            import :: c_ptr
            type(c_ptr), value :: p
        end subroutine
        subroutine set_vector_mode_off_c(p) bind(c, name="vtkGlyph3D_SetVectorModeToVectorRotationOff")
            import :: c_ptr
            type(c_ptr), value :: p
        end subroutine
        function get_vector_mode_c(p) bind(c, name="vtkGlyph3D_GetVectorMode") result(value)
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int) :: value
        end function
        subroutine set_index_mode_scalar_c(p) bind(c, name="vtkGlyph3D_SetIndexModeToScalar")
            import :: c_ptr
            type(c_ptr), value :: p
        end subroutine
        subroutine set_index_mode_vector_c(p) bind(c, name="vtkGlyph3D_SetIndexModeToVector")
            import :: c_ptr
            type(c_ptr), value :: p
        end subroutine
        subroutine set_index_mode_off_c(p) bind(c, name="vtkGlyph3D_SetIndexModeToOff")
            import :: c_ptr
            type(c_ptr), value :: p
        end subroutine
        function get_index_mode_c(p) bind(c, name="vtkGlyph3D_GetIndexMode") result(value)
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int) :: value
        end function
        subroutine set_range_c(p, value) bind(c, name="vtkGlyph3D_SetRange")
            import :: c_ptr, c_double
            type(c_ptr), value :: p
            real(c_double), intent(in) :: value(2)
        end subroutine
        subroutine get_range_c(p, value) bind(c, name="vtkGlyph3D_GetRange")
            import :: c_ptr, c_double
            type(c_ptr), value :: p
            real(c_double), intent(inout) :: value(2)
        end subroutine
    end interface
contains
    subroutine filter_new(this)
        class(vtkGlyph3D), intent(inout) :: this
        call this%AdoptInternalHandle(new_c())
    end subroutine

    subroutine filter_update(this, ok)
        class(vtkGlyph3D), intent(inout) :: this
        logical, optional, intent(out) :: ok
        logical :: success
        success = .false.
        if (c_associated(this%GetInternalHandle())) success = update_c(this%GetInternalHandle()) /= 0_c_int
        if (present(ok)) ok = success
    end subroutine

    subroutine filter_get_output(this, data)
        class(vtkGlyph3D), intent(in) :: this
        type(vtkPolyData), intent(inout) :: data
        call data%Delete()
        if (c_associated(this%GetInternalHandle())) call data%AdoptInternalHandle(output_c(this%GetInternalHandle()))
    end subroutine

    subroutine input_0(this, data)
        class(vtkGlyph3D), intent(inout) :: this
        class(vtkUnstructuredGrid), intent(in) :: data
        if (c_associated(this%GetInternalHandle()) .and. c_associated(data%GetInternalHandle())) &
            call input_c(this%GetInternalHandle(), data%GetInternalHandle())
    end subroutine

    subroutine input_1(this, data)
        class(vtkGlyph3D), intent(inout) :: this
        class(vtkPolyData), intent(in) :: data
        if (c_associated(this%GetInternalHandle()) .and. c_associated(data%GetInternalHandle())) &
            call input_c(this%GetInternalHandle(), data%GetInternalHandle())
    end subroutine

    subroutine input_2(this, data)
        class(vtkGlyph3D), intent(inout) :: this
        class(vtkImageData), intent(in) :: data
        if (c_associated(this%GetInternalHandle()) .and. c_associated(data%GetInternalHandle())) &
            call input_c(this%GetInternalHandle(), data%GetInternalHandle())
    end subroutine

    subroutine input_3(this, data)
        class(vtkGlyph3D), intent(inout) :: this
        class(vtkRectilinearGrid), intent(in) :: data
        if (c_associated(this%GetInternalHandle()) .and. c_associated(data%GetInternalHandle())) &
            call input_c(this%GetInternalHandle(), data%GetInternalHandle())
    end subroutine

    subroutine input_4(this, data)
        class(vtkGlyph3D), intent(inout) :: this
        class(vtkStructuredGrid), intent(in) :: data
        if (c_associated(this%GetInternalHandle()) .and. c_associated(data%GetInternalHandle())) &
            call input_c(this%GetInternalHandle(), data%GetInternalHandle())
    end subroutine

    subroutine input_5(this, data)
        class(vtkGlyph3D), intent(inout) :: this
        class(vtkDataSet), intent(in) :: data
        if (c_associated(this%GetInternalHandle()) .and. c_associated(data%GetInternalHandle())) &
            call input_c(this%GetInternalHandle(), data%GetInternalHandle())
    end subroutine

    subroutine source_first(this, data)
        class(vtkGlyph3D), intent(inout) :: this
        type(vtkPolyData), intent(in) :: data
        call this%SetSourceData(0_ip, data)
    end subroutine

    subroutine source_at(this, id, data)
        class(vtkGlyph3D), intent(inout) :: this
        integer(ip), intent(in) :: id
        type(vtkPolyData), intent(in) :: data
        if (c_associated(this%GetInternalHandle()) .and. c_associated(data%GetInternalHandle())) &
            call source_c(this%GetInternalHandle(), int(id, c_int), data%GetInternalHandle())
    end subroutine

    subroutine set_input_array(this, idx, port, connection, association, name)
        class(vtkGlyph3D), intent(inout) :: this
        integer(ip), intent(in) :: idx, port, connection, association
        character(*), intent(in) :: name
        if (c_associated(this%GetInternalHandle())) &
            call input_array_c(this%GetInternalHandle(), int(idx, c_int), int(port, c_int), &
                               int(connection, c_int), int(association, c_int), trim(name)//c_null_char)
    end subroutine

    subroutine set_scaling(this, value)
        class(vtkGlyph3D), intent(inout) :: this
        logical, intent(in) :: value
        if (c_associated(this%GetInternalHandle())) call set_scaling_c(this%GetInternalHandle(), merge(1_c_int, 0_c_int, value))
    end subroutine

    logical function get_scaling(this) result(value)
        class(vtkGlyph3D), intent(in) :: this
        value = .false.
        if (c_associated(this%GetInternalHandle())) value = get_scaling_c(this%GetInternalHandle()) /= 0_c_int
    end function

    subroutine scaling_on(this)
        class(vtkGlyph3D), intent(inout) :: this
        call this%SetScaling(.true.)
    end subroutine

    subroutine scaling_off(this)
        class(vtkGlyph3D), intent(inout) :: this
        call this%SetScaling(.false.)
    end subroutine

    subroutine set_scale_factor(this, value)
        class(vtkGlyph3D), intent(inout) :: this
        real(rp), intent(in) :: value
        if (c_associated(this%GetInternalHandle())) call set_scale_factor_c(this%GetInternalHandle(), real(value, c_double))
    end subroutine

    real(rp) function get_scale_factor(this) result(value)
        class(vtkGlyph3D), intent(in) :: this
        value = 0._rp
        if (c_associated(this%GetInternalHandle())) value = real(get_scale_factor_c(this%GetInternalHandle()), rp)
    end function

    subroutine set_orient(this, value)
        class(vtkGlyph3D), intent(inout) :: this
        logical, intent(in) :: value
        if (c_associated(this%GetInternalHandle())) call set_orient_c(this%GetInternalHandle(), merge(1_c_int, 0_c_int, value))
    end subroutine

    logical function get_orient(this) result(value)
        class(vtkGlyph3D), intent(in) :: this
        value = .false.
        if (c_associated(this%GetInternalHandle())) value = get_orient_c(this%GetInternalHandle()) /= 0_c_int
    end function

    subroutine orient_on(this)
        class(vtkGlyph3D), intent(inout) :: this
        call this%SetOrient(.true.)
    end subroutine

    subroutine orient_off(this)
        class(vtkGlyph3D), intent(inout) :: this
        call this%SetOrient(.false.)
    end subroutine

    subroutine set_clamping(this, value)
        class(vtkGlyph3D), intent(inout) :: this
        logical, intent(in) :: value
        if (c_associated(this%GetInternalHandle())) call set_clamping_c(this%GetInternalHandle(), merge(1_c_int, 0_c_int, value))
    end subroutine

    logical function get_clamping(this) result(value)
        class(vtkGlyph3D), intent(in) :: this
        value = .false.
        if (c_associated(this%GetInternalHandle())) value = get_clamping_c(this%GetInternalHandle()) /= 0_c_int
    end function

    subroutine clamping_on(this)
        class(vtkGlyph3D), intent(inout) :: this
        call this%SetClamping(.true.)
    end subroutine

    subroutine clamping_off(this)
        class(vtkGlyph3D), intent(inout) :: this
        call this%SetClamping(.false.)
    end subroutine

    subroutine set_generate_point_ids(this, value)
        class(vtkGlyph3D), intent(inout) :: this
        logical, intent(in) :: value
        if (c_associated(this%GetInternalHandle())) &
            call set_generate_point_ids_c(this%GetInternalHandle(), merge(1_c_int, 0_c_int, value))
    end subroutine

    logical function get_generate_point_ids(this) result(value)
        class(vtkGlyph3D), intent(in) :: this
        value = .false.
        if (c_associated(this%GetInternalHandle())) value = get_generate_point_ids_c(this%GetInternalHandle()) /= 0_c_int
    end function

    subroutine generate_point_ids_on(this)
        class(vtkGlyph3D), intent(inout) :: this
        call this%SetGeneratePointIds(.true.)
    end subroutine

    subroutine generate_point_ids_off(this)
        class(vtkGlyph3D), intent(inout) :: this
        call this%SetGeneratePointIds(.false.)
    end subroutine

    subroutine set_fill_cell_data(this, value)
        class(vtkGlyph3D), intent(inout) :: this
        logical, intent(in) :: value
        if (c_associated(this%GetInternalHandle())) &
            call set_fill_cell_data_c(this%GetInternalHandle(), merge(1_c_int, 0_c_int, value))
    end subroutine

    logical function get_fill_cell_data(this) result(value)
        class(vtkGlyph3D), intent(in) :: this
        value = .false.
        if (c_associated(this%GetInternalHandle())) value = get_fill_cell_data_c(this%GetInternalHandle()) /= 0_c_int
    end function

    subroutine fill_cell_data_on(this)
        class(vtkGlyph3D), intent(inout) :: this
        call this%SetFillCellData(.true.)
    end subroutine

    subroutine fill_cell_data_off(this)
        class(vtkGlyph3D), intent(inout) :: this
        call this%SetFillCellData(.false.)
    end subroutine

    subroutine set_output_points_precision(this, value)
        class(vtkGlyph3D), intent(inout) :: this
        integer(ip), intent(in) :: value
        if (c_associated(this%GetInternalHandle())) call set_output_points_precision_c(this%GetInternalHandle(), int(value, c_int))
    end subroutine

    integer(ip) function get_output_points_precision(this) result(value)
        class(vtkGlyph3D), intent(in) :: this
        value = 0_ip
        if (c_associated(this%GetInternalHandle())) value = int(get_output_points_precision_c(this%GetInternalHandle()), ip)
    end function

    subroutine set_scale_mode_scalar(this)
        class(vtkGlyph3D), intent(inout) :: this
        if (c_associated(this%GetInternalHandle())) call set_scale_mode_scalar_c(this%GetInternalHandle())
    end subroutine

    subroutine set_scale_mode_vector(this)
        class(vtkGlyph3D), intent(inout) :: this
        if (c_associated(this%GetInternalHandle())) call set_scale_mode_vector_c(this%GetInternalHandle())
    end subroutine

    subroutine set_scale_mode_components(this)
        class(vtkGlyph3D), intent(inout) :: this
        if (c_associated(this%GetInternalHandle())) call set_scale_mode_components_c(this%GetInternalHandle())
    end subroutine

    subroutine set_scale_mode_off(this)
        class(vtkGlyph3D), intent(inout) :: this
        if (c_associated(this%GetInternalHandle())) call set_scale_mode_off_c(this%GetInternalHandle())
    end subroutine

    integer(ip) function get_scale_mode(this) result(value)
        class(vtkGlyph3D), intent(in) :: this
        value = 0_ip
        if (c_associated(this%GetInternalHandle())) value = int(get_scale_mode_c(this%GetInternalHandle()), ip)
    end function

    subroutine set_color_mode_scale(this)
        class(vtkGlyph3D), intent(inout) :: this
        if (c_associated(this%GetInternalHandle())) call set_color_mode_scale_c(this%GetInternalHandle())
    end subroutine

    subroutine set_color_mode_scalar(this)
        class(vtkGlyph3D), intent(inout) :: this
        if (c_associated(this%GetInternalHandle())) call set_color_mode_scalar_c(this%GetInternalHandle())
    end subroutine

    subroutine set_color_mode_vector(this)
        class(vtkGlyph3D), intent(inout) :: this
        if (c_associated(this%GetInternalHandle())) call set_color_mode_vector_c(this%GetInternalHandle())
    end subroutine

    integer(ip) function get_color_mode(this) result(value)
        class(vtkGlyph3D), intent(in) :: this
        value = 0_ip
        if (c_associated(this%GetInternalHandle())) value = int(get_color_mode_c(this%GetInternalHandle()), ip)
    end function

    subroutine set_vector_mode_vector(this)
        class(vtkGlyph3D), intent(inout) :: this
        if (c_associated(this%GetInternalHandle())) call set_vector_mode_vector_c(this%GetInternalHandle())
    end subroutine

    subroutine set_vector_mode_normal(this)
        class(vtkGlyph3D), intent(inout) :: this
        if (c_associated(this%GetInternalHandle())) call set_vector_mode_normal_c(this%GetInternalHandle())
    end subroutine

    subroutine set_vector_mode_off(this)
        class(vtkGlyph3D), intent(inout) :: this
        if (c_associated(this%GetInternalHandle())) call set_vector_mode_off_c(this%GetInternalHandle())
    end subroutine

    integer(ip) function get_vector_mode(this) result(value)
        class(vtkGlyph3D), intent(in) :: this
        value = 0_ip
        if (c_associated(this%GetInternalHandle())) value = int(get_vector_mode_c(this%GetInternalHandle()), ip)
    end function

    subroutine set_index_mode_scalar(this)
        class(vtkGlyph3D), intent(inout) :: this
        if (c_associated(this%GetInternalHandle())) call set_index_mode_scalar_c(this%GetInternalHandle())
    end subroutine

    subroutine set_index_mode_vector(this)
        class(vtkGlyph3D), intent(inout) :: this
        if (c_associated(this%GetInternalHandle())) call set_index_mode_vector_c(this%GetInternalHandle())
    end subroutine

    subroutine set_index_mode_off(this)
        class(vtkGlyph3D), intent(inout) :: this
        if (c_associated(this%GetInternalHandle())) call set_index_mode_off_c(this%GetInternalHandle())
    end subroutine

    integer(ip) function get_index_mode(this) result(value)
        class(vtkGlyph3D), intent(in) :: this
        value = 0_ip
        if (c_associated(this%GetInternalHandle())) value = int(get_index_mode_c(this%GetInternalHandle()), ip)
    end function

    subroutine set_range_values(this, minimum, maximum)
        class(vtkGlyph3D), intent(inout) :: this
        real(rp), intent(in) :: minimum, maximum
        call this%SetRange([minimum, maximum])
    end subroutine

    subroutine set_range_array(this, value)
        class(vtkGlyph3D), intent(inout) :: this
        real(rp), intent(in) :: value(2)
        if (c_associated(this%GetInternalHandle())) call set_range_c(this%GetInternalHandle(), real(value, c_double))
    end subroutine

    subroutine get_range(this, value)
        class(vtkGlyph3D), intent(in) :: this
        real(rp), intent(out) :: value(2)
        real(c_double) :: current(2)
        current = 0._c_double
        if (c_associated(this%GetInternalHandle())) call get_range_c(this%GetInternalHandle(), current)
        value = real(current, rp)
    end subroutine
end module
