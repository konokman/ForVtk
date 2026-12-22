! Two triangles with a point vector and a two-component cell field.
program test_transient_access
    use vtk_precision_m, only: rp, ip, id
    use vtkCellType_m, only: VTK_TRIANGLE
    use vtkPoints_m, only: vtkPoints
    use vtkUnstructuredGrid_m, only: vtkUnstructuredGrid
    use vtkPointData_m, only: vtkPointData
    use vtkCellData_m, only: vtkCellData
    use vtkDataArray_m, only: vtkDataArray
    use vtkDoubleArray_m, only: vtkDoubleArray
    implicit none

    type(vtkPoints) :: points
    type(vtkUnstructuredGrid) :: mesh
    type(vtkPointData) :: pd
    type(vtkCellData) :: cd
    type(vtkDoubleArray) :: vector, pair, fresh
    type(vtkDataArray) :: velocity, cell, missing
    real(rp), parameter :: xyz(3,4) = reshape([ &
        0._rp,0._rp,0._rp, 1._rp,0._rp,0._rp, &
        1._rp,1._rp,0._rp, 0._rp,1._rp,0._rp], [3,4])
    real(rp) :: v(3), values(2), step_value
    logical :: ok
    integer(id) :: i, stamp

    call points%SetNumberOfPoints(4_id, ok)
    if (ok) error stop 'Null points'
    call points%New()
    call points%SetNumberOfPoints(4_id)
    call points%SetNumberOfPoints(-1_id, ok)
    if (ok) error stop 'Negative size'
    if (points%GetNumberOfPoints() /= 4_id) error stop 'Point count'
    do i = 0, 3
        call points%SetPoint(i, xyz(:,i+1), ok)
        if (.not. ok) error stop 'Point write'
    end do
    call mesh%New()
    call mesh%SetPoints(points)
    if (mesh%InsertNextCell(VTK_TRIANGLE, [0_id,1_id,2_id]) /= 0_id) error stop 'Triangle 0'
    if (mesh%InsertNextCell(VTK_TRIANGLE, [0_id,2_id,3_id]) /= 1_id) error stop 'Triangle 1'
    call mesh%GetPointData(pd)
    call mesh%GetCellData(cd)
    call allocate_field(vector, 'Velocity', 3_ip, mesh%GetNumberOfPoints())
    call allocate_field(pair, 'CellPair', 2_ip, mesh%GetNumberOfCells())
    if (pd%AddArray(vector) /= 0) error stop 'Add point field'
    if (cd%AddArray(pair) /= 0) error stop 'Add cell field'
    call cd%SetActiveScalars('CellPair', ok)
    if (.not. ok) error stop 'Active cell field'
    call pd%GetArray('Velocity', velocity)
    call cd%GetArray(0_ip, cell)
    if (velocity%GetNumberOfTuples() /= 4_id) error stop 'Point tuples'
    if (cell%GetNumberOfTuples() /= 2_id) error stop 'Cell tuples'
    do i = 0, 3
        call velocity%SetTuple(i, xyz(:,i+1))
    end do
    call cell%SetTuple(0_id, [1._rp,2._rp])
    do i = 1, 200
        step_value = real(i,rp)
        stamp = mesh%GetMTime()
        call velocity%SetTuple(3_id, [step_value,-step_value,0._rp], ok)
        if (.not. ok) error stop 'Vector write'
        call velocity%SetComponent(3_id, 2_ip, 0.5_rp*step_value)
        call velocity%Modified()
        if (mesh%GetMTime() <= stamp) error stop 'Point MTime'
        stamp = mesh%GetMTime()
        call cell%SetTuple(1_id, [step_value,0._rp])
        call cell%SetComponent(1_id, 1_ip, -step_value, ok)
        if (.not. ok) error stop 'Cell component'
        call cell%Modified()
        if (mesh%GetMTime() <= stamp) error stop 'Cell MTime'
        call vector%GetTuple(3_id, v, ok)
        if (.not. ok) error stop 'Typed alias'
        if (.not. all(v == [step_value,-step_value,0.5_rp*step_value])) error stop 'Vector alias'
        call cell%GetTuple(1_id, values)
        if (.not. all(values == [step_value,-step_value])) error stop 'Generic tuple'
    end do

    call velocity%SetTuple(3_id, [1._rp,2._rp], ok)
    if (ok) error stop 'Short write'
    call velocity%GetTuple(3_id, values, ok)
    if (ok) error stop 'Short read'
    call velocity%SetComponent(3_id, 3_ip, -1._rp, ok)
    if (ok) error stop 'Component overflow'
    call velocity%SetComponent(3_id, -1_ip, -1._rp, ok)
    if (ok) error stop 'Negative component'
    call velocity%SetTuple(4_id, xyz(:,1), ok)
    if (ok) error stop 'Tuple overflow'
    call cell%GetTuple(-1_id, values, ok)
    if (ok) error stop 'Negative tuple'
    call velocity%GetTuple(3_id, v)
    if (.not. all(v == [200._rp,-200._rp,100._rp])) error stop 'Failed write changed data'

    call vector%Delete()
    call pair%Delete()
    call pd%RemoveArray('Velocity', ok)
    if (.not. ok) error stop 'Remove by name'
    call cd%RemoveArray(0_ip, ok)
    if (.not. ok) error stop 'Remove by index'
    if (pd%GetNumberOfArrays() /= 0) error stop 'Point removal'
    if (cd%GetNumberOfArrays() /= 0) error stop 'Cell removal'
    call pd%GetArray('Velocity', missing)
    if (missing%GetNumberOfTuples() /= -1_id) error stop 'Stale lookup'
    call pd%RemoveArray(0_ip, ok)
    if (ok) error stop 'Missing index'
    call cd%RemoveArray('CellPair', ok)
    if (ok) error stop 'Missing name'
    call allocate_field(fresh, 'Velocity', 3_ip, 4_id)
    if (pd%AddArray(fresh) /= 0) error stop 'Reattach'
    call fresh%SetTuple(3_id, xyz(:,4), ok)
    if (.not. ok) error stop 'New field'
    call fresh%Modified()
    if (velocity%GetComponent(3_id,0_ip) /= 200._rp) error stop 'Old field replaced'
    call pd%RemoveArray(0_ip)
    if (pd%GetNumberOfArrays() /= 0) error stop 'Remove point by index'
    call cd%Delete()
    call pd%Delete()
    call points%Delete()
    call mesh%Delete()
    call cell%GetTuple(1_id, values)
    if (.not. all(values == [200._rp,-200._rp])) error stop 'Cell lifetime'
    call fresh%Delete()
    call velocity%Delete()
    call cell%Delete()
    call cell%SetComponent(0_id, 0_ip, 0._rp, ok)
    if (ok) error stop 'Null component'
    print '(A)', 'TRANSIENT01C_ACCESS_PASS steps=200 points=4 cells=2 retained=2'
contains
    subroutine allocate_field(a, name, width, count)
        type(vtkDoubleArray), intent(inout) :: a
        character(*), intent(in) :: name
        integer(ip), intent(in) :: width
        integer(id), intent(in) :: count
        logical :: allocated_ok

        call a%New()
        call a%SetName(name)
        call a%SetNumberOfComponents(width)
        call a%SetNumberOfTuples(count, allocated_ok)
        if (.not. allocated_ok) error stop 'Tuple allocation'
    end subroutine
end program
