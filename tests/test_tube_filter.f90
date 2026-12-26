! Tubes around known lines, measured from the output points.
program test_tube_filter
    use, intrinsic :: ieee_arithmetic, only: ieee_value, ieee_quiet_nan
    use iso_c_binding, only: c_associated
    use vtk_precision_m, only: ip, rp, id
    use vtkCellType_m, only: VTK_LINE, VTK_POLY_LINE
    use vtkDataArray_m, only: vtkDataArray
    use vtkDataObject_m, only: FIELD_ASSOCIATION_POINTS, FIELD_ASSOCIATION_CELLS
    use vtkDoubleArray_m, only: vtkDoubleArray
    use vtkPointData_m, only: vtkPointData
    use vtkCellData_m, only: vtkCellData
    use vtkPoints_m, only: vtkPoints
    use vtkPolyData_m, only: vtkPolyData
    use vtkTubeFilter_m, only: vtkTubeFilter
    implicit none

    integer, parameter :: n = 5
    real(rp), parameter :: tol = 1.e-5_rp
    character(16) :: mode

    call get_command_argument(1,mode)
    select case (mode)
    case ('geometry')
        call check_defaults()
        call check_constant()
        call check_scalars()
        print *, 'TUBE_GEOMETRY_PASS'
    case ('contract')
        call check_invalid()
        call check_ownership()
        print *, 'TUBE_CONTRACT_PASS'
    case default
        error stop 'mode'
    end select
