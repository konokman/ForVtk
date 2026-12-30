! Arrows and spheres at points, checked with positions that are known.
program test_glyph
    use, intrinsic :: ieee_arithmetic, only: ieee_value, ieee_quiet_nan
    use iso_c_binding, only: c_associated
    use vtk_precision_m, only: ip, rp, id
    use vtkArrowSource_m, only: vtkArrowSource
    use vtkCellData_m, only: vtkCellData
    use vtkCellDataToPointData_m, only: vtkCellDataToPointData
    use vtkCellType_m, only: VTK_QUAD
    use vtkDataArray_m, only: vtkDataArray
    use vtkDataObject_m, only: FIELD_ASSOCIATION_POINTS, FIELD_ASSOCIATION_CELLS
    use vtkDoubleArray_m, only: vtkDoubleArray
    use vtkGlyph3D_m, only: vtkGlyph3D
    use vtkImageData_m, only: vtkImageData
    use vtkPointData_m, only: vtkPointData
    use vtkPoints_m, only: vtkPoints
    use vtkPolyData_m, only: vtkPolyData
    use vtkSphereSource_m, only: vtkSphereSource
    use vtkUnstructuredGrid_m, only: vtkUnstructuredGrid
    implicit none
    real(rp), parameter :: tol = 1.e-5_rp
    ! General, zero, along -x, along z
    real(rp), parameter :: place(3,4) = reshape([0._rp,0._rp,0._rp, 5._rp,0._rp,0._rp, 0._rp,5._rp,1._rp, &
        -4._rp,2._rp,3._rp],[3,4])
    real(rp), parameter :: speed(3,4) = reshape([1._rp,2._rp,2._rp, 0._rp,0._rp,0._rp, -2._rp,0._rp,0._rp, &
        0._rp,0._rp,0.5_rp],[3,4])
    real(rp), parameter :: load(4) = [1._rp,2._rp,0.5_rp,3._rp]

    call check_empty_objects()
    call check_values()
    call check_sphere_and_arrow()
    call check_arrows()
    call check_spheres()
    call check_cell_vectors()
    call check_image()
    call check_refused()
    print *, 'GLYPH_PASS'
