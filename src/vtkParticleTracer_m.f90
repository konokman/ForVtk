module vtkParticleTracer_m
    use iso_c_binding, only: c_ptr, c_associated, c_int
    use vtkParticleTracerBase_m, only: vtkParticleTracerBase
    use vtk_precision_m, only: ip
    implicit none
    private
    public :: vtkParticleTracer

    ! The particles at the given time, as points.
    ! Input, time and output are inherited from vtkParticleTracerBase.
    !
    ! - The output has points and point arrays but no cells, as in VTK. Add
    !   vertices to draw it. The order of the points is not fixed: use
    !   InjectedPointId and InjectionStepId to find a particle.
    ! - SetForceReinjectionEveryNSteps(n) releases new particles from the seeds in
    !   every n-th time step. With 0, the default, only the first step has them.
    type, extends(vtkParticleTracerBase) :: vtkParticleTracer
    contains
        procedure :: New => tracer_new
        procedure :: SetForceReinjectionEveryNSteps => set_reinjection
        procedure :: GetForceReinjectionEveryNSteps => get_reinjection
    end type

    interface
        function new_c() bind(c, name="vtkParticleTracer_New") result(p)
            import :: c_ptr
            type(c_ptr) :: p
        end function
        subroutine set_reinjection_c(p, steps) bind(c, name="vtkParticleTracer_SetForceReinjectionEveryNSteps")
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int), value :: steps
        end subroutine
        function get_reinjection_c(p) bind(c, name="vtkParticleTracer_GetForceReinjectionEveryNSteps") result(steps)
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int) :: steps
        end function
    end interface
contains
    subroutine tracer_new(this)
        class(vtkParticleTracer), intent(inout) :: this
        call this%AdoptInternalHandle(new_c())
    end subroutine

    subroutine set_reinjection(this, steps)
        class(vtkParticleTracer), intent(inout) :: this
        integer(ip), intent(in) :: steps
        if (c_associated(this%GetInternalHandle())) &
            call set_reinjection_c(this%GetInternalHandle(), int(steps, c_int))
    end subroutine

    integer(ip) function get_reinjection(this) result(steps)
        class(vtkParticleTracer), intent(in) :: this
        steps = 0_ip
        if (c_associated(this%GetInternalHandle())) steps = int(get_reinjection_c(this%GetInternalHandle()), ip)
    end function
end module
