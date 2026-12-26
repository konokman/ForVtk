! Scene membership and references of the 2D actors, the legend table and the text position.
! No render window is created.
program test_display_objects
    use iso_c_binding, only: c_ptr, c_int, c_associated
    use vtk_precision_m, only: ip, rp
    use vtkAxisActor2D_m, only: vtkAxisActor2D
    use vtkCoordinate_m, only: vtkCoordinate
    use vtkLookupTable_m, only: vtkLookupTable
    use vtkRenderer_m, only: vtkRenderer
    use vtkScalarBarActor_m, only: vtkScalarBarActor
    use vtkTextActor_m, only: vtkTextActor
    implicit none

    interface
        function has_prop_c(renderer, prop) bind(c, name="fv_has_prop") result(found)
            import :: c_ptr, c_int
            type(c_ptr), value :: renderer, prop
            integer(c_int) :: found
        end function
        function list_actors2d_c(renderer) bind(c, name="fv_list_actors2d") result(count)
            import :: c_ptr, c_int
            type(c_ptr), value :: renderer
            integer(c_int) :: count
        end function
        function reference_count_c(object) bind(c, name="fv_reference_count") result(count)
            import :: c_ptr, c_int
            type(c_ptr), value :: object
            integer(c_int) :: count
        end function
        subroutine set_color_function_c(bar) bind(c, name="fv_set_color_function")
            import :: c_ptr
            type(c_ptr), value :: bar
        end subroutine
        function text_scale_mode_c(text, mode) bind(c, name="fv_text_scale_mode") result(current)
            import :: c_ptr, c_int
            type(c_ptr), value :: text
            integer(c_int), value :: mode
            integer(c_int) :: current
        end function
    end interface

    call check_remove()
    call check_lifetime()
    call check_table()
    call check_text()
    print *, 'DISPLAY_OBJECTS_PASS'
