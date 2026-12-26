! Drawn effect of the mapper, actor, renderer and legend settings. Pixels are
! read back from an off-screen window.
program test_display
    use iso_c_binding, only: c_ptr, c_int, c_double
    use vtk_precision_m, only: ip, rp, id
    use vtkActor_m, only: vtkActor
    use vtkCellData_m, only: vtkCellData
    use vtkCellType_m, only: VTK_TRIANGLE
    use vtkCamera_m, only: vtkCamera
    use vtkCellPicker_m, only: vtkCellPicker
    use vtkCoordinate_m, only: vtkCoordinate
    use vtkDataSetMapper_m, only: vtkDataSetMapper
    use vtkDoubleArray_m, only: vtkDoubleArray
    use vtkLookupTable_m, only: vtkLookupTable
    use vtkPointData_m, only: vtkPointData
    use vtkPoints_m, only: vtkPoints
    use vtkPolyData_m, only: vtkPolyData
    use vtkPolyDataMapper_m, only: vtkPolyDataMapper
    use vtkProperty_m, only: vtkProperty
    use vtkRenderer_m, only: vtkRenderer
    use vtkRenderWindow_m, only: vtkRenderWindow
    use vtkScalarBarActor_m, only: vtkScalarBarActor
    use vtkTextActor_m, only: vtkTextActor
    use vtkTextProperty_m, only: vtkTextProperty
    implicit none

    interface
        ! Test helper: mean color and the number of pixels that are not black.
        function region_c(window, box, rgb) bind(c, name="fv_region_probe") result(drawn)
            import :: c_ptr, c_int, c_double
            type(c_ptr), value :: window
            integer(c_int), intent(in) :: box(4)
            real(c_double), intent(out) :: rgb(3)
            integer(c_int) :: drawn
        end function
    end interface
    integer, parameter :: lower(4) = [240,140,260,160], upper(4) = [140,240,160,260], middle(4) = [198,198,202,202]
    integer, parameter :: bottom(4) = [0,0,399,79], top(4) = [0,320,399,399]
    real(rp), parameter :: red(3) = [1._rp,0._rp,0._rp], green(3) = [0._rp,1._rp,0._rp], blue(3) = [0._rp,0._rp,1._rp]
    real(rp), parameter :: black(3) = 0._rp
    type(vtkPolyData) :: mesh
    type(vtkPolyDataMapper) :: mapper, found
    type(vtkDataSetMapper) :: dataset
    type(vtkActor) :: actor
    type(vtkProperty) :: style
    type(vtkLookupTable) :: table
    type(vtkRenderer) :: renderer
    type(vtkRenderWindow) :: window
    type(vtkCellPicker) :: picker

    call setup_scene()
    ! Constant color, then colors of the cell array. The lower triangle is first.
    call mapper%ScalarVisibilityOff()
    call expect(lower, green, 'constant color')
    call mapper%ScalarVisibilityOn()
    call mapper%SetScalarModeToUseCellFieldData()
    call mapper%SelectColorArray('Band')
    call expect(lower, red, 'first cell')
    call expect(upper, blue, 'second cell')

    call mapper%SetScalarModeToUsePointFieldData()
    call mapper%SelectColorArray('Heat')
    call check_interpolation(.false.)
    call mapper%InterpolateScalarsBeforeMappingOn()
    call check_interpolation(.true.)
    call mapper%InterpolateScalarsBeforeMappingOff()
    call check_interpolation(.false.)

    ! A hidden or removed actor is not drawn and cannot be picked.
    call mapper%ScalarVisibilityOff()
    call expect(middle, green, 'shown')
    call check_pick(.true.)
    call actor%VisibilityOff()
    call expect(middle, black, 'hidden')
    call check_pick(.false.)
    call actor%SetVisibility(.true.)
    call expect(middle, green, 'shown again')
    call renderer%RemoveActor(actor)
    call expect(middle, black, 'removed')
    call check_pick(.false.)
    call renderer%AddActor(actor)
    call expect(middle, green, 'added again')
    call check_pick(.true.)

    ! Settings through the mapper of the actor
    call actor%GetMapper(found)
    call found%ScalarVisibilityOn()
    call found%SetScalarModeToUseCellFieldData()
    call found%SelectColorArray('Band')
    call found%Delete()
    call expect(lower, red, 'mapper of the actor')

    call dataset%New()
    call dataset%SetInputData(mesh)
    call dataset%SetLookupTable(table)
    call dataset%SetScalarRange(0._rp,10._rp)
    call dataset%SetScalarModeToUsePointFieldData()
    call dataset%SelectColorArray('Heat')
    call dataset%ScalarVisibilityOn()
    call actor%SetMapper(dataset)
    call check_interpolation(.false.)
    call dataset%InterpolateScalarsBeforeMappingOn()
    call check_interpolation(.true.)
    call dataset%Delete()

    call actor%VisibilityOff()
    call check_legend()
    call check_text()
    call picker%Delete()
    call window%Delete()
    call renderer%Delete()
    call style%Delete()
    call actor%Delete()
    call mapper%Delete()
    call table%Delete()
    call mesh%Delete()
    print *, 'DISPLAY_PASS'
