module vtkRenderWindowInteractor_m
    use iso_c_binding, only: c_ptr, c_int, c_associated, c_char, c_null_char, c_funptr, c_funloc, c_null_ptr, c_int64_t, &
        c_loc, c_f_pointer, c_size_t, c_float
    use vtk_precision_m, only: rp, ip, id
    use ForVtkObjectHandleABI_m, only: c_register
    use vtkObjectHandle_m, only: vtkObjectHandle
    use vtkRenderWindow_m, only: vtkRenderWindow
    use vtkInteractorStyle_m, only: vtkInteractorStyle
    use vtkDataSetMapper_m, only: vtkDataSetMapper
    implicit none
    private
    public :: vtkRenderWindowInteractor, ForVtkInteractorObserver

    abstract interface
        subroutine key_callback(key, context) bind(C)
            import c_int, c_ptr
            integer(c_int), value :: key
            type(c_ptr), value :: context
        end subroutine
        integer(c_int) function char_callback(key, context) bind(C)
            import c_int, c_ptr
            integer(c_int), value :: key
            type(c_ptr), value :: context
        end function
    end interface

    ! Timers
    ! - CreateRepeatingTimer and CreateOneShotTimer take a time in milliseconds and
    !   return the id of the timer. They return 0 before Initialize and for a time
    !   below 1. Any number of timers can run at the same time.
    ! - The events come while Start runs. Several late events of one timer become
    !   one event, so measure the time for an animation.
    ! - DestroyTimer sets ok to false for an unknown id. The deletion of the
    !   interactor destroys its timers.
    ! GetKeySym is the name of the last key, or an empty text. Read it in a
    !   KeyPressEvent. Examples: Left, Right, space, Return, a.
    ! TerminateApp ends Start. Start can be called again.
    ! Read these in a mouse event:
    ! - GetEventPosition gives x and y in pixels. (0,0) is the lower left corner of
    !   the drawing area, as in the display coordinates of VTK. While a button is
    !   down the position can be outside the window.
    ! - GetShiftKey, GetControlKey and GetAltKey are true if the key is down.
    ! - GetRepeatCount is 1 in the second press of a double click, else 0.
    ! SetInteractorStyle selects the camera control and replaces the present one.
    ! - Observers and your timers stay. A drag that is running ends.
    ! - The interactor keeps its own reference to the style. A style works for one
    !   interactor: a second one takes it away from the first.
    ! - A style without New is ignored.
    type, extends(vtkObjectHandle) :: vtkRenderWindowInteractor
    contains
        procedure :: CreateRepeatingTimer => create_repeating_timer
        procedure :: CreateOneShotTimer => create_one_shot_timer
        procedure :: DestroyTimer => destroy_timer
        procedure :: GetKeySym => get_key_sym
        procedure :: TerminateApp => terminate_app
        procedure :: GetEventPosition => get_event_position
        procedure :: GetShiftKey => get_shift_key
        procedure :: GetControlKey => get_control_key
        procedure :: GetAltKey => get_alt_key
        procedure :: GetRepeatCount => get_repeat_count
        procedure :: ForVtkAddObserver => add_observer
        procedure :: New => create
        procedure :: SetRenderWindow => set_window
        procedure :: SetInteractorStyle => set_interactor_style
        procedure :: ForVtkHasRenderWindow => has_window
        procedure :: Initialize => initialize
        procedure :: Start => start
        procedure :: ForVtkAddKeyPressObserver => add_key_observer
        procedure :: ForVtkAddCharObserver => add_char_observer
        procedure :: ForVtkInvokeCharEvent => invoke_char_event
        procedure :: RemoveObserver => remove_observer
        procedure :: KeyPressEvent => key_press_event
        procedure :: ForVtkInvokeKeyPressEvent => invoke_key_event
        procedure :: SetKeyCode => set_key_code
        procedure :: ForVtkEnablePVDHotkeys => enable_pvd_hotkeys
    end type

    ! Extend this type, put your data in it and write Execute.
    ! - Give the object to ForVtkAddObserver. It is not copied: declare it with
    !   target and keep it until RemoveObserver or the deletion of the interactor.
    ! - Execute can destroy timers, add and remove observers, and end Start.
    !   In a passive observer, VTK writes a warning if observers are added or removed.
    ! - Call AbortFlagOn in Execute to consume the event: observers that come later
    !   do not get it. It has no effect in a passive observer.
    type, abstract :: ForVtkInteractorObserver
    contains
        procedure(execute_event), deferred :: Execute
        procedure, nopass :: AbortFlagOn => abort_event
    end type

    abstract interface
        ! event is a name of event_names. timer_id is 0 if it is not a TimerEvent.
        ! interactor is valid only in this call.
        subroutine execute_event(this, interactor, event, timer_id)
            import :: ForVtkInteractorObserver, vtkRenderWindowInteractor, ip
            class(ForVtkInteractorObserver), intent(inout) :: this
            class(vtkRenderWindowInteractor), intent(inout) :: interactor
            character(*), intent(in) :: event
            integer(ip), intent(in) :: timer_id
        end subroutine
    end interface

    ! The bridge uses the same order.
    character(23), parameter :: event_names(12) = [character(23) :: &
        'TimerEvent', 'KeyPressEvent', 'ConfigureEvent', 'MouseMoveEvent', &
        'LeftButtonPressEvent', 'LeftButtonReleaseEvent', 'MiddleButtonPressEvent', 'MiddleButtonReleaseEvent', &
        'RightButtonPressEvent', 'RightButtonReleaseEvent', 'MouseWheelForwardEvent', 'MouseWheelBackwardEvent']

    type :: observer_link
        class(ForVtkInteractorObserver), pointer :: observer => null()
    end type

    interface
        integer(c_int) function create_repeating_c(i, duration) bind(C, name='fv_interactor_create_repeating_timer')
            import c_ptr, c_int
            type(c_ptr), value :: i
            integer(c_int), value :: duration
        end function
        integer(c_int) function create_one_shot_c(i, duration) bind(C, name='fv_interactor_create_one_shot_timer')
            import c_ptr, c_int
            type(c_ptr), value :: i
            integer(c_int), value :: duration
        end function
        integer(c_int) function destroy_timer_c(i, timer) bind(C, name='fv_interactor_destroy_timer')
            import c_ptr, c_int
            type(c_ptr), value :: i
            integer(c_int), value :: timer
        end function
        subroutine terminate_c(i) bind(C, name='fv_interactor_terminate_app')
            import c_ptr
            type(c_ptr), value :: i
        end subroutine
        type(c_ptr) function key_sym_c(i) bind(C, name='fv_interactor_get_key_sym')
            import c_ptr
            type(c_ptr), value :: i
        end function
        integer(c_size_t) function c_strlen(text) bind(C, name='strlen')
            import c_ptr, c_size_t
            type(c_ptr), value :: text
        end function
        integer(c_int) function shift_key_c(i) bind(C, name='fv_interactor_get_shift_key')
            import c_ptr, c_int
            type(c_ptr), value :: i
        end function
        integer(c_int) function control_key_c(i) bind(C, name='fv_interactor_get_control_key')
            import c_ptr, c_int
            type(c_ptr), value :: i
        end function
        integer(c_int) function alt_key_c(i) bind(C, name='fv_interactor_get_alt_key')
            import c_ptr, c_int
            type(c_ptr), value :: i
        end function
        integer(c_int) function repeat_count_c(i) bind(C, name='fv_interactor_get_repeat_count')
            import c_ptr, c_int
            type(c_ptr), value :: i
        end function
        subroutine event_position_c(i, position) bind(C, name='fv_interactor_get_event_position')
            import c_ptr, c_int
            type(c_ptr), value :: i
            integer(c_int), intent(out) :: position(2)
        end subroutine
        subroutine abort_event_c() bind(C, name='fv_interactor_abort_event')
        end subroutine
        function add_observer_c(i, event, priority, passive, callback, release, context) &
                bind(C, name='fv_interactor_add_event_observer') result(tag)
            import c_ptr, c_int, c_float, c_funptr, c_int64_t
            type(c_ptr), value :: i, context
            integer(c_int), value :: event, passive
            real(c_float), value :: priority
            type(c_funptr), value :: callback, release
            integer(c_int64_t) :: tag
        end function
        function add_char_c(i, callback, context) bind(C, name='fv_interactor_add_char_observer') result(tag)
            import c_ptr, c_funptr, c_int64_t
            type(c_ptr), value :: i, context
            type(c_funptr), value :: callback
            integer(c_int64_t) :: tag
        end function
        integer(c_int) function invoke_char_c(i) bind(C, name='fv_interactor_invoke_char_event')
            import c_ptr, c_int
            type(c_ptr), value :: i
        end function
        function add_key_c(i, callback, context) bind(C, name='fv_interactor_add_key_observer') result(tag)
            import c_ptr, c_funptr, c_int64_t
            type(c_ptr), value :: i, context
            type(c_funptr), value :: callback
            integer(c_int64_t) :: tag
        end function
        subroutine remove_c(i, tag) bind(C, name='fv_interactor_remove_observer')
            import c_ptr, c_int64_t
            type(c_ptr), value :: i
            integer(c_int64_t), value :: tag
        end subroutine
        subroutine press_c(i) bind(C, name='fv_interactor_key_press_event')
            import c_ptr
            type(c_ptr), value :: i
        end subroutine
        subroutine invoke_key_c(i) bind(C, name="fv_interactor_invoke_key_event")
            import c_ptr
            type(c_ptr), value :: i
        end subroutine
        subroutine code_c(i, key) bind(C, name='fv_interactor_set_key_code')
            import c_ptr, c_int
            type(c_ptr), value :: i
            integer(c_int), value :: key
        end subroutine
        integer(c_int) function enable_keys(i,m,f0,f1) bind(C,name="ForVtkPVDSeriesViewer_EnablePVDHotkeys")
            import c_ptr, c_int, c_char
            type(c_ptr), value :: i,m
            character(c_char), intent(in) :: f0(*),f1(*)
        end function
        function new_c() bind(c, name='fv_interactor_new') result(p)
            import c_ptr
            type(c_ptr) :: p
        end function
        subroutine set_window_c(i,w) bind(c, name='fv_interactor_set_window')
            import c_ptr
            type(c_ptr), value :: i,w
        end subroutine
        subroutine set_style_c(i, style) bind(c, name='fv_interactor_set_interactor_style')
            import c_ptr
            type(c_ptr), value :: i, style
        end subroutine
        function has_window_c(i) bind(c, name='fv_interactor_has_window') result(ok)
            import c_ptr,c_int
            type(c_ptr), value :: i
            integer(c_int) :: ok
        end function
        subroutine initialize_c(i) bind(c, name='fv_interactor_initialize')
            import c_ptr
            type(c_ptr), value :: i
        end subroutine
        subroutine start_c(i) bind(c, name='fv_interactor_start')
            import c_ptr
            type(c_ptr), value :: i
        end subroutine
    end interface
