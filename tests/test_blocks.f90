! Multi-block data: surfaces of all blocks in one object, and settings of single blocks in one mapper.
program test_blocks
    use vtk_precision_m, only: rp, ip
    use vtkActor_m, only: vtkActor
    use vtkCompositeDataGeometryFilter_m, only: vtkCompositeDataGeometryFilter
    use vtkCompositePolyDataMapper_m, only: vtkCompositePolyDataMapper
    use vtkMultiBlockDataSet_m, only: vtkMultiBlockDataSet
    use vtkPolyData_m, only: vtkPolyData
    use vtkSphereSource_m, only: vtkSphereSource
    use vtkImageData_m, only: vtkImageData
    implicit none
    type(vtkMultiBlockDataSet) :: blocks, nested, volume
    type(vtkSphereSource) :: sphere
    type(vtkPolyData) :: surface, total
    type(vtkImageData) :: image
    type(vtkCompositeDataGeometryFilter) :: geometry
    type(vtkCompositePolyDataMapper) :: mapper, unused
    type(vtkActor) :: actor
    real(rp) :: color(3)
    integer(ip) :: n
    logical :: ok

    call sphere%New()
    call sphere%Update()
    call sphere%GetOutput(surface)
    n = int(surface%GetNumberOfCells(), ip)
    call nested%New()
    call nested%SetNumberOfBlocks(1_ip)
    call nested%SetBlock(0_ip, surface, ok)
    call check(ok, 'nested block')
    call blocks%New()
    call blocks%SetNumberOfBlocks(2_ip)
    call blocks%SetBlock(0_ip, surface, ok)
    call check(ok, 'block')
    call blocks%SetBlock(1_ip, nested, ok)
    call check(ok, 'block with blocks')

    call geometry%Update(ok)
    call check(.not. ok, 'filter without New')
    call geometry%New()
    call geometry%SetInputDataObject(blocks)
    call geometry%Update(ok)
    call check(ok, 'surfaces')
    call geometry%GetOutput(total)
    call geometry%Delete()
    call check(total%GetNumberOfCells() == 2*n, 'cells of both blocks')

    ! Every call is safe before New and before the input.
    call unused%SetBlockVisibility(1_ip, .false., ok)
    call check(.not. ok .and. unused%GetBlockVisibility(1_ip), 'mapper without New')
    call unused%RemoveBlockColors()
    call mapper%New()
    call mapper%SetBlockColor(1_ip, 1._rp, 0._rp, 0._rp, ok)
    call check(.not. ok, 'color before the input')
    call mapper%SetInputDataObject(blocks, ok)
    call check(ok, 'input')

    ! 0 all, 1 first block, 2 nested, 3 block inside it
    call mapper%SetBlockColor(3_ip, 0.25_rp, 0.5_rp, 0.75_rp, ok)
    call check(ok, 'color')
    call mapper%GetBlockColor(3_ip, color)
    ! Block 3 is the same object as block 1 here, so VTK gives both the color.
    call check(all(abs(color-[0.25_rp,0.5_rp,0.75_rp]) < epsilon(1._rp)), 'color back')
    call mapper%GetBlockColor(1_ip, color)
    call check(abs(color(1)-0.25_rp) < epsilon(1._rp), 'the same object twice')
    call mapper%GetBlockColor(2_ip, color)
    call check(minval(color) > 0.999_rp, 'white without a color')
    call mapper%RemoveBlockColor(3_ip)
    call mapper%GetBlockColor(3_ip, color)
    call check(minval(color) > 0.999_rp, 'color removed')
    call mapper%RemoveBlockColors()

    call mapper%SetBlockOpacity(2_ip, 0.5_rp, ok)
    call check(ok .and. abs(mapper%GetBlockOpacity(2_ip)-0.5_rp) < epsilon(1._rp), 'opacity')
    call mapper%RemoveBlockOpacity(2_ip)
    call check(abs(mapper%GetBlockOpacity(2_ip)) < epsilon(1._rp), 'opacity removed')
    call mapper%RemoveBlockOpacities()
    call mapper%SetBlockVisibility(2_ip, .false., ok)
    call check(ok .and. .not. mapper%GetBlockVisibility(2_ip), 'hidden')
    call mapper%RemoveBlockVisibility(2_ip)
    call check(mapper%GetBlockVisibility(2_ip), 'visible again')
    call mapper%RemoveBlockVisibilities()
    call mapper%SetBlockVisibility(4_ip, .false., ok)
    call check(.not. ok, 'no such block')
    call mapper%SetBlockVisibility(-1_ip, .false., ok)
    call check(.not. ok, 'negative number')

    call check(.not. mapper%GetColorMissingArraysWithNanColor(), 'default for missing arrays')
    call mapper%ColorMissingArraysWithNanColorOn()
    call check(mapper%GetColorMissingArraysWithNanColor(), 'on')
    call mapper%ColorMissingArraysWithNanColorOff()
    call check(.not. mapper%GetColorMissingArraysWithNanColor(), 'off')
    call mapper%ScalarVisibilityOff()
    call check(.not. mapper%GetScalarVisibility(), 'inherited method')

    call image%New()
    call volume%New()
    call volume%SetNumberOfBlocks(1_ip)
    call volume%SetBlock(0_ip, image, ok)
    call check(ok, 'image block')
    call mapper%SetInputDataObject(volume, ok)
    call check(.not. ok, 'only surfaces can be drawn')

    call actor%New()
    call actor%SetMapper(mapper)
    call mapper%Delete()
    call blocks%Delete()
    call check(actor%ForVtkHasMapper(), 'the actor keeps the mapper')
    print *, 'BLOCKS_PASS'
contains
    subroutine check(good, what)
        logical, intent(in) :: good
        character(*), intent(in) :: what
        if (good) return
        print *, 'FAILED: ', what
        error stop 1
    end subroutine
end program
