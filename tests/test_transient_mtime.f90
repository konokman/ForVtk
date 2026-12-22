! Change only the point field. A geometry update would hide a missing
! notification by invalidating the pipeline for an unrelated reason.
program test_transient_mtime
    use vtk_precision_m, only: rp, ip, id
    use vtkCellType_m, only: VTK_TRIANGLE
    use vtkDataObject_m, only: FIELD_ASSOCIATION_POINTS
    use vtkPoints_m, only: vtkPoints
    use vtkUnstructuredGrid_m, only: vtkUnstructuredGrid
    use vtkPointData_m, only: vtkPointData
    use vtkDoubleArray_m, only: vtkDoubleArray
    use vtkDataArray_m, only: vtkDataArray
    use vtkContourFilter_m, only: vtkContourFilter
    use vtkPolyData_m, only: vtkPolyData
    implicit none

    type(vtkUnstructuredGrid) :: mesh
    type(vtkPoints) :: points
    type(vtkPointData) :: pd
    type(vtkDoubleArray) :: field
    type(vtkDataArray) :: view
    type(vtkContourFilter) :: contour
    integer(id) :: old_mesh, old_field, geometry_time
    integer(ip) :: step
    real(rp) :: scale, bounds(2)
    logical :: ok

    call field%Modified()
    if (field%GetMTime() /= 0_id) error stop 'Empty handle'
    call create_mesh()
    call field%New()
    call field%SetName('Temperature')
    call field%SetNumberOfComponents(1_ip)
    call field%SetNumberOfTuples(4_id, ok)
    if (.not. ok) error stop 'Allocation'
    call fill_field(1._rp)
    call field%Modified()
    call mesh%GetPointData(pd)
    if (pd%AddArray(field) < 0) error stop 'AddArray'
    call pd%GetArray('Temperature', view)
    call pd%Delete()

    call contour%New()
    call contour%SetInputData(mesh)
    call contour%SetInputArrayToProcess(0_ip, 0_ip, 0_ip, FIELD_ASSOCIATION_POINTS, 'Temperature')
    call contour%SetValue(0_ip, 0.5_rp)
    call check_output(0.5_rp)
    geometry_time = points%GetMTime()
    do step = 1, 200
        old_field = field%GetMTime()
        old_mesh = mesh%GetMTime()
        scale = 1._rp + real(mod(step, 2), rp)
        call fill_field(scale)
        if (field%GetMTime() /= old_field) error stop 'Unexpected scalar MTime change'
        if (mesh%GetMTime() /= old_mesh) error stop 'Unexpected grid MTime change'

        ! Notify only the changed array once for all four writes.
        call field%Modified()
        if (field%GetMTime() <= old_field) error stop 'Array MTime'
        if (view%GetMTime() /= field%GetMTime()) error stop 'Alias MTime'
        if (mesh%GetMTime() <= old_mesh) error stop 'Grid MTime'
        if (points%GetMTime() /= geometry_time) error stop 'Geometry changed'
        call view%GetRange(bounds, 0_ip, ok)
        if (.not. ok) error stop 'Range unavailable'
        if (.not. all(abs(bounds - [0._rp, scale]) < 1.e-12_rp)) error stop 'Stale range'
        call check_output(0.5_rp / scale)
    end do

    call contour%Delete()
    call field%Delete()
    call field%Modified()
    if (field%GetMTime() /= 0_id) error stop 'Deleted handle'
    old_mesh = mesh%GetMTime()
    call view%Modified()
    if (mesh%GetMTime() <= old_mesh) error stop 'Retained array'
    old_mesh = mesh%GetMTime()
    call mesh%Modified()
    if (mesh%GetMTime() <= old_mesh) error stop 'Explicit mesh Modified'
    call mesh%Delete()
    call points%Delete()
    call view%Delete()
    print '(A)', 'TRANSIENT01B_MTIME_PASS field_only=200 geometry_fixed=1'
contains
    subroutine create_mesh()
        real(rp), parameter :: xyz(3,4) = reshape([ &
            0._rp,0._rp,0._rp, 1._rp,0._rp,0._rp, &
            1._rp,1._rp,0._rp, 0._rp,1._rp,0._rp], [3,4])
        integer(id) :: i

        call points%New()
        do i = 1, 4
            if (points%InsertNextPoint(xyz(:,i)) /= i-1_id) error stop 'Insert point'
        end do
        call mesh%New()
        call mesh%SetPoints(points)
        if (mesh%InsertNextCell(VTK_TRIANGLE, [0_id,1_id,2_id]) /= 0_id) error stop 'Triangle 0'
        if (mesh%InsertNextCell(VTK_TRIANGLE, [0_id,2_id,3_id]) /= 1_id) error stop 'Triangle 1'
    end subroutine

    subroutine fill_field(amplitude)
        real(rp), intent(in) :: amplitude
        real(rp) :: values(4)
        integer(id) :: i
        logical :: written

        values = [0._rp, amplitude, amplitude, 0._rp]
        do i = 1, 4
            call field%SetValue(i-1_id, values(i), written)
            if (.not. written) error stop 'SetValue'
        end do
    end subroutine

    subroutine check_output(x)
        real(rp), intent(in) :: x
        type(vtkPolyData) :: lines
        type(vtkPoints) :: vertices
        integer(id) :: i
        real(rp) :: point(3)
        logical :: read_ok, found(3)

        call contour%Update()
        call contour%GetOutput(lines)
        if (lines%GetNumberOfCells() /= 2_id) error stop 'Line count'
        if (lines%GetNumberOfPoints() /= 3_id) error stop 'Vertex count'
        call lines%GetPoints(vertices)
        found = .false.
        do i = 0, 2
            call vertices%GetPoint(i, point, read_ok)
            if (.not. read_ok) error stop 'GetPoint'
            if (.not. all(abs(point([1,3]) - [x,0._rp]) < 1.e-6_rp)) error stop 'Contour x/z'
            found = found .or. abs(point(2) - [0._rp,x,1._rp]) < 1.e-6_rp
        end do
        if (.not. all(found)) error stop 'Contour y'
        call vertices%Delete()
        call lines%Delete()
    end subroutine
end program
