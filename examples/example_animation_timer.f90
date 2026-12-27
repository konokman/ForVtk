! Plays the time steps of a wave with a repeating timer.
! Keys: space = play or pause, Left and Right = one step, Home = first step, Escape = end.
! example_animation_timer --auto plays for one second and ends.
module wave_player_m
    use vtk_precision_m, only: rp, ip, id
    use vtkDoubleArray_m, only: vtkDoubleArray
    use vtkRenderWindow_m, only: vtkRenderWindow
    use vtkRenderWindowInteractor_m, only: vtkRenderWindowInteractor, ForVtkInteractorObserver
    implicit none
    private
    public :: wave_player, points_per_side

    integer, parameter :: points_per_side = 61
    integer, parameter :: steps = 100
    real(rp), parameter :: steps_per_second = 25._rp

    type, extends(ForVtkInteractorObserver) :: wave_player
        type(vtkDoubleArray) :: height
        type(vtkRenderWindow) :: window
        integer(ip) :: play_timer = 0_ip   ! 0 while the player waits
        integer(ip) :: end_timer = 0_ip
        integer :: step = 0
        integer :: drawn = 0
        real(rp) :: position = 0._rp
        real(rp) :: last_time = 0._rp
    contains
        procedure :: Execute => handle_event
        procedure :: play
        procedure :: pause
        procedure :: show
    end type
contains
    recursive subroutine handle_event(this, interactor, event, timer_id)
        class(wave_player), intent(inout) :: this
        class(vtkRenderWindowInteractor), intent(inout) :: interactor
        character(*), intent(in) :: event
        integer(ip), intent(in) :: timer_id
        real(rp) :: now

        select case (event)
        case ('TimerEvent')
            if (timer_id == this%end_timer) then
                call interactor%TerminateApp()
            else if (timer_id == this%play_timer) then
                ! Late events come together as one event. The measured time keeps
                ! the speed of the animation, also if the drawing is slow.
                now = seconds()
                this%position = this%position + (now-this%last_time)*steps_per_second
                this%last_time = now
                if (int(this%position) /= this%step) call this%show(int(this%position))
            end if
        case ('KeyPressEvent')
            select case (interactor%GetKeySym())
            case ('space')
                if (this%play_timer == 0_ip) then
                    call this%play(interactor)
                else
                    call this%pause(interactor)
                end if
            case ('Left')
                call this%pause(interactor)
                call this%show(this%step-1)
            case ('Right')
                call this%pause(interactor)
                call this%show(this%step+1)
            case ('Home')
                call this%show(0)
            case ('Escape')
                call interactor%TerminateApp()
            end select
        end select
    end subroutine

    subroutine play(this, interactor)
        class(wave_player), intent(inout) :: this
        class(vtkRenderWindowInteractor), intent(inout) :: interactor
        this%last_time = seconds()
        this%play_timer = interactor%CreateRepeatingTimer(20_ip)
        if (this%play_timer == 0_ip) error stop 'timer'
    end subroutine

    subroutine pause(this, interactor)
        class(wave_player), intent(inout) :: this
        class(vtkRenderWindowInteractor), intent(inout) :: interactor
        call interactor%DestroyTimer(this%play_timer)
        this%play_timer = 0_ip
    end subroutine

    ! After the last step the first one comes again.
    subroutine show(this, step)
        class(wave_player), intent(inout) :: this
        integer, intent(in) :: step
        real(rp), parameter :: pi = acos(-1._rp)
        real(rp) :: x, y, phase
        integer :: i, j
        logical :: ok

        this%position = modulo(this%position-real(int(this%position)-step,rp),real(steps,rp))
        this%step = int(this%position)
        phase = 2._rp*pi*real(this%step,rp)/real(steps,rp)
        do j = 1, points_per_side
            y = real(j-1,rp)/real(points_per_side-1,rp)
            do i = 1, points_per_side
                x = real(i-1,rp)/real(points_per_side-1,rp)
                call this%height%SetValue(int((j-1)*points_per_side+i-1,id),sin(4._rp*pi*x-phase)*cos(2._rp*pi*y),ok)
                if (.not. ok) error stop 'height'
            end do
        end do
        call this%height%Modified()
        call this%window%Render()
        this%drawn = this%drawn + 1
    end subroutine

    real(rp) function seconds()
        integer(id) :: count, rate
        call system_clock(count,rate)
        seconds = real(count,rp)/real(rate,rp)
    end function
