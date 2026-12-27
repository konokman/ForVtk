! Window size, mouse events and observers that watch or consume them.
module mouse_observers_m
    use vtk_precision_m, only: ip, id
    use vtkRenderWindow_m, only: vtkRenderWindow
    use vtkRenderWindowInteractor_m, only: vtkRenderWindowInteractor, ForVtkInteractorObserver
    implicit none
    private
    public :: mouse_log, panel

    ! Watches all events and separates a click from a drag.
    type, extends(ForVtkInteractorObserver) :: mouse_log
        type(vtkRenderWindow) :: window
        integer(ip) :: size(2) = -1_ip, position(2) = -1_ip, start(2) = 0_ip
        integer :: sizes = 0, presses = 0, moves = 0, releases = 0, clicks = 0, drags = 0, other = 0
        logical :: down = .false., moved = .false., shift = .false.
    contains
        procedure :: Execute => log_event
    end type

    ! Consumes a press in the left 100 pixels.
    type, extends(ForVtkInteractorObserver) :: panel
        integer :: presses = 0, moves = 0, releases = 0
        integer(id) :: tag = 0_id
        logical :: remove = .false.
    contains
        procedure :: Execute => panel_event
    end type
contains
    recursive subroutine log_event(this, interactor, event, timer_id)
        class(mouse_log), intent(inout) :: this
        class(vtkRenderWindowInteractor), intent(inout) :: interactor
        character(*), intent(in) :: event
        integer(ip), intent(in) :: timer_id

        if (timer_id /= 0_ip) error stop 'timer id'
        select case (event)
        case ('ConfigureEvent')
            this%sizes = this%sizes + 1
            call this%window%GetSize(this%size)
            return
        case ('LeftButtonPressEvent')
            this%presses = this%presses + 1
            call interactor%GetEventPosition(this%start)
            this%down = .true.
            this%moved = .false.
            this%shift = interactor%GetShiftKey()
        case ('MouseMoveEvent')
            this%moves = this%moves + 1
            call interactor%GetEventPosition(this%position)
            if (this%down .and. any(abs(this%position-this%start) > 3_ip)) this%moved = .true.
        case ('LeftButtonReleaseEvent')
            this%releases = this%releases + 1
            call interactor%GetEventPosition(this%position)
            if (this%moved) then
                this%drags = this%drags + 1
            else
                this%clicks = this%clicks + 1
            end if
            this%down = .false.
        case default
            this%other = this%other + 1
        end select
        if (interactor%GetControlKey() .or. interactor%GetRepeatCount() /= 0_ip) error stop 'keys'
        call this%AbortFlagOn()   ! a passive observer cannot consume an event
    end subroutine

    recursive subroutine panel_event(this, interactor, event, timer_id)
        class(panel), intent(inout) :: this
        class(vtkRenderWindowInteractor), intent(inout) :: interactor
        character(*), intent(in) :: event
        integer(ip), intent(in) :: timer_id
        integer(ip) :: position(2)

        if (timer_id /= 0_ip) error stop 'timer id'
        select case (event)
        case ('LeftButtonPressEvent')
            call interactor%GetEventPosition(position)
            if (position(1) >= 100_ip) return
            this%presses = this%presses + 1
            call this%AbortFlagOn()
            if (this%remove) call interactor%RemoveObserver(this%tag)
        case ('MouseMoveEvent')
            this%moves = this%moves + 1
        case ('LeftButtonReleaseEvent')
            this%releases = this%releases + 1
        end select
    end subroutine
end module

