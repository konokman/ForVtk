! von Mises stress from the components of a stress tensor, for points and cells.
program test_calculator_scalar
    use vtk_precision_m, only: rp, ip, id
    use vtkArrayCalculator_m, only: vtkArrayCalculator
    use vtkCellData_m, only: vtkCellData
    use vtkCellType_m, only: VTK_VERTEX
    use vtkDoubleArray_m, only: vtkDoubleArray
    use vtkPointData_m, only: vtkPointData
    use vtkPoints_m, only: vtkPoints
    use vtkPolyData_m, only: vtkPolyData
    implicit none
    ! xx, yy, zz, xy, yz, xz: tension, pure shear, pressure, general
    real(rp), parameter :: stress(6,4) = reshape([100._rp,0._rp,0._rp,0._rp,0._rp,0._rp, &
        0._rp,0._rp,0._rp,10._rp,0._rp,0._rp, -7._rp,-7._rp,-7._rp,0._rp,0._rp,0._rp, &
        3._rp,-5._rp,11._rp,2._rp,-4._rp,6._rp],[6,4])
    character(2), parameter :: names(6) = ['xx','yy','zz','xy','yz','xz']
    character(*), parameter :: mises = &
        'sqrt(0.5*((xx-yy)^2+(yy-zz)^2+(zz-xx)^2)+3*(xy^2+yz^2+xz^2))'
    type(vtkPoints) :: points
    type(vtkPolyData) :: mesh, output
    type(vtkDoubleArray) :: tensor, found
    type(vtkPointData) :: point_data
    type(vtkCellData) :: cell_data
    type(vtkArrayCalculator) :: calculator, empty
    real(rp) :: value(1), expected
    integer(id) :: i
    integer :: k, kind
    logical :: ok

    call empty%AddScalarVariable('xx','Stress',0_ip)
    call points%New()
    call mesh%New()
    call tensor%New()
    call tensor%SetName('Stress')
    call tensor%SetNumberOfComponents(6_ip)
    do i = 0_id, 3_id
        if (points%InsertNextPoint([real(i,rp),0._rp,0._rp]) /= i) error stop 'point'
        if (tensor%InsertNextTuple(stress(:,i+1_id)) /= i) error stop 'tensor'
    end do
    call mesh%SetPoints(points)
    do i = 0_id, 3_id
        if (mesh%InsertNextCell(VTK_VERTEX,[i]) /= i) error stop 'cell'
    end do
    call mesh%GetPointData(point_data)
    if (point_data%AddArray(tensor) < 0) error stop 'array'
    call mesh%GetCellData(cell_data)
    if (cell_data%AddArray(tensor) < 0) error stop 'array'

    do kind = 1, 2
        call calculator%New()
        call calculator%SetInputData(mesh)
        if (kind == 1) call calculator%SetAttributeTypeToPointData()
        if (kind == 2) call calculator%SetAttributeTypeToCellData()
        call calculator%AddScalarVariable(names(1),'Stress')      ! component 0
        do k = 2, 6
            call calculator%AddScalarVariable(names(k),'Stress',int(k-1,ip))
        end do
        call calculator%AddScalarVariable('bad','Stress',-1_ip)   ! ignored
        call calculator%SetFunction(mises)
        call calculator%SetResultArrayName('Mises')
        call calculator%Update()
        call calculator%GetOutput(output)
        if (kind == 1) then
            call output%GetPointData(point_data)
            call point_data%GetArray('Mises',found)
        else
            call output%GetCellData(cell_data)
            call cell_data%GetArray('Mises',found)
        end if
        if (found%GetNumberOfTuples() /= 4_id .or. found%GetNumberOfComponents() /= 1_ip) error stop 'result'
        do i = 0_id, 3_id
            associate (s => stress(:,i+1_id))
                expected = sqrt(0.5_rp*((s(1)-s(2))**2+(s(2)-s(3))**2+(s(3)-s(1))**2)+3._rp*sum(s(4:6)**2))
            end associate
            call found%GetTuple(i,value,ok)
            if (.not. ok .or. abs(value(1)-expected) > 1.e-12_rp*max(1._rp,expected)) error stop 'von Mises stress'
        end do
        call found%GetTuple(0_id,value,ok)
        if (abs(value(1)-100._rp) > 1.e-10_rp) error stop 'tension'
        call found%GetTuple(1_id,value,ok)
        if (abs(value(1)-10._rp*sqrt(3._rp)) > 1.e-10_rp) error stop 'shear'
        call calculator%Delete()
    end do
    print *, 'CALCULATOR_SCALAR_PASS'
end program
