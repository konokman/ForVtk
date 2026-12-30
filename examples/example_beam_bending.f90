! A bent beam of quadratic elements: strain and von Mises stress from the displacement,
! the deformed shape with its curved sides, and the original shape. The displacement is
! the exact solution of pure bending. Writes beam_bending.png without a window.
program example_beam_bending
    use vtk_precision_m, only: rp, ip, id
    use vtkActor_m, only: vtkActor
    use vtkArrayCalculator_m, only: vtkArrayCalculator
    use vtkCamera_m, only: vtkCamera
    use vtkCellType_m, only: VTK_QUADRATIC_HEXAHEDRON
    use vtkDataObject_m, only: FIELD_ASSOCIATION_POINTS
    use vtkDataSetSurfaceFilter_m, only: vtkDataSetSurfaceFilter
    use vtkDoubleArray_m, only: vtkDoubleArray
    use vtkGradientFilter_m, only: vtkGradientFilter
    use vtkImageData_m, only: vtkImageData
    use vtkLookupTable_m, only: vtkLookupTable
    use vtkPNGWriter_m, only: vtkPNGWriter
    use vtkPointData_m, only: vtkPointData
    use vtkPoints_m, only: vtkPoints
    use vtkPolyData_m, only: vtkPolyData
    use vtkPolyDataMapper_m, only: vtkPolyDataMapper
    use vtkProperty_m, only: vtkProperty
    use vtkRenderer_m, only: vtkRenderer
    use vtkRenderWindow_m, only: vtkRenderWindow
    use vtkScalarBarActor_m, only: vtkScalarBarActor
    use vtkUnstructuredGrid_m, only: vtkUnstructuredGrid
    use vtkWarpVector_m, only: vtkWarpVector
    use vtkWindowToImageFilter_m, only: vtkWindowToImageFilter
    implicit none
    ! mm, N, MPa: 3 elements along x, height 10, width 8
    integer, parameter :: elements = 3
    real(rp), parameter :: length = 90._rp, height = 10._rp, width = 8._rp
    real(rp), parameter :: young = 210000._rp, poisson = 0.3_rp, curvature = 2.e-4_rp
    real(rp), parameter :: largest = young*curvature*height/2
    ! Places of the 20 points of an element in half steps, in the order of VTK
    integer, parameter :: place(3,20) = reshape([0,0,0, 2,0,0, 2,2,0, 0,2,0, 0,0,2, 2,0,2, 2,2,2, 0,2,2, &
        1,0,0, 2,1,0, 1,2,0, 0,1,0, 1,0,2, 2,1,2, 1,2,2, 0,1,2, 0,0,1, 2,0,1, 2,2,1, 0,2,1],[3,20])
    ! Components of the gradient of the displacement (ux,uy,uz)
    character(2), parameter :: names(0:8) = ['xx','xy','xz','yx','yy','yz','zx','zy','zz']
    type(vtkPoints) :: points
    type(vtkDoubleArray) :: displacement
    type(vtkPointData) :: fields
    type(vtkUnstructuredGrid) :: grid, strained
    type(vtkGradientFilter) :: gradient
    type(vtkArrayCalculator) :: calculator
    type(vtkWarpVector) :: warp
    type(vtkPolyData) :: first, skin, stressed, bent
    type(vtkLookupTable) :: colors
    type(vtkActor) :: bent_actor, first_actor
    type(vtkPolyDataMapper) :: bent_mapper, first_mapper
    type(vtkProperty) :: property
    type(vtkScalarBarActor) :: bar
    type(vtkCamera) :: camera
    type(vtkRenderer) :: renderer
    type(vtkRenderWindow) :: window
    type(vtkWindowToImageFilter) :: picture
    type(vtkImageData) :: image
    type(vtkPNGWriter) :: writer
    integer(id) :: number(0:2*elements,0:2,0:2), cell(20)
    character(16) :: factor
    real(rp) :: x, y, z
    integer :: e, i, k, step(3)
    logical :: ok

    call points%New()
    call displacement%New()
    call displacement%SetName('Displacement')
    call displacement%SetNumberOfComponents(3_ip)
    call grid%New()
    call grid%SetPoints(points)
    number = -1_id
    do e = 0, elements-1
        do i = 1, 20
            step = place(:,i)+[2*e,0,0]
            if (number(step(1),step(2),step(3)) < 0_id) then
                x = length*step(1)/(2*elements)
                y = height*(step(2)-1)/2
                z = width*(step(3)-1)/2
                number(step(1),step(2),step(3)) = points%InsertNextPoint([x,y,z])
                if (displacement%InsertNextTuple([curvature*x*y, &
                    -curvature/2*(x*x+poisson*(y*y-z*z)), -curvature*poisson*y*z]) < 0_id) error stop 'displacement'
            end if
            cell(i) = number(step(1),step(2),step(3))
        end do
        if (grid%InsertNextCell(VTK_QUADRATIC_HEXAHEDRON,cell) < 0_id) error stop 'cell'
    end do
    call grid%GetPointData(fields)
    if (fields%AddArray(displacement) < 0_ip) error stop 'array'

    ! Strain is the symmetric part of the gradient. Its von Mises value times
    ! E/(1+nu) is the stress of an isotropic elastic material.
    call gradient%New()
    call gradient%SetInputData(grid)
    call gradient%SetInputScalars(FIELD_ASSOCIATION_POINTS,'Displacement')
    call gradient%Update()
    call gradient%GetOutput(strained)
    ! The stress is computed on the fine surface. Values between the points would be less
    ! exact, because the von Mises stress is not a polynomial.
    call make_surface(strained,4_ip,skin)
    call calculator%New()
    call calculator%SetInputData(skin)
    do k = 0, 8
        call calculator%AddScalarVariable(names(k),'Gradients',int(k,ip))
    end do
    write(factor,'(es16.9)') young/(1._rp+poisson)
    call calculator%SetFunction('sqrt(0.5*((xx-yy)^2+(yy-zz)^2+(zz-xx)^2)' // &
        '+0.75*((xy+yx)^2+(yz+zy)^2+(zx+xz)^2))*' // trim(adjustl(factor)))
    call calculator%SetResultArrayName('Mises stress')
    call calculator%Update(ok)
    if (.not. ok) error stop 'stress'
    call calculator%GetOutput(stressed)
    call check_stress()

    ! The displacement 15 times larger, so that it can be seen.
    call warp%New()
    call warp%SetInputData(stressed)
    call warp%SetInputArrayToProcess(0_ip,0_ip,0_ip,FIELD_ASSOCIATION_POINTS,'Displacement')
    call warp%SetScaleFactor(15._rp)
    call warp%Update(ok)
    if (.not. ok) error stop 'deformed beam'
    call warp%GetOutput(bent)

    call colors%New()
    call colors%SetHueRange(0.667_rp,0._rp)       ! blue to red
    call colors%SetRange(0._rp,largest)
    call colors%Build()
    call renderer%New()
    call show(bent,bent_mapper,bent_actor)
    call bent_mapper%InterpolateScalarsBeforeMappingOn()
    call bent_mapper%SetLookupTable(colors)
    call bent_mapper%SetScalarRange(0._rp,largest)
    call bent_mapper%SetScalarModeToUsePointFieldData()
    call bent_mapper%SelectColorArray('Mises stress')
    call make_surface(grid,1_ip,first)
    call show(first,first_mapper,first_actor)
    call first_mapper%ScalarVisibilityOff()
    call first_actor%GetProperty(property)
    call property%SetOpacity(0.25_rp)
    call bar%New()
    call bar%SetLookupTable(colors)
    call bar%SetTitle('Mises (MPa)')
    call renderer%AddActor2D(bar)

    call renderer%SetBackground(0.12_rp,0.16_rp,0.22_rp)
    call window%New()
    call window%SetOffScreenRendering(.true.)
    call window%SetSize(1000_ip,600_ip)
    call window%AddRenderer(renderer)
    call renderer%GetActiveCamera(camera)
    call camera%Azimuth(-20._rp)
    call camera%Elevation(20._rp)
    call renderer%ResetCamera()
    call picture%New()
    call picture%SetInput(window)
    call picture%Update(ok)
    if (.not. ok) error stop 'no picture'
    call picture%GetOutput(image)
    call writer%New()
    call writer%SetFileName('beam_bending.png')
    call writer%SetInputData(image)
    if (writer%Write() /= 1_ip) error stop 'cannot write the file'
    print *, 'BEAM_BENDING_EXAMPLE_PASS'
contains
    subroutine make_surface(data,level,shape)
        type(vtkUnstructuredGrid), intent(in) :: data
        integer(ip), intent(in) :: level
        type(vtkPolyData), intent(inout) :: shape
        type(vtkDataSetSurfaceFilter) :: surface
        logical :: done
        call surface%New()
        call surface%SetInputData(data)
        call surface%SetNonlinearSubdivisionLevel(level)
        call surface%Update(done)
        if (.not. done) error stop 'surface'
        call surface%GetOutput(shape)
    end subroutine

    subroutine show(shape,mapper,actor)
        type(vtkPolyData), intent(in) :: shape
        type(vtkPolyDataMapper), intent(inout) :: mapper
        type(vtkActor), intent(inout) :: actor
        call mapper%New()
        call mapper%SetInputData(shape)
        call actor%New()
        call actor%SetMapper(mapper)
        call renderer%AddActor(actor)
    end subroutine

    ! The exact stress is E*curvature*y in the direction x.
    subroutine check_stress()
        type(vtkDoubleArray) :: stress
        type(vtkPoints) :: places
        real(rp) :: value(1), p(3)
        integer(id) :: n
        logical :: found
        call stressed%GetPointData(fields)
        call fields%GetArray('Mises stress',stress)
        call stressed%GetPoints(places)
        do n = 0_id, stressed%GetNumberOfPoints()-1_id
            call stress%GetTuple(n,value,found)
            if (found) call places%GetPoint(n,p,found)
            if (.not. found) error stop 'no stress'
            if (abs(value(1)-young*curvature*abs(p(2))) > 1.e-6_rp*largest) error stop 'wrong stress'
        end do
    end subroutine
end program
