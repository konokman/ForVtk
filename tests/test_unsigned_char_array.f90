program test_unsigned_char_array
    use vtkUnsignedCharArray_m, only: vtkUnsignedCharArray
    use vtkDataArray_m, only: vtkDataArray
    use vtkCellData_m, only: vtkCellData
    use vtkPointData_m, only: vtkPointData
    use vtkDataSetAttributes_m, only: HIDDENCELL
    use vtk_precision_m, only: ip,id,rp
    implicit none
    type(vtkUnsignedCharArray) :: a
    type(vtkDataArray) :: one,two
    type(vtkCellData) :: cd
    type(vtkPointData) :: pd
    integer(ip) :: v
    integer(id) :: i,stamp
    logical :: ok

    call a%SetValue(0_id,1_ip,ok)
    if (ok) error stop 'Null write'
    call a%New()
    call a%SetName('Flags')
    call a%SetNumberOfTuples(256_id)
    call a%SetNumberOfTuples(-1_id,ok)
    if (ok) error stop 'Negative size'
    if (a%GetNumberOfTuples()/=256) error stop 'Size'
    do i=0,255
        call a%SetValue(i,int(i,ip))
        call a%GetValue(i,v)
        if (v/=i) error stop 'Unsigned round trip'
    end do
    call a%SetValue(0_id,-1_ip,ok)
    if (ok) error stop 'Negative value'
    call a%SetValue(0_id,256_ip,ok)
    if (ok) error stop 'Overflow'
    call a%SetValue(256_id,1_ip,ok)
    if (ok) error stop 'Index overflow'
    call a%GetValue(-1_id,v,ok)
    if (ok) error stop 'Negative index'
    call a%GetValue(0_id,v)
    if (v/=0) error stop 'Rejected write changed data'
    call cd%New()
    call pd%New()
    if (cd%AddArray(a)<0) error stop 'Cell attach'
    if (pd%AddArray(a)<0) error stop 'Point attach'
    call cd%GetArray('Flags',one)
    call pd%GetArray('Flags',two)
    stamp=one%GetMTime()
    call a%SetValue(0_id,ior(1_ip,HIDDENCELL))
    call a%Modified()
    if (one%GetMTime()<=stamp) error stop 'Stale MTime'
    call a%Delete()
    call cd%Delete()
    call pd%Delete()
    if (one%GetComponent(0_id,0_ip)/=33._rp) error stop 'Lifetime'
    call one%Delete()
    if (two%GetComponent(255_id,0_ip)/=255._rp) error stop 'Shared lifetime'
    call two%Delete()
    print '(a)', 'UNSIGNED_CHAR_ARRAY_PASS values=256 retained=2'
end program