program test_mouse_events
    use iso_c_binding, only: c_int, c_ptr
    use ieee_arithmetic, only: ieee_value, ieee_quiet_nan
    use vtk_precision_m, only: rp, ip, id
    use ForVtkDisplayHotkeys_m, only: ForVtkEnableDisplayModeHotkeys
    use vtkActor_m, only: vtkActor
    use vtkCamera_m, only: vtkCamera
    use vtkRenderer_m, only: vtkRenderer
    use vtkRenderWindow_m, only: vtkRenderWindow
    use vtkRenderWindowInteractor_m, only: vtkRenderWindowInteractor
    use ForVtkMouseInteractor_m, only: ForVtkMouseInteractor
    use mouse_observers_m, only: mouse_log, panel
    implicit none
    interface
        subroutine send_mouse(window, button, x, y, keys) bind(C, name='fv_test_send_mouse')
            import c_int, c_ptr
            type(c_ptr), value :: window
            integer(c_int), value :: button, x, y, keys
        end subroutine
        subroutine resize(window, width, height) bind(C, name='fv_test_resize')
            import c_int, c_ptr
            type(c_ptr), value :: window
            integer(c_int), value :: width, height
        end subroutine
    end interface
    character(23), parameter :: names(12) = [character(23) :: &
        'TimerEvent', 'KeyPressEvent', 'ConfigureEvent', 'MouseMoveEvent', &
        'LeftButtonPressEvent', 'LeftButtonReleaseEvent', 'MiddleButtonPressEvent', 'MiddleButtonReleaseEvent', &
        'RightButtonPressEvent', 'RightButtonReleaseEvent', 'MouseWheelForwardEvent', 'MouseWheelBackwardEvent']
    type(vtkRenderer) :: renderer
    type(vtkCamera) :: camera
    type(vtkActor) :: actor
    type(vtkRenderWindow), pointer :: window
    type(vtkRenderWindow) :: no_window
    type(ForVtkMouseInteractor) :: interactor, empty
    type(mouse_log), target :: watcher
    type(panel), target :: side
    integer(id) :: tags(12)
    integer(ip) :: size(2), position(2)
    real(rp) :: before(3), after(3)
    integer :: k
    character(8) :: mode

    ! Calls without an object, and refused observers
    call no_window%GetSize(size)
    call empty%GetEventPosition(position)
    if (any(size /= 0_ip) .or. any(position /= 0_ip)) error stop 'size and position without New'
    if (empty%GetShiftKey() .or. empty%GetControlKey() .or. empty%GetAltKey()) error stop 'keys without New'
    if (empty%GetRepeatCount() /= 0_ip) error stop 'repeat count without New'
    if (empty%ForVtkAddObserver('MouseMoveEvent',side) /= 0_id) error stop 'observer without New'
    call side%AbortFlagOn()
    call interactor%New()
    if (interactor%ForVtkAddObserver('MouseMove',side) /= 0_id) error stop 'unknown event'
    if (interactor%ForVtkAddObserver('',side) /= 0_id) error stop 'empty event'
    if (interactor%ForVtkAddObserver('MouseMoveEvent',side,ieee_value(1._rp,ieee_quiet_nan)) /= 0_id) error stop 'priority'
    do k = 1, 12
        tags(k) = interactor%ForVtkAddObserver(trim(names(k)),side,passive=mod(k,2) == 0)
        if (tags(k) <= 0_id) error stop 'event name'
    end do
    do k = 1, 12
        call interactor%RemoveObserver(tags(k))
    end do

    ! An observer can consume a press before the camera and other observers get it.
    side%tag = interactor%ForVtkAddObserver('LeftButtonPressEvent',side,priority=1._rp)
    tags(1) = interactor%ForVtkAddObserver('LeftButtonPressEvent',watcher,passive=.true.)
    call interactor%ForVtkInvokeLeftButtonPressEvent(20_ip,30_ip)
    call interactor%ForVtkInvokeLeftButtonPressEvent(120_ip,31_ip)
    if (side%presses /= 1 .or. watcher%presses /= 2) error stop 'press events'
    if (any(watcher%start /= [120_ip,31_ip])) error stop 'press position'
    side%remove = .true.
    call interactor%ForVtkInvokeLeftButtonPressEvent(20_ip,30_ip)
    call interactor%ForVtkInvokeLeftButtonPressEvent(20_ip,30_ip)
    if (side%presses /= 2 .or. watcher%presses /= 4) error stop 'removal in the callback'
    call interactor%Delete()
    call get_command_argument(1,mode)
    if (mode /= 'window') then
        print *, 'INTERACTOR_MOUSE_PASS'
        stop
    end if

    watcher = mouse_log()
    side = panel()
    window => watcher%window
    call renderer%New()
    call window%New()
    call window%SetSize(400,300)
    call window%AddRenderer(renderer)
    call interactor%New()
    call interactor%SetRenderWindow(window)
    call interactor%Initialize()
    call actor%New()
    if (.not. ForVtkEnableDisplayModeHotkeys(interactor%vtkRenderWindowInteractor,actor)) error stop 'trackball camera'
    call window%Render()
    call window%GetSize(size)
    if (any(size /= [400_ip,300_ip])) error stop 'first size'
    do k = 3, 6
        if (interactor%ForVtkAddObserver(trim(names(k)),watcher,passive=.true.) == 0_id) error stop 'watcher'
    end do

    ! New size, in the event and after it. Positions follow the new height.
    call resize(window%GetInternalHandle(),650_c_int,520_c_int)
    call window%GetSize(size)
    if (watcher%sizes < 1 .or. any(watcher%size /= size)) error stop 'size event'
    if (size(1) <= 600_ip .or. size(1) > 650_ip .or. size(2) <= 400_ip .or. size(2) >= 520_ip) error stop 'new size'
    call mouse(0,200,0,0)
    if (any(watcher%position /= [200_ip,size(2)-1_ip])) error stop 'position in the first line'

    ! A drag moves the camera, and the watcher sees all of it.
    call renderer%GetActiveCamera(camera)
    call camera%GetPosition(before)
    call drag(200)
    call camera%GetPosition(after)
    if (all(abs(after-before) < 1.e-6_rp)) error stop 'camera drag'
    if (watcher%presses /= 1 .or. watcher%releases /= 1 .or. watcher%moves /= 3 .or. watcher%drags /= 1) error stop 'drag events'

    ! A click with Shift
    before = after
    call mouse(1,300,200,4)
    call mouse(0,301,200,4)
    call mouse(-1,301,200,4)
    if (watcher%clicks /= 1 .or. watcher%drags /= 1 .or. .not. watcher%shift) error stop 'click'
    call camera%GetPosition(before)

    ! The panel consumes a press in its area. The camera then stays, and the panel gets
    ! the moves and the release. Outside its area the camera moves as before.
    do k = 4, 6
        if (interactor%ForVtkAddObserver(trim(names(k)),side,priority=1._rp) == 0_id) error stop 'panel'
    end do
    call drag(50)
    call camera%GetPosition(after)
    if (any(abs(after-before) > 0._rp)) error stop 'camera behind the panel'
    if (side%presses /= 1 .or. side%moves /= 2 .or. side%releases /= 1) error stop 'panel events'
    call drag(200)
    call camera%GetPosition(after)
    if (all(abs(after-before) < 1.e-6_rp)) error stop 'camera beside the panel'
    if (side%presses /= 1 .or. side%moves /= 2 .or. side%releases /= 1) error stop 'panel during a camera drag'
    if (watcher%drags /= 3 .or. watcher%other /= 0) error stop 'watcher'

    call camera%Delete()
    call interactor%Delete()
    call actor%Delete()
    call window%Delete()
    call renderer%Delete()
    print *, 'MOUSE_EVENTS_PASS'
contains
    subroutine mouse(button, x, y, keys)
        integer, intent(in) :: button, x, y, keys
        call send_mouse(window%GetInternalHandle(),int(button,c_int),int(x,c_int),int(y,c_int),int(keys,c_int))
    end subroutine

    subroutine drag(x)
        integer, intent(in) :: x
        call mouse(1,x,150,0)
        call mouse(0,x+20,170,0)
        call mouse(0,x+45,190,0)
        call mouse(-1,x+45,190,0)
    end subroutine
end program