contains
    ! ForVtk-specific helper, not a native VTK method. Keep mapper alive during interaction.
    logical function enable_pvd_hotkeys(this, mapper, file0, file1) result(ok)
        class(vtkRenderWindowInteractor), intent(inout) :: this
        type(vtkDataSetMapper), intent(in) :: mapper
        character(*), intent(in) :: file0, file1

        ok = enable_keys(this%GetInternalHandle(), mapper%GetInternalHandle(), &
                         trim(file0)//c_null_char, trim(file1)//c_null_char) == 1
    end function
    subroutine create(this)
        class(vtkRenderWindowInteractor), intent(inout) :: this
        call this%AdoptInternalHandle(new_c())
    end subroutine
    subroutine set_window(this, window)
        class(vtkRenderWindowInteractor), intent(inout) :: this
        type(vtkRenderWindow), intent(in) :: window
        if (c_associated(this%GetInternalHandle()) .and. c_associated(window%GetInternalHandle())) &
            call set_window_c(this%GetInternalHandle(), window%GetInternalHandle())
    end subroutine
    subroutine set_interactor_style(this, style)
        class(vtkRenderWindowInteractor), intent(inout) :: this
        class(vtkInteractorStyle), intent(in) :: style
        if (c_associated(this%GetInternalHandle()) .and. c_associated(style%GetInternalHandle())) &
            call set_style_c(this%GetInternalHandle(), style%GetInternalHandle())
    end subroutine
    logical function has_window(this)
        class(vtkRenderWindowInteractor), intent(in) :: this
        has_window = .false.
        if (c_associated(this%GetInternalHandle())) has_window = has_window_c(this%GetInternalHandle()) /= 0
    end function
    subroutine initialize(this)
        class(vtkRenderWindowInteractor), intent(inout) :: this
        if (c_associated(this%GetInternalHandle())) call initialize_c(this%GetInternalHandle())
    end subroutine
    subroutine start(this)
        class(vtkRenderWindowInteractor), intent(inout) :: this
        if (c_associated(this%GetInternalHandle())) call start_c(this%GetInternalHandle())
    end subroutine
    function add_key_observer(this, callback, context) result(tag)
        class(vtkRenderWindowInteractor), intent(inout) :: this
        procedure(key_callback) :: callback
        type(c_ptr), optional, intent(in) :: context
        integer(id) :: tag
        type(c_ptr) :: data

        data = c_null_ptr
        if (present(context)) data = context
        tag = int(add_key_c(this%GetInternalHandle(), c_funloc(callback), data), id)
    end function

    function add_char_observer(this, callback, context) result(tag)
        class(vtkRenderWindowInteractor), intent(inout) :: this
        procedure(char_callback) :: callback
        type(c_ptr), optional, intent(in) :: context
        integer(id) :: tag
        type(c_ptr) :: data

        data = c_null_ptr
        if (present(context)) data = context
        tag = int(add_char_c(this%GetInternalHandle(), c_funloc(callback), data), id)
    end function

    logical function invoke_char_event(this) result(consumed)
        class(vtkRenderWindowInteractor), intent(inout) :: this
        consumed = invoke_char_c(this%GetInternalHandle()) /= 0
    end function

    subroutine remove_observer(this, tag)
        class(vtkRenderWindowInteractor), intent(inout) :: this
        integer(id), intent(in) :: tag
        call remove_c(this%GetInternalHandle(), int(tag, c_int64_t))
    end subroutine

    subroutine key_press_event(this)
        class(vtkRenderWindowInteractor), intent(inout) :: this
        call press_c(this%GetInternalHandle())
    end subroutine

    subroutine invoke_key_event(this)
        class(vtkRenderWindowInteractor), intent(inout) :: this
        call invoke_key_c(this%GetInternalHandle())
    end subroutine

    subroutine set_key_code(this, key)
        class(vtkRenderWindowInteractor), intent(inout) :: this
        character(kind=c_char), intent(in) :: key
        call code_c(this%GetInternalHandle(), iachar(key, kind=c_int))
    end subroutine

    integer(ip) function create_repeating_timer(this, duration) result(timer_id)
        class(vtkRenderWindowInteractor), intent(inout) :: this
        integer(ip), intent(in) :: duration
        timer_id = int(create_repeating_c(this%GetInternalHandle(), int(duration, c_int)), ip)
    end function

    integer(ip) function create_one_shot_timer(this, duration) result(timer_id)
        class(vtkRenderWindowInteractor), intent(inout) :: this
        integer(ip), intent(in) :: duration
        timer_id = int(create_one_shot_c(this%GetInternalHandle(), int(duration, c_int)), ip)
    end function

    subroutine destroy_timer(this, timer_id, ok)
        class(vtkRenderWindowInteractor), intent(inout) :: this
        integer(ip), intent(in) :: timer_id
        logical, optional, intent(out) :: ok
        integer(c_int) :: status

        status = destroy_timer_c(this%GetInternalHandle(), int(timer_id, c_int))
        if (present(ok)) ok = status /= 0
    end subroutine

    subroutine terminate_app(this)
        class(vtkRenderWindowInteractor), intent(inout) :: this
        call terminate_c(this%GetInternalHandle())
    end subroutine

    function get_key_sym(this) result(name)
        class(vtkRenderWindowInteractor), intent(in) :: this
        character(:), allocatable :: name
        character(kind=c_char), pointer :: text(:)
        type(c_ptr) :: p
        integer :: i

        p = key_sym_c(this%GetInternalHandle())
        if (.not. c_associated(p)) then
            name = ''
            return
        end if
        call c_f_pointer(p, text, [c_strlen(p)])
        allocate(character(size(text)) :: name)
        do i = 1, size(text)
            name(i:i) = text(i)
        end do
    end function

    subroutine get_event_position(this, position)
        class(vtkRenderWindowInteractor), intent(in) :: this
        integer(ip), intent(out) :: position(2)
        integer(c_int) :: tmp(2)
        call event_position_c(this%GetInternalHandle(), tmp)
        position = int(tmp, ip)
    end subroutine

    logical function get_shift_key(this) result(down)
        class(vtkRenderWindowInteractor), intent(in) :: this
        down = shift_key_c(this%GetInternalHandle()) /= 0
    end function

    logical function get_control_key(this) result(down)
        class(vtkRenderWindowInteractor), intent(in) :: this
        down = control_key_c(this%GetInternalHandle()) /= 0
    end function

    logical function get_alt_key(this) result(down)
        class(vtkRenderWindowInteractor), intent(in) :: this
        down = alt_key_c(this%GetInternalHandle()) /= 0
    end function

    integer(ip) function get_repeat_count(this) result(count)
        class(vtkRenderWindowInteractor), intent(in) :: this
        count = int(repeat_count_c(this%GetInternalHandle()), ip)
    end function

    subroutine abort_event()
        call abort_event_c()
    end subroutine

    ! event: a name of event_names. The result is 0 if the call fails.
    ! priority: observers with a higher value get the event first. The default is 0,
    !   the same as the mouse control of the camera.
    ! passive: the observer sees each event before all others, also while the camera
    !   moves, and cannot consume it. The default is false.
    function add_observer(this, event, observer, priority, passive) result(tag)
        class(vtkRenderWindowInteractor), intent(inout) :: this
        character(*), intent(in) :: event
        class(ForVtkInteractorObserver), target, intent(inout) :: observer
        real(rp), optional, intent(in) :: priority
        logical, optional, intent(in) :: passive
        integer(id) :: tag
        type(observer_link), pointer :: link
        integer(c_int) :: code, passive_c
        real(c_float) :: priority_c

        tag = 0_id
        do code = 1_c_int, size(event_names, kind=c_int)
            if (event_names(code) == event) exit
        end do
        if (code > size(event_names)) return
        priority_c = 0._c_float
        if (present(priority)) priority_c = real(priority, c_float)
        passive_c = 0_c_int
        if (present(passive)) passive_c = merge(1_c_int, 0_c_int, passive)
        allocate(link)
        link%observer => observer
        tag = int(add_observer_c(this%GetInternalHandle(), code, priority_c, passive_c, c_funloc(run_observer), &
                                 c_funloc(release_observer), c_loc(link)), id)
        if (tag == 0_id) deallocate(link)
    end function

    recursive subroutine run_observer(caller, event, timer_id, context) bind(C, name='')
        type(c_ptr), value :: caller, context
        integer(c_int), value :: event, timer_id
        type(observer_link), pointer :: link
        type(vtkRenderWindowInteractor) :: interactor

        call c_f_pointer(context, link)
        call c_register(caller)
        call interactor%AdoptInternalHandle(caller)
        call link%observer%Execute(interactor, trim(event_names(event)), int(timer_id, ip))
        call interactor%Delete()
    end subroutine

    subroutine release_observer(context) bind(C, name='')
        type(c_ptr), value :: context
        type(observer_link), pointer :: link
        call c_f_pointer(context, link)
        deallocate(link)
    end subroutine
end module
