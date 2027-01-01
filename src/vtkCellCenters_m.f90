module vtkCellCenters_m
    use iso_c_binding, only: c_ptr, c_associated, c_int
    use vtkObjectHandle_m, only: vtkObjectHandle
    use vtkPolyData_m, only: vtkPolyData
    use vtkDataSet_m, only: vtkDataSet
    use vtkImageData_m, only: vtkImageData
    use vtkRectilinearGrid_m, only: vtkRectilinearGrid
    use vtkStructuredGrid_m, only: vtkStructuredGrid
    use vtkUnstructuredGrid_m, only: vtkUnstructuredGrid
    implicit none
    private
    public :: vtkCellCenters

    ! One point at the center of each cell, for example for arrows with vtkGlyph3D.
    !
    ! - The cell arrays become point arrays of the output with the same values.
    !   CopyArraysOff leaves them out. The point arrays of the input are not used.
    ! - The center is the one of the cell parameters, not the center of mass.
    ! - The output has points only. Use VertexCellsOn to draw them with a mapper.
    ! - An empty cell gives no point. The other points keep the order of the cells.
    ! - Ghost cells become ghost points, unless ConvertGhostCellsToGhostPoints is off.
    ! - The optional argument of Update is false, and the output empty, if an array, the
    !   points or a cell do not fit the grid. For no cells it is true.
    type, extends(vtkObjectHandle) :: vtkCellCenters
    contains
        procedure :: New => filter_new
        procedure, private :: input_0
        procedure, private :: input_1
        procedure, private :: input_2
        procedure, private :: input_3
        procedure, private :: input_4
        procedure, private :: input_5
        generic :: SetInputData => input_0, input_1, input_2, input_3, input_4, input_5
        procedure :: Update => filter_update
        procedure :: GetOutput => filter_get_output
        procedure :: SetVertexCells => set_vertex_cells
        procedure :: GetVertexCells => get_vertex_cells
        procedure :: VertexCellsOn => vertex_cells_on
        procedure :: VertexCellsOff => vertex_cells_off
        procedure :: SetCopyArrays => set_copy_arrays
        procedure :: GetCopyArrays => get_copy_arrays
        procedure :: CopyArraysOn => copy_arrays_on
        procedure :: CopyArraysOff => copy_arrays_off
        procedure :: SetConvertGhostCellsToGhostPoints => set_convert_ghost_cells_to_ghost_points
        procedure :: GetConvertGhostCellsToGhostPoints => get_convert_ghost_cells_to_ghost_points
        procedure :: ConvertGhostCellsToGhostPointsOn => convert_ghost_cells_to_ghost_points_on
        procedure :: ConvertGhostCellsToGhostPointsOff => convert_ghost_cells_to_ghost_points_off
    end type

    interface
        function new_c() bind(c, name="vtkCellCenters_New") result(p)
            import :: c_ptr
            type(c_ptr) :: p
        end function
        subroutine input_c(p, data) bind(c, name="vtkCellCenters_SetInputData")
            import :: c_ptr
            type(c_ptr), value :: p, data
        end subroutine
        function update_c(p) bind(c, name="vtkCellCenters_Update") result(ok)
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int) :: ok
        end function
        function output_c(p) bind(c, name="vtkCellCenters_GetOutput") result(data)
            import :: c_ptr
            type(c_ptr), value :: p
            type(c_ptr) :: data
        end function
        subroutine set_vertex_cells_c(p, value) &
                bind(c, name="vtkCellCenters_SetVertexCells")
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int), value :: value
        end subroutine
        function get_vertex_cells_c(p) &
                bind(c, name="vtkCellCenters_GetVertexCells") result(value)
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int) :: value
        end function
        subroutine set_copy_arrays_c(p, value) &
                bind(c, name="vtkCellCenters_SetCopyArrays")
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int), value :: value
        end subroutine
        function get_copy_arrays_c(p) &
                bind(c, name="vtkCellCenters_GetCopyArrays") result(value)
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int) :: value
        end function
        subroutine set_convert_ghost_cells_to_ghost_points_c(p, value) &
                bind(c, name="vtkCellCenters_SetConvertGhostCellsToGhostPoints")
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int), value :: value
        end subroutine
        function get_convert_ghost_cells_to_ghost_points_c(p) &
                bind(c, name="vtkCellCenters_GetConvertGhostCellsToGhostPoints") result(value)
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int) :: value
        end function
    end interface

