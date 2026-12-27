! Shows the size of the window and mouse events, and has a button.
! - Drag beside the button: the camera moves. Shift moves the box, the wheel zooms.
! - Click the box or the background: the text shows the position of the click.
! - Click "Reset view": the button takes the press, so the camera does not turn.
! - Change the size of the window: the button stays in the upper left corner.
! Keys 1 to 4 change the display of the box. Escape ends the program. example_mouse_events --auto ends after half a second.
module mouse_view_m
    use vtk_precision_m, only: rp, ip
    use vtkRenderer_m, only: vtkRenderer
    use vtkCamera_m, only: vtkCamera
    use vtkRenderWindow_m, only: vtkRenderWindow
    use vtkRenderWindowInteractor_m, only: vtkRenderWindowInteractor, ForVtkInteractorObserver
    use vtkTextActor_m, only: vtkTextActor
    implicit none
    private
    public :: mouse_view, view_button

    integer(ip), parameter :: button_width = 150_ip, button_height = 36_ip
    integer(ip), parameter :: click_distance = 3_ip   ! a longer way is a drag

    ! This observer only watches. The camera gets the same events.
    type, extends(ForVtkInteractorObserver) :: mouse_view
        type(vtkRenderWindow) :: window
        type(vtkRenderer) :: renderer
        type(vtkTextActor) :: button_text, status_text
        integer(ip) :: size(2) = 0_ip
        integer(ip) :: start(2) = 0_ip
        logical :: down = .false., dragged = .false.
        character(40) :: action = 'Move the mouse'
    contains
        procedure :: Execute => watch
        procedure :: place
        procedure :: on_button
        procedure :: show
        procedure :: reset
    end type

    ! This observer takes the presses on the button.
    type, extends(ForVtkInteractorObserver) :: view_button
        type(mouse_view), pointer :: view => null()
        logical :: pressed = .false.
    contains
        procedure :: Execute => press_button
    end type
contains
    recursive subroutine watch(this, interactor, event, timer_id)
        class(mouse_view), intent(inout) :: this
        class(vtkRenderWindowInteractor), intent(inout) :: interactor
        character(*), intent(in) :: event
        integer(ip), intent(in) :: timer_id
        integer(ip) :: position(2)

        call interactor%GetEventPosition(position)
        select case (event)
        case ('TimerEvent')
            if (timer_id > 0_ip) call interactor%TerminateApp()
            return
        case ('KeyPressEvent')
            if (interactor%GetKeySym() == 'Escape') call interactor%TerminateApp()
            return
        case ('ConfigureEvent')
            call this%place()
        case ('LeftButtonPressEvent')
            this%down = .true.
            this%dragged = .false.
            this%start = position
        case ('MouseMoveEvent')
            if (this%down .and. any(abs(position-this%start) > click_distance)) then
                this%dragged = .true.
                this%action = 'Drag'
            end if
        case ('LeftButtonReleaseEvent')
            if (.not. this%dragged) write(this%action,'(a,i0,a,i0)') 'Click at ', this%start(1), ', ', this%start(2)
            this%down = .false.
        end select
        call this%show(position)
    end subroutine

    recursive subroutine press_button(this, interactor, event, timer_id)
        class(view_button), intent(inout) :: this
        class(vtkRenderWindowInteractor), intent(inout) :: interactor
        character(*), intent(in) :: event
        integer(ip), intent(in) :: timer_id
        integer(ip) :: position(2)

        if (timer_id /= 0_ip) return
        call interactor%GetEventPosition(position)
        if (event == 'LeftButtonPressEvent') then
            this%pressed = this%view%on_button(position)
            if (this%pressed) call this%AbortFlagOn()   ! the camera does not get this press
        else if (this%pressed) then
            ! The camera did not start a drag, so the release comes here too.
            this%pressed = .false.
            if (this%view%on_button(position)) then
                call this%view%reset()
                call this%view%show(position)
            end if
        end if
    end subroutine

    ! Positions start at the lower left corner. The button keeps its distance to the
    ! upper edge, so it needs the present height.
    subroutine place(this)
        class(mouse_view), intent(inout) :: this
        integer(ip) :: size(2)
        call this%window%GetSize(size)
        if (any(size == 0_ip)) return   ! minimized
        this%size = size
        call this%button_text%SetDisplayPosition(20_ip,size(2)-button_height+10_ip)
        call this%status_text%SetDisplayPosition(20_ip,14_ip)
    end subroutine

    logical function on_button(this, position)
        class(mouse_view), intent(in) :: this
        integer(ip), intent(in) :: position(2)
        on_button = position(1) >= 0_ip .and. position(1) < button_width .and. &
                    position(2) >= this%size(2)-button_height .and. position(2) < this%size(2)
    end function

    subroutine show(this, position)
        class(mouse_view), intent(inout) :: this
        integer(ip), intent(in) :: position(2)
        character(120) :: line
        write(line,'(a,i0,a,i0,a,i0,a,i0,2a)') 'Window ', this%size(1), ' x ', this%size(2), &
            '   Mouse ', position(1), ', ', position(2), '   ', trim(this%action)
        call this%status_text%SetInput(trim(line))
        if (this%size(1) > 0_ip) call this%window%Render()
    end subroutine

    subroutine reset(this)
        class(mouse_view), intent(inout) :: this
        type(vtkCamera) :: camera
        call this%renderer%GetActiveCamera(camera)
        call camera%SetFocalPoint(0._rp,0._rp,0._rp)
        call camera%SetPosition(3._rp,2._rp,4._rp)
        call camera%SetViewUp(0._rp,1._rp,0._rp)
        call this%renderer%ResetCamera()
        call camera%Delete()
        this%action = 'Reset view'
    end subroutine
