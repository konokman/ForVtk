module vtkThreshold_m
    use iso_c_binding, only: c_ptr, c_int, c_double, c_associated, c_char, c_null_char
    use vtkObjectHandle_m, only: vtkObjectHandle
    use vtkImageData_m, only: vtkImageData
    use vtkRectilinearGrid_m, only: vtkRectilinearGrid
    use vtkStructuredGrid_m, only: vtkStructuredGrid
    use vtkUnstructuredGrid_m, only: vtkUnstructuredGrid
    use vtk_precision_m, only: rp, ip
    implicit none
    private
    public :: vtkThreshold
    integer(ip), parameter, public :: THRESHOLD_BETWEEN=0_ip, THRESHOLD_LOWER=1_ip, THRESHOLD_UPPER=2_ip
    integer(ip), parameter, public :: VTK_COMPONENT_MODE_USE_SELECTED = 0_ip
    integer(ip), parameter, public :: VTK_COMPONENT_MODE_USE_ALL = 1_ip
    integer(ip), parameter, public :: VTK_COMPONENT_MODE_USE_ANY = 2_ip
    ! Keeps the cells whose point or cell values are in a range. The input is a
    ! vtkUnstructuredGrid, vtkImageData, vtkRectilinearGrid or vtkStructuredGrid. The
    ! output is always a vtkUnstructuredGrid. The optional argument of Update is false,
    ! and the output empty, if there is no such array or if an array or the points do
    ! not fit the grid. It is true if no cell is in the range.
    type, extends(vtkObjectHandle) :: vtkThreshold
    contains
        procedure :: New => threshold_new
        procedure, private :: threshold_input
        procedure, private :: set_input_image
        procedure, private :: set_input_rectilinear
        procedure, private :: set_input_structured
        generic :: SetInputData => threshold_input, set_input_image, set_input_rectilinear, set_input_structured
        procedure :: SetInputArrayToProcess => threshold_set_input_array_to_process
        procedure :: Update => threshold_update
        procedure :: GetOutput => threshold_output
        procedure :: SetLowerThreshold => set_LowerThreshold
        procedure :: GetLowerThreshold => get_LowerThreshold
        procedure :: SetUpperThreshold => set_UpperThreshold
        procedure :: GetUpperThreshold => get_UpperThreshold
        procedure :: SetThresholdFunction => set_ThresholdFunction
        procedure :: GetThresholdFunction => get_ThresholdFunction
        procedure :: SetComponentMode => th_SetComponentMode
        procedure :: GetComponentMode => th_GetComponentMode
        procedure :: GetComponentModeAsString => th_mode_string
        procedure :: SetSelectedComponent => th_SetSelectedComponent
        procedure :: GetSelectedComponent => th_GetSelectedComponent
        procedure :: SetOutputPointsPrecision => th_SetOutputPointsPrecision
        procedure :: GetOutputPointsPrecision => th_GetOutputPointsPrecision
        procedure :: SetAllScalars => th_SetAllScalars
        procedure :: GetAllScalars => th_GetAllScalars
        procedure :: AllScalarsOn => th_AllScalarsOn
        procedure :: AllScalarsOff => th_AllScalarsOff
        procedure :: SetInvert => th_SetInvert
        procedure :: GetInvert => th_GetInvert
        procedure :: InvertOn => th_InvertOn
        procedure :: InvertOff => th_InvertOff
        procedure :: SetUseContinuousCellRange => th_SetUseContinuousCellRange
        procedure :: GetUseContinuousCellRange => th_GetUseContinuousCellRange
        procedure :: UseContinuousCellRangeOn => th_UseContinuousCellRangeOn
        procedure :: UseContinuousCellRangeOff => th_UseContinuousCellRangeOff
        procedure :: SetComponentModeToUseSelected => th_SetComponentModeToUseSelected
        procedure :: SetComponentModeToUseAll => th_SetComponentModeToUseAll
        procedure :: SetComponentModeToUseAny => th_SetComponentModeToUseAny
    end type
    interface
        function new_c() bind(c,name="vtkThreshold_New") result(p)
            import c_ptr
            type(c_ptr) :: p
        end function
        subroutine input_c(p,d) bind(c,name="vtkThreshold_SetInputData")
            import c_ptr
            type(c_ptr), value :: p,d
        end subroutine

        subroutine set_input_array_to_process_c(p, array_index, port, connection, association, name) &
                bind(c, name="vtkThreshold_SetInputArrayToProcess")
            import c_ptr, c_int, c_char
            type(c_ptr), value :: p
            integer(c_int), value :: array_index, port, connection, association
            character(kind=c_char), intent(in) :: name(*)
        end subroutine
        function update_c(p) bind(c,name="vtkThreshold_Update") result(ok)
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int) :: ok
        end function
        function output_c(p) bind(c,name="vtkThreshold_GetOutput") result(out)
            import c_ptr
            type(c_ptr), value :: p
            type(c_ptr) :: out
        end function
        subroutine set_LowerThreshold_c(p,v) bind(c,name="vtkThreshold_SetLowerThreshold")
            import c_ptr, c_double
            type(c_ptr), value :: p
            real(c_double), value :: v
        end subroutine
        function get_LowerThreshold_c(p) bind(c,name="vtkThreshold_GetLowerThreshold") result(v)
            import c_ptr, c_double
            type(c_ptr), value :: p
            real(c_double) :: v
        end function
        subroutine set_UpperThreshold_c(p,v) bind(c,name="vtkThreshold_SetUpperThreshold")
            import c_ptr, c_double
            type(c_ptr), value :: p
            real(c_double), value :: v
        end subroutine
        function get_UpperThreshold_c(p) bind(c,name="vtkThreshold_GetUpperThreshold") result(v)
            import c_ptr, c_double
            type(c_ptr), value :: p
            real(c_double) :: v
        end function
        subroutine set_ThresholdFunction_c(p,v) bind(c,name="vtkThreshold_SetThresholdFunction")
            import c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int), value :: v
        end subroutine
        function get_ThresholdFunction_c(p) bind(c,name="vtkThreshold_GetThresholdFunction") result(v)
            import c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int) :: v
        end function
        subroutine th_SetComponentMode_c(p,v) bind(c,name="vtkThreshold_SetComponentMode")
            import c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int), value :: v
        end subroutine

        function th_GetComponentMode_c(p) bind(c,name="vtkThreshold_GetComponentMode") result(v)
            import c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int) :: v
        end function

        subroutine th_SetSelectedComponent_c(p,v) bind(c,name="vtkThreshold_SetSelectedComponent")
            import c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int), value :: v
        end subroutine

        function th_GetSelectedComponent_c(p) bind(c,name="vtkThreshold_GetSelectedComponent") result(v)
            import c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int) :: v
        end function

        subroutine th_SetOutputPointsPrecision_c(p,v) bind(c,name="vtkThreshold_SetOutputPointsPrecision")
            import c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int), value :: v
        end subroutine

        function th_GetOutputPointsPrecision_c(p) bind(c,name="vtkThreshold_GetOutputPointsPrecision") result(v)
            import c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int) :: v
        end function

        subroutine th_SetAllScalars_c(p,v) bind(c,name="vtkThreshold_SetAllScalars")
            import c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int), value :: v
        end subroutine

        function th_GetAllScalars_c(p) bind(c,name="vtkThreshold_GetAllScalars") result(v)
            import c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int) :: v
        end function

        subroutine th_AllScalarsOn_c(p) bind(c,name="vtkThreshold_AllScalarsOn")
            import c_ptr
            type(c_ptr), value :: p
        end subroutine

        subroutine th_AllScalarsOff_c(p) bind(c,name="vtkThreshold_AllScalarsOff")
            import c_ptr
            type(c_ptr), value :: p
        end subroutine

        subroutine th_SetInvert_c(p,v) bind(c,name="vtkThreshold_SetInvert")
            import c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int), value :: v
        end subroutine

        function th_GetInvert_c(p) bind(c,name="vtkThreshold_GetInvert") result(v)
            import c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int) :: v
        end function

        subroutine th_InvertOn_c(p) bind(c,name="vtkThreshold_InvertOn")
            import c_ptr
            type(c_ptr), value :: p
        end subroutine

        subroutine th_InvertOff_c(p) bind(c,name="vtkThreshold_InvertOff")
            import c_ptr
            type(c_ptr), value :: p
        end subroutine

        subroutine th_SetUseContinuousCellRange_c(p,v) bind(c,name="vtkThreshold_SetUseContinuousCellRange")
            import c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int), value :: v
        end subroutine

        function th_GetUseContinuousCellRange_c(p) bind(c,name="vtkThreshold_GetUseContinuousCellRange") result(v)
            import c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int) :: v
        end function

        subroutine th_UseContinuousCellRangeOn_c(p) bind(c,name="vtkThreshold_UseContinuousCellRangeOn")
            import c_ptr
            type(c_ptr), value :: p
        end subroutine

        subroutine th_UseContinuousCellRangeOff_c(p) bind(c,name="vtkThreshold_UseContinuousCellRangeOff")
            import c_ptr
            type(c_ptr), value :: p
        end subroutine

        subroutine th_SetComponentModeToUseSelected_c(p) bind(c,name="vtkThreshold_SetComponentModeToUseSelected")
            import c_ptr
            type(c_ptr), value :: p
        end subroutine

        subroutine th_SetComponentModeToUseAll_c(p) bind(c,name="vtkThreshold_SetComponentModeToUseAll")
            import c_ptr
            type(c_ptr), value :: p
        end subroutine

        subroutine th_SetComponentModeToUseAny_c(p) bind(c,name="vtkThreshold_SetComponentModeToUseAny")
            import c_ptr
            type(c_ptr), value :: p
        end subroutine
        function th_mode_string_c(p,buf,n) bind(c,name="vtkThreshold_GetComponentModeAsString") result(length)
            import c_ptr, c_char, c_int
            type(c_ptr), value :: p
            character(c_char), intent(out) :: buf(*)
            integer(c_int), value :: n
            integer(c_int) :: length
        end function
    end interface
