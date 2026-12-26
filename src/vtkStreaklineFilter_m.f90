module vtkStreaklineFilter_m
    use iso_c_binding, only: c_ptr
    use vtkParticleTracerBase_m, only: vtkParticleTracerBase
    implicit none
    private
    public :: vtkStreaklineFilter

    ! Streaklines: each seed releases a particle in every time step, and a line
    ! joins the particles of one seed at the given time.
    ! Input, time and output are inherited from vtkParticleTracerBase.
    !
    ! - A line starts at the oldest particle and ends at the seed. Particles that
    !   left the mesh are not in the line. One remaining particle is a vertex.
    ! - VTK 9.6 joins particles of the same age from different seeds instead.
    !   ForVtk uses the particles of VTK and makes the lines itself.
    type, extends(vtkParticleTracerBase) :: vtkStreaklineFilter
    contains
        procedure :: New => streakline_new
    end type

    interface
        function new_c() bind(c, name="vtkStreaklineFilter_New") result(p)
            import :: c_ptr
            type(c_ptr) :: p
        end function
    end interface
contains
    subroutine streakline_new(this)
        class(vtkStreaklineFilter), intent(inout) :: this
        call this%AdoptInternalHandle(new_c())
    end subroutine
end module