end module

program example_mouse_events
    use vtk_precision_m, only: rp, ip, id
    use ForVtkDisplayHotkeys_m, only: ForVtkEnableDisplayModeHotkeys
    use vtkActor_m, only: vtkActor
    use vtkCellType_m, only: VTK_HEXAHEDRON
    use vtkDataSetMapper_m, only: vtkDataSetMapper
    use vtkPoints_m, only: vtkPoints
    use vtkProperty_m, only: vtkProperty
    use vtkRenderWindowInteractor_m, only: vtkRenderWindowInteractor
    use vtkTextProperty_m, only: vtkTextProperty
    use vtkUnstructuredGrid_m, only: vtkUnstructuredGrid
    use mouse_view_m, only: mouse_view, view_button
    implicit none
    character(22), parameter :: watched(6) = [character(22) :: 'ConfigureEvent', 'MouseMoveEvent', &
        'LeftButtonPressEvent', 'LeftButtonReleaseEvent', 'KeyPressEvent', 'TimerEvent']
    integer, parameter :: x(8) = [-1,1,1,-1,-1,1,1,-1], y(8) = [-1,-1,1,1,-1,-1,1,1], z(8) = [-1,-1,-1,-1,1,1,1,1]
    type(vtkPoints) :: points
    type(vtkUnstructuredGrid) :: grid
    type(vtkDataSetMapper) :: mapper
    type(vtkActor) :: actor
    type(vtkProperty) :: property
    type(vtkTextProperty) :: style
    type(vtkRenderWindowInteractor) :: interactor
    type(mouse_view), target :: view        ! the interactor uses these objects
    type(view_button), target :: button
    character(16) :: option
    integer :: k

    option = ''
    if (command_argument_count() > 0) call get_command_argument(1,option)

    call points%New()
    do k = 1, 8
        if (points%InsertNextPoint(real([x(k),y(k),z(k)],rp)) < 0_id) error stop 'point'
    end do
    call grid%New()
    call grid%SetPoints(points)
    if (grid%InsertNextCell(VTK_HEXAHEDRON,[0_id,1_id,2_id,3_id,4_id,5_id,6_id,7_id]) < 0_id) error stop 'cell'
    call mapper%New()
    call mapper%SetInputData(grid)
    call actor%New()
    call actor%SetMapper(mapper)
    call actor%GetProperty(property)
    call property%SetColor([0.9_rp,0.6_rp,0.2_rp])
    call property%SetEdgeVisibility(.true.)

    call view%renderer%New()
    call view%renderer%AddActor(actor)
    call view%renderer%SetBackground(0.12_rp,0.16_rp,0.22_rp)
    call view%window%New()
    call view%window%SetSize(700,500)
    call view%window%SetWindowName('ForVtk mouse events')
    call view%window%AddRenderer(view%renderer)
    call view%button_text%New()
    call view%button_text%SetInput('[ Reset view ]')
    call view%button_text%GetTextProperty(style)
    call style%SetFontSize(18_ip)
    call style%SetColor([1._rp,1._rp,0.4_rp])
    call view%button_text%ForVtkAddToRenderer(view%renderer)
    call view%status_text%New()
    call view%status_text%GetTextProperty(style)
    call style%SetFontSize(16_ip)
    call view%status_text%ForVtkAddToRenderer(view%renderer)

    call interactor%New()
    call interactor%SetRenderWindow(view%window)
    call interactor%Initialize()
    ! This also selects the "trackball" camera: the box follows the mouse. The
    ! default of VTK is "joystick": the box turns as long as the button is down.
    if (.not. ForVtkEnableDisplayModeHotkeys(interactor,actor)) error stop 'camera control'

    ! passive: the camera takes the moves and the release in a drag, but a passive
    ! observer still sees them.
    do k = 1, size(watched)
        if (interactor%ForVtkAddObserver(trim(watched(k)),view,passive=.true.) == 0_id) error stop 'observer'
    end do
    ! priority 1: before the camera, which has 0.
    button%view => view
    if (interactor%ForVtkAddObserver('LeftButtonPressEvent',button,priority=1._rp) == 0_id) error stop 'button press'
    if (interactor%ForVtkAddObserver('LeftButtonReleaseEvent',button,priority=1._rp) == 0_id) error stop 'button release'

    call view%place()
    call view%reset()
    call view%show([0_ip,0_ip])
    if (option == '--auto') then
        call view%window%SetSize(640,480)
        if (any(view%size /= [640_ip,480_ip])) error stop 'size event'
        if (interactor%CreateOneShotTimer(500_ip) == 0_ip) error stop 'timer'
    end if
    call interactor%Start()
    if (option == '--auto') print *, 'MOUSE_EXAMPLE_PASS'

    call interactor%Delete()
    call view%window%Delete()
    call view%button_text%Delete()
    call view%status_text%Delete()
    call view%renderer%Delete()
    call style%Delete()
    call property%Delete()
    call actor%Delete()
    call mapper%Delete()
    call grid%Delete()
    call points%Delete()
end program
