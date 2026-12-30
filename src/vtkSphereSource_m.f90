module vtkSphereSource_m
    use iso_c_binding, only: c_ptr, c_associated, c_int, c_double
    use vtk_precision_m, only: ip, rp
    use vtkObjectHandle_m, only: vtkObjectHandle
    use vtkPolyData_m, only: vtkPolyData
    implicit none
    private
    public :: vtkSphereSource

    ! A sphere of triangles, for example as the source of vtkGlyph3D.
    !
    ! - The default radius is 0.5, so that the size in vtkGlyph3D is the diameter.
    ! - Theta is the angle around z, phi the angle from +z, both in degrees. The
    !   default resolution is 8 and the lowest 3.
    ! - Call Update before GetOutput. Its optional argument is false for a value
    !   that is not finite and for a sphere that is too large for the memory.
    ! - OutputPointsPrecision: 0 single (default), 1 double.
    type, extends(vtkObjectHandle) :: vtkSphereSource
    contains
        procedure :: New => filter_new
        procedure :: Update => filter_update
        procedure :: GetOutput => filter_get_output
        procedure :: SetRadius => set_radius
        procedure :: GetRadius => get_radius
        procedure :: SetThetaResolution => set_theta_resolution
        procedure :: GetThetaResolution => get_theta_resolution
        procedure :: SetPhiResolution => set_phi_resolution
        procedure :: GetPhiResolution => get_phi_resolution
        procedure :: SetStartTheta => set_start_theta
        procedure :: GetStartTheta => get_start_theta
        procedure :: SetEndTheta => set_end_theta
        procedure :: GetEndTheta => get_end_theta
        procedure :: SetStartPhi => set_start_phi
        procedure :: GetStartPhi => get_start_phi
        procedure :: SetEndPhi => set_end_phi
        procedure :: GetEndPhi => get_end_phi
        procedure :: SetLatLongTessellation => set_lat_long_tessellation
        procedure :: GetLatLongTessellation => get_lat_long_tessellation
        procedure :: LatLongTessellationOn => lat_long_tessellation_on
        procedure :: LatLongTessellationOff => lat_long_tessellation_off
        procedure :: SetGenerateNormals => set_generate_normals
        procedure :: GetGenerateNormals => get_generate_normals
        procedure :: GenerateNormalsOn => generate_normals_on
        procedure :: GenerateNormalsOff => generate_normals_off
        procedure :: SetOutputPointsPrecision => set_output_points_precision
        procedure :: GetOutputPointsPrecision => get_output_points_precision
        procedure, private :: set_center_values
        procedure, private :: set_center_array
        generic :: SetCenter => set_center_values, set_center_array
        procedure :: GetCenter => get_center
    end type

    interface
        function new_c() bind(c, name="vtkSphereSource_New") result(p)
            import :: c_ptr
            type(c_ptr) :: p
        end function
        function update_c(p) bind(c, name="vtkSphereSource_Update") result(ok)
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int) :: ok
        end function
        function output_c(p) bind(c, name="vtkSphereSource_GetOutput") result(data)
            import :: c_ptr
            type(c_ptr), value :: p
            type(c_ptr) :: data
        end function
        subroutine set_radius_c(p, value) bind(c, name="vtkSphereSource_SetRadius")
            import :: c_ptr, c_double
            type(c_ptr), value :: p
            real(c_double), value :: value
        end subroutine
        function get_radius_c(p) bind(c, name="vtkSphereSource_GetRadius") result(value)
            import :: c_ptr, c_double
            type(c_ptr), value :: p
            real(c_double) :: value
        end function
        subroutine set_theta_resolution_c(p, value) bind(c, name="vtkSphereSource_SetThetaResolution")
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int), value :: value
        end subroutine
        function get_theta_resolution_c(p) bind(c, name="vtkSphereSource_GetThetaResolution") result(value)
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int) :: value
        end function
        subroutine set_phi_resolution_c(p, value) bind(c, name="vtkSphereSource_SetPhiResolution")
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int), value :: value
        end subroutine
        function get_phi_resolution_c(p) bind(c, name="vtkSphereSource_GetPhiResolution") result(value)
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int) :: value
        end function
        subroutine set_start_theta_c(p, value) bind(c, name="vtkSphereSource_SetStartTheta")
            import :: c_ptr, c_double
            type(c_ptr), value :: p
            real(c_double), value :: value
        end subroutine
        function get_start_theta_c(p) bind(c, name="vtkSphereSource_GetStartTheta") result(value)
            import :: c_ptr, c_double
            type(c_ptr), value :: p
            real(c_double) :: value
        end function
        subroutine set_end_theta_c(p, value) bind(c, name="vtkSphereSource_SetEndTheta")
            import :: c_ptr, c_double
            type(c_ptr), value :: p
            real(c_double), value :: value
        end subroutine
        function get_end_theta_c(p) bind(c, name="vtkSphereSource_GetEndTheta") result(value)
            import :: c_ptr, c_double
            type(c_ptr), value :: p
            real(c_double) :: value
        end function
        subroutine set_start_phi_c(p, value) bind(c, name="vtkSphereSource_SetStartPhi")
            import :: c_ptr, c_double
            type(c_ptr), value :: p
            real(c_double), value :: value
        end subroutine
        function get_start_phi_c(p) bind(c, name="vtkSphereSource_GetStartPhi") result(value)
            import :: c_ptr, c_double
            type(c_ptr), value :: p
            real(c_double) :: value
        end function
        subroutine set_end_phi_c(p, value) bind(c, name="vtkSphereSource_SetEndPhi")
            import :: c_ptr, c_double
            type(c_ptr), value :: p
            real(c_double), value :: value
        end subroutine
        function get_end_phi_c(p) bind(c, name="vtkSphereSource_GetEndPhi") result(value)
            import :: c_ptr, c_double
            type(c_ptr), value :: p
            real(c_double) :: value
        end function
        subroutine set_lat_long_tessellation_c(p, value) bind(c, name="vtkSphereSource_SetLatLongTessellation")
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int), value :: value
        end subroutine
        function get_lat_long_tessellation_c(p) bind(c, name="vtkSphereSource_GetLatLongTessellation") result(value)
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int) :: value
        end function
        subroutine set_generate_normals_c(p, value) bind(c, name="vtkSphereSource_SetGenerateNormals")
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int), value :: value
        end subroutine
        function get_generate_normals_c(p) bind(c, name="vtkSphereSource_GetGenerateNormals") result(value)
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int) :: value
        end function
        subroutine set_output_points_precision_c(p, value) bind(c, name="vtkSphereSource_SetOutputPointsPrecision")
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int), value :: value
        end subroutine
        function get_output_points_precision_c(p) bind(c, name="vtkSphereSource_GetOutputPointsPrecision") result(value)
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int) :: value
        end function
        subroutine set_center_c(p, value) bind(c, name="vtkSphereSource_SetCenter")
            import :: c_ptr, c_double
            type(c_ptr), value :: p
            real(c_double), intent(in) :: value(3)
        end subroutine
        subroutine get_center_c(p, value) bind(c, name="vtkSphereSource_GetCenter")
            import :: c_ptr, c_double
            type(c_ptr), value :: p
            real(c_double), intent(inout) :: value(3)
        end subroutine
    end interface
