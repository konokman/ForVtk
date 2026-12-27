! Timers, key names and observers in the event loop of a real window.
module timer_observers_m
    use vtk_precision_m, only: ip, id
    use vtkRenderWindowInteractor_m, only: vtkRenderWindowInteractor, ForVtkInteractorObserver
    implicit none
    private
    public :: counter

    ! Data and callback are in one object.
    type, extends(ForVtkInteractorObserver) :: counter
        integer(ip) :: timers(2) = 0_ip, once = 0_ip
        integer :: ticks(2) = 0, once_ticks = 0, other = 0, keys = 0
        integer :: stop_after = 10
        integer(id) :: tag = 0_id
        logical :: remove = .false., delete = .false.
        character(16) :: names(8) = ''
    contains
        procedure :: Execute => count_event
    end type
contains
    recursive subroutine count_event(this, interactor, event, timer_id)
        class(counter), intent(inout) :: this
        class(vtkRenderWindowInteractor), intent(inout) :: interactor
        character(*), intent(in) :: event
        integer(ip), intent(in) :: timer_id
        logical :: ok

        if (event == 'KeyPressEvent') then
            if (timer_id /= 0_ip) error stop 'timer id of a key'
            this%keys = this%keys + 1
            if (this%keys <= size(this%names)) this%names(this%keys) = interactor%GetKeySym()
            return
        end if
        if (event /= 'TimerEvent') error stop 'event name'
        if (timer_id == this%timers(1)) then
            this%ticks(1) = this%ticks(1) + 1
            if (this%ticks(1) == 3) then
                call interactor%DestroyTimer(timer_id,ok)
                if (.not. ok) error stop 'destroy in the callback'
            end if
        else if (timer_id == this%timers(2)) then
            this%ticks(2) = this%ticks(2) + 1
            if (this%ticks(2) == this%stop_after) then
                if (this%remove) call interactor%RemoveObserver(this%tag)
                call interactor%TerminateApp()
                ! This handle belongs to the call. Its deletion is harmless.
                if (this%delete) call interactor%Delete()
            end if
        else if (timer_id == this%once) then
            this%once_ticks = this%once_ticks + 1
        else
            this%other = this%other + 1
        end if
    end subroutine
end module

