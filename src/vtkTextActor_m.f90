module vtkTextActor_m
    use iso_c_binding, only: c_ptr,c_char,c_int,c_null_char
    use vtk_precision_m, only: ip
    use vtkObjectHandle_m, only: vtkObjectHandle
    use vtkCoordinate_m, only: vtkCoordinate
    use vtkTextProperty_m, only: vtkTextProperty
    use vtkRenderer_m, only: vtkRenderer
    implicit none
    private
    public :: vtkTextActor

    type, extends(vtkObjectHandle) :: vtkTextActor
    contains
        procedure :: New => create
        procedure :: SetInput => set_input
        procedure :: SetDisplayPosition => position
        procedure :: GetTextProperty => get_style
        ! The coordinate of the actor itself, not a copy. The default system is the
        ! viewport in pixels. SetDisplayPosition changes the system to display.
        procedure :: GetPositionCoordinate => get_position_coordinate
        ! The font size of the text property is used without scaling (VTK default).
        procedure :: SetTextScaleModeToNone => set_text_scale_mode_to_none
        procedure :: ForVtkAddToRenderer => attach
    end type

    interface
        function new_c() bind(c,name='vtkTextActor_New') result(p)
            import c_ptr
            type(c_ptr) :: p
        end function
        subroutine input_c(p,s) bind(c,name='vtkTextActor_SetInput')
            import c_ptr,c_char
            type(c_ptr), value :: p
            character(kind=c_char), intent(in) :: s(*)
        end subroutine
        subroutine position_c(p,x,y) bind(c,name='vtkTextActor_SetDisplayPosition')
            import c_ptr,c_int
            type(c_ptr), value :: p
            integer(c_int), value :: x,y
        end subroutine
        function style_c(p) bind(c,name='vtkTextActor_GetTextProperty') result(q)
            import c_ptr
            type(c_ptr), value :: p
            type(c_ptr) :: q
        end function
        function get_position_coordinate_c(p) bind(c, name="vtkTextActor_GetPositionCoordinate") result(coordinate)
            import :: c_ptr
            type(c_ptr), value :: p
            type(c_ptr) :: coordinate
        end function
        subroutine set_text_scale_mode_to_none_c(p) bind(c, name="vtkTextActor_SetTextScaleModeToNone")
            import :: c_ptr
            type(c_ptr), value :: p
        end subroutine
        subroutine attach_c(p,r) bind(c,name='fv_text_attach')
            import c_ptr
            type(c_ptr), value :: p,r
        end subroutine
    end interface
contains
    subroutine create(this)
        class(vtkTextActor), intent(inout) :: this
        call this%AdoptInternalHandle(new_c())
    end subroutine

    subroutine set_input(this,s)
        class(vtkTextActor), intent(inout) :: this
        character(*), intent(in) :: s
        call input_c(this%GetInternalHandle(),trim(s)//c_null_char)
    end subroutine

    subroutine position(this,x,y)
        class(vtkTextActor), intent(inout) :: this
        integer(ip), intent(in) :: x,y
        call position_c(this%GetInternalHandle(),int(x,c_int),int(y,c_int))
    end subroutine

    subroutine get_style(this,style)
        class(vtkTextActor), intent(in) :: this
        type(vtkTextProperty), intent(inout) :: style
        call style%Delete()
        call style%AdoptInternalHandle(style_c(this%GetInternalHandle()))
    end subroutine

    subroutine get_position_coordinate(this, coordinate)
        class(vtkTextActor), intent(in) :: this
        type(vtkCoordinate), intent(inout) :: coordinate
        call coordinate%Delete()
        call coordinate%AdoptInternalHandle(get_position_coordinate_c(this%GetInternalHandle()))
    end subroutine

    subroutine set_text_scale_mode_to_none(this)
        class(vtkTextActor), intent(inout) :: this
        call set_text_scale_mode_to_none_c(this%GetInternalHandle())
    end subroutine

    ! ForVtk helper for adding a non-pickable annotation to the SDK renderer.
    subroutine attach(this,renderer)
        class(vtkTextActor), intent(inout) :: this
        type(vtkRenderer), intent(inout) :: renderer
        call attach_c(this%GetInternalHandle(),renderer%GetInternalHandle())
    end subroutine
end module
