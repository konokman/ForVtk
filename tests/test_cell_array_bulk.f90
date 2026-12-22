program test_cell_array_bulk
    use vtk_precision_m, only: rp,ip,id
    use vtkCellArray_m, only: vtkCellArray
    use vtkUnstructuredGrid_m, only: vtkUnstructuredGrid
    use vtkPoints_m, only: vtkPoints
    use vtkCellType_m, only: VTK_TRIANGLE,VTK_QUAD
    implicit none
    type(vtkCellArray) :: cells,other
    type(vtkUnstructuredGrid) :: grid
    type(vtkPoints) :: points
    integer(id) :: off(3),conn(6)
    integer(id), allocatable :: ids(:)
    logical :: ok

    call grid%New()
    call points%New()
    if (points%InsertNextPoint([0._rp,0._rp,0._rp])/=0) error stop 'Point 0'
    if (points%InsertNextPoint([1._rp,0._rp,0._rp])/=1) error stop 'Point 1'
    if (points%InsertNextPoint([1._rp,1._rp,0._rp])/=2) error stop 'Point 2'
    if (points%InsertNextPoint([0._rp,1._rp,0._rp])/=3) error stop 'Point 3'
    call grid%SetPoints(points)
    call points%Delete()
    off=[0,3,6]
    conn=[0,1,2,0,2,3]
    if (cells%SetData(off,conn)) error stop 'Null array'
    call cells%New()
    if (.not.cells%SetData(off,conn)) error stop 'Valid data'
    if (cells%SetData([1_id,3_id,6_id],conn)) error stop 'First offset'
    if (cells%SetData([0_id,4_id,3_id,6_id],conn)) error stop 'Decreasing offsets'
    if (cells%SetData([0_id,5_id],conn)) error stop 'Final offset'
    conn(2)=-1
    if (cells%SetData(off,conn)) error stop 'Negative ID'
    off=-1
    conn=-1
    if (cells%GetNumberOfCells()/=2) error stop 'Rejected data changed count'
    call grid%SetCells(VTK_TRIANGLE,cells)
    call cells%Delete()
    call grid%GetCellPointIds(0_id,ids)
    if (size(ids)/=3) error stop 'First width'
    if (any(ids/=[0,1,2])) error stop 'Copy independence'
    call other%New()
    if (.not.other%SetData([0_id,3_id],[0_id,1_id,4_id])) error stop 'Detached data'
    call grid%SetCells(VTK_TRIANGLE,other,ok)
    if (ok) error stop 'Out-of-range ID'
    if (.not.other%SetData([0_id,3_id],[0_id,1_id,2_id])) error stop 'Valid triangle'
    call grid%SetCells(VTK_QUAD,other,ok)
    if (ok) error stop 'Wrong width'
    if (grid%GetNumberOfCells()/=2) error stop 'Rejected replacement'
    call grid%GetCellPointIds(1_id,ids)
    if (size(ids)/=3) error stop 'Second width'
    if (any(ids/=[0,2,3])) error stop 'Old connectivity'
    call other%Reset()
    if (other%GetNumberOfCells()/=0) error stop 'Reset'
    if (.not.other%SetData([0_id],conn(:0))) error stop 'Empty array'
    call other%Initialize()
    if (other%GetNumberOfCells()/=0) error stop 'Initialize'
    if (.not.other%SetData([0_id,4_id],[0_id,1_id,2_id,3_id])) error stop 'Quad copy'
    call grid%SetCells(VTK_QUAD,other)
    call other%Delete()
    if (grid%GetNumberOfCells()/=1.or.grid%GetCellType(0_id)/=VTK_QUAD) error stop 'Replacement'
    call grid%Delete()
    print '(a)', 'CELL_ARRAY_BULK_PASS copy=1 retained=1 replaced=1'
end program
