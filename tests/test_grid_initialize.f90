program test_grid_initialize
    use vtk_precision_m, only: rp,ip,id
    use vtkUnstructuredGrid_m, only: vtkUnstructuredGrid
    use vtkCellType_m, only: VTK_TRIANGLE
    use vtkPoints_m, only: vtkPoints
    use vtkCellData_m, only: vtkCellData
    use vtkDoubleArray_m, only: vtkDoubleArray
    use vtkDataArray_m, only: vtkDataArray
    implicit none
    type(vtkUnstructuredGrid) :: grid
    type(vtkPoints) :: points,saved
    type(vtkCellData) :: cd
    type(vtkDoubleArray) :: field
    type(vtkDataArray) :: old
    real(rp) :: xyz(3)
    logical :: ok

    if (grid%AllocateExact(1_id,3_id)) error stop 'Null grid'
    call grid%New()
    if (grid%AllocateExact(-1_id,3_id)) error stop 'Negative cell count'
    if (grid%AllocateExact(1_id,-1_id)) error stop 'Negative connectivity'
    if (.not.grid%AllocateExact(1_id,3_id)) error stop 'Allocation'
    call points%New()
    if (points%InsertNextPoint([0._rp,0._rp,0._rp])/=0) error stop 'First'
    if (points%InsertNextPoint([1._rp,0._rp,0._rp])/=1) error stop 'Second'
    if (points%InsertNextPoint([0._rp,1._rp,0._rp])/=2) error stop 'Third'
    call grid%SetPoints(points)
    call points%Delete()
    if (grid%InsertNextCell(VTK_TRIANGLE,[0_id,1_id,2_id])/=0) error stop 'Triangle'
    call grid%GetCellData(cd)
    call field%New()
    call field%SetName('Old')
    call field%SetNumberOfTuples(1_id,ok)
    if (.not.ok) error stop 'Allocation'
    call field%SetValue(0_id,42._rp,ok)
    if (.not.ok) error stop 'Value'
    if (cd%AddArray(field)<0) error stop 'Attach'
    call field%Delete()
    call cd%GetArray('Old',old)
    call cd%Delete()
    call grid%GetPoints(saved)
    call grid%Initialize()
    if (grid%GetNumberOfCells()/=0.or.grid%GetNumberOfPoints()/=0) error stop 'Reset'
    call grid%GetCellData(cd)
    if (cd%GetNumberOfArrays()/=0) error stop 'Stale array'
    call cd%Delete()
    call grid%Initialize()
    call grid%Delete()
    call saved%GetPoint(1_id,xyz,ok)
    if (.not.ok.or.xyz(1)/=1._rp) error stop 'Saved coordinates'
    if (old%GetNumberOfTuples()/=1) error stop 'Saved count'
    if (old%GetComponent(0_id,0_ip)/=42._rp) error stop 'Saved value'
    call saved%Delete()
    call old%Delete()
    print '(a)', 'GRID_INITIALIZE_PASS retained=2 reset=2'
end program