contains
    subroutine check(ok,what)
        logical, intent(in) :: ok
        character(*), intent(in) :: what
        if (ok) return
        print *, 'FAILED: ', what
        error stop 1
    end subroutine

    subroutine fill(array,name,values)
        type(vtkDoubleArray), intent(inout) :: array
        character(*), intent(in) :: name
        real(rp), intent(in) :: values(:,:)
        integer(id) :: i
        call array%New()
        call array%SetName(name)
        call array%SetNumberOfComponents(size(values,1,kind=ip))
        do i = 1_id, size(values,2,kind=id)
            call check(array%InsertNextTuple(values(:,i)) == i-1_id, 'tuple')
        end do
    end subroutine

    subroutine make_points(mesh)
        type(vtkPolyData), intent(inout) :: mesh
        type(vtkPoints) :: points
        type(vtkDoubleArray) :: array
        type(vtkPointData) :: fields
        integer :: i
        call points%New()
        do i = 1, 4
            call check(points%InsertNextPoint(place(:,i)) == i-1, 'point')
        end do
        call mesh%New()
        call mesh%SetPoints(points)
        call mesh%GetPointData(fields)
        call fill(array,'Velocity',speed)
        call check(fields%AddArray(array) >= 0_ip, 'vectors')
        call fill(array,'Load',reshape(load,[1,4]))
        call check(fields%AddArray(array) >= 0_ip, 'scalars')
    end subroutine

    subroutine make_arrow(shape)
        type(vtkPolyData), intent(inout) :: shape
        type(vtkArrowSource) :: arrow
        logical :: ok
        call arrow%New()
        call arrow%Update(ok)
        call check(ok, 'arrow')
        call arrow%GetOutput(shape)
        call arrow%Delete()
    end subroutine

    ! Smallest distance of points first...last of the mesh to x.
    real(rp) function distance(mesh,first,last,x)
        type(vtkPolyData), intent(in) :: mesh
        integer(id), intent(in) :: first, last
        real(rp), intent(in) :: x(3)
        type(vtkPoints) :: points
        real(rp) :: p(3)
        integer(id) :: i
        logical :: ok
        call mesh%GetPoints(points)
        distance = huge(1._rp)
        do i = first, last
            call points%GetPoint(i,p,ok)
            call check(ok, 'output point')
            distance = min(distance,norm2(p-x))
        end do
    end function

    real(rp) function value_of(mesh,name,i)
        type(vtkPolyData), intent(in) :: mesh
        character(*), intent(in) :: name
        integer(id), intent(in) :: i
        type(vtkPointData) :: fields
        type(vtkDataArray) :: array
        call mesh%GetPointData(fields)
        call fields%GetArray(name,array)
        call check(array%GetNumberOfTuples() == mesh%GetNumberOfPoints(), 'array '//name)
        value_of = array%GetComponent(i,0_ip)
    end function

    ! Every call before New is harmless.
    subroutine check_empty_objects()
        type(vtkGlyph3D) :: glyph
        type(vtkArrowSource) :: arrow
        type(vtkSphereSource) :: sphere
        type(vtkPolyData) :: mesh
        real(rp) :: r(2), c(3)
        logical :: ok
        call glyph%SetInputData(mesh)
        call glyph%SetSourceData(mesh)
        call glyph%SetInputArrayToProcess(1_ip,0_ip,0_ip,FIELD_ASSOCIATION_POINTS,'Velocity')
        call glyph%SetScaleFactor(2._rp)
        call glyph%SetRange(1._rp,2._rp)
        call glyph%GetRange(r)
        call glyph%Update(ok)
        call check(.not. ok .and. all(r == 0._rp) .and. glyph%GetScaleFactor() == 0._rp, 'empty glyph')
        call glyph%GetOutput(mesh)
        call check(.not. c_associated(mesh%GetInternalHandle()), 'output of an empty glyph')
        call arrow%InvertOn()
        call arrow%Update(ok)
        call check(.not. ok .and. .not. arrow%GetInvert(), 'empty arrow')
        call sphere%SetCenter(1._rp,2._rp,3._rp)
        call sphere%GetCenter(c)
        call sphere%Update(ok)
        call check(.not. ok .and. all(c == 0._rp), 'empty sphere')
    end subroutine

    subroutine check_values()
        type(vtkGlyph3D) :: g
        type(vtkArrowSource) :: a
        type(vtkSphereSource) :: s
        real(rp) :: r(2), c(3)
        call g%New()
        call g%GetRange(r)
        call check(all(r == [0._rp,1._rp]) .and. g%GetScaleFactor() == 1._rp, 'defaults')
        call check(g%GetScaling() .and. g%GetOrient() .and. .not. g%GetClamping() .and. &
            .not. g%GetGeneratePointIds() .and. .not. g%GetFillCellData(), 'default switches')
        call check(g%GetScaleMode() == 0_ip .and. g%GetColorMode() == 0_ip .and. g%GetVectorMode() == 0_ip .and. &
            g%GetIndexMode() == 0_ip .and. g%GetOutputPointsPrecision() == 2_ip, 'default modes')
        call g%ScalingOff()
        call g%OrientOff()
        call g%ClampingOn()
        call g%GeneratePointIdsOn()
        call g%FillCellDataOn()
        call check(.not. g%GetScaling() .and. .not. g%GetOrient() .and. g%GetClamping() .and. &
            g%GetGeneratePointIds() .and. g%GetFillCellData(), 'switches')
        call g%ScalingOn()
        call g%OrientOn()
        call g%ClampingOff()
        call g%GeneratePointIdsOff()
        call g%FillCellDataOff()
        call check(g%GetScaling() .and. g%GetOrient() .and. .not. g%GetClamping() .and. &
            .not. g%GetGeneratePointIds() .and. .not. g%GetFillCellData(), 'switches back')
        call g%SetScaleModeToScaleByVector()
        call check(g%GetScaleMode() == 1_ip, 'scale by vector')
        call g%SetScaleModeToScaleByVectorComponents()
        call check(g%GetScaleMode() == 2_ip, 'scale by components')
        call g%SetScaleModeToDataScalingOff()
        call check(g%GetScaleMode() == 3_ip, 'scale off')
        call g%SetScaleModeToScaleByScalar()
        call check(g%GetScaleMode() == 0_ip, 'scale by scalar')
        call g%SetColorModeToColorByScalar()
        call check(g%GetColorMode() == 1_ip, 'color by scalar')
        call g%SetColorModeToColorByVector()
        call check(g%GetColorMode() == 2_ip, 'color by vector')
        call g%SetColorModeToColorByScale()
        call check(g%GetColorMode() == 0_ip, 'color by scale')
        call g%SetVectorModeToUseNormal()
        call check(g%GetVectorMode() == 1_ip, 'normal')
        call g%SetVectorModeToVectorRotationOff()
        call check(g%GetVectorMode() == 2_ip, 'rotation off')
        call g%SetVectorModeToUseVector()
        call check(g%GetVectorMode() == 0_ip, 'vector')
        call g%SetIndexModeToScalar()
        call check(g%GetIndexMode() == 1_ip, 'index by scalar')
        call g%SetIndexModeToVector()
        call check(g%GetIndexMode() == 2_ip, 'index by vector')
        call g%SetIndexModeToOff()
        call check(g%GetIndexMode() == 0_ip, 'index off')
        call g%SetRange([2._rp,7._rp])
        call g%GetRange(r)
        call g%SetOutputPointsPrecision(1_ip)
        call check(all(r == [2._rp,7._rp]) .and. g%GetOutputPointsPrecision() == 1_ip, 'range')

        call a%New()
        call check(abs(a%GetTipLength()-0.35_rp) < tol .and. abs(a%GetTipRadius()-0.1_rp) < tol .and. &
            abs(a%GetShaftRadius()-0.03_rp) < tol .and. a%GetTipResolution() == 6_ip .and. &
            a%GetShaftResolution() == 6_ip .and. .not. a%GetInvert() .and. a%GetArrowOrigin() == 0_ip, 'arrow defaults')
        call a%SetTipLength(2._rp)
        call a%SetTipResolution(500_ip)
        call a%SetShaftResolution(1_ip)
        call a%SetArrowOriginToCenter()
        call check(a%GetTipLength() == 1._rp .and. a%GetTipResolution() == 128_ip .and. &
            a%GetShaftResolution() == 3_ip .and. a%GetArrowOrigin() == 1_ip, 'arrow limits')
        call a%SetArrowOriginToDefault()
        call check(a%GetArrowOrigin() == 0_ip, 'arrow origin')

        call s%New()
        call s%GetCenter(c)
        call check(s%GetRadius() == 0.5_rp .and. all(c == 0._rp) .and. s%GetThetaResolution() == 8_ip .and. &
            s%GetPhiResolution() == 8_ip .and. s%GetStartTheta() == 0._rp .and. s%GetEndTheta() == 360._rp .and. &
            s%GetStartPhi() == 0._rp .and. s%GetEndPhi() == 180._rp .and. s%GetGenerateNormals() .and. &
            .not. s%GetLatLongTessellation() .and. s%GetOutputPointsPrecision() == 0_ip, 'sphere defaults')
        call s%SetThetaResolution(1_ip)
        call s%SetRadius(-1._rp)
        call check(s%GetThetaResolution() == 3_ip .and. s%GetRadius() == 0._rp, 'sphere limits')
    end subroutine

    subroutine check_sphere_and_arrow()
        type(vtkSphereSource) :: sphere
        type(vtkArrowSource) :: arrow
        type(vtkPolyData) :: mesh
        type(vtkPoints) :: points
        real(rp), parameter :: center(3) = [1._rp,-2._rp,4._rp]
        real(rp) :: p(3)
        integer(id) :: i
        logical :: ok
        call sphere%New()
        call sphere%SetCenter(center)
        call sphere%SetRadius(3._rp)
        call sphere%SetThetaResolution(12_ip)
        call sphere%SetPhiResolution(9_ip)
        call sphere%SetOutputPointsPrecision(1_ip)
        call sphere%Update(ok)
        call check(ok, 'sphere')
        call sphere%GetOutput(mesh)
        call sphere%Delete()
        ! Two poles and seven rings, all triangles.
        call check(mesh%GetNumberOfPoints() == 2_id+12_id*7_id .and. mesh%GetNumberOfCells() == 2_id*12_id*7_id, 'sphere size')
        call mesh%GetPoints(points)
        do i = 0_id, mesh%GetNumberOfPoints()-1_id
            call points%GetPoint(i,p,ok)
            call check(ok .and. abs(norm2(p-center)-3._rp) < 1.e-12_rp, 'sphere radius')
        end do
        call arrow%New()
        call arrow%Update()
        call arrow%GetOutput(mesh)
        i = mesh%GetNumberOfPoints()-1_id
        call check(distance(mesh,0_id,i,[1._rp,0._rp,0._rp]) < tol, 'arrow tip')
        call arrow%SetArrowOriginToCenter()
        call arrow%Update()
        call check(distance(mesh,0_id,i,[0.5_rp,0._rp,0._rp]) < tol, 'centered arrow in the same output')
    end subroutine

    ! The tip of each arrow is at the point plus factor times the vector.
    subroutine check_arrows()
        type(vtkGlyph3D) :: glyph
        type(vtkPolyData) :: mesh, shape, output
        real(rp), parameter :: factor = 0.5_rp
        integer(id) :: each, i
        logical :: ok
        call make_points(mesh)
        call make_arrow(shape)
        each = shape%GetNumberOfPoints()
        call glyph%New()
        call glyph%SetInputData(mesh)
        call glyph%SetSourceData(shape)
        call mesh%Delete()
        call shape%Delete()
        call glyph%SetInputArrayToProcess(1_ip,0_ip,0_ip,FIELD_ASSOCIATION_POINTS,'Velocity')
        call glyph%SetScaleModeToScaleByVector()
        call glyph%SetColorModeToColorByVector()
        call glyph%SetScaleFactor(factor)
        call glyph%GeneratePointIdsOn()
        call glyph%Update(ok)
        call check(ok, 'arrows')
        call glyph%GetOutput(output)
        call check(output%GetNumberOfPoints() == 4_id*each, 'number of arrow points')
        do i = 1_id, 4_id
            call check(distance(output,(i-1)*each,i*each-1,place(:,i)+factor*speed(:,i)) < tol, 'arrow tip at the vector')
            call check(abs(value_of(output,'VectorMagnitude',(i-1)*each)-norm2(speed(:,i))) < tol, 'color')
            call check(nint(value_of(output,'InputPointIds',i*each-1),id) == i-1_id, 'point id')
        end do
        ! A zero vector: all points of the arrow are at the input point.
        do i = each, 2_id*each-1_id
            call check(distance(output,i,i,place(:,2)) < tol, 'zero vector')
        end do
        ! The same length for all.
        call glyph%SetScaleModeToDataScalingOff()
        call glyph%Update(ok)
        call check(ok, 'fixed length')
        do i = 1_id, 4_id
            if (i == 2_id) cycle
            call check(distance(output,(i-1)*each,i*each-1,place(:,i)+factor*speed(:,i)/norm2(speed(:,i))) < tol, 'direction')
        end do
        call glyph%Delete()
        call check(output%GetNumberOfPoints() == 4_id*each, 'output lifetime')
    end subroutine

    ! The diameter follows the scalar, the color another array.
    subroutine check_spheres()
        type(vtkGlyph3D) :: glyph
        type(vtkSphereSource) :: sphere
        type(vtkPolyData) :: mesh, shape, output
        integer(id) :: each, i
        logical :: ok
        call make_points(mesh)
        call sphere%New()
        call sphere%Update()
        call sphere%GetOutput(shape)
        each = shape%GetNumberOfPoints()
        call glyph%New()
        call glyph%SetInputData(mesh)
        call glyph%SetSourceData(0_ip,shape)
        call glyph%SetInputArrayToProcess(0_ip,0_ip,0_ip,FIELD_ASSOCIATION_POINTS,'Load')
        call glyph%SetScaleFactor(2._rp)
        call glyph%Update(ok)
        call check(ok, 'spheres')
        call glyph%GetOutput(output)
        do i = 1_id, 4_id
            call check(distance(output,(i-1)*each,i*each-1,place(:,i)+[0._rp,0._rp,load(i)]) < tol, 'sphere pole')
            call check(abs(value_of(output,'Load',(i-1)*each)-load(i)) < tol, 'sphere color')
        end do
        ! Clamping: 1 to 3 becomes 0 to 1.
        call glyph%ClampingOn()
        call glyph%SetRange(1._rp,3._rp)
        call glyph%Update()
        call check(distance(output,each,2_id*each-1_id,place(:,2)+[0._rp,0._rp,0.5_rp]) < tol, 'clamped size')
        call check(distance(output,3_id*each,4_id*each-1_id,place(:,4)+[0._rp,0._rp,1._rp]) < tol, 'upper limit')
    end subroutine

    ! Vectors of cells go through vtkCellDataToPointData. A uniform field stays as it is.
    subroutine check_cell_vectors()
        type(vtkUnstructuredGrid) :: grid, converted
        type(vtkPoints) :: points
        type(vtkDoubleArray) :: flux
        type(vtkCellData) :: fields
        type(vtkCellDataToPointData) :: convert
        type(vtkGlyph3D) :: glyph
        type(vtkPolyData) :: shape, output
        real(rp), parameter :: vector(3) = [0._rp,-3._rp,4._rp]
        integer(id) :: each, i
        integer :: x, y
        logical :: ok
        call points%New()
        do y = 0, 1
            do x = 0, 2
                call check(points%InsertNextPoint(real([x,y,0],rp)) >= 0_id, 'grid point')
            end do
        end do
        call grid%New()
        call grid%SetPoints(points)
        call check(grid%InsertNextCell(VTK_QUAD,[0_id,1_id,4_id,3_id]) == 0_id, 'cell 1')
        call check(grid%InsertNextCell(VTK_QUAD,[1_id,2_id,5_id,4_id]) == 1_id, 'cell 2')
        call fill(flux,'Flux',spread(vector,2,2))
        call grid%GetCellData(fields)
        call check(fields%AddArray(flux) >= 0_ip, 'flux')
        call make_arrow(shape)
        each = shape%GetNumberOfPoints()
        call glyph%New()
        call glyph%SetSourceData(shape)
        call glyph%SetScaleModeToScaleByVector()
        call glyph%SetInputData(grid)
        call glyph%SetInputArrayToProcess(1_ip,0_ip,0_ip,FIELD_ASSOCIATION_CELLS,'Flux')
        call glyph%Update(ok)
        call check(.not. ok, 'cell array without conversion')
        call convert%New()
        call convert%SetInputData(grid)
        call convert%Update()
        call convert%GetOutput(converted)
        call glyph%SetInputData(converted)
        call glyph%SetInputArrayToProcess(1_ip,0_ip,0_ip,FIELD_ASSOCIATION_POINTS,'Flux')
        call glyph%Update(ok)
        call check(ok, 'converted cell array')
        call glyph%GetOutput(output)
        call check(output%GetNumberOfPoints() == 6_id*each, 'arrows of the cells')
        i = 4_id
        call check(distance(output,i*each,(i+1)*each-1_id,[1._rp,1._rp,0._rp]+vector) < tol, 'cell vector')
    end subroutine

    ! Another type of input, without arrays: every point gets the source as it is.
    subroutine check_image()
        type(vtkImageData) :: image
        type(vtkGlyph3D) :: glyph
        type(vtkPolyData) :: shape, output
        integer(id) :: each
        logical :: ok
        call image%New()
        call image%SetDimensions([3_ip,2_ip,2_ip])
        call make_arrow(shape)
        each = shape%GetNumberOfPoints()
        call glyph%New()
        call glyph%SetInputData(image)
        call glyph%SetSourceData(shape)
        call glyph%Update(ok)
        call check(ok, 'image')
        call glyph%GetOutput(output)
        call check(output%GetNumberOfPoints() == 12_id*each, 'arrows of the image')
        call check(distance(output,11_id*each,12_id*each-1_id,[3._rp,1._rp,1._rp]) < tol, 'last point of the image')
    end subroutine

    subroutine check_refused()
        type(vtkGlyph3D) :: glyph
        type(vtkPolyData) :: mesh, shape, output, hollow
        type(vtkArrowSource) :: arrow
        logical :: ok
        call make_points(mesh)
        call make_arrow(shape)
        call glyph%New()
        call glyph%SetInputData(mesh)
        call glyph%SetSourceData(shape)
        call glyph%SetInputArrayToProcess(1_ip,0_ip,0_ip,FIELD_ASSOCIATION_POINTS,'Speed')
        call glyph%Update(ok)
        call check(.not. ok, 'unknown array')
        call glyph%GetOutput(output)
        call check(output%GetNumberOfPoints() == 0_id, 'output of an unknown array')
        call glyph%SetInputArrayToProcess(1_ip,0_ip,0_ip,FIELD_ASSOCIATION_POINTS,'Velocity')
        call glyph%SetScaleFactor(ieee_value(1._rp,ieee_quiet_nan))
        call glyph%Update(ok)
        call check(.not. ok, 'NaN factor')
        call glyph%SetScaleFactor(1._rp)
        call arrow%New()
        call arrow%GetOutput(hollow)
        call glyph%SetSourceData(hollow)
        call glyph%Update(ok)
        call check(.not. ok, 'source before its Update')
        call arrow%Update()
        call glyph%Update(ok)
        call check(ok .and. output%GetNumberOfPoints() == 4_id*shape%GetNumberOfPoints(), 'after the errors')
    end subroutine
end program
