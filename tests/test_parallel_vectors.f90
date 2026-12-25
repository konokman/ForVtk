program test_parallel_vectors
    use iso_c_binding, only: c_associated
    use vtk_precision_m, only: ip, rp, id
    use vtkParallelVectors_m, only: vtkParallelVectors
    use vtkXMLUnstructuredGridReader_m, only: vtkXMLUnstructuredGridReader
    use vtkUnstructuredGrid_m, only: vtkUnstructuredGrid
    use vtkPolyData_m, only: vtkPolyData
    use vtkPoints_m, only: vtkPoints
    use vtkPointData_m, only: vtkPointData
    use vtkDataArray_m, only: vtkDataArray
    use vtkDoubleArray_m, only: vtkDoubleArray
    implicit none

    ! Box 0<=x,y<=2.5, 0<=z<=2, hexahedra of size 0.5.
    ! Velocity = (-2*(y-1.2), 2*(x-1.1), 1+z/2) and Guide = (z/2, 0, 1) are
    ! parallel only on the curve x = 1.1, y = 1.2-z*(1+z/2)/4.
    ! The curve crosses five grid planes in z and the planes y=1 and y=0.5.
    integer(id), parameter :: curve_points = 7_id
    ! Line points are stored in single precision.
    real(rp), parameter :: tol = 2.e-6_rp

    type(vtkUnstructuredGrid) :: grid
    character(4096) :: file
    character(32) :: mode

    call get_command_argument(1,file)
    call get_command_argument(2,mode)
    call read_grid()
    select case (mode)
    case ('curve')
        call check_curve()
        print *, 'PARALLEL_CURVE_PASS'
    case ('contract')
        call check_invalid()
        call check_ownership()
        print *, 'PARALLEL_CONTRACT_PASS'
    case default
        error stop 'mode'
    end select
    call grid%Delete()