contains
    ! One straight line along x with n points at x = 0, 1, ..., n-1.
    subroutine make_line(line)
        type(vtkPolyData), intent(inout) :: line
        type(vtkPoints) :: points
        integer(id) :: i

        call points%New()
        do i = 0_id, n-1_id
            if (points%InsertNextPoint([real(i,rp),2._rp,-1._rp]) /= i) error stop 'point id'
        end do
        call line%New()
        call line%SetPoints(points)
        call points%Delete()
        if (line%InsertNextCell(VTK_POLY_LINE,[(i,i=0_id,n-1_id)]) /= 0_id) error stop 'line id'
    end subroutine

    subroutine add_scalars(line, name, values, cells)
        type(vtkPolyData), intent(inout) :: line
        character(*), intent(in) :: name
        real(rp), intent(in) :: values(:)
        logical, intent(in) :: cells
        type(vtkDoubleArray) :: scalars
        type(vtkPointData) :: point_fields
        type(vtkCellData) :: cell_fields
        integer(id) :: i

        call scalars%New()
        call scalars%SetNumberOfComponents(1_ip)
        call scalars%SetName(name)
        do i = 1_id, size(values,kind=id)
            if (scalars%InsertNextTuple([values(i)]) /= i-1_id) error stop 'scalar id'
        end do
        if (cells) then
            call line%GetCellData(cell_fields)
            if (cell_fields%AddArray(scalars) < 0) error stop 'cell array'
            call cell_fields%Delete()
        else
            call line%GetPointData(point_fields)
            if (point_fields%AddArray(scalars) < 0) error stop 'point array'
            call point_fields%Delete()
        end if
        call scalars%Delete()
    end subroutine

    ! Each input point gives a ring in its plane. Compare the ring radii.
    subroutine check_radii(tube, sides, expected, what)
        type(vtkTubeFilter), intent(in) :: tube
        integer, intent(in) :: sides
        real(rp), intent(in) :: expected(n)
        character(*), intent(in) :: what
        type(vtkPolyData) :: mesh
        type(vtkPoints) :: points
        real(rp) :: p(3), radius
        integer(id) :: i
        integer :: ring, rings(n)
        logical :: ok

        call tube%GetOutput(mesh)
        call mesh%GetPoints(points)
        rings = 0
        do i = 0_id, mesh%GetNumberOfPoints()-1_id
            call points%GetPoint(i,p,ok)
            if (.not. ok) error stop 'output point'
            ring = nint(p(1))+1
            if (ring < 1 .or. ring > n .or. abs(p(1)-nint(p(1))) > tol) error stop 'ring plane'
            rings(ring) = rings(ring)+1
            radius = hypot(p(2)-2._rp,p(3)+1._rp)
            if (abs(radius-expected(ring)) > tol*max(1._rp,expected(ring))) then
                print *, what,' ring=',ring,' radius=',radius,' expected=',expected(ring)
                error stop 'ring radius'
            end if
        end do
        call points%Delete()
        call mesh%Delete()
        if (any(rings < sides)) error stop 'ring size'
    end subroutine

    subroutine check_defaults()
        type(vtkTubeFilter) :: tube, unset
        type(vtkPolyData) :: mesh

        call unset%SetRadius(1._rp)
        call unset%CappingOn()
        call unset%Update()
        if (unset%GetRadius() /= 0._rp .or. unset%GetNumberOfSides() /= 0_ip .or. unset%GetCapping()) error stop 'unset tube'
        call unset%GetOutput(mesh)
        if (c_associated(mesh%GetInternalHandle())) error stop 'unset output'

        call tube%New()
        if (abs(tube%GetRadius()-0.5_rp) > tol) error stop 'default radius'
        if (tube%GetNumberOfSides() /= 3_ip) error stop 'default sides'
        if (abs(tube%GetRadiusFactor()-10._rp) > tol) error stop 'default factor'
        if (tube%GetVaryRadius() /= 0_ip .or. tube%GetCapping()) error stop 'default options'
        ! VTK raises small values to its limits.
        call tube%SetNumberOfSides(1_ip)
        if (tube%GetNumberOfSides() /= 3_ip) error stop 'side limit'
        call tube%SetRadius(-1._rp)
        if (tube%GetRadius() /= 0._rp) error stop 'radius limit'
        call tube%SetVaryRadiusToVaryRadiusByScalar()
        if (tube%GetVaryRadius() /= 1_ip) error stop 'by scalar'
        call tube%SetVaryRadiusToVaryRadiusByAbsoluteScalar()
        if (tube%GetVaryRadius() /= 3_ip) error stop 'by absolute scalar'
        call tube%SetVaryRadiusToVaryRadiusOff()
        if (tube%GetVaryRadius() /= 0_ip) error stop 'constant'
        call tube%Delete()
    end subroutine

    subroutine check_constant()
        type(vtkTubeFilter) :: tube
        type(vtkPolyData) :: line, mesh
        integer(id) :: open_cells

        call make_line(line)
        call tube%New()
        call tube%SetInputData(line)
        call line%Delete()
        call tube%SetRadius(0.25_rp)
        call tube%SetNumberOfSides(12_ip)
        call tube%Update()
        call check_radii(tube, 12, spread(0.25_rp,1,n), 'constant')
        call tube%GetOutput(mesh)
        open_cells = mesh%GetNumberOfCells()
        ! One strip for each side
        if (open_cells /= 12_id) error stop 'strips'
        call tube%CappingOn()
        if (.not. tube%GetCapping()) error stop 'capping'
        call tube%Update()
        call tube%GetOutput(mesh)
        if (mesh%GetNumberOfCells() /= open_cells+2_id) error stop 'caps'
        call tube%CappingOff()
        call tube%Update()
        call tube%GetOutput(mesh)
        if (mesh%GetNumberOfCells() /= open_cells) error stop 'caps removed'
        call mesh%Delete()
        call tube%Delete()
    end subroutine

    subroutine check_scalars()
        type(vtkTubeFilter) :: tube
        type(vtkPolyData) :: line, mesh
        type(vtkPointData) :: fields
        type(vtkDataArray) :: speed
        real(rp), parameter :: values(n) = [2._rp,3._rp,6._rp,4._rp,2.5_rp]
        logical :: ok

        call make_line(line)
        call add_scalars(line, 'Speed', values, .false.)
        call add_scalars(line, 'Other', 10*values(n:1:-1), .false.)
        call tube%New()
        call tube%SetInputData(line)
        call tube%SetNumberOfSides(6_ip)
        call tube%SetRadius(0.1_rp)
        call tube%SetRadiusFactor(5._rp)
        call tube%SetInputArrayToProcess(0_ip,0_ip,0_ip,FIELD_ASSOCIATION_POINTS,'Speed')
        call tube%SetVaryRadiusToVaryRadiusByScalar()
        call tube%Update()
        call check_radii(tube, 6, 0.1_rp*(1+4*(values-2._rp)/4._rp), 'by scalar')
        call tube%SetVaryRadiusToVaryRadiusByAbsoluteScalar()
        call tube%Update()
        call check_radii(tube, 6, values, 'by absolute scalar')
        call tube%SetInputArrayToProcess(0_ip,0_ip,0_ip,FIELD_ASSOCIATION_POINTS,'Other')
        call tube%Update()
        call check_radii(tube, 6, 10*values(n:1:-1), 'other array')

        ! A missing array keeps the constant radius.
        call tube%SetInputArrayToProcess(0_ip,0_ip,0_ip,FIELD_ASSOCIATION_POINTS,'Absent')
        call tube%Update()
        call check_radii(tube, 6, spread(0.1_rp,1,n), 'missing array')

        ! Active point scalars are used without a name. The output keeps the array.
        call tube%Delete()
        call tube%New()
        call line%GetPointData(fields)
        call fields%SetActiveScalars('Speed',ok)
        if (.not. ok) error stop 'active scalars'
        call fields%Delete()
        call tube%SetInputData(line)
        call tube%SetRadius(0.1_rp)
        call tube%SetVaryRadiusToVaryRadiusByAbsoluteScalar()
        call tube%Update()
        call check_radii(tube, 3, values, 'active scalars')
        call tube%GetOutput(mesh)
        call mesh%GetPointData(fields)
        call fields%GetArray('Speed',speed)
        if (speed%GetNumberOfTuples() /= mesh%GetNumberOfPoints()) error stop 'output scalars'
        call speed%Delete()
        call fields%Delete()
        call mesh%Delete()
        call tube%Delete()
        call line%Delete()
    end subroutine

    subroutine expect_empty(tube, what)
        type(vtkTubeFilter), intent(inout) :: tube
        character(*), intent(in) :: what
        type(vtkPolyData) :: mesh

        call tube%Update()
        call tube%GetOutput(mesh)
        if (mesh%GetNumberOfPoints() /= 0_id .or. mesh%GetNumberOfCells() /= 0_id) then
            print *, what
            error stop 'output is not empty'
        end if
        call mesh%Delete()
    end subroutine

    ! A wrong array gives a VTK error and an empty output. A valid setting works again.
    subroutine check_invalid()
        type(vtkTubeFilter) :: tube
        type(vtkPolyData) :: line, no_lines
        real(rp), parameter :: values(n) = [1._rp,2._rp,3._rp,4._rp,5._rp]

        call make_line(line)
        call add_scalars(line, 'Cell', [3._rp], .true.)
        call add_scalars(line, 'Short', values(:2), .false.)
        call add_scalars(line, 'Speed', values, .false.)
        call tube%New()
        call tube%SetInputData(line)
        call tube%SetRadius(0.1_rp)
        call tube%SetVaryRadiusToVaryRadiusByAbsoluteScalar()
        call tube%SetInputArrayToProcess(0_ip,0_ip,0_ip,FIELD_ASSOCIATION_CELLS,'Cell')
        call expect_empty(tube, 'cell array')
        call tube%SetInputArrayToProcess(0_ip,0_ip,0_ip,FIELD_ASSOCIATION_POINTS,'Short')
        call expect_empty(tube, 'short array')
        ! The constant radius does not read the array.
        call tube%SetVaryRadiusToVaryRadiusOff()
        call tube%Update()
        call check_radii(tube, 3, spread(0.1_rp,1,n), 'unused array')
        call tube%SetVaryRadiusToVaryRadiusByAbsoluteScalar()
        call tube%SetInputArrayToProcess(0_ip,0_ip,0_ip,FIELD_ASSOCIATION_POINTS,'Speed')
        call tube%SetRadius(ieee_value(1._rp,ieee_quiet_nan))
        call expect_empty(tube, 'undefined radius')
        call tube%SetRadius(0.1_rp)
        call tube%Update()
        call check_radii(tube, 3, values, 'valid again')

        call no_lines%New()
        call tube%SetInputData(no_lines)
        call expect_empty(tube, 'no lines')
        call no_lines%Delete()
        call line%Delete()
        call tube%Delete()
    end subroutine

    subroutine check_ownership()
        type(vtkTubeFilter) :: tube
        type(vtkPolyData) :: line, mesh, again
        type(vtkPoints) :: points
        integer(id) :: count

        ! Two separate line cells, input released before Update
        call points%New()
        if (points%InsertNextPoint([0._rp,0._rp,0._rp]) /= 0_id) error stop 'first'
        if (points%InsertNextPoint([1._rp,0._rp,0._rp]) /= 1_id) error stop 'second'
        if (points%InsertNextPoint([0._rp,5._rp,0._rp]) /= 2_id) error stop 'third'
        if (points%InsertNextPoint([1._rp,5._rp,0._rp]) /= 3_id) error stop 'fourth'
        call line%New()
        call line%SetPoints(points)
        call points%Delete()
        if (line%InsertNextCell(VTK_LINE,[0_id,1_id]) /= 0_id) error stop 'line one'
        if (line%InsertNextCell(VTK_LINE,[2_id,3_id]) /= 1_id) error stop 'line two'
        call tube%New()
        call tube%SetInputData(line)
        call line%Delete()
        call tube%SetNumberOfSides(8_ip)
        call tube%Update()
        call tube%GetOutput(mesh)
        call tube%GetOutput(again)
        if (.not. c_associated(mesh%GetInternalHandle(),again%GetInternalHandle())) error stop 'output identity'
        count = mesh%GetNumberOfCells()
        if (count /= 16_id) error stop 'two tubes'
        call tube%Delete()
        call again%Delete()
        if (mesh%GetNumberOfCells() /= count) error stop 'output lifetime'
        call mesh%Delete()
    end subroutine
end program
