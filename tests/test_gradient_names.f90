! Names and values of the vtkGradientFilter results for a known linear velocity.
program test_gradient_names
    use iso_c_binding, only: c_associated
    use vtk_precision_m, only: ip, rp, id
    use vtkCellType_m, only: VTK_HEXAHEDRON, VTK_TETRA
    use vtkDataArray_m, only: vtkDataArray
    use vtkDataObject_m, only: FIELD_ASSOCIATION_POINTS
    use vtkDoubleArray_m, only: vtkDoubleArray
    use vtkGradientFilter_m, only: vtkGradientFilter
    use vtkPointData_m, only: vtkPointData
    use vtkPoints_m, only: vtkPoints
    use vtkUnstructuredGrid_m, only: vtkUnstructuredGrid
    implicit none

    ! u = 2x - y + 3z, v = x/2 + y - 2z, w = 4x - 3y + z/4.
    ! gradient holds du/dx, du/dy, du/dz, dv/dx, ... The other results are worked
    ! out by hand: the trace, the curl and Q = -(du_i/dx_j)(du_j/dx_i)/2.
    real(rp), parameter :: gradient(9) = [2._rp,-1._rp,3._rp, 0.5_rp,1._rp,-2._rp, 4._rp,-3._rp,0.25_rp]
    real(rp), parameter :: divergence(1) = [3.25_rp], vorticity(3) = [-1._rp,-1._rp,1.5_rp], q(1) = [-20.03125_rp]
    character(16) :: mode

    call get_command_argument(1,mode)
    select case (mode)
    case ('fields')
        call check_fields()
        print *, 'GRADIENT_FIELDS_PASS'
    case ('contract')
        call check_contract()
        print *, 'GRADIENT_CONTRACT_PASS'
    case default
        error stop 'mode'
    end select
