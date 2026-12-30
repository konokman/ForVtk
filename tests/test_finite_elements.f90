! Stress, strain and deformed shapes of finite element grids against exact solutions.
program test_finite_elements
    use iso_c_binding, only: c_associated
    use, intrinsic :: ieee_arithmetic, only: ieee_value, ieee_quiet_nan
    use vtk_precision_m, only: ip, rp, id
    use vtkArrayCalculator_m, only: vtkArrayCalculator
    use vtkCellData_m, only: vtkCellData
    use vtkCellDataToPointData_m, only: vtkCellDataToPointData
    use vtkCellType_m, only: VTK_HEXAHEDRON, VTK_QUADRATIC_HEXAHEDRON, VTK_LAGRANGE_QUADRILATERAL
    use vtkDataObject_m, only: FIELD_ASSOCIATION_POINTS
    use vtkDataSetSurfaceFilter_m, only: vtkDataSetSurfaceFilter
    use vtkDoubleArray_m, only: vtkDoubleArray
    use vtkGradientFilter_m, only: vtkGradientFilter
    use vtkPointData_m, only: vtkPointData
    use vtkPoints_m, only: vtkPoints
    use vtkPolyData_m, only: vtkPolyData
    use vtkUnstructuredGrid_m, only: vtkUnstructuredGrid
    use vtkWarpVector_m, only: vtkWarpVector
    implicit none
    integer, parameter :: n(3) = [4,2,2]               ! elements
    real(rp), parameter :: size_of(3) = [8._rp,2._rp,1._rp]
    real(rp), parameter :: young = 200000._rp, poisson = 0.3_rp, curvature = 1.e-3_rp
    integer, parameter :: place(3,20) = reshape([0,0,0, 2,0,0, 2,2,0, 0,2,0, 0,0,2, 2,0,2, 2,2,2, 0,2,2, &
        1,0,0, 2,1,0, 1,2,0, 0,1,0, 1,0,2, 2,1,2, 1,2,2, 0,1,2, 0,0,1, 2,0,1, 2,2,1, 0,2,1],[3,20])
    character(2), parameter :: names(0:8) = ['xx','xy','xz','yx','yy','yz','zx','zy','zz']
    character(2), parameter :: voigt(0:5) = ['xx','yy','zz','xy','yz','xz']

    call check_empty_objects()
    call check_bending()
    call check_cell_stress()
    call check_curved_side()
    call check_refused()
    print *, 'FINITE_ELEMENTS_PASS'