contains
    subroutine read_grid()
        type(vtkXMLUnstructuredGridReader) :: reader
        logical :: ok
        call reader%New()
        call reader%SetFileName(trim(file))
        call reader%Update(ok)
        if (.not. ok) error stop 'read'
        call reader%GetOutput(grid)
        call reader%Delete()
    end subroutine

    subroutine start(filter, first, second)
        type(vtkParallelVectors), intent(inout) :: filter
        character(*), intent(in) :: first, second
        call filter%New()
        call filter%SetInputData(grid)
        call filter%SetFirstVectorFieldName(first)
        call filter%SetSecondVectorFieldName(second)
    end subroutine

    subroutine check_curve()
        type(vtkParallelVectors) :: filter
        type(vtkPolyData) :: mesh
        call start(filter, 'Velocity', 'Guide')
        call filter%Update()
        call filter%GetOutput(mesh)
        call check_mesh(mesh)
        ! The relation is symmetric
        call filter%SetFirstVectorFieldName('Guide')
        call filter%SetSecondVectorFieldName('Velocity')
        call filter%Update()
        call filter%GetOutput(mesh)
        call check_mesh(mesh)
        call mesh%Delete()
        call filter%Delete()
        ! Velocity always has a z component, so it is never parallel to x
        call add_array('AlongX', 3_ip, grid%GetNumberOfPoints())
        call start(filter, 'Velocity', 'AlongX')
        call expect_empty(filter, 'no parallel points')
        call filter%Delete()
    end subroutine

    ! One polyline through all face crossings of the curve, with the input
    ! vectors interpolated on it.
    subroutine check_mesh(mesh)
        type(vtkPolyData), intent(in) :: mesh
        type(vtkPoints) :: points
        type(vtkPointData) :: fields
        type(vtkDataArray) :: velocity, guide
        integer(id), allocatable :: ids(:)
        integer(id) :: k
        integer(ip) :: j
        real(rp) :: p(3), v(3), w(3), z(curve_points), y
        logical :: ok, used(curve_points)

        if (mesh%GetNumberOfPoints() /= curve_points) error stop 'point count'
        if (mesh%GetNumberOfCells() /= 1_id) error stop 'line count'
        if (mesh%GetCellType(0_id) /= 4_ip) error stop 'not a polyline'
        call mesh%GetCellPointIds(0_id,ids)
        if (size(ids,kind=id) /= curve_points) error stop 'line size'
        call mesh%GetPoints(points)
        call mesh%GetPointData(fields)
        call fields%GetArray('Velocity',velocity)
        call fields%GetArray('Guide',guide)
        if (velocity%GetNumberOfTuples() /= curve_points) error stop 'velocity count'
        if (guide%GetNumberOfTuples() /= curve_points) error stop 'guide count'
        used = .false.
        do k = 1_id, curve_points
            if (ids(k) < 0_id .or. ids(k) >= curve_points) error stop 'point id'
            if (used(ids(k)+1_id)) error stop 'repeated point'
            used(ids(k)+1_id) = .true.
            call points%GetPoint(ids(k),p,ok)
            if (.not. ok) error stop 'point'
            z(k) = p(3)
            y = 1.2_rp-p(3)*(1+p(3)/2)/4
            if (.not. (abs(p(1)-1.1_rp) < tol .and. abs(p(2)-y) < tol)) error stop 'point is not on the curve'
            do j = 0_ip, 2_ip
                v(j+1) = velocity%GetComponent(ids(k),j)
                w(j+1) = guide%GetComponent(ids(k),j)
            end do
            if (.not. all(abs(v-[-2*(p(2)-1.2_rp),2*(p(1)-1.1_rp),1+p(3)/2]) < 2*tol)) error stop 'velocity value'
            if (.not. all(abs(w-[p(3)/2,0._rp,1._rp]) < tol)) error stop 'guide value'
            if (.not. all(abs([v(2)*w(3)-v(3)*w(2),v(3)*w(1)-v(1)*w(3),v(1)*w(2)-v(2)*w(1)]) < tol)) &
                error stop 'vectors are not parallel'
        end do
        ! From one end of the box to the other without turning back
        if (z(1) > z(curve_points)) z = z(curve_points:1_id:-1_id)
        if (.not. all(z(2:) > z(:curve_points-1_id)+tol)) error stop 'line order'
        if (.not. (abs(z(1)) < tol .and. abs(z(curve_points)-2._rp) < tol)) error stop 'line ends'
        call guide%Delete()
        call velocity%Delete()
        call fields%Delete()
        call points%Delete()
    end subroutine

    subroutine expect_empty(filter, what)
        type(vtkParallelVectors), intent(inout) :: filter
        character(*), intent(in) :: what
        type(vtkPolyData) :: mesh
        call filter%Update()
        call filter%GetOutput(mesh)
        if (.not. c_associated(mesh%GetInternalHandle())) error stop 'no output object'
        if (mesh%GetNumberOfPoints() /= 0_id .or. mesh%GetNumberOfCells() /= 0_id) then
            print *, what
            error stop 'output is not empty'
        end if
        call mesh%Delete()
    end subroutine

    ! VTK reports an error for each invalid setting and the output is empty.
    ! A valid setting afterwards works again.
    subroutine check_invalid()
        type(vtkParallelVectors) :: filter
        type(vtkUnstructuredGrid) :: no_grid
        type(vtkPolyData) :: mesh

        ! Null object
        call filter%SetInputData(grid)
        call filter%SetFirstVectorFieldName('Velocity')
        call filter%SetSecondVectorFieldName('Guide')
        call filter%Update()
        call filter%GetOutput(mesh)
        if (c_associated(mesh%GetInternalHandle())) error stop 'null output'

        call filter%New()
        call filter%SetInputData(no_grid)
        call expect_empty(filter, 'no input')
        call filter%SetInputData(grid)
        call expect_empty(filter, 'names not set')
        call filter%SetFirstVectorFieldName('Velocity')
        call expect_empty(filter, 'second name not set')
        call filter%SetSecondVectorFieldName('Absent')
        call expect_empty(filter, 'missing array')
        call add_array('Pair', 2_ip, grid%GetNumberOfPoints())
        call filter%SetSecondVectorFieldName('Pair')
        call expect_empty(filter, 'two components')
        call add_array('Short', 3_ip, 3_id)
        call filter%SetSecondVectorFieldName('Short')
        call expect_empty(filter, 'short second array')
        call filter%SetFirstVectorFieldName('Short')
        call filter%SetSecondVectorFieldName('Guide')
        call expect_empty(filter, 'short first array')
        call remove_short()

        call filter%SetFirstVectorFieldName('Velocity')
        call filter%Update()
        call filter%GetOutput(mesh)
        call check_mesh(mesh)

        call no_grid%New()
        call filter%SetInputData(no_grid)
        call expect_empty(filter, 'grid without cells')
        call no_grid%Delete()
        call mesh%Delete()
        call filter%Delete()
    end subroutine

    subroutine add_array(name, components, count)
        character(*), intent(in) :: name
        integer(ip), intent(in) :: components
        integer(id), intent(in) :: count
        type(vtkDoubleArray) :: values
        type(vtkPointData) :: fields
        real(rp) :: tuple(components)
        integer(id) :: i

        tuple = 0._rp
        tuple(1) = 1._rp
        call values%New()
        call values%SetNumberOfComponents(components)
        call values%SetName(name)
        do i = 0_id, count-1_id
            if (values%InsertNextTuple(tuple) /= i) error stop 'tuple id'
        end do
        call grid%GetPointData(fields)
        if (fields%AddArray(values) < 0) error stop 'add array'
        call fields%Delete()
        call values%Delete()
    end subroutine

    ! VTK interpolates every point array, so replace the short one.
    subroutine remove_short()
        call add_array('Short', 3_ip, grid%GetNumberOfPoints())
    end subroutine

    subroutine check_ownership()
        type(vtkParallelVectors) :: first, second
        type(vtkPolyData) :: mesh

        call start(first, 'Velocity', 'Guide')
        ! The filter keeps the input after the wrapper releases it
        call grid%Delete()
        ! Assignment shares one VTK object
        second = first
        if (.not. c_associated(second%GetInternalHandle(),first%GetInternalHandle())) error stop 'assignment'
        call first%Delete()
        if (c_associated(first%GetInternalHandle())) error stop 'deleted handle'
        call second%Update()
        ! The output outlives the filter
        call second%GetOutput(mesh)
        call second%Delete()
        call second%Delete()
        call check_mesh(mesh)
        call mesh%Delete()
    end subroutine
end program
