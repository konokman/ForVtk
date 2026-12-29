! Selects the trackball camera: the box follows the mouse and stands still with it.
! Left button: turn, with Shift: move. Right button and wheel: zoom. Key q: end.
! example_camera_style --auto ends after half a second.
module stop_timer_m
    use vtk_precision_m, only: ip
    use vtkRenderWindowInteractor_m, only: vtkRenderWindowInteractor, ForVtkInteractorObserver
    implicit none
    private
    public :: stop_timer

    type, extends(ForVtkInteractorObserver) :: stop_timer
    contains
        procedure :: Execute => stop_program
    end type
contains
    subroutine stop_program(this, interactor, event, timer_id)
        class(stop_timer), intent(inout) :: this
        class(vtkRenderWindowInteractor), intent(inout) :: interactor
        character(*), intent(in) :: event
        integer(ip), intent(in) :: timer_id
        if (event == 'TimerEvent' .and. timer_id > 0_ip) call interactor%TerminateApp()
    end subroutine
end module

program example_camera_style
    use vtk_precision_m, only: rp, ip, id
    use vtkActor_m, only: vtkActor
    use vtkCellType_m, only: VTK_HEXAHEDRON
    use vtkDataSetMapper_m, only: vtkDataSetMapper
    use vtkInteractorStyleTrackballCamera_m, only: vtkInteractorStyleTrackballCamera
    use vtkPoints_m, only: vtkPoints
    use vtkRenderer_m, only: vtkRenderer
    use vtkRenderWindow_m, only: vtkRenderWindow
    use vtkRenderWindowInteractor_m, only: vtkRenderWindowInteractor
    use vtkUnstructuredGrid_m, only: vtkUnstructuredGrid
    use stop_timer_m, only: stop_timer
    implicit none
    integer, parameter :: x(8) = [-1,1,1,-1,-1,1,1,-1], y(8) = [-1,-1,1,1,-1,-1,1,1], z(8) = [-1,-1,-1,-1,1,1,1,1]
    type(vtkPoints) :: points
    type(vtkUnstructuredGrid) :: grid
    type(vtkDataSetMapper) :: mapper
    type(vtkActor) :: actor
    type(vtkRenderer) :: renderer
    type(vtkRenderWindow) :: window
    type(vtkRenderWindowInteractor) :: interactor
    type(vtkInteractorStyleTrackballCamera) :: style
    type(stop_timer), target :: clock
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
    call renderer%New()
    call renderer%AddActor(actor)
    call renderer%SetBackground(0.12_rp,0.16_rp,0.22_rp)
    call window%New()
    call window%SetSize(700,500)
    call window%SetWindowName('ForVtk camera style')
    call window%AddRenderer(renderer)

    call interactor%New()
    call interactor%SetRenderWindow(window)
    call style%New()
    call style%SetMotionFactor(6._rp)            ! slower than the default of 10
    call interactor%SetInteractorStyle(style)
    call style%Delete()                          ! the interactor keeps its own reference
    call interactor%Initialize()
    call window%Render()

    if (option == '--auto') then
        if (interactor%ForVtkAddObserver('TimerEvent',clock) == 0_id) error stop 'observer'
        if (interactor%CreateOneShotTimer(500_ip) == 0_ip) error stop 'timer'
    end if
    call interactor%Start()
    if (option == '--auto') print *, 'CAMERA_STYLE_EXAMPLE_PASS'

    call interactor%Delete()
    call window%Delete()
    call renderer%Delete()
    call actor%Delete()
    call mapper%Delete()
    call grid%Delete()
    call points%Delete()
end program