contains
    subroutine filter_new(this)
        class(vtkSphereSource), intent(inout) :: this
        call this%AdoptInternalHandle(new_c())
    end subroutine

    subroutine filter_update(this, ok)
        class(vtkSphereSource), intent(inout) :: this
        logical, optional, intent(out) :: ok
        logical :: success
        success = .false.
        if (c_associated(this%GetInternalHandle())) success = update_c(this%GetInternalHandle()) /= 0_c_int
        if (present(ok)) ok = success
    end subroutine

    subroutine filter_get_output(this, data)
        class(vtkSphereSource), intent(in) :: this
        type(vtkPolyData), intent(inout) :: data
        call data%Delete()
        if (c_associated(this%GetInternalHandle())) call data%AdoptInternalHandle(output_c(this%GetInternalHandle()))
    end subroutine

    subroutine set_radius(this, value)
        class(vtkSphereSource), intent(inout) :: this
        real(rp), intent(in) :: value
        if (c_associated(this%GetInternalHandle())) call set_radius_c(this%GetInternalHandle(), real(value, c_double))
    end subroutine

    real(rp) function get_radius(this) result(value)
        class(vtkSphereSource), intent(in) :: this
        value = 0._rp
        if (c_associated(this%GetInternalHandle())) value = real(get_radius_c(this%GetInternalHandle()), rp)
    end function

    subroutine set_theta_resolution(this, value)
        class(vtkSphereSource), intent(inout) :: this
        integer(ip), intent(in) :: value
        if (c_associated(this%GetInternalHandle())) call set_theta_resolution_c(this%GetInternalHandle(), int(value, c_int))
    end subroutine

    integer(ip) function get_theta_resolution(this) result(value)
        class(vtkSphereSource), intent(in) :: this
        value = 0_ip
        if (c_associated(this%GetInternalHandle())) value = int(get_theta_resolution_c(this%GetInternalHandle()), ip)
    end function

    subroutine set_phi_resolution(this, value)
        class(vtkSphereSource), intent(inout) :: this
        integer(ip), intent(in) :: value
        if (c_associated(this%GetInternalHandle())) call set_phi_resolution_c(this%GetInternalHandle(), int(value, c_int))
    end subroutine

    integer(ip) function get_phi_resolution(this) result(value)
        class(vtkSphereSource), intent(in) :: this
        value = 0_ip
        if (c_associated(this%GetInternalHandle())) value = int(get_phi_resolution_c(this%GetInternalHandle()), ip)
    end function

    subroutine set_start_theta(this, value)
        class(vtkSphereSource), intent(inout) :: this
        real(rp), intent(in) :: value
        if (c_associated(this%GetInternalHandle())) call set_start_theta_c(this%GetInternalHandle(), real(value, c_double))
    end subroutine

    real(rp) function get_start_theta(this) result(value)
        class(vtkSphereSource), intent(in) :: this
        value = 0._rp
        if (c_associated(this%GetInternalHandle())) value = real(get_start_theta_c(this%GetInternalHandle()), rp)
    end function

    subroutine set_end_theta(this, value)
        class(vtkSphereSource), intent(inout) :: this
        real(rp), intent(in) :: value
        if (c_associated(this%GetInternalHandle())) call set_end_theta_c(this%GetInternalHandle(), real(value, c_double))
    end subroutine

    real(rp) function get_end_theta(this) result(value)
        class(vtkSphereSource), intent(in) :: this
        value = 0._rp
        if (c_associated(this%GetInternalHandle())) value = real(get_end_theta_c(this%GetInternalHandle()), rp)
    end function

    subroutine set_start_phi(this, value)
        class(vtkSphereSource), intent(inout) :: this
        real(rp), intent(in) :: value
        if (c_associated(this%GetInternalHandle())) call set_start_phi_c(this%GetInternalHandle(), real(value, c_double))
    end subroutine

    real(rp) function get_start_phi(this) result(value)
        class(vtkSphereSource), intent(in) :: this
        value = 0._rp
        if (c_associated(this%GetInternalHandle())) value = real(get_start_phi_c(this%GetInternalHandle()), rp)
    end function

    subroutine set_end_phi(this, value)
        class(vtkSphereSource), intent(inout) :: this
        real(rp), intent(in) :: value
        if (c_associated(this%GetInternalHandle())) call set_end_phi_c(this%GetInternalHandle(), real(value, c_double))
    end subroutine

    real(rp) function get_end_phi(this) result(value)
        class(vtkSphereSource), intent(in) :: this
        value = 0._rp
        if (c_associated(this%GetInternalHandle())) value = real(get_end_phi_c(this%GetInternalHandle()), rp)
    end function

    subroutine set_lat_long_tessellation(this, value)
        class(vtkSphereSource), intent(inout) :: this
        logical, intent(in) :: value
        if (c_associated(this%GetInternalHandle())) &
            call set_lat_long_tessellation_c(this%GetInternalHandle(), merge(1_c_int, 0_c_int, value))
    end subroutine

    logical function get_lat_long_tessellation(this) result(value)
        class(vtkSphereSource), intent(in) :: this
        value = .false.
        if (c_associated(this%GetInternalHandle())) value = get_lat_long_tessellation_c(this%GetInternalHandle()) /= 0_c_int
    end function

    subroutine lat_long_tessellation_on(this)
        class(vtkSphereSource), intent(inout) :: this
        call this%SetLatLongTessellation(.true.)
    end subroutine

    subroutine lat_long_tessellation_off(this)
        class(vtkSphereSource), intent(inout) :: this
        call this%SetLatLongTessellation(.false.)
    end subroutine

    subroutine set_generate_normals(this, value)
        class(vtkSphereSource), intent(inout) :: this
        logical, intent(in) :: value
        if (c_associated(this%GetInternalHandle())) &
            call set_generate_normals_c(this%GetInternalHandle(), merge(1_c_int, 0_c_int, value))
    end subroutine

    logical function get_generate_normals(this) result(value)
        class(vtkSphereSource), intent(in) :: this
        value = .false.
        if (c_associated(this%GetInternalHandle())) value = get_generate_normals_c(this%GetInternalHandle()) /= 0_c_int
    end function

    subroutine generate_normals_on(this)
        class(vtkSphereSource), intent(inout) :: this
        call this%SetGenerateNormals(.true.)
    end subroutine

    subroutine generate_normals_off(this)
        class(vtkSphereSource), intent(inout) :: this
        call this%SetGenerateNormals(.false.)
    end subroutine

    subroutine set_output_points_precision(this, value)
        class(vtkSphereSource), intent(inout) :: this
        integer(ip), intent(in) :: value
        if (c_associated(this%GetInternalHandle())) call set_output_points_precision_c(this%GetInternalHandle(), int(value, c_int))
    end subroutine

    integer(ip) function get_output_points_precision(this) result(value)
        class(vtkSphereSource), intent(in) :: this
        value = 0_ip
        if (c_associated(this%GetInternalHandle())) value = int(get_output_points_precision_c(this%GetInternalHandle()), ip)
    end function

    subroutine set_center_values(this, x, y, z)
        class(vtkSphereSource), intent(inout) :: this
        real(rp), intent(in) :: x, y, z
        call this%SetCenter([x, y, z])
    end subroutine

    subroutine set_center_array(this, value)
        class(vtkSphereSource), intent(inout) :: this
        real(rp), intent(in) :: value(3)
        if (c_associated(this%GetInternalHandle())) call set_center_c(this%GetInternalHandle(), real(value, c_double))
    end subroutine

    subroutine get_center(this, value)
        class(vtkSphereSource), intent(in) :: this
        real(rp), intent(out) :: value(3)
        real(c_double) :: current(3)
        current = 0._c_double
        if (c_associated(this%GetInternalHandle())) call get_center_c(this%GetInternalHandle(), current)
        value = real(current, rp)
    end subroutine
end module
