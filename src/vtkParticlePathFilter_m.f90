module vtkParticlePathFilter_m
    use iso_c_binding, only: c_ptr
    use vtkParticleTracerBase_m, only: vtkParticleTracerBase
    implicit none
    private
    public :: vtkParticlePathFilter

    ! Pathlines: the way of each seed particle through the time steps.
    ! Input, time and output are inherited from vtkParticleTracerBase.
    type, extends(vtkParticleTracerBase) :: vtkParticlePathFilter
    contains
        procedure :: New => path_new
    end type

    interface
        function new_c() bind(c, name="vtkParticlePathFilter_New") result(p)
            import :: c_ptr
            type(c_ptr) :: p
        end function
    end interface
contains
    subroutine path_new(this)
        class(vtkParticlePathFilter), intent(inout) :: this
        call this%AdoptInternalHandle(new_c())
    end subroutine
end module