contains
    subroutine setup_scene()
        type(vtkPoints) :: points
        type(vtkDoubleArray) :: heat, band
        type(vtkPointData) :: point_fields
        type(vtkCellData) :: cell_fields
        type(vtkCamera) :: camera
        real(rp), parameter :: x(4) = [-1._rp,1._rp,1._rp,-1._rp], y(4) = [-1._rp,-1._rp,1._rp,1._rp]
        integer(id) :: i

        call points%New()
        call heat%New()
        call heat%SetNumberOfComponents(1_ip)
        call heat%SetName('Heat')
        do i = 1_id, 4_id
            if (points%InsertNextPoint([x(i),y(i),0._rp]) /= i-1_id) error stop 'point'
            if (heat%InsertNextTuple([5*(x(i)+1)]) /= i-1_id) error stop 'heat'
        end do
        call band%New()
        call band%SetNumberOfComponents(1_ip)
        call band%SetName('Band')
        if (band%InsertNextTuple([0._rp]) /= 0_id .or. band%InsertNextTuple([10._rp]) /= 1_id) error stop 'band'
        call mesh%New()
        call mesh%SetPoints(points)
        if (mesh%InsertNextCell(VTK_TRIANGLE,[0_id,1_id,2_id]) /= 0_id) error stop 'lower triangle'
        if (mesh%InsertNextCell(VTK_TRIANGLE,[0_id,2_id,3_id]) /= 1_id) error stop 'upper triangle'
        call mesh%GetPointData(point_fields)
        if (point_fields%AddArray(heat) < 0) error stop 'point field'
        call mesh%GetCellData(cell_fields)
        if (cell_fields%AddArray(band) < 0) error stop 'cell field'
        call point_fields%Delete()
        call cell_fields%Delete()
        call heat%Delete()
        call band%Delete()
        call points%Delete()

        ! Red for 0, green for 5 and blue for 10
        call table%New()
        call table%SetRange(0._rp,10._rp)
        call table%SetHueRange(0._rp,2._rp/3._rp)
        call table%Build()
        call mapper%New()
        call mapper%SetInputData(mesh)
        call mapper%SetLookupTable(table)
        call mapper%SetScalarRange(0._rp,10._rp)
        call actor%New()
        call actor%SetMapper(mapper)
        call actor%GetProperty(style)
        call style%SetColor(green)
        call style%LightingOff()
        call renderer%New()
        call renderer%AddActor(actor)
        call window%New()
        call window%SetOffScreenRendering(.true.)
        call window%SetSize(400_ip,400_ip)
        call window%AddRenderer(renderer)
        call renderer%GetActiveCamera(camera)
        call camera%SetPosition([0._rp,0._rp,10._rp])
        call camera%SetFocalPoint([0._rp,0._rp,0._rp])
        call camera%ParallelProjectionOn()
        call camera%SetParallelScale(2._rp)
        call renderer%ResetCameraClippingRange()
        call camera%Delete()
        call picker%New()
        call picker%SetTolerance(0.001_rp)
    end subroutine

    function drawn(box, rgb) result(count)
        integer, intent(in) :: box(4)
        real(rp), intent(out) :: rgb(3)
        integer :: count
        real(c_double) :: mean(3)
        call window%Render()
        count = int(region_c(window%GetInternalHandle(),int(box,c_int),mean))
        if (count < 0) error stop 'read pixels'
        rgb = real(mean,rp)
    end function

    subroutine expect(box, rgb, what)
        integer, intent(in) :: box(4)
        real(rp), intent(in) :: rgb(3)
        character(*), intent(in) :: what
        real(rp) :: mean(3)
        if (drawn(box,mean) < 0) error stop
        if (any(abs(mean-rgb) > 0.03_rp)) then
            print *, what,' mean=',mean,' expected=',rgb
            error stop 'pixel color'
        end if
    end subroutine

    ! In the middle, mapping the interpolated value gives green. Interpolating the
    ! red and blue corner colors gives purple.
    subroutine check_interpolation(before)
        logical, intent(in) :: before
        real(rp) :: mean(3)
        if (drawn(middle,mean) < 1) error stop 'nothing drawn'
        print *, 'before mapping=',before,' middle=',mean
        if (before) then
            if (mean(2) < 0.9_rp .or. mean(1) > 0.2_rp .or. mean(3) > 0.2_rp) error stop 'interpolated value'
        else
            if (mean(2) > 0.1_rp .or. abs(mean(1)-0.5_rp) > 0.1_rp .or. abs(mean(3)-0.5_rp) > 0.1_rp) &
                error stop 'interpolated color'
        end if
    end subroutine

    subroutine check_pick(expected)
        logical, intent(in) :: expected
        if ((picker%Pick(250._rp,150._rp,0._rp,renderer) == 1_ip) .neqv. expected) error stop 'pick'
        if (picker%GetCellId() /= merge(0_id,-1_id,expected)) error stop 'picked cell'
    end subroutine

    subroutine check_legend()
        type(vtkScalarBarActor) :: bar
        type(vtkTextProperty) :: text
        real(rp) :: mean(3)
        integer :: small, large, dark, small_dark

        call bar%New()
        call bar%SetLookupTable(table)
        call bar%SetOrientationToHorizontal()
        call bar%SetPosition([0.1_rp,0.02_rp])
        call bar%SetWidth(0.8_rp)
        call bar%SetHeight(0.15_rp)
        call bar%SetLabelFormat('%.1f')
        call renderer%AddActor2D(bar)
        if (drawn(bottom,mean) < 1000) error stop 'legend at the bottom'
        if (drawn(top,mean) /= 0) error stop 'legend outside its box'
        call bar%SetPosition([0.1_rp,0.82_rp])
        if (drawn(top,mean) < 1000) error stop 'legend at the top'
        if (drawn(bottom,mean) /= 0) error stop 'legend did not move'
        call bar%SetVisibility(.false.)
        if (drawn(top,mean) /= 0) error stop 'hidden legend'
        call bar%SetVisibility(.true.)
        call renderer%RemoveActor2D(bar)
        if (drawn(top,mean) /= 0) error stop 'removed legend'
        call renderer%AddActor2D(bar)
        if (drawn(top,mean) < 1000) error stop 'legend added again'

        ! Larger labels cover more pixels, black labels cover none.
        call bar%UnconstrainedFontSizeOn()
        call bar%GetLabelTextProperty(text)
        call text%SetFontSize(8_ip)
        small = drawn(top,mean)
        call text%SetFontSize(20_ip)
        large = drawn(top,mean)
        print *, 'legend pixels small/large=',small,large
        if (large <= small) error stop 'label font size'
        call text%SetColor(black)
        dark = drawn(top,mean)
        call text%SetFontSize(8_ip)
        small_dark = drawn(top,mean)
        print *, 'legend pixels black large/small=',dark,small_dark
        if (dark >= large .or. small_dark >= small) error stop 'label color'
        ! An unusable format is refused, so drawing continues with the old one.
        call bar%SetLabelFormat('%s')
        if (drawn(top,mean) < 1000) error stop 'legend after refused format'
        call text%Delete()
        call bar%Delete()
    end subroutine

    ! A normalized position follows the window size and the font size stays the same.
    subroutine check_text()
        type(vtkTextActor) :: text
        type(vtkTextProperty) :: font
        type(vtkCoordinate) :: position
        integer, parameter :: before(4) = [50,75,150,125], after(4) = [150,175,250,225]
        real(rp) :: mean(3)
        integer :: small, large

        call text%New()
        call text%SetInput('TEXT')
        call text%SetTextScaleModeToNone()
        call text%GetTextProperty(font)
        call font%SetFontSize(16_ip)
        call font%SetJustificationToCentered()
        call font%SetVerticalJustificationToCentered()
        call font%Delete()
        call text%GetPositionCoordinate(position)
        call position%SetCoordinateSystemToNormalizedViewport()
        call position%SetValue([0.25_rp,0.25_rp,0._rp])
        call position%Delete()
        call text%ForVtkAddToRenderer(renderer)
        small = drawn(before,mean)
        if (small < 50 .or. drawn(after,mean) /= 0) error stop 'text position'
        call window%SetSize(800_ip,800_ip)
        large = drawn(after,mean)
        print *, 'text pixels 400/800=',small,large
        if (large < 50 .or. drawn(before,mean) /= 0) error stop 'text did not follow the window'
        if (abs(large-small) > small/10) error stop 'text was scaled'
        call window%SetSize(400_ip,400_ip)
        if (drawn(before,mean) /= small) error stop 'text did not return'
        call text%Delete()
    end subroutine
end program
