module vtkActor_m
    use iso_c_binding, only: c_ptr, c_int, c_associated
    use vtkObjectHandle_m, only: vtkObjectHandle
    use vtkDataSetMapper_m, only: vtkDataSetMapper
    use vtkPolyDataMapper_m, only: vtkPolyDataMapper
    use vtkProperty_m, only: vtkProperty
    implicit none
    private
    public :: vtkActor
    type, extends(vtkObjectHandle) :: vtkActor
    contains
        procedure :: New => actor_new
        procedure, private :: actor_mapper_dataset => actor_mapper
        procedure, private :: actor_mapper_poly
        generic :: SetMapper => actor_mapper_dataset, actor_mapper_poly
        procedure, private :: get_mapper_dataset
        procedure, private :: get_mapper_poly
        ! The result is empty when the actor has no mapper or one of the other class.
        generic :: GetMapper => get_mapper_dataset, get_mapper_poly
        procedure :: GetProperty => actor_property
        procedure :: ForVtkHasMapper => actor_has_mapper
        procedure :: SetVisibility => set_visibility
        procedure :: GetVisibility => get_visibility
        procedure :: VisibilityOn => visibility_on
        procedure :: VisibilityOff => visibility_off
    end type
    interface
        function new_c() bind(c, name='fv_actor_new') result(p)
            import c_ptr
            type(c_ptr) :: p
        end function
        subroutine mapper_c(a, m) bind(c, name='fv_actor_mapper')
            import c_ptr
            type(c_ptr), value :: a, m
        end subroutine
        function has_mapper_c(a) bind(c, name='fv_actor_has_mapper') result(ok)
            import c_ptr, c_int
            type(c_ptr), value :: a
            integer(c_int) :: ok
        end function
        function property_c(a) bind(c, name='fv_actor_property') result(p)
            import c_ptr
            type(c_ptr), value :: a
            type(c_ptr) :: p
        end function
        subroutine set_visibility_c(p, value) bind(c, name="vtkActor_SetVisibility")
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int), value :: value
        end subroutine
        function get_visibility_c(p) bind(c, name="vtkActor_GetVisibility") result(value)
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int) :: value
        end function
        subroutine visibility_on_c(p) bind(c, name="vtkActor_VisibilityOn")
            import :: c_ptr
            type(c_ptr), value :: p
        end subroutine
        subroutine visibility_off_c(p) bind(c, name="vtkActor_VisibilityOff")
            import :: c_ptr
            type(c_ptr), value :: p
        end subroutine
        function get_mapper_dataset_c(p) bind(c, name="vtkActor_GetDataSetMapper") result(mapper)
            import :: c_ptr
            type(c_ptr), value :: p
            type(c_ptr) :: mapper
        end function
        function get_mapper_poly_c(p) bind(c, name="vtkActor_GetPolyDataMapper") result(mapper)
            import :: c_ptr
            type(c_ptr), value :: p
            type(c_ptr) :: mapper
        end function
    end interface
contains
    subroutine actor_new(this)
        class(vtkActor), intent(inout) :: this
        call this%AdoptInternalHandle(new_c())
    end subroutine
    subroutine actor_mapper(this, mapper)
        class(vtkActor), intent(inout) :: this
        type(vtkDataSetMapper), intent(in) :: mapper
        if (c_associated(this%GetInternalHandle()) .and. c_associated(mapper%GetInternalHandle())) &
            call mapper_c(this%GetInternalHandle(), mapper%GetInternalHandle())
    end subroutine
    ! Native VTK vtkActor::SetMapper overload for vtkPolyDataMapper.
    subroutine actor_mapper_poly(this, mapper)
        class(vtkActor), intent(inout) :: this
        class(vtkPolyDataMapper), intent(in) :: mapper
        if (c_associated(this%GetInternalHandle()) .and. c_associated(mapper%GetInternalHandle())) &
            call mapper_c(this%GetInternalHandle(), mapper%GetInternalHandle())
    end subroutine
    subroutine actor_property(this, property)
        class(vtkActor), intent(in) :: this
        type(vtkProperty), intent(inout) :: property
        call property%Delete()
        if (c_associated(this%GetInternalHandle())) call property%AdoptInternalHandle(property_c(this%GetInternalHandle()))
    end subroutine
    function actor_has_mapper(this) result(ok)
        class(vtkActor), intent(in) :: this
        logical :: ok
        ok = .false.
        if (c_associated(this%GetInternalHandle())) ok = has_mapper_c(this%GetInternalHandle()) /= 0
    end function

    subroutine set_visibility(this, value)
        class(vtkActor), intent(inout) :: this
        logical, intent(in) :: value
        if (c_associated(this%GetInternalHandle())) call set_visibility_c(this%GetInternalHandle(), merge(1_c_int, 0_c_int, value))
    end subroutine

    logical function get_visibility(this) result(value)
        class(vtkActor), intent(in) :: this
        value = .false.
        if (c_associated(this%GetInternalHandle())) value = get_visibility_c(this%GetInternalHandle()) /= 0_c_int
    end function

    subroutine visibility_on(this)
        class(vtkActor), intent(inout) :: this
        if (c_associated(this%GetInternalHandle())) call visibility_on_c(this%GetInternalHandle())
    end subroutine

    subroutine visibility_off(this)
        class(vtkActor), intent(inout) :: this
        if (c_associated(this%GetInternalHandle())) call visibility_off_c(this%GetInternalHandle())
    end subroutine

    subroutine get_mapper_dataset(this, mapper)
        class(vtkActor), intent(in) :: this
        type(vtkDataSetMapper), intent(inout) :: mapper
        call mapper%Delete()
        call mapper%AdoptInternalHandle(get_mapper_dataset_c(this%GetInternalHandle()))
    end subroutine

    subroutine get_mapper_poly(this, mapper)
        class(vtkActor), intent(in) :: this
        type(vtkPolyDataMapper), intent(inout) :: mapper
        call mapper%Delete()
        call mapper%AdoptInternalHandle(get_mapper_poly_c(this%GetInternalHandle()))
    end subroutine
end module
