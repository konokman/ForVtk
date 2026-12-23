module vtkStreamSurface_m
    use iso_c_binding, only: c_ptr, c_associated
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
    ! - SetMaximumNumberOfSteps also sets the number of strips between two
    !   neighbouring streamlines. Use a value of at least 1. When it is smaller
    !   than the number of tracer steps, rounding in the VTK resampling can end
    !   the surface one tracer step before the streamlines.
    ! - SetIntegrationDirectionToBoth also joins the last forward line to the
    !   first backward line. Use two filters to get separate surfaces.
    type, extends(vtkStreamTracer) :: vtkStreamSurface
    contains
        procedure :: New => surface_new
        ! Does nothing until seeds are connected, and then keeps the previous
        ! output. The check belongs to this binding: calling Update through the
        ! parent component (surface%vtkStreamTracer%Update) bypasses it.
        procedure :: Update => surface_update
    end type

    interface
        function new_c() bind(c, name="vtkStreamSurface_New") result(p)
            import :: c_ptr
            type(c_ptr) :: p
        end function
        subroutine update_c(p) bind(c, name="vtkStreamSurface_Update")
            import :: c_ptr
            type(c_ptr), value :: p
        end subroutine
    end interface
contains
    subroutine surface_new(this)
        class(vtkStreamSurface), intent(inout) :: this
        call this%AdoptInternalHandle(new_c())
    end subroutine

    subroutine surface_update(this)
        class(vtkStreamSurface), intent(inout) :: this
        if (c_associated(this%GetInternalHandle())) call update_c(this%GetInternalHandle())
    end subroutine
end module
