! Gradient, threshold, streamlines and cell centers for the four types of grids.
program test_structured_grids
    use iso_c_binding, only: c_associated
    use vtk_precision_m, only: ip, rp, id
    use vtkArrowSource_m, only: vtkArrowSource
    use vtkCellCenters_m, only: vtkCellCenters
    use vtkCellData_m, only: vtkCellData
    use vtkCellType_m, only: VTK_HEXAHEDRON, VTK_POLY_LINE
    use vtkDataObject_m, only: FIELD_ASSOCIATION_POINTS, FIELD_ASSOCIATION_CELLS
    use vtkDoubleArray_m, only: vtkDoubleArray
    use vtkGlyph3D_m, only: vtkGlyph3D
    use vtkGradientFilter_m, only: vtkGradientFilter
    use vtkImageData_m, only: vtkImageData
    use vtkPointData_m, only: vtkPointData
    use vtkPoints_m, only: vtkPoints
    use vtkPolyData_m, only: vtkPolyData
    use vtkRectilinearGrid_m, only: vtkRectilinearGrid
    use vtkStreamSurface_m, only: vtkStreamSurface
    use vtkStreamTracer_m, only: vtkStreamTracer
    use vtkStructuredGrid_m, only: vtkStructuredGrid
    use vtkThreshold_m, only: vtkThreshold
    use vtkUnstructuredGrid_m, only: vtkUnstructuredGrid
    implicit none
    integer(ip), parameter :: n(3) = [6_ip,5_ip,4_ip]
    integer(id), parameter :: np = 120_id, nc = 60_id
    real(rp), parameter :: h(3) = [0.5_rp,0.4_rp,0.25_rp]
    ! du(i)/dx(j) in the order of VTK
    real(rp), parameter :: slope(9) = [2._rp,-3._rp,0.5_rp,-1._rp,4._rp,1._rp,0.25_rp,1._rp,-2._rp]
    type(vtkImageData) :: image
    type(vtkRectilinearGrid) :: rectilinear
    type(vtkStructuredGrid) :: structured
    type(vtkUnstructuredGrid) :: unstructured
    type(vtkDoubleArray) :: velocity, cell_velocity

    call check_empty_objects()
    call make_grids()
    call check_gradient()
    call check_threshold()
    call check_streamlines()
    call check_centers()
    print *, 'STRUCTURED_GRIDS_PASS'
