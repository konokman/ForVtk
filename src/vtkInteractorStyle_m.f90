module vtkInteractorStyle_m
    use vtkObjectHandle_m, only: vtkObjectHandle
    implicit none
    private
    public :: vtkInteractorStyle

    ! The base of the camera controls for vtkRenderWindowInteractor%SetInteractorStyle.
    type, abstract, extends(vtkObjectHandle) :: vtkInteractorStyle
    end type
end module