contains
    subroutine threshold_new(this)
        class(vtkThreshold), intent(inout) :: this
        call this%AdoptInternalHandle(new_c())
    end subroutine
    subroutine threshold_input(this,d)
        class(vtkThreshold), intent(inout) :: this
        type(vtkUnstructuredGrid), intent(in) :: d
        if(c_associated(this%GetInternalHandle())) call input_c(this%GetInternalHandle(),d%GetInternalHandle())
    end subroutine

    subroutine set_input_image(this, data)
        class(vtkThreshold), intent(inout) :: this
        type(vtkImageData), intent(in) :: data
        if (c_associated(this%GetInternalHandle()) .and. c_associated(data%GetInternalHandle())) &
            call input_c(this%GetInternalHandle(), data%GetInternalHandle())
    end subroutine

    subroutine set_input_rectilinear(this, data)
        class(vtkThreshold), intent(inout) :: this
        type(vtkRectilinearGrid), intent(in) :: data
        if (c_associated(this%GetInternalHandle()) .and. c_associated(data%GetInternalHandle())) &
            call input_c(this%GetInternalHandle(), data%GetInternalHandle())
    end subroutine

    subroutine set_input_structured(this, data)
        class(vtkThreshold), intent(inout) :: this
        type(vtkStructuredGrid), intent(in) :: data
        if (c_associated(this%GetInternalHandle()) .and. c_associated(data%GetInternalHandle())) &
            call input_c(this%GetInternalHandle(), data%GetInternalHandle())
    end subroutine

    ! Native VTK method: vtkAlgorithm::SetInputArrayToProcess.
    ! The association argument uses vtkDataObject FIELD_ASSOCIATION_* values.
    subroutine threshold_set_input_array_to_process(this, array_index, port, connection, association, name)
        class(vtkThreshold), intent(inout) :: this
        integer(ip), intent(in) :: array_index, port, connection, association
        character(len=*), intent(in) :: name

        if (.not. c_associated(this%GetInternalHandle())) return
        if (len_trim(name) == 0) return

        call set_input_array_to_process_c(this%GetInternalHandle(), int(array_index, c_int), &
            int(port, c_int), int(connection, c_int), int(association, c_int), &
            trim(name) // c_null_char)
    end subroutine

    subroutine threshold_update(this, ok)
        class(vtkThreshold), intent(inout) :: this
        logical, optional, intent(out) :: ok
        logical :: success
        success = .false.
        if (c_associated(this%GetInternalHandle())) success = update_c(this%GetInternalHandle()) /= 0_c_int
        if (present(ok)) ok = success
    end subroutine
    subroutine threshold_output(this,out)
        class(vtkThreshold), intent(in) :: this
        type(vtkUnstructuredGrid), intent(inout) :: out
        call out%Delete()
        if(c_associated(this%GetInternalHandle())) call out%AdoptInternalHandle(output_c(this%GetInternalHandle()))
    end subroutine
    subroutine set_LowerThreshold(this,v)
        class(vtkThreshold), intent(inout) :: this
        real(rp), intent(in) :: v
        if (c_associated(this%GetInternalHandle())) call set_LowerThreshold_c(this%GetInternalHandle(), real(v,c_double))
    end subroutine

    function get_LowerThreshold(this) result(v)
        class(vtkThreshold), intent(in) :: this
        real(rp) :: v
        v = 0
        if (c_associated(this%GetInternalHandle())) v = real(get_LowerThreshold_c(this%GetInternalHandle()),rp)
    end function
    subroutine set_UpperThreshold(this,v)
        class(vtkThreshold), intent(inout) :: this
        real(rp), intent(in) :: v
        if (c_associated(this%GetInternalHandle())) call set_UpperThreshold_c(this%GetInternalHandle(), real(v,c_double))
    end subroutine

    function get_UpperThreshold(this) result(v)
        class(vtkThreshold), intent(in) :: this
        real(rp) :: v
        v = 0
        if (c_associated(this%GetInternalHandle())) v = real(get_UpperThreshold_c(this%GetInternalHandle()),rp)
    end function
    subroutine set_ThresholdFunction(this,v)
        class(vtkThreshold), intent(inout) :: this
        integer(ip), intent(in) :: v
        if (c_associated(this%GetInternalHandle())) call set_ThresholdFunction_c(this%GetInternalHandle(), int(v,c_int))
    end subroutine

    function get_ThresholdFunction(this) result(v)
        class(vtkThreshold), intent(in) :: this
        integer(ip) :: v
        v = 0
        if (c_associated(this%GetInternalHandle())) v = int(get_ThresholdFunction_c(this%GetInternalHandle()),ip)
    end function
    subroutine th_SetComponentMode(this,v)
        class(vtkThreshold), intent(inout) :: this
        integer(ip), intent(in) :: v

        if (.not. c_associated(this%GetInternalHandle())) return
        call th_SetComponentMode_c(this%GetInternalHandle(), int(v,c_int))
    end subroutine

    function th_GetComponentMode(this) result(v)
        class(vtkThreshold), intent(in) :: this
        integer(ip) :: v

        v = 0_ip
        if (.not. c_associated(this%GetInternalHandle())) return
        v = int(th_GetComponentMode_c(this%GetInternalHandle()),ip)
    end function

    subroutine th_SetSelectedComponent(this,v)
        class(vtkThreshold), intent(inout) :: this
        integer(ip), intent(in) :: v

        if (.not. c_associated(this%GetInternalHandle())) return
        call th_SetSelectedComponent_c(this%GetInternalHandle(), int(v,c_int))
    end subroutine

    function th_GetSelectedComponent(this) result(v)
        class(vtkThreshold), intent(in) :: this
        integer(ip) :: v

        v = 0_ip
        if (.not. c_associated(this%GetInternalHandle())) return
        v = int(th_GetSelectedComponent_c(this%GetInternalHandle()),ip)
    end function

    subroutine th_SetOutputPointsPrecision(this,v)
        class(vtkThreshold), intent(inout) :: this
        integer(ip), intent(in) :: v

        if (.not. c_associated(this%GetInternalHandle())) return
        call th_SetOutputPointsPrecision_c(this%GetInternalHandle(), int(v,c_int))
    end subroutine

    function th_GetOutputPointsPrecision(this) result(v)
        class(vtkThreshold), intent(in) :: this
        integer(ip) :: v

        v = 0_ip
        if (.not. c_associated(this%GetInternalHandle())) return
        v = int(th_GetOutputPointsPrecision_c(this%GetInternalHandle()),ip)
    end function

    subroutine th_SetAllScalars(this,v)
        class(vtkThreshold), intent(inout) :: this
        logical, intent(in) :: v

        if (.not. c_associated(this%GetInternalHandle())) return
        call th_SetAllScalars_c(this%GetInternalHandle(), merge(1_c_int, 0_c_int, v))
    end subroutine

    function th_GetAllScalars(this) result(v)
        class(vtkThreshold), intent(in) :: this
        logical :: v

        v = .false.
        if (.not. c_associated(this%GetInternalHandle())) return
        v = th_GetAllScalars_c(this%GetInternalHandle()) /= 0_c_int
    end function

    subroutine th_AllScalarsOn(this)
        class(vtkThreshold), intent(inout) :: this

        if (.not. c_associated(this%GetInternalHandle())) return
        call th_AllScalarsOn_c(this%GetInternalHandle())
    end subroutine

    subroutine th_AllScalarsOff(this)
        class(vtkThreshold), intent(inout) :: this

        if (.not. c_associated(this%GetInternalHandle())) return
        call th_AllScalarsOff_c(this%GetInternalHandle())
    end subroutine

    subroutine th_SetInvert(this,v)
        class(vtkThreshold), intent(inout) :: this
        logical, intent(in) :: v

        if (.not. c_associated(this%GetInternalHandle())) return
        call th_SetInvert_c(this%GetInternalHandle(), merge(1_c_int, 0_c_int, v))
    end subroutine

    function th_GetInvert(this) result(v)
        class(vtkThreshold), intent(in) :: this
        logical :: v

        v = .false.
        if (.not. c_associated(this%GetInternalHandle())) return
        v = th_GetInvert_c(this%GetInternalHandle()) /= 0_c_int
    end function

    subroutine th_InvertOn(this)
        class(vtkThreshold), intent(inout) :: this

        if (.not. c_associated(this%GetInternalHandle())) return
        call th_InvertOn_c(this%GetInternalHandle())
    end subroutine

    subroutine th_InvertOff(this)
        class(vtkThreshold), intent(inout) :: this

        if (.not. c_associated(this%GetInternalHandle())) return
        call th_InvertOff_c(this%GetInternalHandle())
    end subroutine

    subroutine th_SetUseContinuousCellRange(this,v)
        class(vtkThreshold), intent(inout) :: this
        logical, intent(in) :: v

        if (.not. c_associated(this%GetInternalHandle())) return
        call th_SetUseContinuousCellRange_c(this%GetInternalHandle(), merge(1_c_int, 0_c_int, v))
    end subroutine

    function th_GetUseContinuousCellRange(this) result(v)
        class(vtkThreshold), intent(in) :: this
        logical :: v

        v = .false.
        if (.not. c_associated(this%GetInternalHandle())) return
        v = th_GetUseContinuousCellRange_c(this%GetInternalHandle()) /= 0_c_int
    end function

    subroutine th_UseContinuousCellRangeOn(this)
        class(vtkThreshold), intent(inout) :: this

        if (.not. c_associated(this%GetInternalHandle())) return
        call th_UseContinuousCellRangeOn_c(this%GetInternalHandle())
    end subroutine

    subroutine th_UseContinuousCellRangeOff(this)
        class(vtkThreshold), intent(inout) :: this

        if (.not. c_associated(this%GetInternalHandle())) return
        call th_UseContinuousCellRangeOff_c(this%GetInternalHandle())
    end subroutine

    subroutine th_SetComponentModeToUseSelected(this)
        class(vtkThreshold), intent(inout) :: this

        if (.not. c_associated(this%GetInternalHandle())) return
        call th_SetComponentModeToUseSelected_c(this%GetInternalHandle())
    end subroutine

    subroutine th_SetComponentModeToUseAll(this)
        class(vtkThreshold), intent(inout) :: this

        if (.not. c_associated(this%GetInternalHandle())) return
        call th_SetComponentModeToUseAll_c(this%GetInternalHandle())
    end subroutine

    subroutine th_SetComponentModeToUseAny(this)
        class(vtkThreshold), intent(inout) :: this

        if (.not. c_associated(this%GetInternalHandle())) return
        call th_SetComponentModeToUseAny_c(this%GetInternalHandle())
    end subroutine
    function th_mode_string(this) result(value)
        class(vtkThreshold), intent(in) :: this
        character(:), allocatable :: value
        character(c_char) :: buf(128)
        integer(c_int) :: n
        integer :: i

        value = ''
        if (.not. c_associated(this%GetInternalHandle())) return
        n = th_mode_string_c(this%GetInternalHandle(),buf,128_c_int)
        if (n < 0 .or. n >= 128) return
        value = repeat(' ',int(n))
        do i = 1, int(n)
            value(i:i) = buf(i)
        end do
    end function
end module
