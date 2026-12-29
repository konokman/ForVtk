! The trackball camera control: ownership, changes of the style, and the events of observers.
module style_observers_m
    use vtk_precision_m, only: ip
    use vtkInteractorStyleTrackballCamera_m, only: vtkInteractorStyleTrackballCamera
    use vtkRenderWindowInteractor_m, only: vtkRenderWindowInteractor, ForVtkInteractorObserver
    implicit none
    private
    public :: event_count

    ! Counts the events. change: the next event selects a new style, which exists only in the interactor.
    type, extends(ForVtkInteractorObserver) :: event_count
        integer :: events = 0, timers = 0, keys = 0
        logical :: change = .false., finish = .false.
    contains
        procedure :: Execute => count_event
    end type
contains
    recursive subroutine count_event(this, interactor, event, timer_id)
        class(event_count), intent(inout) :: this
        class(vtkRenderWindowInteractor), intent(inout) :: interactor
        character(*), intent(in) :: event
        integer(ip), intent(in) :: timer_id
        type(vtkInteractorStyleTrackballCamera) :: style

        this%events = this%events + 1
        if (timer_id > 0_ip) this%timers = this%timers + 1
        if (event == 'KeyPressEvent') this%keys = this%keys + 1
        if (this%change) then
            this%change = .false.
            call style%New()
            call interactor%SetInteractorStyle(style)
            call style%Delete()
        end if
        if (this%finish .and. this%timers > 2) call interactor%TerminateApp()
    end subroutine
end module