contains
    subroutine check(ok,what)
        logical, intent(in) :: ok
        character(*), intent(in) :: what
        if (ok) return
        print *, 'FAILED: ', what
        error stop 1
    end subroutine

    ! Displacement of pure bending: the stress is sxx = E*curvature*y, all others are 0.
    pure function bending(p) result(u)
        real(rp), intent(in) :: p(3)
        real(rp) :: u(3)
        u = [curvature*p(1)*p(2), -curvature/2*(p(1)**2+poisson*(p(2)**2-p(3)**2)), -curvature*poisson*p(2)*p(3)]
    end function

    ! A block of hexahedra with 8 or 20 points and the array Displacement.
    subroutine make_block(grid,corners)
        type(vtkUnstructuredGrid), intent(inout) :: grid
        integer, intent(in) :: corners
        type(vtkPoints) :: points
        type(vtkDoubleArray) :: displacement
        type(vtkPointData) :: fields
        integer(id) :: number(0:2*n(1),0:2*n(2),0:2*n(3)), cell(20)
        integer :: a, b, c, i, s(3)
        real(rp) :: p(3)
        call points%New()
        call displacement%New()
        call displacement%SetName('Displacement')
        call displacement%SetNumberOfComponents(3_ip)
        call grid%New()
        call grid%SetPoints(points)
        number = -1_id
        do c = 0, n(3)-1
            do b = 0, n(2)-1
                do a = 0, n(1)-1
                    do i = 1, corners
                        s = place(:,i)+2*[a,b,c]
                        if (number(s(1),s(2),s(3)) < 0_id) then
                            p = size_of*(real(s,rp)/(2*n)-[0._rp,0.5_rp,0.5_rp])
                            number(s(1),s(2),s(3)) = points%InsertNextPoint(p)
                            call check(displacement%InsertNextTuple(bending(p)) >= 0_id, 'displacement')
                        end if
                        cell(i) = number(s(1),s(2),s(3))
                    end do
                    call check(grid%InsertNextCell(merge(VTK_HEXAHEDRON,VTK_QUADRATIC_HEXAHEDRON,corners == 8), &
                        cell(:corners)) >= 0_id, 'cell')
                end do
            end do
        end do
        call grid%GetPointData(fields)
        call check(fields%AddArray(displacement) >= 0_ip, 'array')
    end subroutine

    ! Adds one formula of the gradient of the displacement as a point array.
    subroutine formula(grid,name,text)
        type(vtkUnstructuredGrid), intent(inout) :: grid
        character(*), intent(in) :: name, text
        type(vtkArrayCalculator) :: calculator
        integer :: k
        logical :: ok
        call calculator%New()
        call calculator%SetInputData(grid)
        do k = 0, 8
            call calculator%AddScalarVariable(names(k),'Gradients',int(k,ip))
        end do
        call calculator%SetFunction(text)
        call calculator%SetResultArrayName(name)
        call calculator%Update(ok)
        call check(ok, name)
        call calculator%GetOutput(grid)
    end subroutine

    real(rp) function value_at(grid,name,i)
        type(vtkUnstructuredGrid), intent(in) :: grid
        character(*), intent(in) :: name
        integer(id), intent(in) :: i
        type(vtkPointData) :: fields
        type(vtkDoubleArray) :: array
        real(rp) :: value(1)
        logical :: ok
        call grid%GetPointData(fields)
        call fields%GetArray(name,array)
        call array%GetTuple(i,value,ok)
        call check(ok, 'value of '//name)
        value_at = value(1)
    end function

    ! Displacement -> strain -> stress -> von Mises, then the deformed grid.
    subroutine check_bending()
        type(vtkUnstructuredGrid) :: grid, bent
        type(vtkGradientFilter) :: gradient
        type(vtkWarpVector) :: warp
        type(vtkDataSetSurfaceFilter) :: surface
        type(vtkPolyData) :: skin, bent_skin
        type(vtkPoints) :: points, moved, skin_points
        real(rp) :: p(3), q(3), largest, stress, error(4)
        character(16) :: e_text, nu_text
        character(:), allocatable :: hooke
        integer(id) :: i
        logical :: ok
        largest = young*curvature*size_of(2)/2
        call make_block(grid,20)
        call grid%GetPoints(points)
        call gradient%New()
        call gradient%SetInputData(grid)
        call gradient%SetInputScalars(FIELD_ASSOCIATION_POINTS,'Displacement')
        call gradient%Update()
        call gradient%GetOutput(grid)
        write(e_text,'(es16.9)') young/(1+poisson)
        write(nu_text,'(es16.9)') poisson/(1-2*poisson)
        hooke = '*'//trim(adjustl(e_text))
        call formula(grid,'Exx','xx')
        call formula(grid,'Exy','0.5*(xy+yx)')
        call formula(grid,'Sxx','(xx+'//trim(adjustl(nu_text))//'*(xx+yy+zz))'//hooke)
        call formula(grid,'Syy','(yy+'//trim(adjustl(nu_text))//'*(xx+yy+zz))'//hooke)
        call formula(grid,'Mises','sqrt(0.5*((xx-yy)^2+(yy-zz)^2+(zz-xx)^2)+0.75*((xy+yx)^2+(yz+zy)^2+(zx+xz)^2))'//hooke)
        error = 0._rp
        do i = 0_id, grid%GetNumberOfPoints()-1_id
            call points%GetPoint(i,p,ok)
            stress = young*curvature*p(2)
            error(1) = max(error(1),abs(value_at(grid,'Exx',i)-curvature*p(2))/curvature)
            error(2) = max(error(2),abs(value_at(grid,'Exy',i))/curvature)
            error(3) = max(error(3),abs(value_at(grid,'Sxx',i)-stress)/largest,abs(value_at(grid,'Syy',i))/largest)
            error(4) = max(error(4),abs(value_at(grid,'Mises',i)-abs(stress))/largest)
        end do
        call check(all(error < 1.e-7_rp), 'bending stress')

        call warp%New()
        call warp%SetInputData(grid)
        call warp%SetInputArrayToProcess(0_ip,0_ip,0_ip,FIELD_ASSOCIATION_POINTS,'Displacement')
        call check(warp%GetScaleFactor() == 1._rp, 'default scale factor')
        call warp%SetScaleFactor(50._rp)
        call warp%Update(ok)
        call check(ok .and. warp%GetScaleFactor() == 50._rp, 'warp')
        call warp%GetOutput(bent)
        call bent%GetPoints(moved)
        call check(bent%GetNumberOfPoints() == grid%GetNumberOfPoints() .and. &
            bent%GetNumberOfCells() == grid%GetNumberOfCells(), 'deformed grid')
        do i = 0_id, grid%GetNumberOfPoints()-1_id
            call points%GetPoint(i,p,ok)
            call moved%GetPoint(i,q,ok)
            call check(ok .and. norm2(q-p-50*bending(p)) < 1.e-12_rp, 'deformed point')
        end do
        call check(abs(value_at(bent,'Mises',0_id)-largest) < 1.e-7_rp*largest, 'stress of the deformed grid')

        ! Curved sides: the deformed surface follows the exact displacement. VTK writes the
        ! points of such a surface in single precision.
        call surface%New()
        call surface%SetInputData(grid)
        call surface%SetNonlinearSubdivisionLevel(3_ip)
        call check(surface%GetNonlinearSubdivisionLevel() == 3_ip, 'level')
        call surface%Update(ok)
        call check(ok, 'surface')
        call surface%GetOutput(skin)
        call warp%SetInputData(skin)
        call warp%Update(ok)
        call check(ok, 'warp of a surface')
        call warp%GetOutput(bent_skin)
        call warp%GetOutput(bent)
        call check(.not. c_associated(bent%GetInternalHandle()), 'grid output for a surface')
        call skin%GetPoints(skin_points)
        call bent_skin%GetPoints(moved)
        do i = 0_id, skin%GetNumberOfPoints()-1_id
            call skin_points%GetPoint(i,p,ok)
            call moved%GetPoint(i,q,ok)
            call check(ok .and. norm2(q-p-50*bending(p)) < 2.e-6_rp, 'deformed surface')
        end do
        call warp%Delete()
        call surface%Delete()
        call check(bent_skin%GetNumberOfPoints() == skin%GetNumberOfPoints(), 'output lifetime')
    end subroutine

    ! One stress tensor for each cell, and its mean value at the points.
    subroutine check_cell_stress()
        type(vtkUnstructuredGrid) :: grid, result
        type(vtkDoubleArray) :: tensor, found
        type(vtkCellData) :: fields
        type(vtkPolyData) :: wrong
        type(vtkArrayCalculator) :: calculator
        type(vtkCellDataToPointData) :: convert
        real(rp) :: s(6), value(1), expected
        integer(id) :: i
        integer :: k
        logical :: ok
        call make_block(grid,8)
        call tensor%New()
        call tensor%SetName('Stress')
        call tensor%SetNumberOfComponents(6_ip)
        do i = 0_id, grid%GetNumberOfCells()-1_id
            call check(tensor%InsertNextTuple(stress_of(i)) == i, 'tensor')
        end do
        call grid%GetCellData(fields)
        call check(fields%AddArray(tensor) >= 0_ip, 'cell array')
        call calculator%New()
        call calculator%SetInputData(grid)
        do k = 0, 5
            call calculator%AddScalarVariable(voigt(k),'Stress',int(k,ip))
        end do
        call calculator%SetFunction('sqrt(0.5*((xx-yy)^2+(yy-zz)^2+(zz-xx)^2)+3*(xy^2+yz^2+xz^2))')
        call calculator%SetResultArrayName('Mises')
        call calculator%Update(ok)
        call check(.not. ok, 'cell array as point array')
        call calculator%SetAttributeTypeToCellData()
        call calculator%Update(ok)
        call check(ok, 'cell stress')
        call calculator%GetOutput(wrong)
        call check(.not. c_associated(wrong%GetInternalHandle()), 'surface output for a grid')
        call calculator%GetOutput(result)
        call result%GetCellData(fields)
        call fields%GetArray('Mises',found)
        do i = 0_id, grid%GetNumberOfCells()-1_id
            s = stress_of(i)
            expected = sqrt(0.5_rp*((s(1)-s(2))**2+(s(2)-s(3))**2+(s(3)-s(1))**2)+3*sum(s(4:6)**2))
            call found%GetTuple(i,value,ok)
            call check(ok .and. abs(value(1)-expected) < 1.e-12_rp*expected, 'von Mises stress of a cell')
        end do
        ! The first point belongs to the first cell only.
        s = stress_of(0_id)
        expected = sqrt(0.5_rp*((s(1)-s(2))**2+(s(2)-s(3))**2+(s(3)-s(1))**2)+3*sum(s(4:6)**2))
        call convert%New()
        call convert%SetInputData(result)
        call convert%Update()
        call convert%GetOutput(result)
        call check(abs(value_at(result,'Mises',0_id)-expected) < 1.e-12_rp*expected, 'stress at a point')
    end subroutine

    pure function stress_of(i) result(s)
        integer(id), intent(in) :: i
        real(rp) :: s(6)
        integer :: k
        s = [(real(mod(7*int(i)+3*k*k,11)-4,rp),k=1,6)]
    end function

    ! A cubic side y = x**3 on a cell with 16 points.
    subroutine check_curved_side()
        type(vtkUnstructuredGrid) :: grid
        type(vtkPoints) :: points
        type(vtkDataSetSurfaceFilter) :: surface
        type(vtkPolyData) :: skin
        integer, parameter :: at(2,16) = reshape([0,0, 3,0, 3,3, 0,3, 1,0, 2,0, 3,1, 3,2, 1,3, 2,3, 0,1, 0,2, &
            1,1, 2,1, 1,2, 2,2],[2,16])
        integer(ip) :: level
        integer(id) :: i, cells
        real(rp) :: p(3)
        integer :: k
        logical :: ok
        call points%New()
        do k = 1, 16
            p = [at(1,k)/3._rp,(at(1,k)/3._rp)**3,at(2,k)/3._rp]
            call check(points%InsertNextPoint(p) == k-1, 'point')
        end do
        call grid%New()
        call grid%SetPoints(points)
        call check(grid%InsertNextCell(VTK_LAGRANGE_QUADRILATERAL,[(int(k,id),k=0,15)]) == 0_id, 'cubic cell')
        call surface%New()
        call check(surface%GetNonlinearSubdivisionLevel() == 1_ip, 'default level')
        call surface%SetInputData(grid)
        cells = 18_id
        do level = 1_ip, 4_ip
            call surface%SetNonlinearSubdivisionLevel(level)
            call surface%Update(ok)
            call check(ok, 'cubic surface')
            call surface%GetOutput(skin)
            call check(skin%GetNumberOfCells() == cells, 'number of triangles')
            cells = 4_id*cells
            call skin%GetPoints(points)
            do i = 0_id, skin%GetNumberOfPoints()-1_id
                call points%GetPoint(i,p,ok)
                call check(ok .and. abs(p(2)-p(1)**3) < 2.e-7_rp, 'point on the cubic side')
            end do
        end do
    end subroutine

    subroutine check_empty_objects()
        type(vtkUnstructuredGrid) :: grid
        type(vtkPolyData) :: mesh
        type(vtkWarpVector) :: warp
        type(vtkArrayCalculator) :: calculator
        type(vtkDataSetSurfaceFilter) :: surface
        logical :: ok
        call warp%SetInputData(grid)
        call warp%SetInputData(mesh)
        call warp%SetScaleFactor(2._rp)
        call warp%Update(ok)
        call warp%GetOutput(mesh)
        call check(.not. ok .and. warp%GetScaleFactor() == 0._rp .and. .not. c_associated(mesh%GetInternalHandle()), 'empty warp')
        call calculator%SetInputData(grid)
        call calculator%Update(ok)
        call calculator%GetOutput(grid)
        call check(.not. ok .and. .not. c_associated(grid%GetInternalHandle()), 'empty calculator')
        call surface%SetNonlinearSubdivisionLevel(2_ip)
        call surface%Update(ok)
        call check(.not. ok .and. surface%GetNonlinearSubdivisionLevel() == 0_ip, 'empty surface')
    end subroutine

    subroutine check_refused()
        type(vtkUnstructuredGrid) :: grid, output
        type(vtkPolyData) :: skin
        type(vtkWarpVector) :: warp
        type(vtkDataSetSurfaceFilter) :: surface
        logical :: ok
        call make_block(grid,8)
        call warp%New()
        call warp%SetInputData(grid)
        call warp%SetInputArrayToProcess(0_ip,0_ip,0_ip,FIELD_ASSOCIATION_POINTS,'Displacements')
        call warp%Update(ok)
        call check(.not. ok, 'unknown displacement')
        call warp%SetInputArrayToProcess(0_ip,0_ip,0_ip,FIELD_ASSOCIATION_POINTS,'Displacement')
        call warp%SetScaleFactor(ieee_value(1._rp,ieee_quiet_nan))
        call warp%Update(ok)
        call warp%GetOutput(output)
        call check(.not. ok .and. output%GetNumberOfPoints() == 0_id, 'NaN scale factor')
        call check(grid%InsertNextCell(VTK_QUADRATIC_HEXAHEDRON,[0_id,1_id,2_id,3_id,4_id,5_id,6_id,7_id]) > 0_id, 'short cell')
        call surface%New()
        call surface%SetInputData(grid)
        call surface%Update(ok)
        call surface%GetOutput(skin)
        call check(.not. ok .and. skin%GetNumberOfCells() == 0_id, 'cell with too few points')
    end subroutine
end program
