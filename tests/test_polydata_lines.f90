! Polylines with two points next to other cells of vtkPolyData.
program test_polydata_lines
    use vtk_precision_m, only: ip, rp, id
    use vtkCellData_m, only: vtkCellData
    use vtkCellType_m, only: VTK_VERTEX, VTK_LINE, VTK_POLY_LINE, VTK_TRIANGLE
    use vtkCleanPolyData_m, only: vtkCleanPolyData
    use vtkDataArray_m, only: vtkDataArray
    use vtkDoubleArray_m, only: vtkDoubleArray
    use vtkPoints_m, only: vtkPoints
    use vtkPolyData_m, only: vtkPolyData
    use vtkTubeFilter_m, only: vtkTubeFilter
    use vtkUnstructuredGrid_m, only: vtkUnstructuredGrid
    use vtkXMLPolyDataReader_m, only: vtkXMLPolyDataReader
    use vtkXMLPolyDataWriter_m, only: vtkXMLPolyDataWriter
    implicit none
    character(1024) :: file

    call get_command_argument(1,file)
    if (len_trim(file) == 0) error stop 'file name'
    call check_mixed()
    call check_tube()
    call check_grid()
    print *, 'POLYDATA_LINES_PASS'
contains
    subroutine make_points(points)
        type(vtkPoints), intent(inout) :: points
        integer(id) :: i
        call points%New()
        do i = 0_id, 7_id
            if (points%InsertNextPoint([real(i,rp),real(mod(i,3_id),rp),0.5_rp*real(i,rp)]) /= i) error stop 'point'
        end do
    end subroutine

    subroutine expect_cell(mesh, cell, kind, ids)
        type(vtkPolyData), intent(in) :: mesh
        integer(id), intent(in) :: cell, ids(:)
        integer(ip), intent(in) :: kind
        integer(id), allocatable :: found(:)
        integer(ip) :: status

        call mesh%GetCellPointIds(cell,found,status)
        if (status /= 0_ip .or. size(found) /= size(ids)) error stop 'cell size'
        if (any(found /= ids) .or. mesh%GetCellType(cell) /= kind) then
            print *, cell, mesh%GetCellType(cell), found
            error stop 'cell'
        end if
    end subroutine

    ! The order of the cells, their points and the cell values.
    subroutine expect_mesh(mesh)
        type(vtkPolyData), intent(in) :: mesh
        type(vtkCellData) :: fields
        type(vtkDataArray) :: marks
        integer(id) :: i

        if (mesh%GetNumberOfPoints() /= 8_id .or. mesh%GetNumberOfCells() /= 6_id) error stop 'mesh size'
        call expect_cell(mesh,0_id,VTK_VERTEX,[0_id])
        call expect_cell(mesh,1_id,VTK_LINE,[0_id,7_id])
        call expect_cell(mesh,2_id,VTK_LINE,[2_id,1_id])
        call expect_cell(mesh,3_id,VTK_POLY_LINE,[1_id,3_id,4_id])
        call expect_cell(mesh,4_id,VTK_LINE,[6_id,5_id])
        call expect_cell(mesh,5_id,VTK_TRIANGLE,[5_id,6_id,7_id])
        call mesh%GetCellData(fields)
        call fields%GetArray('Mark',marks)
        if (marks%GetNumberOfTuples() /= 6_id) error stop 'cell values'
        do i = 0_id, 5_id
            if (abs(marks%GetComponent(i,0_ip)-10._rp*real(i,rp)) > 1.e-6_rp) error stop 'cell value'
        end do
        call marks%Delete()
        call fields%Delete()
    end subroutine

    subroutine check_mixed()
        type(vtkPoints) :: points
        type(vtkPolyData) :: mesh, copy
        type(vtkCellData) :: fields
        type(vtkDoubleArray) :: marks
        type(vtkCleanPolyData) :: clean
        type(vtkXMLPolyDataWriter) :: writer
        type(vtkXMLPolyDataReader) :: reader
        integer(id) :: i
        logical :: ok

        call make_points(points)
        call mesh%New()
        call mesh%SetPoints(points)
        call points%Delete()
        if (mesh%InsertNextCell(VTK_VERTEX,[0_id]) /= 0_id) error stop 'vertex'
        ! The first and the last point of the mesh
        if (mesh%InsertNextCell(VTK_POLY_LINE,[0_id,7_id]) /= 1_id) error stop 'two points'
        if (mesh%InsertNextCell(VTK_LINE,[2_id,1_id]) /= 2_id) error stop 'line'
        call expect_cell(mesh,1_id,VTK_LINE,[0_id,7_id])
        if (mesh%InsertNextCell(VTK_POLY_LINE,[1_id,3_id,4_id]) /= 3_id) error stop 'three points'
        if (mesh%InsertNextCell(VTK_POLY_LINE,[6_id,5_id]) /= 4_id) error stop 'two points again'

        ! Refused cells change nothing.
        if (mesh%InsertNextCell(VTK_POLY_LINE,[1_id]) /= -1_id) error stop 'one point'
        if (mesh%InsertNextCell(VTK_POLY_LINE,[1_id,8_id]) /= -1_id) error stop 'point after the last'
        if (mesh%InsertNextCell(VTK_POLY_LINE,[-1_id,1_id]) /= -1_id) error stop 'negative point'
        if (mesh%InsertNextCell(VTK_LINE,[1_id,2_id,3_id]) /= -1_id) error stop 'line with three points'
        if (mesh%GetNumberOfCells() /= 5_id) error stop 'refused cell was added'
        if (mesh%InsertNextCell(VTK_TRIANGLE,[5_id,6_id,7_id]) /= 5_id) error stop 'triangle'
        ! Lines come before polygons in vtkPolyData.
        if (mesh%InsertNextCell(VTK_POLY_LINE,[1_id,2_id]) /= -1_id) error stop 'line after a triangle'

        call marks%New()
        call marks%SetNumberOfComponents(1_ip)
        call marks%SetName('Mark')
        do i = 0_id, 5_id
            if (marks%InsertNextTuple([10._rp*real(i,rp)]) /= i) error stop 'mark'
        end do
        call mesh%GetCellData(fields)
        if (fields%AddArray(marks) < 0) error stop 'cell array'
        call fields%Delete()
        call marks%Delete()
        call expect_mesh(mesh)

        call writer%New()
        call writer%SetFileName(trim(file))
        call writer%SetInputData(mesh)
        if (writer%Write() /= 1) error stop 'write'
        call writer%Delete()
        call reader%New()
        call reader%SetFileName(trim(file))
        call reader%Update(ok)
        if (.not. ok) error stop 'read'
        call reader%GetOutput(copy)
        call reader%Delete()
        call expect_mesh(copy)

        call clean%New()
        call clean%SetInputData(mesh)
        call clean%PointMergingOff()
        call clean%Update()
        call clean%GetOutput(copy)
        call clean%Delete()
        if (copy%GetNumberOfCells() /= 6_id) error stop 'cleaned cells'
        if (copy%GetCellType(1_id) /= VTK_LINE .or. copy%GetCellType(3_id) /= VTK_POLY_LINE) error stop 'cleaned lines'
        call copy%Delete()
        call mesh%Delete()
    end subroutine

    ! A filter gives the same result for both ways to add the segment.
    subroutine check_tube()
        type(vtkPoints) :: points
        type(vtkPolyData) :: line, tubes(2)
        type(vtkTubeFilter) :: tube
        real(rp) :: a(3), b(3)
        integer(ip), parameter :: kinds(2) = [VTK_LINE,VTK_POLY_LINE]
        integer :: k
        integer(id) :: i
        logical :: ok(2)

        do k = 1, 2
            call make_points(points)
            call line%New()
            call line%SetPoints(points)
            call points%Delete()
            if (line%InsertNextCell(kinds(k),[3_id,6_id]) /= 0_id) error stop 'only cell'
            call tube%New()
            call tube%SetInputData(line)
            call tube%SetRadius(0.1_rp)
            call tube%SetNumberOfSides(6_ip)
            call tube%Update()
            call tube%GetOutput(tubes(k))
            call tube%Delete()
            call line%Delete()
        end do
        if (tubes(1)%GetNumberOfPoints() /= 12_id .or. tubes(2)%GetNumberOfPoints() /= 12_id) error stop 'tube points'
        if (tubes(1)%GetNumberOfCells() /= tubes(2)%GetNumberOfCells()) error stop 'tube cells'
        do i = 0_id, 11_id
            call tubes(1)%GetPoints(points)
            call points%GetPoint(i,a,ok(1))
            call tubes(2)%GetPoints(points)
            call points%GetPoint(i,b,ok(2))
            if (.not. all(ok) .or. any(abs(a-b) > 1.e-6_rp)) error stop 'tube geometry'
        end do
        call points%Delete()
        call tubes(1)%Delete()
        call tubes(2)%Delete()
    end subroutine

    ! vtkUnstructuredGrid stores the type, also after other cells.
    subroutine check_grid()
        type(vtkPoints) :: points
        type(vtkUnstructuredGrid) :: grid
        integer(id), allocatable :: ids(:)

        call make_points(points)
        call grid%New()
        call grid%SetPoints(points)
        call points%Delete()
        if (grid%InsertNextCell(VTK_TRIANGLE,[5_id,6_id,7_id]) /= 0_id) error stop 'grid triangle'
        if (grid%InsertNextCell(VTK_POLY_LINE,[7_id,0_id]) /= 1_id) error stop 'grid polyline'
        call grid%GetCellPointIds(1_id,ids)
        if (grid%GetCellType(1_id) /= VTK_POLY_LINE .or. size(ids) /= 2) error stop 'grid cell'
        if (any(ids /= [7_id,0_id])) error stop 'grid points'
        call grid%Delete()
    end subroutine
end program