contains
    subroutine expect(object, references, what)
        type(c_ptr), intent(in) :: object
        integer, intent(in) :: references
        character(*), intent(in) :: what
        if (reference_count_c(object) /= references) then
            print *, what,' references=',reference_count_c(object),' expected=',references
            error stop 'reference count'
        end if
    end subroutine

    logical function in_scene(renderer, prop)
        type(vtkRenderer), intent(in) :: renderer
        type(c_ptr), intent(in) :: prop
        in_scene = has_prop_c(renderer%GetInternalHandle(),prop) /= 0_c_int
    end function

    subroutine check_remove()
        type(vtkRenderer) :: renderer, other
        type(vtkScalarBarActor) :: bar, second
        type(vtkAxisActor2D) :: axis
        type(c_ptr) :: b, s, a

        call renderer%New()
        call other%New()
        call bar%New()
        call second%New()
        call axis%New()
        b = bar%GetInternalHandle()
        s = second%GetInternalHandle()
        a = axis%GetInternalHandle()
        call expect(b,1,'new bar')

        ! Not in the scene
        call renderer%RemoveActor2D(bar)
        call expect(b,1,'not added')

        call renderer%AddActor2D(bar)
        call renderer%AddActor2D(second)
        call renderer%AddActor2D(axis)
        if (.not. (in_scene(renderer,b) .and. in_scene(renderer,s) .and. in_scene(renderer,a))) error stop 'added'
        call expect(b,2,'bar in the scene')
        ! VTK adds an actor once.
        call renderer%AddActor2D(bar)
        call expect(b,2,'bar added twice')
        ! The other renderer does not have the bar.
        call other%RemoveActor2D(bar)
        if (.not. in_scene(renderer,b)) error stop 'removed from the wrong renderer'

        ! The renderer keeps a second reference in its list of 2D actors.
        if (list_actors2d_c(renderer%GetInternalHandle()) /= 3_c_int) error stop 'list of three'
        call expect(b,3,'bar in the list')
        call renderer%RemoveActor2D(bar)
        if (in_scene(renderer,b)) error stop 'bar not removed'
        call expect(b,1,'removed bar')
        if (.not. (in_scene(renderer,s) .and. in_scene(renderer,a))) error stop 'other actor removed'
        call renderer%RemoveActor2D(bar)
        call expect(b,1,'removed twice')
        call renderer%RemoveActor2D(axis)
        if (in_scene(renderer,a)) error stop 'axis not removed'
        call expect(a,1,'removed axis')
        if (list_actors2d_c(renderer%GetInternalHandle()) /= 1_c_int) error stop 'list of one'

        call renderer%AddActor2D(bar)
        if (.not. in_scene(renderer,b)) error stop 'added again'
        call expect(b,2,'added again')
        call renderer%RemoveActor2D(bar)
        call renderer%RemoveActor2D(second)
        if (list_actors2d_c(renderer%GetInternalHandle()) /= 0_c_int) error stop 'empty list'
        call axis%Delete()
        call second%Delete()
        call bar%Delete()
        call other%Delete()
        call renderer%Delete()
    end subroutine

    subroutine check_lifetime()
        type(vtkRenderer) :: renderer
        type(vtkScalarBarActor) :: bar, kept
        type(c_ptr) :: b

        ! The scene keeps an actor after its wrapper is released.
        call renderer%New()
        call bar%New()
        b = bar%GetInternalHandle()
        call renderer%AddActor2D(bar)
        call bar%Delete()
        if (.not. in_scene(renderer,b)) error stop 'actor lost with its wrapper'
        call expect(b,1,'actor of the scene')
        ! An empty wrapper removes nothing.
        call renderer%RemoveActor2D(bar)
        if (.not. in_scene(renderer,b)) error stop 'removed by an empty wrapper'

        ! A removed actor and an actor of a deleted renderer stay usable.
        call kept%New()
        call kept%SetWidth(0.25_rp)
        call renderer%AddActor2D(kept)
        call renderer%RemoveActor2D(kept)
        if (abs(kept%GetWidth()-0.25_rp) > 1.e-6_rp) error stop 'removed actor'
        call renderer%AddActor2D(kept)
        call renderer%Delete()
        call expect(kept%GetInternalHandle(),1,'deleted renderer')
        call renderer%RemoveActor2D(kept)
        if (abs(kept%GetWidth()-0.25_rp) > 1.e-6_rp) error stop 'actor after its renderer'
        call kept%Delete()
    end subroutine

    subroutine check_table()
        type(vtkScalarBarActor) :: bar
        type(vtkLookupTable) :: table, found, again
        type(c_ptr) :: t

        call bar%New()
        call table%New()
        t = table%GetInternalHandle()
        call bar%SetLookupTable(table)
        call expect(t,2,'table of the bar')
        call bar%GetLookupTable(found)
        if (.not. c_associated(found%GetInternalHandle(),t)) error stop 'another table'
        call expect(t,3,'returned table')
        ! The same variable again does not keep an extra reference.
        call bar%GetLookupTable(found)
        call expect(t,3,'returned twice')
        call bar%GetLookupTable(again)
        call expect(t,4,'two variables')
        call again%Delete()
        call expect(t,3,'one released')

        ! A color function is not a vtkLookupTable. The old result is released.
        call set_color_function_c(bar%GetInternalHandle())
        call expect(t,2,'table replaced')
        call bar%GetLookupTable(found)
        if (c_associated(found%GetInternalHandle())) error stop 'wrong class returned'
        call expect(t,1,'old result released')

        ! The returned table outlives the bar and the first wrapper.
        call bar%SetLookupTable(table)
        call bar%GetLookupTable(found)
        call table%Delete()
        call bar%Delete()
        call expect(t,1,'last reference')
        call found%SetNumberOfTableValues(2_ip)
        call found%Delete()
    end subroutine

    subroutine check_text()
        type(vtkTextActor) :: text, unset
        type(vtkCoordinate) :: position, again, own
        real(rp) :: value(3)
        type(c_ptr) :: p

        call own%SetCoordinateSystemToNormalizedViewport()
        call own%SetValue([1._rp,2._rp,3._rp])
        call own%GetValue(value)
        if (any(value /= 0._rp) .or. own%GetCoordinateSystem() /= 0_ip) error stop 'unset coordinate'
        call own%New()
        if (own%GetCoordinateSystem() /= 6_ip) error stop 'default system'
        call own%SetValue([0.25_rp,-2._rp,3._rp])
        call own%GetValue(value)
        if (any(abs(value-[0.25_rp,-2._rp,3._rp]) > 1.e-6_rp)) error stop 'value'

        ! The previous object is released, also when the result is empty.
        call unset%SetTextScaleModeToNone()
        call unset%GetPositionCoordinate(own)
        if (c_associated(own%GetInternalHandle())) error stop 'coordinate of an unset text'

        call text%New()
        call text%GetPositionCoordinate(position)
        p = position%GetInternalHandle()
        ! VTK keeps two references: the position and the reference of the second corner.
        call expect(p,3,'position')
        if (position%GetCoordinateSystem() /= 2_ip) error stop 'default text system'
        call text%GetPositionCoordinate(again)
        if (.not. c_associated(again%GetInternalHandle(),p)) error stop 'another coordinate'
        call expect(p,4,'two variables')
        call text%GetPositionCoordinate(again)
        call expect(p,4,'returned twice')

        ! Both variables show the coordinate of the actor.
        call position%SetCoordinateSystemToNormalizedViewport()
        call position%SetValue([0.5_rp,0.75_rp,0._rp])
        call again%GetValue(value)
        if (again%GetCoordinateSystem() /= 3_ip .or. any(abs(value-[0.5_rp,0.75_rp,0._rp]) > 1.e-6_rp)) &
            error stop 'copied coordinate'
        call text%SetDisplayPosition(12_ip,34_ip)
        call position%GetValue(value)
        if (position%GetCoordinateSystem() /= 0_ip .or. any(abs(value-[12._rp,34._rp,0._rp]) > 1.e-6_rp)) &
            error stop 'display position'

        if (text_scale_mode_c(text%GetInternalHandle(),2_c_int) /= 2_c_int) error stop 'viewport scale mode'
        call text%SetTextScaleModeToNone()
        if (text_scale_mode_c(text%GetInternalHandle(),-1_c_int) /= 0_c_int) error stop 'scale mode'

        ! The coordinate outlives the actor.
        call again%Delete()
        call text%Delete()
        call expect(p,1,'last reference')
        call position%GetValue(value)
        if (abs(value(2)-34._rp) > 1.e-6_rp) error stop 'coordinate lifetime'
        call position%Delete()
    end subroutine
end program
