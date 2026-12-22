program test_mixed_cell_types
    use vtk_precision_m, only: rp,ip,id
    use vtkCellArray_m, only: vtkCellArray
    use vtkUnstructuredGrid_m, only: vtkUnstructuredGrid
    use vtkPoints_m, only: vtkPoints
    use vtkCellType_m, only: VTK_TRIANGLE,VTK_QUAD
    implicit none
    type(vtkCellArray) :: cells,other
    type(vtkUnstructuredGrid) :: grid
    type(vtkPoints) :: points
    integer(ip) :: types(2)
    integer(id), parameter :: off(3)=[0,4,7], conn(7)=[0,1,2,3,1,4,2]
    integer(id), allocatable :: ids(:)
    logical :: ok

    call grid%New()
    call points%New()
    if (points%InsertNextPoint([0._rp,0._rp,0._rp])/=0) error stop 'Point 0'
    if (points%InsertNextPoint([1._rp,0._rp,0._rp])/=1) error stop 'Point 1'
    if (points%InsertNextPoint([1._rp,1._rp,0._rp])/=2) error stop 'Point 2'
    if (points%InsertNextPoint([0._rp,1._rp,0._rp])/=3) error stop 'Point 3'
    if (points%InsertNextPoint([2._rp,0._rp,0._rp])/=4) error stop 'Point 4'
    call grid%SetPoints(points)
    call points%Delete()

    call cells%New()
    if (.not.cells%SetData(off,conn)) error stop 'Copy'
    types=[VTK_QUAD,VTK_TRIANGLE]
    call grid%SetCells(types,cells,ok)
    if (.not.ok) error stop 'Mixed cells'
    types=-1
    call grid%SetCells(types,cells,ok)
    if (ok) error stop 'Negative type'
    call grid%SetCells([VTK_QUAD],cells,ok)
    if (ok) error stop 'Wrong count'
    call grid%SetCells([VTK_TRIANGLE,VTK_QUAD],cells,ok)
    if (ok) error stop 'Wrong widths'
    call grid%SetCells([VTK_QUAD,999_ip],cells,ok)
    if (ok) error stop 'Unknown type'
    call cells%Delete()

    call other%New()
    if (.not.other%SetData(off,[conn(:6),5_id])) error stop 'Detached array'
    call grid%SetCells([VTK_QUAD,VTK_TRIANGLE],other,ok)
    if (ok) error stop 'Invalid point'
    if (grid%GetNumberOfCells()/=2) error stop 'Retained size'
    if (grid%GetCellType(0_id)/=VTK_QUAD) error stop 'Quad'
    if (grid%GetCellType(1_id)/=VTK_TRIANGLE) error stop 'Triangle'
    call grid%GetCellPointIds(0_id,ids)
    if (size(ids)/=4) error stop 'Quad width'
    if (any(ids/=conn(:4))) error stop 'Quad connectivity'
    call grid%GetCellPointIds(1_id,ids)
    if (size(ids)/=3) error stop 'Triangle width'
    if (any(ids/=conn(5:))) error stop 'Triangle connectivity'

    if (.not.other%SetData([0_id],conn(:0))) error stop 'Empty storage'
    call grid%SetCells(types(:0),other,ok)
    if (.not.ok.or.grid%GetNumberOfCells()/=0) error stop 'Clear'
    call other%Delete()
    call grid%Delete()
    print '(a)', 'MIXED_CELL_TYPES_PASS rejected=5 retained=1 empty=1'
end program