contains

    subroutine filter_new(this)
        class(vtkCellCenters), intent(inout) :: this
        call this%AdoptInternalHandle(new_c())
    end subroutine

    subroutine input_0(this, data)
        class(vtkCellCenters), intent(inout) :: this
        class(vtkUnstructuredGrid), intent(in) :: data
        if (c_associated(this%GetInternalHandle()) .and. c_associated(data%GetInternalHandle())) &
            call input_c(this%GetInternalHandle(), data%GetInternalHandle())
    end subroutine

    subroutine input_1(this, data)
        class(vtkCellCenters), intent(inout) :: this
        class(vtkPolyData), intent(in) :: data
        if (c_associated(this%GetInternalHandle()) .and. c_associated(data%GetInternalHandle())) &
            call input_c(this%GetInternalHandle(), data%GetInternalHandle())
    end subroutine

    subroutine input_2(this, data)
        class(vtkCellCenters), intent(inout) :: this
        class(vtkImageData), intent(in) :: data
        if (c_associated(this%GetInternalHandle()) .and. c_associated(data%GetInternalHandle())) &
            call input_c(this%GetInternalHandle(), data%GetInternalHandle())
    end subroutine

    subroutine input_3(this, data)
        class(vtkCellCenters), intent(inout) :: this
        class(vtkRectilinearGrid), intent(in) :: data
        if (c_associated(this%GetInternalHandle()) .and. c_associated(data%GetInternalHandle())) &
            call input_c(this%GetInternalHandle(), data%GetInternalHandle())
    end subroutine

    subroutine input_4(this, data)
        class(vtkCellCenters), intent(inout) :: this
        class(vtkStructuredGrid), intent(in) :: data
        if (c_associated(this%GetInternalHandle()) .and. c_associated(data%GetInternalHandle())) &
            call input_c(this%GetInternalHandle(), data%GetInternalHandle())
    end subroutine

    subroutine input_5(this, data)
        class(vtkCellCenters), intent(inout) :: this
        class(vtkDataSet), intent(in) :: data
        if (c_associated(this%GetInternalHandle()) .and. c_associated(data%GetInternalHandle())) &
            call input_c(this%GetInternalHandle(), data%GetInternalHandle())
    end subroutine

    subroutine filter_update(this, ok)
        class(vtkCellCenters), intent(inout) :: this
        logical, optional, intent(out) :: ok
        logical :: success
        success = .false.
        if (c_associated(this%GetInternalHandle())) success = update_c(this%GetInternalHandle()) /= 0_c_int
        if (present(ok)) ok = success
    end subroutine

    subroutine filter_get_output(this, data)
        class(vtkCellCenters), intent(in) :: this
        type(vtkPolyData), intent(inout) :: data
        call data%Delete()
        if (c_associated(this%GetInternalHandle())) call data%AdoptInternalHandle(output_c(this%GetInternalHandle()))
    end subroutine

    subroutine set_vertex_cells(this, enabled)
        class(vtkCellCenters), intent(inout) :: this
        logical, intent(in) :: enabled
        if (c_associated(this%GetInternalHandle())) &
            call set_vertex_cells_c(this%GetInternalHandle(), merge(1_c_int, 0_c_int, enabled))
    end subroutine

    function get_vertex_cells(this) result(enabled)
        class(vtkCellCenters), intent(in) :: this
        logical :: enabled
        enabled = .false.
        if (c_associated(this%GetInternalHandle())) &
            enabled = get_vertex_cells_c(this%GetInternalHandle()) /= 0_c_int
    end function

    subroutine vertex_cells_on(this)
        class(vtkCellCenters), intent(inout) :: this
        call this%SetVertexCells(.true.)
    end subroutine

    subroutine vertex_cells_off(this)
        class(vtkCellCenters), intent(inout) :: this
        call this%SetVertexCells(.false.)
    end subroutine

    subroutine set_copy_arrays(this, enabled)
        class(vtkCellCenters), intent(inout) :: this
        logical, intent(in) :: enabled
        if (c_associated(this%GetInternalHandle())) &
            call set_copy_arrays_c(this%GetInternalHandle(), merge(1_c_int, 0_c_int, enabled))
    end subroutine

    function get_copy_arrays(this) result(enabled)
        class(vtkCellCenters), intent(in) :: this
        logical :: enabled
        enabled = .false.
        if (c_associated(this%GetInternalHandle())) &
            enabled = get_copy_arrays_c(this%GetInternalHandle()) /= 0_c_int
    end function

    subroutine copy_arrays_on(this)
        class(vtkCellCenters), intent(inout) :: this
        call this%SetCopyArrays(.true.)
    end subroutine

    subroutine copy_arrays_off(this)
        class(vtkCellCenters), intent(inout) :: this
        call this%SetCopyArrays(.false.)
    end subroutine

    subroutine set_convert_ghost_cells_to_ghost_points(this, enabled)
        class(vtkCellCenters), intent(inout) :: this
        logical, intent(in) :: enabled
        if (c_associated(this%GetInternalHandle())) &
            call set_convert_ghost_cells_to_ghost_points_c(this%GetInternalHandle(), merge(1_c_int, 0_c_int, enabled))
    end subroutine

    function get_convert_ghost_cells_to_ghost_points(this) result(enabled)
        class(vtkCellCenters), intent(in) :: this
        logical :: enabled
        enabled = .false.
        if (c_associated(this%GetInternalHandle())) &
            enabled = get_convert_ghost_cells_to_ghost_points_c(this%GetInternalHandle()) /= 0_c_int
    end function

    subroutine convert_ghost_cells_to_ghost_points_on(this)
        class(vtkCellCenters), intent(inout) :: this
        call this%SetConvertGhostCellsToGhostPoints(.true.)
    end subroutine

    subroutine convert_ghost_cells_to_ghost_points_off(this)
        class(vtkCellCenters), intent(inout) :: this
        call this%SetConvertGhostCellsToGhostPoints(.false.)
    end subroutine
end module
