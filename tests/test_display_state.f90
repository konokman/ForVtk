! Settings and ownership of the display classes. Nothing is drawn here.
program test_display_state
    use iso_c_binding, only: c_associated, c_ptr
    use vtk_precision_m, only: ip, rp
    use vtkActor_m, only: vtkActor
    use vtkAxisActor2D_m, only: vtkAxisActor2D
    use vtkLookupTable_m, only: vtkLookupTable
    use vtkAxesActor_m, only: vtkAxesActor
    use vtkDataSetMapper_m, only: vtkDataSetMapper
    use vtkPolyDataMapper_m, only: vtkPolyDataMapper
    use vtkMapper_m, only: VTK_SCALAR_MODE_DEFAULT, VTK_SCALAR_MODE_USE_POINT_FIELD_DATA, VTK_SCALAR_MODE_USE_CELL_FIELD_DATA
    use vtkRenderer_m, only: vtkRenderer
    use vtkScalarBarActor_m, only: vtkScalarBarActor
    use vtkTextProperty_m, only: vtkTextProperty
    implicit none

    call check_mapper()
    call check_actor()
    call check_renderer()
    call check_actor2d()
    call check_bar()
    call check_table()
    print *, 'DISPLAY_STATE_PASS'
contains
    subroutine check_mapper()
        type(vtkPolyDataMapper) :: mapper, other, unset
        type(vtkDataSetMapper) :: dataset
        character(:), allocatable :: name

        call unset%ScalarVisibilityOff()
        call unset%SetScalarModeToUseCellFieldData()
        call unset%InterpolateScalarsBeforeMappingOn()
        if (unset%GetScalarVisibility() .or. unset%GetInterpolateScalarsBeforeMapping()) error stop 'unset mapper'
        if (unset%GetScalarMode() /= 0_ip) error stop 'unset mode'
        call unset%GetArrayName(name)
        if (len(name) /= 0) error stop 'unset name'

        call mapper%New()
        call other%New()
        if (.not. mapper%GetScalarVisibility()) error stop 'default visibility'
        if (mapper%GetScalarMode() /= VTK_SCALAR_MODE_DEFAULT) error stop 'default mode'
        if (mapper%GetInterpolateScalarsBeforeMapping()) error stop 'default interpolation'
        call mapper%GetArrayName(name)
        if (len(name) /= 0) error stop 'default name'

        call mapper%ScalarVisibilityOff()
        if (mapper%GetScalarVisibility()) error stop 'visibility off'
        if (.not. other%GetScalarVisibility()) error stop 'other mapper changed'
        call mapper%ScalarVisibilityOn()
        if (.not. mapper%GetScalarVisibility()) error stop 'visibility on'

        call mapper%SetScalarModeToUsePointFieldData()
        call mapper%SelectColorArray('Temperature')
        if (mapper%GetScalarMode() /= VTK_SCALAR_MODE_USE_POINT_FIELD_DATA) error stop 'point mode'
        call mapper%GetArrayName(name)
        if (name /= 'Temperature' .or. len(name) /= 11) error stop 'point name'
        call mapper%SetScalarModeToUseCellFieldData()
        call mapper%SelectColorArray('Band')
        if (mapper%GetScalarMode() /= VTK_SCALAR_MODE_USE_CELL_FIELD_DATA) error stop 'cell mode'
        call mapper%GetArrayName(name)
        if (name /= 'Band' .or. len(name) /= 4) error stop 'cell name'

        call mapper%InterpolateScalarsBeforeMappingOn()
        if (.not. mapper%GetInterpolateScalarsBeforeMapping()) error stop 'interpolation on'
        call mapper%InterpolateScalarsBeforeMappingOff()
        if (mapper%GetInterpolateScalarsBeforeMapping()) error stop 'interpolation off'
        call dataset%New()
        if (dataset%GetInterpolateScalarsBeforeMapping()) error stop 'dataset default'
        call dataset%InterpolateScalarsBeforeMappingOn()
        if (.not. dataset%GetInterpolateScalarsBeforeMapping()) error stop 'dataset on'
        call dataset%InterpolateScalarsBeforeMappingOff()
        if (dataset%GetInterpolateScalarsBeforeMapping()) error stop 'dataset off'
        call dataset%Delete()
        call other%Delete()
        call mapper%Delete()
    end subroutine

    subroutine check_actor()
        type(vtkActor) :: actor, unset
        type(vtkPolyDataMapper) :: poly, found
        type(vtkDataSetMapper) :: dataset, found_dataset
        type(c_ptr) :: address

        call unset%SetVisibility(.true.)
        if (unset%GetVisibility()) error stop 'unset actor'
        call unset%GetMapper(found)
        if (c_associated(found%GetInternalHandle())) error stop 'unset actor mapper'

        call actor%New()
        if (.not. actor%GetVisibility()) error stop 'default actor'
        call actor%SetVisibility(.false.)
        if (actor%GetVisibility()) error stop 'actor hidden'
        call actor%VisibilityOn()
        if (.not. actor%GetVisibility()) error stop 'actor on'
        call actor%VisibilityOff()
        if (actor%GetVisibility()) error stop 'actor off'
        call actor%SetVisibility(.true.)
        if (.not. actor%GetVisibility()) error stop 'actor shown'

        call actor%GetMapper(found)
        if (c_associated(found%GetInternalHandle())) error stop 'no mapper'
        call poly%New()
        address = poly%GetInternalHandle()
        call poly%ScalarVisibilityOff()
        call actor%SetMapper(poly)
        call poly%Delete()
        call actor%GetMapper(found)
        if (.not. c_associated(found%GetInternalHandle(),address)) error stop 'mapper identity'
        if (found%GetScalarVisibility()) error stop 'mapper state'
        ! The other class gives an empty object and also clears an old one.
        call found_dataset%New()
        call actor%GetMapper(found_dataset)
        if (c_associated(found_dataset%GetInternalHandle())) error stop 'mapper class'

        call dataset%New()
        address = dataset%GetInternalHandle()
        call actor%SetMapper(dataset)
        call dataset%Delete()
        call actor%GetMapper(found_dataset)
        if (.not. c_associated(found_dataset%GetInternalHandle(),address)) error stop 'dataset identity'
        ! The earlier mapper is kept by its wrapper, the later one outlives the actor.
        if (found%GetScalarVisibility()) error stop 'replaced mapper'
        call actor%GetMapper(found)
        if (c_associated(found%GetInternalHandle())) error stop 'poly after dataset'
        call actor%Delete()
        if (.not. found_dataset%GetScalarVisibility()) error stop 'mapper lifetime'
        call found_dataset%Delete()
    end subroutine

    subroutine check_renderer()
        type(vtkRenderer) :: renderer, unset
        type(vtkActor) :: first, second, empty
        type(vtkAxesActor) :: axes

        call first%New()
        call second%New()
        call unset%RemoveActor(first)
        call renderer%New()
        call renderer%AddActor(first)
        call renderer%AddActor(second)
        if (renderer%ForVtkGetActorCount() /= 2) error stop 'two actors'
        call renderer%RemoveActor(empty)
        call renderer%RemoveActor(first)
        if (renderer%ForVtkGetActorCount() /= 1) error stop 'one actor'
        call renderer%RemoveActor(first)
        if (renderer%ForVtkGetActorCount() /= 1) error stop 'removed twice'
        if (.not. first%GetVisibility()) error stop 'removed actor'
        call renderer%AddActor(first)
        if (renderer%ForVtkGetActorCount() /= 2) error stop 'added again'
        call renderer%RemoveActor(second)
        call renderer%RemoveActor(first)
        if (renderer%ForVtkGetActorCount() /= 0) error stop 'no actors'
        call axes%New()
        call renderer%AddActor(axes)
        call renderer%RemoveActor(axes)
        call axes%Delete()
        call second%Delete()
        call first%Delete()
        call renderer%Delete()
    end subroutine

    ! Empty wrappers and repeated calls are safe.
    subroutine check_actor2d()
        type(vtkRenderer) :: renderer, unset
        type(vtkScalarBarActor) :: bar, empty
        type(vtkAxisActor2D) :: axis, no_axis

        call bar%New()
        call axis%New()
        call unset%RemoveActor2D(bar)
        call unset%RemoveActor2D(axis)
        call renderer%New()
        call renderer%RemoveActor2D(empty)
        call renderer%RemoveActor2D(no_axis)
        call renderer%RemoveActor2D(bar)
        call renderer%AddActor2D(bar)
        call renderer%AddActor2D(axis)
        call renderer%RemoveActor2D(bar)
        call renderer%RemoveActor2D(bar)
        call renderer%RemoveActor2D(axis)
        call bar%SetWidth(0.5_rp)
        if (abs(bar%GetWidth()-0.5_rp) > 1.e-6_rp) error stop 'removed bar'
        call renderer%AddActor2D(bar)
        call renderer%Delete()
        if (abs(bar%GetWidth()-0.5_rp) > 1.e-6_rp) error stop 'bar after its renderer'
        call axis%Delete()
        call bar%Delete()
    end subroutine

    subroutine check_table()
        type(vtkScalarBarActor) :: bar, unset
        type(vtkLookupTable) :: table, found, empty
        real(rp) :: range(2)

        call bar%New()
        call bar%GetLookupTable(found)
        if (c_associated(found%GetInternalHandle())) error stop 'default table'
        call table%New()
        call table%SetRange(2._rp,5._rp)
        call bar%SetLookupTable(table)
        call bar%GetLookupTable(found)
        if (.not. c_associated(found%GetInternalHandle(),table%GetInternalHandle())) error stop 'table of the bar'
        ! The result is the table of the bar, not a copy.
        call found%SetRange(-1._rp,8._rp)
        call table%GetRange(range)
        if (any(abs(range-[-1._rp,8._rp]) > 1.e-6_rp)) error stop 'copied table'

        ! An empty table clears the setting. A bar without a table clears an old result.
        call bar%SetLookupTable(empty)
        call bar%GetLookupTable(found)
        if (c_associated(found%GetInternalHandle())) error stop 'cleared table'
        call bar%SetLookupTable(table)
        call bar%GetLookupTable(found)
        call unset%GetLookupTable(found)
        if (c_associated(found%GetInternalHandle())) error stop 'unset bar table'

        call bar%GetLookupTable(found)
        call table%Delete()
        call bar%Delete()
        call found%GetRange(range)
        if (any(abs(range-[-1._rp,8._rp]) > 1.e-6_rp)) error stop 'table lifetime'
        call found%Delete()
    end subroutine

    subroutine check_bar()
        type(vtkScalarBarActor) :: bar, unset
        type(vtkTextProperty) :: title, labels
        character(:), allocatable :: text, initial
        character(8), parameter :: refused(8) = [character(8) :: '%s', '%d', '%n', '{', '{:d}', '%*d', '%g %g', '{} {}']
        character(8), parameter :: accepted(5) = [character(8) :: '%.2f', '%-#6.3g', '{:.2f}', '%.1f K', '%.0f%%']
        real(rp) :: xy(2), rgb(3)
        integer :: i

        call unset%SetWidth(1._rp)
        call unset%SetLabelFormat('%.2f')
        if (unset%GetWidth() /= 0._rp .or. unset%GetOrientation() /= 0_ip .or. unset%GetVisibility()) error stop 'unset bar'
        call unset%GetPosition(xy)
        if (any(xy /= 0._rp)) error stop 'unset position'
        call unset%GetTitle(text)
        if (len(text) /= 0) error stop 'unset title'
        call unset%GetTitleTextProperty(title)
        if (c_associated(title%GetInternalHandle())) error stop 'unset text'

        call bar%New()
        if (.not. bar%GetVisibility()) error stop 'default bar'
        call bar%SetVisibility(.false.)
        if (bar%GetVisibility()) error stop 'hidden bar'
        call bar%SetVisibility(.true.)
        if (.not. bar%GetVisibility()) error stop 'shown bar'
        if (bar%GetOrientation() /= 1_ip) error stop 'default orientation'
        call bar%SetOrientationToHorizontal()
        if (bar%GetOrientation() /= 0_ip) error stop 'horizontal'
        call bar%SetOrientationToVertical()
        if (bar%GetOrientation() /= 1_ip) error stop 'vertical'
        call bar%SetPosition([0.125_rp,0.25_rp])
        call bar%SetWidth(0.5_rp)
        call bar%SetHeight(0.375_rp)
        call bar%GetPosition(xy)
        if (any(abs(xy-[0.125_rp,0.25_rp]) > 1.e-6_rp)) error stop 'position'
        if (abs(bar%GetWidth()-0.5_rp) > 1.e-6_rp) error stop 'width'
        if (abs(bar%GetHeight()-0.375_rp) > 1.e-6_rp) error stop 'height'
        call bar%SetTextPad(7_ip)
        if (bar%GetTextPad() /= 7_ip) error stop 'text pad'
        if (bar%GetUnconstrainedFontSize()) error stop 'default font size'
        call bar%UnconstrainedFontSizeOn()
        if (.not. bar%GetUnconstrainedFontSize()) error stop 'free font size'
        call bar%UnconstrainedFontSizeOff()
        if (bar%GetUnconstrainedFontSize()) error stop 'fitted font size'

        call bar%GetTitle(text)
        if (len(text) /= 0) error stop 'default title'
        call bar%SetTitle('Temperature [K]')
        call bar%GetTitle(text)
        if (text /= 'Temperature [K]' .or. len(text) /= 15) error stop 'title'
        call bar%SetTitle('')
        call bar%GetTitle(text)
        if (len(text) /= 0) error stop 'empty title'

        call bar%GetLabelFormat(initial)
        if (len(initial) == 0) error stop 'default format'
        do i = 1, size(refused)
            call bar%SetLabelFormat(trim(refused(i)))
            call bar%GetLabelFormat(text)
            if (text /= initial) error stop 'unusable format accepted'
        end do
        do i = 1, size(accepted)
            call bar%SetLabelFormat(trim(accepted(i)))
            call bar%GetLabelFormat(text)
            if (text /= trim(accepted(i))) error stop 'format refused'
        end do

        ! The text properties are the objects of the bar and outlive it.
        call bar%GetTitleTextProperty(title)
        call bar%GetLabelTextProperty(labels)
        if (c_associated(title%GetInternalHandle(),labels%GetInternalHandle())) error stop 'same text property'
        call title%SetFontSize(21_ip)
        call title%SetColor([1._rp,0.5_rp,0.25_rp])
        call labels%SetFontSize(13_ip)
        call title%Delete()
        call labels%Delete()
        call bar%GetTitleTextProperty(title)
        call bar%GetLabelTextProperty(labels)
        if (title%GetFontSize() /= 21_ip .or. labels%GetFontSize() /= 13_ip) error stop 'font sizes'
        call bar%Delete()
        call title%GetColor(rgb)
        if (any(abs(rgb-[1._rp,0.5_rp,0.25_rp]) > 1.e-6_rp)) error stop 'title color'
        call title%Delete()
        call labels%Delete()
    end subroutine
end program