end module

program example_animation_timer
    use vtk_precision_m, only: rp, ip, id
    use vtkActor_m, only: vtkActor
    use vtkCellType_m, only: VTK_QUAD
    use vtkDataSetMapper_m, only: vtkDataSetMapper
    use vtkPointData_m, only: vtkPointData
    use vtkPoints_m, only: vtkPoints
    use vtkRenderer_m, only: vtkRenderer
    use vtkRenderWindowInteractor_m, only: vtkRenderWindowInteractor
    use vtkUnstructuredGrid_m, only: vtkUnstructuredGrid
    use wave_player_m, only: wave_player, points_per_side
    implicit none
    type(vtkPoints) :: points
    type(vtkUnstructuredGrid) :: grid
    type(vtkPointData) :: point_data
    type(vtkDataSetMapper) :: mapper
    type(vtkActor) :: actor
    type(vtkRenderer) :: renderer
    type(vtkRenderWindowInteractor) :: interactor
    type(wave_player), target :: player   ! the interactor uses this object
    character(16) :: option
    integer(id) :: i, j, n
    logical :: ok

    option = ''
    if (command_argument_count() > 0) call get_command_argument(1,option)
    n = int(points_per_side,id)

    call points%New()
    do j = 0_id, n-1_id
        do i = 0_id, n-1_id
            if (points%InsertNextPoint([real(i,rp),real(j,rp),0._rp]) < 0_id) error stop 'point'
        end do
    end do
    call grid%New()
    call grid%SetPoints(points)
    do j = 0_id, n-2_id
        do i = 0_id, n-2_id
            if (grid%InsertNextCell(VTK_QUAD,[j*n+i, j*n+i+1_id, (j+1_id)*n+i+1_id, (j+1_id)*n+i]) < 0_id) error stop 'cell'
        end do
    end do
    call player%height%New()
    call player%height%SetName('Height')
    call player%height%SetNumberOfTuples(n*n,ok)
    if (.not. ok) error stop 'heights'
    call grid%GetPointData(point_data)
    call point_data%SetScalars(player%height,ok)
    if (.not. ok) error stop 'scalars'

    call mapper%New()
    call mapper%SetInputData(grid)
    call mapper%SetScalarRange(-1._rp,1._rp)
    call actor%New()
    call actor%SetMapper(mapper)
    call renderer%New()
    call renderer%AddActor(actor)
    call renderer%SetBackground(0.12_rp,0.16_rp,0.22_rp)
    call player%window%New()
    call player%window%SetSize(700,700)
    call player%window%SetWindowName('ForVtk animation')
    call player%window%AddRenderer(renderer)

    call interactor%New()
    call interactor%SetRenderWindow(player%window)
    call interactor%Initialize()   ! timers need the window
    call player%show(0)
    if (interactor%ForVtkAddObserver('TimerEvent',player) == 0_id) error stop 'timer observer'
    if (interactor%ForVtkAddObserver('KeyPressEvent',player) == 0_id) error stop 'key observer'
    call player%play(interactor)
    if (option == '--auto') player%end_timer = interactor%CreateOneShotTimer(1000_ip)
    call interactor%Start()

    if (option == '--auto') then
        if (player%step < 10 .or. player%drawn < 3) error stop 'animation'
        print *, 'ANIMATION_TIMER_PASS'
    end if
    call interactor%Delete()   ! this also destroys the timers
    call player%window%Delete()
    call player%height%Delete()
    call renderer%Delete()
    call actor%Delete()
    call mapper%Delete()
    call point_data%Delete()
    call grid%Delete()
    call points%Delete()
end program
