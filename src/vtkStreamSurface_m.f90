module vtkStreamSurface_m
    use iso_c_binding, only: c_ptr, c_int, c_associated
    use vtkStreamTracer_m, only: vtkStreamTracer
    implicit none
    private
    public :: vtkStreamSurface

    ! Surface through the streamlines of an ordered seed curve (SetSourceData).
    ! Input, output and tracer settings are inherited from vtkStreamTracer.
    !
    ! VTK 9.6 computes the surface with an internal tracer and does not forward
    ! every inherited setting to it:
    ! - No effect: SetTerminalSpeed, SetMaximumError, SetMinimumIntegrationStep,
    !   SetMaximumIntegrationStep and SetStartPosition.
    !
    ! Simple method (default), triangle strips between complete streamlines:
    ! - SetMaximumNumberOfSteps also sets the number of strips between two
    !   neighbouring streamlines. Use a value of at least 1. When it is smaller
    !   than the number of tracer steps, rounding in the VTK resampling can end
    !   the surface one tracer step before the streamlines.
    ! - SetIntegrationDirectionToBoth also joins the last forward line to the
    !   first backward line. Use two filters to get separate surfaces.
    !
    ! Iterative method (SetUseIterativeSeeding), triangles built step by step with
    ! new seeds where neighbouring points are more than one initial step apart:
    ! - SetMaximumNumberOfSteps is the number of steps in each direction.
    ! - SetMaximumPropagation limits each step, not the length of the surface.
    ! - The surface stops at the last complete step inside the domain.
    ! - The vectors must be point data, otherwise the surface is empty.
    ! - SetIntegrationDirectionToBoth gives two surfaces that meet at the seeds.
    ! - Rows are not merged, so points repeat and edges may not match where seeds
    !   were added.
    type, extends(vtkStreamTracer) :: vtkStreamSurface
    contains
        procedure :: New => surface_new
        procedure :: SetUseIterativeSeeding => surface_setuseiterativeseeding
        procedure :: GetUseIterativeSeeding => surface_getuseiterativeseeding
        ! Does nothing until seeds are connected, and then keeps the previous
        ! output; the optional argument is false. The check belongs to this binding: calling Update through the
        ! parent component (surface%vtkStreamTracer%Update) bypasses it.
        procedure :: Update => surface_update
    end type

    interface
        function new_c() bind(c, name="vtkStreamSurface_New") result(p)
            import :: c_ptr
            type(c_ptr) :: p
        end function
        function update_c(p) bind(c, name="vtkStreamSurface_Update") result(ok)
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int) :: ok
        end function
        subroutine setuseiterativeseeding_c(p, enabled) bind(c, name="vtkStreamSurface_SetUseIterativeSeeding")
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int), value :: enabled
        end subroutine
        function getuseiterativeseeding_c(p) bind(c, name="vtkStreamSurface_GetUseIterativeSeeding") result(enabled)
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int) :: enabled
        end function
    end interface
contains
    subroutine surface_new(this)
        class(vtkStreamSurface), intent(inout) :: this
        call this%AdoptInternalHandle(new_c())
    end subroutine

    subroutine surface_update(this, ok)
        class(vtkStreamSurface), intent(inout) :: this
        logical, optional, intent(out) :: ok
        logical :: success
        success = .false.
        if (c_associated(this%GetInternalHandle())) success = update_c(this%GetInternalHandle()) /= 0_c_int
        if (present(ok)) ok = success
    end subroutine

    subroutine surface_setuseiterativeseeding(this, enabled)
        class(vtkStreamSurface), intent(inout) :: this
        logical, intent(in) :: enabled
        if (c_associated(this%GetInternalHandle())) &
            call setuseiterativeseeding_c(this%GetInternalHandle(), merge(1_c_int, 0_c_int, enabled))
    end subroutine

    function surface_getuseiterativeseeding(this) result(enabled)
        class(vtkStreamSurface), intent(in) :: this
        logical :: enabled
        enabled = .false.
        if (c_associated(this%GetInternalHandle())) &
            enabled = getuseiterativeseeding_c(this%GetInternalHandle()) /= 0_c_int
    end function
end module