contains
    ! A hexahedron and a tetrahedron. The input has its own array named Divergence.
    subroutine make_grid(grid)
        type(vtkUnstructuredGrid), intent(inout) :: grid
        type(vtkPoints) :: points
        type(vtkDoubleArray) :: velocity, own
        type(vtkPointData) :: fields
        real(rp), parameter :: x(3,9) = reshape([0._rp,0._rp,0._rp, 1._rp,0._rp,0._rp, 1._rp,1._rp,0._rp, &
            0._rp,1._rp,0._rp, 0._rp,0._rp,1._rp, 1._rp,0._rp,1._rp, 1._rp,1._rp,1._rp, 0._rp,1._rp,1._rp, &
            0.25_rp,0.25_rp,2._rp], [3,9])
        integer(id) :: i

        call points%New()
        call velocity%New()
        call velocity%SetNumberOfComponents(3_ip)
        call velocity%SetName('Velocity')
        call own%New()
        call own%SetNumberOfComponents(1_ip)
        call own%SetName('Divergence')
        do i = 1_id, 9_id
            if (points%InsertNextPoint(x(:,i)) /= i-1_id) error stop 'point'
            if (velocity%InsertNextTuple([dot_product(gradient(1:3),x(:,i)), dot_product(gradient(4:6),x(:,i)), &
                dot_product(gradient(7:9),x(:,i))]) /= i-1_id) error stop 'velocity'
            if (own%InsertNextTuple([7._rp]) /= i-1_id) error stop 'own array'
        end do
        call grid%New()
        call grid%SetPoints(points)
        if (grid%InsertNextCell(VTK_HEXAHEDRON,[(i,i=0_id,7_id)]) /= 0_id) error stop 'hexahedron'
        if (grid%InsertNextCell(VTK_TETRA,[4_id,5_id,7_id,8_id]) /= 1_id) error stop 'tetrahedron'
        call grid%GetPointData(fields)
        if (fields%AddArray(velocity) < 0 .or. fields%AddArray(own) < 0) error stop 'point fields'
        call fields%Delete()
        call velocity%Delete()
        call own%Delete()
        call points%Delete()
    end subroutine

    ! Every point has the expected tuple.
    subroutine expect(grid, name, values)
        type(vtkUnstructuredGrid), intent(in) :: grid
        character(*), intent(in) :: name
        real(rp), intent(in) :: values(:)
        type(vtkPointData) :: fields
        type(vtkDataArray) :: array
        integer(id) :: i
        integer(ip) :: j

        call grid%GetPointData(fields)
        call fields%GetArray(name, array)
        if (array%GetNumberOfTuples() /= 9_id .or. array%GetNumberOfComponents() /= size(values)) then
            print *, 'missing or wrong size: ', name
            error stop 'result array'
        end if
        do i = 0_id, 8_id
            do j = 0_ip, size(values,kind=ip)-1_ip
                if (.not. abs(array%GetComponent(i,j)-values(j+1)) < 1.e-5_rp) then
                    print *, name, i, j, array%GetComponent(i,j), values(j+1)
                    error stop 'result value'
                end if
            end do
        end do
        call array%Delete()
        call fields%Delete()
    end subroutine

    subroutine expect_count(grid, count)
        type(vtkUnstructuredGrid), intent(in) :: grid
        integer(ip), intent(in) :: count
        type(vtkPointData) :: fields
        integer(ip) :: i

        call grid%GetPointData(fields)
        if (fields%GetNumberOfArrays() /= count) then
            do i = 0_ip, fields%GetNumberOfArrays()-1_ip
                print *, fields%GetArrayName(i)
            end do
            error stop 'number of arrays'
        end if
        call fields%Delete()
    end subroutine

    subroutine check_fields()
        type(vtkUnstructuredGrid) :: grid, out
        type(vtkGradientFilter) :: filter

        call make_grid(grid)
        call filter%New()
        call filter%SetInputData(grid)
        call filter%SetInputScalars(FIELD_ASSOCIATION_POINTS,'Velocity')
        call filter%SetComputeDivergence(.true.)
        call filter%SetComputeVorticity(.true.)
        call filter%SetComputeQCriterion(.true.)
        call filter%Update()
        call filter%GetOutput(out)
        ! Default names. The result replaces the input array Divergence in the output only.
        call expect(out,'Gradients',gradient)
        call expect(out,'Divergence',divergence)
        call expect(out,'Vorticity',vorticity)
        call expect(out,'Q-criterion',q)
        call expect_count(out,5_ip)
        call expect(grid,'Divergence',[7._rp])
        call expect_count(grid,2_ip)

        ! Other names keep both.
        call filter%SetResultArrayName('Velocity gradient')
        call filter%SetDivergenceArrayName('div(U)')
        call filter%SetVorticityArrayName('curl(U)')
        call filter%SetQCriterionArrayName('Q')
        call filter%Update()
        call filter%GetOutput(out)
        call expect(out,'Velocity gradient',gradient)
        call expect(out,'div(U)',divergence)
        call expect(out,'curl(U)',vorticity)
        call expect(out,'Q',q)
        call expect(out,'Divergence',[7._rp])
        call expect_count(out,6_ip)

        ! Without the gradient the other results are the same.
        call filter%SetComputeGradient(.false.)
        call filter%Update()
        call filter%GetOutput(out)
        call expect(out,'div(U)',divergence)
        call expect(out,'curl(U)',vorticity)
        call expect(out,'Q',q)
        call expect(out,'Divergence',[7._rp])
        call expect_count(out,5_ip)

        call filter%SetComputeGradient(.true.)
        call filter%SetComputeDivergence(.false.)
        call filter%SetComputeVorticity(.false.)
        call filter%SetComputeQCriterion(.false.)
        call filter%Update()
        call filter%GetOutput(out)
        call filter%Delete()
        call grid%Delete()
        ! The output outlives the filter and the input.
        call expect(out,'Velocity gradient',gradient)
        call expect_count(out,3_ip)
        call out%Delete()
    end subroutine

    subroutine check_names(filter, names)
        type(vtkGradientFilter), intent(in) :: filter
        character(*), intent(in) :: names(4)
        character(:), allocatable :: text

        text = 'old text'
        call filter%GetResultArrayName(text)
        if (len(text) /= len_trim(names(1)) .or. text /= names(1)) error stop 'result name'
        call filter%GetDivergenceArrayName(text)
        if (len(text) /= len_trim(names(2)) .or. text /= names(2)) error stop 'divergence name'
        call filter%GetVorticityArrayName(text)
        if (len(text) /= len_trim(names(3)) .or. text /= names(3)) error stop 'vorticity name'
        call filter%GetQCriterionArrayName(text)
        if (len(text) /= len_trim(names(4)) .or. text /= names(4)) error stop 'Q criterion name'
    end subroutine

    subroutine check_contract()
        type(vtkGradientFilter) :: filter
        character(:), allocatable :: text

        ! An object that was not created
        call filter%SetDivergenceArrayName('a')
        call filter%SetVorticityArrayName('b')
        call filter%SetQCriterionArrayName('c')
        call filter%SetComputeGradient(.true.)
        call check_names(filter, ['','','',''])
        if (filter%GetComputeGradient()) error stop 'unset object'
        if (c_associated(filter%GetInternalHandle())) error stop 'object was created'

        call filter%New()
        call check_names(filter, ['','','',''])
        if (.not. filter%GetComputeGradient()) error stop 'default gradient'
        call filter%SetComputeGradient(.false.)
        if (filter%GetComputeGradient()) error stop 'gradient off'
        call filter%SetComputeGradient(.true.)
        if (.not. filter%GetComputeGradient()) error stop 'gradient on'

        ! Each setter changes only its own name. Trailing blanks are not kept.
        call filter%SetResultArrayName('grad')
        call check_names(filter, ['grad','    ','    ','    '])
        call filter%SetDivergenceArrayName('div U  ')
        call check_names(filter, ['grad ','div U','     ','     '])
        call filter%SetVorticityArrayName('curl')
        call filter%SetQCriterionArrayName('Q')
        call check_names(filter, ['grad ','div U','curl ','Q    '])
        call filter%SetQCriterionArrayName(repeat('q',3000))
        call filter%GetQCriterionArrayName(text)
        if (text /= repeat('q',3000) .or. len(text) /= 3000) error stop 'long name'
        call filter%SetQCriterionArrayName('')
        call check_names(filter, ['grad ','div U','curl ','     '])
        call filter%Delete()
    end subroutine
end program
