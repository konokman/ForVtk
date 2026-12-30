module vtkWarpVector_m
    use iso_c_binding, only: c_ptr, c_associated, c_int, c_char, c_null_char, c_double
    use vtkObjectHandle_m, only: vtkObjectHandle
    use vtkPolyData_m, only: vtkPolyData
    use vtkUnstructuredGrid_m, only: vtkUnstructuredGrid
    use vtk_precision_m, only: ip, rp
    implicit none
    private
    public :: vtkWarpVector

    ! Moves the points by ScaleFactor times a point vector, for example a displacement.
    !
    ! - The input is a vtkUnstructuredGrid or a vtkPolyData, and the output has the
    !   same type. GetOutput for the other type gives an empty object.
    ! - Choose the array with SetInputArrayToProcess(0,0,0,FIELD_ASSOCIATION_POINTS,name).
    ! - The optional argument of Update is false for a cell array, vectors without 3
    !   components, too few vectors and a ScaleFactor that is not finite. The output
    !   is then empty. If there is no such array it is also false, but the output has
    !   the points of the input, as in VTK.
    type, extends(vtkObjectHandle) :: vtkWarpVector
    contains
        procedure :: New => filter_new
        procedure, private :: filter_set_input
        procedure, private :: filter_set_input_poly
        generic :: SetInputData => filter_set_input, filter_set_input_poly
        procedure :: SetInputArrayToProcess => set_input_array
        procedure :: SetScaleFactor => set_scale_factor
        procedure :: GetScaleFactor => get_scale_factor
        procedure :: Update => filter_update
        procedure, private :: filter_get_output
        procedure, private :: filter_get_output_poly
        generic :: GetOutput => filter_get_output, filter_get_output_poly
    end type

    interface
        function new_c() bind(c, name="vtkWarpVector_New") result(p)
            import :: c_ptr
            type(c_ptr) :: p
        end function
        subroutine input_c(p, data) bind(c, name="vtkWarpVector_SetInputData")
            import :: c_ptr
            type(c_ptr), value :: p, data
        end subroutine
        function update_c(p) bind(c, name="vtkWarpVector_Update") result(ok)
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int) :: ok
        end function
        function output_poly_c(p) bind(c, name="vtkWarpVector_GetOutput_PolyData") result(data)
            import :: c_ptr
            type(c_ptr), value :: p
            type(c_ptr) :: data
        end function
        function output_c(p) bind(c, name="vtkWarpVector_GetOutput") result(data)
            import :: c_ptr
            type(c_ptr), value :: p
            type(c_ptr) :: data
        end function
        subroutine scalars_c(p, idx, port, connection, association, name) bind(c, name="vtkWarpVector_SetInputArrayToProcess")
            import :: c_ptr, c_int, c_char
            type(c_ptr), value :: p
            integer(c_int), value :: idx, port, connection, association
            character(kind=c_char), intent(in) :: name(*)
        end subroutine
        subroutine scale_c(p, scale) bind(c, name="vtkWarpVector_SetScaleFactor")
            import :: c_ptr, c_double
            type(c_ptr), value :: p
            real(c_double), value :: scale
        end subroutine
        function get_scale_c(p) bind(c, name="vtkWarpVector_GetScaleFactor") result(scale)
            import :: c_ptr, c_double
            type(c_ptr), value :: p
            real(c_double) :: scale
        end function
    end interface
contains
    subroutine filter_new(this)
        class(vtkWarpVector), intent(inout) :: this
        call this%AdoptInternalHandle(new_c())
    end subroutine

    subroutine filter_set_input(this, data)
        class(vtkWarpVector), intent(inout) :: this
        type(vtkUnstructuredGrid), intent(in) :: data
        if (.not. c_associated(this%GetInternalHandle())) return
        if (.not. c_associated(data%GetInternalHandle())) return
        call input_c(this%GetInternalHandle(), data%GetInternalHandle())
    end subroutine

    subroutine filter_set_input_poly(this, data)
        class(vtkWarpVector), intent(inout) :: this
        type(vtkPolyData), intent(in) :: data
        if (.not. c_associated(this%GetInternalHandle())) return
        if (.not. c_associated(data%GetInternalHandle())) return
        call input_c(this%GetInternalHandle(), data%GetInternalHandle())
    end subroutine

    subroutine filter_update(this, ok)
        class(vtkWarpVector), intent(inout) :: this
        logical, optional, intent(out) :: ok
        logical :: success
        success = .false.
        if (c_associated(this%GetInternalHandle())) success = update_c(this%GetInternalHandle()) /= 0_c_int
        if (present(ok)) ok = success
    end subroutine

    subroutine filter_get_output(this, data)
        class(vtkWarpVector), intent(in) :: this
        type(vtkUnstructuredGrid), intent(inout) :: data
        call data%Delete()
        if (.not. c_associated(this%GetInternalHandle())) return
        call data%AdoptInternalHandle(output_c(this%GetInternalHandle()))
    end subroutine

    subroutine filter_get_output_poly(this, data)
        class(vtkWarpVector), intent(in) :: this
        type(vtkPolyData), intent(inout) :: data
        call data%Delete()
        if (.not. c_associated(this%GetInternalHandle())) return
        call data%AdoptInternalHandle(output_poly_c(this%GetInternalHandle()))
    end subroutine
    subroutine set_input_array(this, idx, port, connection, association, name)
        class(vtkWarpVector), intent(inout) :: this
        integer(ip), intent(in) :: idx, port, connection, association
        character(*), intent(in) :: name
        if (c_associated(this%GetInternalHandle())) &
            call scalars_c(this%GetInternalHandle(), int(idx,c_int), int(port,c_int), int(connection,c_int), &
                           int(association,c_int), trim(name)//c_null_char)
    end subroutine

    subroutine set_scale_factor(this, scale)
        class(vtkWarpVector), intent(inout) :: this
        real(rp), intent(in) :: scale
        if (c_associated(this%GetInternalHandle())) call scale_c(this%GetInternalHandle(), real(scale,c_double))
    end subroutine

    real(rp) function get_scale_factor(this) result(scale)
        class(vtkWarpVector), intent(in) :: this
        scale = 0._rp
        if (c_associated(this%GetInternalHandle())) scale = real(get_scale_c(this%GetInternalHandle()), rp)
    end function
end module
