program test_getter_ownership
    use vtk_precision_m, only: rp, id
    use vtkPoints_m, only: vtkPoints
    use vtkUnstructuredGrid_m, only: vtkUnstructuredGrid
    implicit none

    type(vtkPoints) :: original, extracted, retained
    type(vtkUnstructuredGrid) :: grid
    real(rp) :: xyz(3)
    integer(id) :: point_id
    logical :: ok

    call original%New()
    point_id = original%InsertNextPoint([2.0_rp, 4.0_rp, 6.0_rp])
    if (point_id /= 0_id) error stop 11

    call grid%New()
    call grid%SetPoints(original)
    call grid%GetPoints(extracted)
    if (extracted%GetNumberOfPoints() /= 1_id) error stop 12

    ! GetPoints retains the same native points through an additional reference.
    call original%Delete()
    call grid%Delete()
    call extracted%GetPoint(0_id, xyz, ok)
    if (.not. ok) error stop 13
    if (any(abs(xyz - [2.0_rp, 4.0_rp, 6.0_rp]) > 1.0e-12_rp)) error stop 14

    ! Explicitly retain the returned object, then destroy its first wrapper.
    call retained%RetainReferenceFrom(extracted)
    call extracted%Delete()
    if (retained%GetNumberOfPoints() /= 1_id) error stop 15
    call retained%Delete()

    print '(A)', 'GETTER_OWNERSHIP_PASS'
end program test_getter_ownership
