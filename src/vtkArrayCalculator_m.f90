module vtkArrayCalculator_m
    use iso_c_binding, only: c_ptr, c_associated, c_char, c_null_char, c_int
    use vtk_precision_m, only: ip
    use vtkObjectHandle_m, only: vtkObjectHandle
    use vtkPolyData_m, only: vtkPolyData
    implicit none
    private
    public :: vtkArrayCalculator

    ! AddScalarVariable(variable, array [, component]) gives one component of an
    ! array a name for SetFunction, for example a stress component. The first
    ! component is 0, which is also the default. A negative one is ignored.
    type, extends(vtkObjectHandle) :: vtkArrayCalculator
    contains
        procedure :: New => filter_new
        procedure :: SetInputData => filter_set_input
        procedure :: SetAttributeTypeToCellData => cell_data
        procedure :: SetAttributeTypeToPointData => point_data
        procedure :: AddVectorArrayName => vector_array
        procedure :: AddScalarVariable => scalar_variable
        procedure :: SetFunction => expression
        procedure :: SetResultArrayName => result_name
        procedure :: Update => filter_update
        procedure :: GetOutput => filter_get_output
    end type

    interface
        function new_c() bind(c, name="vtkArrayCalculator_New") result(p)
            import :: c_ptr
            type(c_ptr) :: p
        end function
        subroutine input_c(p, data) bind(c, name="vtkArrayCalculator_SetInputData")
            import :: c_ptr
            type(c_ptr), value :: p, data
        end subroutine
        subroutine update_c(p) bind(c, name="vtkArrayCalculator_Update")
            import :: c_ptr
            type(c_ptr), value :: p
        end subroutine
        function output_c(p) bind(c, name="vtkArrayCalculator_GetOutput") result(data)
            import :: c_ptr
            type(c_ptr), value :: p
            type(c_ptr) :: data
        end function
        subroutine cell_data_c(p) bind(c, name="vtkArrayCalculator_SetAttributeTypeToCellData")
            import :: c_ptr
            type(c_ptr), value :: p
        end subroutine
        subroutine point_data_c(p) bind(c, name="vtkArrayCalculator_SetAttributeTypeToPointData")
            import :: c_ptr
            type(c_ptr), value :: p
        end subroutine
        subroutine vector_array_c(p, value) bind(c, name="vtkArrayCalculator_AddVectorArrayName")
            import :: c_ptr, c_char
            type(c_ptr), value :: p
            character(kind=c_char), intent(in) :: value(*)
        end subroutine
        subroutine scalar_variable_c(p, variable, array, component) bind(c, name="vtkArrayCalculator_AddScalarVariable")
            import :: c_ptr, c_char, c_int
            type(c_ptr), value :: p
            character(kind=c_char), intent(in) :: variable(*), array(*)
            integer(c_int), value :: component
        end subroutine
        subroutine expression_c(p, value) bind(c, name="vtkArrayCalculator_SetFunction")
            import :: c_ptr, c_char
            type(c_ptr), value :: p
            character(kind=c_char), intent(in) :: value(*)
        end subroutine
        subroutine result_name_c(p, value) bind(c, name="vtkArrayCalculator_SetResultArrayName")
            import :: c_ptr, c_char
            type(c_ptr), value :: p
            character(kind=c_char), intent(in) :: value(*)
        end subroutine
    end interface
contains
    subroutine filter_new(this)
        class(vtkArrayCalculator), intent(inout) :: this
        call this%AdoptInternalHandle(new_c())
    end subroutine

    subroutine filter_set_input(this, data)
        class(vtkArrayCalculator), intent(inout) :: this
        type(vtkPolyData), intent(in) :: data
        if (.not. c_associated(this%GetInternalHandle())) return
        if (.not. c_associated(data%GetInternalHandle())) return
        call input_c(this%GetInternalHandle(), data%GetInternalHandle())
    end subroutine

    subroutine filter_update(this)
        class(vtkArrayCalculator), intent(inout) :: this
        if (c_associated(this%GetInternalHandle())) call update_c(this%GetInternalHandle())
    end subroutine

    subroutine filter_get_output(this, data)
        class(vtkArrayCalculator), intent(in) :: this
        type(vtkPolyData), intent(inout) :: data
        call data%Delete()
        if (.not. c_associated(this%GetInternalHandle())) return
        call data%AdoptInternalHandle(output_c(this%GetInternalHandle()))
    end subroutine
    subroutine cell_data(this)
        class(vtkArrayCalculator), intent(inout) :: this
        if (.not. c_associated(this%GetInternalHandle())) return
        call cell_data_c(this%GetInternalHandle())
    end subroutine

    subroutine point_data(this)
        class(vtkArrayCalculator), intent(inout) :: this
        if (.not. c_associated(this%GetInternalHandle())) return
        call point_data_c(this%GetInternalHandle())
    end subroutine

    subroutine vector_array(this, value)
        class(vtkArrayCalculator), intent(inout) :: this
        character(*), intent(in) :: value
        if (.not. c_associated(this%GetInternalHandle())) return
        call vector_array_c(this%GetInternalHandle(), trim(value)//c_null_char)
    end subroutine

    subroutine scalar_variable(this, variable, array, component)
        class(vtkArrayCalculator), intent(inout) :: this
        character(*), intent(in) :: variable, array
        integer(ip), optional, intent(in) :: component
        integer(c_int) :: selected
        if (.not. c_associated(this%GetInternalHandle())) return
        selected = 0_c_int
        if (present(component)) selected = int(component, c_int)
        call scalar_variable_c(this%GetInternalHandle(), trim(variable)//c_null_char, trim(array)//c_null_char, selected)
    end subroutine

    subroutine expression(this, value)
        class(vtkArrayCalculator), intent(inout) :: this
        character(*), intent(in) :: value
        if (.not. c_associated(this%GetInternalHandle())) return
        call expression_c(this%GetInternalHandle(), trim(value)//c_null_char)
    end subroutine

    subroutine result_name(this, value)
        class(vtkArrayCalculator), intent(inout) :: this
        character(*), intent(in) :: value
        if (.not. c_associated(this%GetInternalHandle())) return
        call result_name_c(this%GetInternalHandle(), trim(value)//c_null_char)
    end subroutine

end module
