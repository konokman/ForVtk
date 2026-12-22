program test_pass_cell_data
    use vtk_precision_m, only: rp, ip, id
    use vtkPoints_m, only: vtkPoints
    use vtkUnstructuredGrid_m, only: vtkUnstructuredGrid
    use vtkDoubleArray_m, only: vtkDoubleArray
    use vtkDataArray_m, only: vtkDataArray
    use vtkCellData_m, only: vtkCellData
    use vtkPointData_m, only: vtkPointData
    use vtkCellDataToPointData_m, only: vtkCellDataToPointData
    implicit none

    type(vtkCellDataToPointData) :: filter
    type(vtkUnstructuredGrid) :: grid, output
    real(rp), parameter :: cell_values(2) = [10._rp, 30._rp]
    real(rp), parameter :: averages(4) = [20._rp, 10._rp, 20._rp, 30._rp]

    call build_grid()
    call filter%New()
    call filter%SetInputData(grid)
    call grid%Delete()

    call check_state(.false.)
    call filter%SetPassCellData(.true.)
    call check_state(.true.)
    call filter%PassCellDataOff()
    call check_state(.false.)
    call filter%PassCellDataOn()
    call check_state(.true.)
    call filter%SetPassCellData(.false.)
    call check_state(.false.)
    call filter%PassCellDataOn()
    call check_state(.true.)

    ! GetOutput retains a reference even after the filter is released.
    call filter%Delete()
    call check_fields(.true.)
    call output%Delete()
    print '(a)', 'PASS_CELL_DATA_OK states=6 cells=2 points=4 retained=1'

contains

    subroutine build_grid()
        type(vtkPoints) :: points
        type(vtkCellData) :: cells
        type(vtkDoubleArray) :: field
        integer(id) :: i, index
        integer(ip) :: slot
        real(rp), parameter :: x(4) = [0._rp, 1._rp, 1._rp, 0._rp]
        real(rp), parameter :: y(4) = [0._rp, 0._rp, 1._rp, 1._rp]

        call points%New()
        do i = 1_id, 4_id
            index = points%InsertNextPoint([x(i), y(i), 0._rp])
            if (index /= i-1) error stop 'Point insertion failed'
        end do
        call grid%New()
        call grid%SetPoints(points)
        call points%Delete()
        index = grid%ForVtkInsertNextTriangle(0_id, 1_id, 2_id)
        if (index /= 0_id) error stop 'First triangle'
        index = grid%ForVtkInsertNextTriangle(0_id, 2_id, 3_id)
        if (index /= 1_id) error stop 'Second triangle'

        call field%New()
        call field%SetName('pressure')
        call field%SetNumberOfComponents(1_ip)
        do i = 1_id, 2_id
            index = field%InsertNextTuple([cell_values(i)])
            if (index /= i-1) error stop 'Tuple insertion failed'
        end do
        call grid%GetCellData(cells)
        slot = cells%AddArray(field)
        if (slot < 0_ip) error stop 'Cannot add pressure'
        call field%Delete()
        call cells%Delete()
    end subroutine

    subroutine check_state(expected)
        logical, intent(in) :: expected

        if (filter%GetPassCellData() .neqv. expected) error stop 'Unexpected PassCellData'
        call filter%Update()
        call filter%GetOutput(output)
        call check_fields(expected)
    end subroutine

    subroutine check_fields(keep)
        logical, intent(in) :: keep
        type(vtkPointData) :: points
        type(vtkCellData) :: cells
        type(vtkDataArray) :: values
        integer(id) :: i

        if (output%GetNumberOfCells() /= 2_id) error stop 'Cell count'
        if (output%GetNumberOfPoints() /= 4_id) error stop 'Point count'
        call output%GetPointData(points)
        call points%GetArray('pressure', values)
        call points%Delete()
        if (values%GetNumberOfTuples() /= 4_id) error stop 'Missing point pressure'
        do i = 0_id, 3_id
            if (values%GetComponent(i, 0_ip) /= averages(i+1)) error stop 'Point average'
        end do
        call values%Delete()

        call output%GetCellData(cells)
        if (cells%GetNumberOfArrays() /= merge(1_ip, 0_ip, keep)) error stop 'Cell data policy'
        if (keep) then
            call cells%GetArray('pressure', values)
            if (values%GetNumberOfTuples() /= 2_id) error stop 'Missing cell pressure'
            do i = 0_id, 1_id
                if (values%GetComponent(i, 0_ip) /= cell_values(i+1)) error stop 'Cell pressure'
            end do
            call values%Delete()
        end if
        call cells%Delete()
    end subroutine
end program