contains
    subroutine check(ok,what)
        logical, intent(in) :: ok
        character(*), intent(in) :: what
        if (ok) return
        print *, 'FAILED: ', what
        error stop 1
    end subroutine

    pure function place(i) result(p)
        integer(id), intent(in) :: i
        real(rp) :: p(3)
        p = h*[mod(i,6_id),mod(i/6_id,5_id),i/30_id]
    end function

    pure function center(i) result(p)
        integer(id), intent(in) :: i
        real(rp) :: p(3)
        p = h*(0.5_rp+[mod(i,5_id),mod(i/5_id,4_id),i/20_id])
    end function

    pure function field(p) result(v)
        real(rp), intent(in) :: p(3)
        real(rp) :: v(3)
        v = [1._rp,0._rp,0._rp]+matmul(transpose(reshape(slope,[3,3])),p)
    end function

    ! The same block of cells in four types, with the vectors at the points and cells.
    subroutine make_grids()
        type(vtkPoints) :: points
        type(vtkDoubleArray) :: x(3)
        integer(id) :: i
        integer(ip) :: a, b, c, d
        logical :: ok
        call velocity%New()
        call velocity%SetName('Velocity')
        call velocity%SetNumberOfComponents(3_ip)
        call points%New()
        do i = 0_id, np-1_id
            call check(points%InsertNextPoint(place(i)) == i, 'point')
            call check(velocity%InsertNextTuple(field(place(i))) == i, 'vector')
        end do
        call cell_velocity%New()
        call cell_velocity%SetName('Velocity')
        call cell_velocity%SetNumberOfComponents(3_ip)
        do i = 0_id, nc-1_id
            call check(cell_velocity%InsertNextTuple(field(center(i))) == i, 'cell vector')
        end do
        do d = 1_ip, 3_ip
            call x(d)%New()
            call x(d)%SetNumberOfTuples(int(n(d),id),ok)
            do a = 0_ip, n(d)-1_ip
                call x(d)%SetValue(int(a,id),h(d)*a,ok)
                call check(ok, 'coordinate')
            end do
        end do
        call image%New()
        call image%SetDimensions(n)
        call image%SetSpacing(h)
        call rectilinear%New()
        call rectilinear%SetDimensions(n)
        call rectilinear%SetXCoordinates(x(1))
        call rectilinear%SetYCoordinates(x(2))
        call rectilinear%SetZCoordinates(x(3))
        call structured%New()
        call structured%SetDimensions(n)
        call structured%SetPoints(points)
        call unstructured%New()
        call unstructured%SetPoints(points)
        do c = 0_ip, n(3)-2_ip
            do b = 0_ip, n(2)-2_ip
                do a = 0_ip, n(1)-2_ip
                    i = a+6_id*(b+5_id*c)
                    call check(unstructured%InsertNextCell(VTK_HEXAHEDRON, &
                        i+[0_id,1_id,7_id,6_id,30_id,31_id,37_id,36_id]) >= 0_id, 'cell')
                end do
            end do
        end do
        call add_fields(1)
        call add_fields(2)
        call add_fields(3)
        call add_fields(4)
    end subroutine

    subroutine add_fields(kind)
        integer, intent(in) :: kind
        type(vtkPointData) :: p
        type(vtkCellData) :: c
        select case (kind)
        case (1)
            call image%GetPointData(p)
            call image%GetCellData(c)
        case (2)
            call rectilinear%GetPointData(p)
            call rectilinear%GetCellData(c)
        case (3)
            call structured%GetPointData(p)
            call structured%GetCellData(c)
        case (4)
            call unstructured%GetPointData(p)
            call unstructured%GetCellData(c)
        end select
        call check(p%AddArray(velocity) >= 0_ip .and. c%AddArray(cell_velocity) >= 0_ip, 'arrays')
    end subroutine

    ! One filter object for all types. The output has the type of the input.
    subroutine check_gradient()
        type(vtkGradientFilter) :: filter
        type(vtkImageData) :: out1
        type(vtkRectilinearGrid) :: out2
        type(vtkStructuredGrid) :: out3
        type(vtkUnstructuredGrid) :: out4
        type(vtkPointData) :: p
        type(vtkDoubleArray) :: g
        integer(ip) :: dims(3)
        integer(id) :: i
        integer :: kind
        real(rp) :: v(9), error
        logical :: ok, has(4)
        call filter%New()
        call filter%SetInputScalars(FIELD_ASSOCIATION_POINTS,'Velocity')
        call filter%SetResultArrayName('Slope')
        do kind = 1, 4
            select case (kind)
            case (1)
                call filter%SetInputData(image)
            case (2)
                call filter%SetInputData(rectilinear)
            case (3)
                call filter%SetInputData(structured)
            case (4)
                call filter%SetInputData(unstructured)
            end select
            call filter%Update(ok)
            call check(ok, 'gradient')
            call filter%GetOutput(out1)
            call filter%GetOutput(out2)
            call filter%GetOutput(out3)
            call filter%GetOutput(out4)
            has = [c_associated(out1%GetInternalHandle()),c_associated(out2%GetInternalHandle()), &
                   c_associated(out3%GetInternalHandle()),c_associated(out4%GetInternalHandle())]
            call check(has(kind) .and. count(has) == 1, 'type of the output')
            dims = n
            if (kind == 1) then
                call out1%GetPointData(p)
                call out1%GetDimensions(dims)
            else if (kind == 2) then
                call out2%GetPointData(p)
                call out2%GetDimensions(dims)
            else if (kind == 3) then
                call out3%GetPointData(p)
                call out3%GetDimensions(dims)
            else
                call out4%GetPointData(p)
            end if
            call check(all(dims == n), 'dimensions')
            call p%GetArray('Slope',g)
            call check(g%GetNumberOfTuples() == np .and. g%GetNumberOfComponents() == 9_ip, 'size of the gradient')
            error = 0._rp
            do i = 0_id, np-1_id
                call g%GetTuple(i,v,ok)
                call check(ok, 'gradient value')
                error = max(error,maxval(abs(v-slope)))
            end do
            call check(error < 1.e-12_rp, 'gradient of a linear field')
        end do
        call filter%SetInputScalars(FIELD_ASSOCIATION_POINTS,'Absent')
        call filter%Update(ok)
        call check(.not. ok, 'absent array')
    end subroutine

    subroutine check_threshold()
        type(vtkThreshold) :: filter
        type(vtkUnstructuredGrid) :: output
        type(vtkCellData) :: c
        type(vtkDoubleArray) :: values
        integer(id) :: i, expected, next
        integer :: kind
        real(rp) :: v(3)
        logical :: ok
        expected = 0_id
        do i = 0_id, nc-1_id
            v = field(center(i))
            if (v(1) >= 0._rp .and. v(1) <= 2._rp) expected = expected+1_id
        end do
        call check(expected > 0_id .and. expected < nc, 'useful range')
        call filter%New()
        call filter%SetInputArrayToProcess(0_ip,0_ip,0_ip,FIELD_ASSOCIATION_CELLS,'Velocity')
        call filter%SetSelectedComponent(0_ip)
        call filter%SetLowerThreshold(0._rp)
        call filter%SetUpperThreshold(2._rp)
        do kind = 1, 4
            select case (kind)
            case (1)
                call filter%SetInputData(image)
            case (2)
                call filter%SetInputData(rectilinear)
            case (3)
                call filter%SetInputData(structured)
            case (4)
                call filter%SetInputData(unstructured)
            end select
            call filter%Update(ok)
            call check(ok, 'threshold')
            call filter%GetOutput(output)
            call check(output%GetNumberOfCells() == expected, 'number of cells')
            call output%GetCellData(c)
            call c%GetArray('Velocity',values)
            next = 0_id
            do i = 0_id, nc-1_id
                v = field(center(i))
                if (v(1) < 0._rp .or. v(1) > 2._rp) cycle
                call values%GetTuple(next,v,ok)
                call check(ok .and. norm2(v-field(center(i))) < 1.e-14_rp, 'value of a cell')
                next = next+1_id
            end do
        end do
        call filter%SetInputArrayToProcess(0_ip,0_ip,0_ip,FIELD_ASSOCIATION_CELLS,'Absent')
        call filter%Update(ok)
        call filter%GetOutput(output)
        call check(.not. ok .and. output%GetNumberOfCells() == 0_id, 'absent array')
    end subroutine

    ! The same line in all grids: the velocity is linear, and so are the cells.
    subroutine check_streamlines()
        type(vtkStreamTracer) :: tracer
        type(vtkStreamSurface) :: surface
        type(vtkPolyData) :: seeds, line
        type(vtkPoints) :: points
        integer(id) :: i, last, first_last
        integer :: kind
        real(rp) :: p(3), first(3)
        logical :: ok
        call points%New()
        do i = 0_id, 3_id
            call check(points%InsertNextPoint([0.3_rp,0.8_rp,0.2_rp+0.1_rp*i]) == i, 'seed')
        end do
        call seeds%New()
        call seeds%SetPoints(points)
        call check(seeds%InsertNextCell(VTK_POLY_LINE,[0_id,1_id,2_id,3_id]) >= 0_id, 'seed line')
        call tracer%New()
        call tracer%SetStartPosition([0.3_rp,0.8_rp,0.3_rp])
        call tracer%SetIntegratorTypeToRungeKutta4()
        call tracer%SetInputArrayToProcess(0_ip,0_ip,0_ip,FIELD_ASSOCIATION_POINTS,'Velocity')
        call tracer%SetMaximumPropagation(0.6_rp)
        call tracer%SetInitialIntegrationStep(0.1_rp)
        call surface%New()
        call surface%SetSourceData(seeds)
        call surface%SetInputArrayToProcess(0_ip,0_ip,0_ip,FIELD_ASSOCIATION_POINTS,'Velocity')
        call surface%SetMaximumPropagation(0.6_rp)
        do kind = 1, 4
            select case (kind)
            case (1)
                call tracer%SetInputData(image)
                call surface%SetInputData(image)
            case (2)
                call tracer%SetInputData(rectilinear)
                call surface%SetInputData(rectilinear)
            case (3)
                call tracer%SetInputData(structured)
                call surface%SetInputData(structured)
            case (4)
                call tracer%SetInputData(unstructured)
                call surface%SetInputData(unstructured)
            end select
            call tracer%Update(ok)
            call check(ok, 'streamline')
            call tracer%GetOutput(line)
            call line%GetPoints(points)
            last = line%GetNumberOfPoints()-1_id
            call check(last > 3_id, 'length of the line')
            call points%GetPoint(last,p,ok)
            if (kind == 1) then
                first = p
                first_last = last
            end if
            call check(ok .and. last == first_last .and. norm2(p-first) < 1.e-5_rp, 'the same line in all grids')
            call surface%Update(ok)
            call check(ok, 'stream surface')
            call surface%GetOutput(line)
            call check(line%GetNumberOfCells() > 0_id, 'cells of the surface')
        end do
        call tracer%SetInputArrayToProcess(0_ip,0_ip,0_ip,FIELD_ASSOCIATION_POINTS,'Absent')
        call tracer%Update(ok)
        call check(.not. ok, 'absent vectors')
        call tracer%SetInputArrayToProcess(0_ip,0_ip,0_ip,FIELD_ASSOCIATION_POINTS,'Velocity')
        call tracer%SetStartPosition([50._rp,0._rp,0._rp])
        call tracer%Update(ok)
        call tracer%GetOutput(line)
        call check(ok .and. line%GetNumberOfPoints() == 0_id, 'seed outside of the grid')
    end subroutine

    ! An arrow at the center of each cell with the vector of the cell.
    subroutine check_centers()
        type(vtkCellCenters) :: filter
        type(vtkPolyData) :: centers, shape, arrows
        type(vtkArrowSource) :: arrow
        type(vtkGlyph3D) :: glyph
        type(vtkPoints) :: points
        type(vtkPointData) :: p
        type(vtkDoubleArray) :: values
        integer(id) :: i, k, per
        integer :: kind
        real(rp) :: x(3), v(3), tail(3), tip, distance, along
        logical :: ok
        call arrow%New()
        call arrow%Update()
        call arrow%GetOutput(shape)
        per = shape%GetNumberOfPoints()
        do kind = 1, 5
            call filter%New()
            call check(filter%GetCopyArrays() .and. .not. filter%GetVertexCells() .and. &
                filter%GetConvertGhostCellsToGhostPoints(), 'defaults')
            select case (kind)
            case (1)
                call filter%SetInputData(image)
            case (2)
                call filter%SetInputData(rectilinear)
            case (3)
                call filter%SetInputData(structured)
            case (4)
                call filter%SetInputData(unstructured)
            case (5)
                call filter%SetInputData(shape)
            end select
            call filter%VertexCellsOn()
            call filter%Update(ok)
            call check(ok, 'cell centers')
            call filter%GetOutput(centers)
            call filter%Delete()
            if (kind == 5) then
                call check(centers%GetNumberOfPoints() == shape%GetNumberOfCells(), 'centers of a surface')
                exit
            end if
            call check(centers%GetNumberOfPoints() == nc .and. centers%GetNumberOfCells() == nc, 'one point for each cell')
            call centers%GetPoints(points)
            call centers%GetPointData(p)
            call p%GetArray('Velocity',values)
            do i = 0_id, nc-1_id
                call points%GetPoint(i,x,ok)
                call check(ok .and. norm2(x-center(i)) < 1.e-14_rp, 'center')
                call values%GetTuple(i,v,ok)
                call check(ok .and. norm2(v-field(center(i))) < 1.e-14_rp, 'vector at the center')
            end do
            call glyph%New()
            call glyph%SetInputData(centers)
            call glyph%SetSourceData(shape)
            call glyph%SetInputArrayToProcess(1_ip,0_ip,0_ip,FIELD_ASSOCIATION_POINTS,'Velocity')
            call glyph%SetScaleModeToScaleByVector()
            call glyph%SetScaleFactor(0.1_rp)
            call glyph%Update(ok)
            call check(ok, 'arrows')
            call glyph%GetOutput(arrows)
            call check(arrows%GetNumberOfPoints() == per*nc, 'number of arrows')
            call arrows%GetPoints(points)
            do i = 0_id, nc-1_id
                v = field(center(i))
                tip = 0._rp
                distance = huge(1._rp)
                do k = 0_id, per-1_id
                    call points%GetPoint(i*per+k,x,ok)
                    tail = x-center(i)
                    along = dot_product(tail,v)/norm2(v)
                    tip = max(tip,along)
                    distance = min(distance,norm2(x-center(i)-0.1_rp*v))
                end do
                call check(abs(tip-0.1_rp*norm2(v)) < 1.e-5_rp .and. distance < 1.e-5_rp, 'direction and length of an arrow')
            end do
            call glyph%Delete()
        end do
        call filter%New()
        call filter%SetInputData(image)
        call filter%CopyArraysOff()
        call filter%ConvertGhostCellsToGhostPointsOff()
        call filter%Update(ok)
        call filter%GetOutput(centers)
        call centers%GetPointData(p)
        call check(ok .and. p%GetNumberOfArrays() == 0_ip .and. centers%GetNumberOfCells() == 0_id .and. &
            .not. filter%GetConvertGhostCellsToGhostPoints(), 'points only')
        call filter%CopyArraysOn()
        call filter%ConvertGhostCellsToGhostPointsOn()
        call filter%VertexCellsOff()
        call check(filter%GetCopyArrays() .and. .not. filter%GetVertexCells() .and. &
            filter%GetConvertGhostCellsToGhostPoints(), 'switches')
    end subroutine

    subroutine check_empty_objects()
        type(vtkGradientFilter) :: gradient
        type(vtkThreshold) :: threshold
        type(vtkStreamTracer) :: tracer
        type(vtkStreamSurface) :: surface
        type(vtkCellCenters) :: centers
        type(vtkImageData) :: grid
        type(vtkPolyData) :: output
        logical :: ok(5)
        call gradient%SetInputData(grid)
        call threshold%SetInputData(grid)
        call tracer%SetInputData(grid)
        call centers%SetInputData(grid)
        call centers%VertexCellsOn()
        call gradient%Update(ok(1))
        call threshold%Update(ok(2))
        call tracer%Update(ok(3))
        call surface%Update(ok(4))
        call centers%Update(ok(5))
        call check(.not. any(ok), 'objects without New')
        call gradient%GetOutput(grid)
        call centers%GetOutput(output)
        call check(.not. c_associated(grid%GetInternalHandle()) .and. .not. c_associated(output%GetInternalHandle()), &
            'output without New')
        call gradient%New()
        call threshold%New()
        call tracer%New()
        call surface%New()
        call centers%New()
        call gradient%SetInputData(grid)
        call centers%SetInputData(grid)
        call surface%Update(ok(4))
        call check(.not. ok(4), 'surface without seeds')
        call gradient%Delete()
        call threshold%Delete()
        call tracer%Delete()
        call surface%Delete()
        call centers%Delete()
    end subroutine
end program
