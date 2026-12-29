module vtkInteractorStyleTrackballCamera_m
    use iso_c_binding, only: c_ptr, c_associated, c_double
    use vtkInteractorStyle_m, only: vtkInteractorStyle
    use vtk_precision_m, only: rp
    implicit none
    private
    public :: vtkInteractorStyleTrackballCamera

    ! The view follows the mouse and stands still when the mouse does.
    !
    ! - The left button turns, with Shift moves, with Control rolls. The middle
    !   button moves, the right button and the wheel zoom.
    ! - MotionFactor is the sensitivity of turning and zooming. The default is 10.
    ! - Give the object to vtkRenderWindowInteractor%SetInteractorStyle. The
    !   interactor keeps its own reference, so Delete can follow at once.
    type, extends(vtkInteractorStyle) :: vtkInteractorStyleTrackballCamera
    contains
        procedure :: New => style_new
        procedure :: SetMotionFactor => set_motion_factor
        procedure :: GetMotionFactor => get_motion_factor
    end type

    interface
        function new_c() bind(c, name="vtkInteractorStyleTrackballCamera_New") result(p)
            import :: c_ptr
            type(c_ptr) :: p
        end function
        subroutine set_motion_factor_c(p, value) bind(c, name="vtkInteractorStyleTrackballCamera_SetMotionFactor")
            import :: c_ptr, c_double
            type(c_ptr), value :: p
            real(c_double), value :: value
        end subroutine
        function get_motion_factor_c(p) bind(c, name="vtkInteractorStyleTrackballCamera_GetMotionFactor") result(value)
            import :: c_ptr, c_double
            type(c_ptr), value :: p
            real(c_double) :: value
        end function
    end interface
contains
    subroutine style_new(this)
        class(vtkInteractorStyleTrackballCamera), intent(inout) :: this
        call this%AdoptInternalHandle(new_c())
    end subroutine

    subroutine set_motion_factor(this, value)
        class(vtkInteractorStyleTrackballCamera), intent(inout) :: this
        real(rp), intent(in) :: value
        if (c_associated(this%GetInternalHandle())) call set_motion_factor_c(this%GetInternalHandle(), real(value, c_double))
    end subroutine

    real(rp) function get_motion_factor(this) result(value)
        class(vtkInteractorStyleTrackballCamera), intent(in) :: this
        value = 0.0_rp
        if (c_associated(this%GetInternalHandle())) value = real(get_motion_factor_c(this%GetInternalHandle()), rp)
    end function
end module