program test_interactor_style
    use iso_c_binding, only: c_int, c_ptr
    use vtk_precision_m, only: rp, ip, id
    use ForVtkDisplayHotkeys_m, only: ForVtkEnableDisplayModeHotkeys
    use vtkActor_m, only: vtkActor
    use vtkCamera_m, only: vtkCamera
    use vtkInteractorStyleTrackballCamera_m, only: vtkInteractorStyleTrackballCamera
    use vtkRenderer_m, only: vtkRenderer
    use vtkRenderWindow_m, only: vtkRenderWindow
    use vtkRenderWindowInteractor_m, only: vtkRenderWindowInteractor
    use style_observers_m, only: event_count
    implicit none
    interface
        integer(c_int) function references(p) bind(C, name='fv_reference_count')
            import c_int, c_ptr
            type(c_ptr), value :: p
        end function
        subroutine send_mouse(window, button, x, y, keys) bind(C, name='fv_test_send_mouse')
            import c_int, c_ptr
            type(c_ptr), value :: window
            integer(c_int), value :: button, x, y, keys
        end subroutine
    end interface
    type(vtkInteractorStyleTrackballCamera) :: style, other, none
    type(vtkRenderWindowInteractor) :: interactor, second, empty
    type(vtkRenderWindow) :: window
    type(vtkRenderer) :: renderer
    type(vtkCamera) :: camera
    type(vtkActor) :: actor
    type(event_count), target :: watcher, clock, presses
    integer(ip) :: timer
    real(rp) :: slow, fast
    character(8) :: mode

    ! Calls without an object
    call none%SetMotionFactor(3._rp)
    if (abs(none%GetMotionFactor()) > 0._rp) error stop 'factor without New'
    call empty%SetInteractorStyle(none)
    call style%New()
    call empty%SetInteractorStyle(style)
    if (references(style%GetInternalHandle()) /= 1) error stop 'interactor without New'

    if (abs(style%GetMotionFactor()-10._rp) > 0._rp) error stop 'default factor'
    call style%SetMotionFactor(2.5_rp)
    if (abs(style%GetMotionFactor()-2.5_rp) > 0._rp) error stop 'factor'

    ! The interactor holds one reference. It gives it back for another style.
    call interactor%New()
    call interactor%SetInteractorStyle(style)
    call interactor%SetInteractorStyle(style)
    if (references(style%GetInternalHandle()) /= 2) error stop 'reference of the interactor'
    call interactor%SetInteractorStyle(none)
    if (references(style%GetInternalHandle()) /= 2) error stop 'a style without New is ignored'
    call other%New()
    call interactor%SetInteractorStyle(other)
    if (references(style%GetInternalHandle()) /= 1) error stop 'reference of the old style'
    if (references(other%GetInternalHandle()) /= 2) error stop 'reference of the new style'

    ! A second interactor takes the style. The first one can go on with another one.
    call second%New()
    call second%SetInteractorStyle(other)
    if (references(other%GetInternalHandle()) /= 2) error stop 'style in two interactors'
    call interactor%SetInteractorStyle(style)
    if (references(other%GetInternalHandle()) /= 2) error stop 'style of the second interactor'

    ! Both orders of deletion
    call interactor%Delete()
    if (references(style%GetInternalHandle()) /= 1) error stop 'interactor deleted first'
    call other%Delete()
    call second%KeyPressEvent()
    call second%Delete()
    call style%Delete()

    call get_command_argument(1,mode)
    if (mode /= 'window') then
        print *, 'INTERACTOR_STYLE_PASS'
        stop
    end if

    call renderer%New()
    call window%New()
    call window%SetSize(400,300)
    call window%AddRenderer(renderer)
    call interactor%New()
    call interactor%SetRenderWindow(window)
    call interactor%Initialize()
    call renderer%GetActiveCamera(camera)
    if (interactor%ForVtkAddObserver('LeftButtonPressEvent',watcher,passive=.true.) == 0_id) error stop 'watcher'
    if (interactor%ForVtkAddObserver('MouseMoveEvent',watcher,passive=.true.) == 0_id) error stop 'watcher'
    if (interactor%ForVtkAddObserver('LeftButtonReleaseEvent',watcher,passive=.true.) == 0_id) error stop 'watcher'
    if (interactor%ForVtkAddObserver('KeyPressEvent',watcher) == 0_id) error stop 'watcher'

    ! No actor is needed. Observers from before the change still get all events.
    call style%New()
    call interactor%SetInteractorStyle(style)
    call window%Render()
    fast = drag()
    if (fast < 1.e-3_rp) error stop 'drag'
    if (watcher%events /= 4) error stop 'events in a drag'
    call style%SetMotionFactor(5._rp)
    slow = drag()
    if (slow < 1.e-3_rp .or. slow > 0.7_rp*fast) error stop 'factor in a drag'
    call style%SetMotionFactor(10._rp)
    call reset()
    call mouse(1,200)
    call mouse(-1,200)
    if (moved() > 0._rp) error stop 'a click moves the camera'

    ! A new style in the middle of a drag: the drag ends. The old style can come
    ! back and does not go on with it.
    call other%New()
    call reset()
    call mouse(1,200)
    call interactor%SetInteractorStyle(other)
    call mouse(0,240)
    call mouse(-1,240)
    if (moved() > 0._rp) error stop 'drag of the old style'
    if (abs(drag()-fast) > 1.e-12_rp) error stop 'drag of the new style'
    call interactor%SetInteractorStyle(style)
    call reset()
    call mouse(0,250)
    if (moved() > 0._rp) error stop 'the old style goes on'
    if (abs(drag()-fast) > 1.e-12_rp) error stop 'drag of the old style after its return'

    ! A change in a press before the camera gets it, and in a timer event of Start.
    if (interactor%ForVtkAddObserver('LeftButtonPressEvent',presses,priority=1._rp) == 0_id) error stop 'press observer'
    presses%change = .true.
    call reset()
    call mouse(1,200)
    call mouse(-1,200)
    if (presses%events /= 1 .or. references(style%GetInternalHandle()) /= 1) error stop 'change in a press'
    if (abs(drag()-fast) > 1.e-12_rp) error stop 'drag after a change in a press'
    call interactor%SetInteractorStyle(style)
    if (interactor%ForVtkAddObserver('TimerEvent',clock) == 0_id) error stop 'clock'
    timer = interactor%CreateRepeatingTimer(10_ip)
    if (timer == 0_ip) error stop 'timer'
    call interactor%SetInteractorStyle(other)
    clock%change = .true.
    clock%finish = .true.
    call interactor%Start()
    if (clock%timers < 3 .or. references(other%GetInternalHandle()) /= 1) error stop 'change in a timer event'
    call interactor%SetInteractorStyle(style)
    clock%timers = 0
    call interactor%Start()
    if (clock%timers < 3) error stop 'timer after a change'
    call interactor%KeyPressEvent()
    call interactor%ForVtkInvokeKeyPressEvent()
    if (watcher%keys /= 2) error stop 'key events'

    ! The helper for the display keys still selects its own style, before and after.
    call actor%New()
    if (.not. ForVtkEnableDisplayModeHotkeys(interactor,actor)) error stop 'display keys'
    if (references(style%GetInternalHandle()) /= 1) error stop 'style of the display keys'
    if (abs(drag()-fast) > 1.e-12_rp) error stop 'drag with the display keys'
    call interactor%SetInteractorStyle(style)
    if (abs(drag()-fast) > 1.e-12_rp) error stop 'drag after the display keys'

    ! Deletion in the middle of a drag, with a running timer
    call mouse(1,200)
    call mouse(0,230)
    call style%Delete()
    call interactor%Delete()
    call other%Delete()
    call actor%Delete()
    call camera%Delete()
    call window%Delete()
    call renderer%Delete()
    print *, 'STYLE_WINDOW_PASS'
contains
    subroutine mouse(button, x)
        integer, intent(in) :: button, x
        call send_mouse(window%GetInternalHandle(),int(button,c_int),int(x,c_int),150_c_int,0_c_int)
    end subroutine

    subroutine reset()
        call camera%SetPosition(0._rp,0._rp,5._rp)
        call camera%SetFocalPoint(0._rp,0._rp,0._rp)
        call camera%SetViewUp(0._rp,1._rp,0._rp)
    end subroutine

    real(rp) function moved()
        real(rp) :: position(3)
        call camera%GetPosition(position)
        moved = norm2(position-[0._rp,0._rp,5._rp])
    end function

    real(rp) function drag()
        call reset()
        call mouse(1,200)
        call mouse(0,210)
        call mouse(0,220)
        call mouse(-1,220)
        drag = moved()
    end function
end program