program test_interactor_timer
    use iso_c_binding, only: c_int, c_ptr
    use vtk_precision_m, only: ip, id
    use vtkRenderer_m, only: vtkRenderer
    use vtkRenderWindow_m, only: vtkRenderWindow
    use vtkRenderWindowInteractor_m, only: vtkRenderWindowInteractor
    use timer_observers_m, only: counter
    implicit none
    interface
        integer(c_int) function post_key(window, code) bind(C, name='fv_test_post_key')
            import c_int, c_ptr
            type(c_ptr), value :: window
            integer(c_int), value :: code
        end function
    end interface
    type(vtkRenderer) :: renderer
    type(vtkRenderWindow) :: window
    type(vtkRenderWindowInteractor) :: interactor, empty
    type(counter), target :: first, second, third
    integer(id) :: tag
    integer(ip) :: timer
    logical :: ok
    character(8) :: mode

    ! Calls without an object
    if (empty%CreateRepeatingTimer(10_ip) /= 0_ip .or. empty%CreateOneShotTimer(10_ip) /= 0_ip) error stop 'timer without New'
    call empty%DestroyTimer(1_ip,ok)
    if (ok) error stop 'destroy without New'
    call empty%DestroyTimer(1_ip)
    call empty%TerminateApp()
    if (len(empty%GetKeySym()) /= 0) error stop 'key without New'
    if (empty%ForVtkAddObserver('TimerEvent',first) /= 0_id) error stop 'observer without New'

    ! Refused calls and the deletion of observers, without a window
    call interactor%New()
    if (interactor%CreateRepeatingTimer(10_ip) /= 0_ip) error stop 'timer before Initialize'
    if (interactor%GetKeySym() /= '') error stop 'name before a key'
    if (interactor%ForVtkAddObserver('timerevent',first) /= 0_id) error stop 'unknown event'
    tag = interactor%ForVtkAddObserver('TimerEvent',first)
    if (tag <= 0_id) error stop 'observer'
    call interactor%RemoveObserver(tag)
    call interactor%RemoveObserver(tag)
    tag = interactor%ForVtkAddObserver('KeyPressEvent',first)
    if (tag <= 0_id) error stop 'key observer'
    call interactor%ForVtkInvokeKeyPressEvent()
    if (first%keys /= 1 .or. first%names(1) /= '') error stop 'key event without a name'
    call interactor%Delete()
    call get_command_argument(1,mode)
    if (mode /= 'window') then
        print *, 'INTERACTOR_OBSERVER_PASS'
        stop
    end if

    call renderer%New()
    call window%New()
    call window%SetSize(200,200)
    call window%AddRenderer(renderer)
    call interactor%New()
    call interactor%SetRenderWindow(window)
    call interactor%Initialize()
    call window%Render()
    if (interactor%CreateRepeatingTimer(0_ip) /= 0_ip .or. interactor%CreateOneShotTimer(-1_ip) /= 0_ip) error stop 'duration'

    ! Two repeating timers, one one-shot timer and keys
    first = counter()
    first%timers(1) = interactor%CreateRepeatingTimer(15_ip)
    first%timers(2) = interactor%CreateRepeatingTimer(20_ip)
    first%once = interactor%CreateOneShotTimer(10_ip)
    if (any(first%timers <= 0_ip) .or. first%once <= 0_ip) error stop 'timers'
    first%tag = interactor%ForVtkAddObserver('TimerEvent',first)
    tag = interactor%ForVtkAddObserver('KeyPressEvent',first)
    call press([37_c_int,39_c_int,32_c_int])
    call interactor%Start()
    if (first%ticks(1) /= 3 .or. first%ticks(2) < 10) error stop 'timer events'
    if (first%once_ticks /= 1 .or. first%other /= 0) error stop 'one-shot timer'
    if (first%keys /= 3) error stop 'key events'
    if (any(first%names(1:3) /= [character(16) :: 'Left','Right','space'])) error stop 'key names'
    call interactor%DestroyTimer(first%timers(1),ok)
    if (ok) error stop 'timer destroyed before'

    ! Again with a second observer. The first one removes itself in its last call.
    first%ticks = 0
    first%remove = .true.
    second%timers = first%timers
    second%stop_after = 14
    second%tag = interactor%ForVtkAddObserver('TimerEvent',second)
    call interactor%Start()
    if (first%ticks(2) /= 10 .or. second%ticks(2) < 10 .or. second%ticks(2) >= 14) error stop 'two observers'
    call interactor%Start()
    if (first%ticks(2) /= 10 .or. second%ticks(2) < 14) error stop 'observer after removal'
    call interactor%DestroyTimer(first%timers(2),ok)
    if (.not. ok) error stop 'destroy after the loop'
    call interactor%RemoveObserver(second%tag)
    call interactor%RemoveObserver(tag)

    ! Delete the interactor while its timers run.
    third%timers(2) = interactor%CreateRepeatingTimer(5_ip)
    timer = interactor%CreateRepeatingTimer(5_ip)
    if (timer <= third%timers(2)) error stop 'last timers'
    third%delete = .true.
    third%tag = interactor%ForVtkAddObserver('TimerEvent',third)
    call interactor%Start()
    if (third%ticks(2) < 10 .or. third%other < 1) error stop 'last loop'
    call interactor%Delete()
    call window%Delete()
    call renderer%Delete()
    print *, 'INTERACTOR_TIMER_PASS'
contains
    subroutine press(codes)
        integer(c_int), intent(in) :: codes(:)
        integer :: k
        do k = 1, size(codes)
            if (post_key(window%GetInternalHandle(),codes(k)) == 0_c_int) error stop 'post a key'
        end do
    end subroutine
end program
