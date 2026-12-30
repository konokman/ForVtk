module vtkPNGWriter_m
    use iso_c_binding, only: c_ptr, c_associated, c_char, c_int, c_null_char
    use vtk_precision_m, only: ip
    use vtkImageData_m, only: vtkImageData
    use vtkObjectHandle_m, only: vtkObjectHandle
    implicit none
    private
    public :: vtkPNGWriter

    ! Writes an image as a PNG file.
    !
    ! - The image has one layer and active scalars of 8 or 16 bits without sign: 1 gray,
    !   2 gray and alpha, 3 RGB, 4 RGBA. The first line of the image is the lowest.
    ! - Write returns 1 if the file is complete, else 0. It replaces an old file. It
    !   does not make a directory. After an error an incomplete file can remain.
    ! - GetErrorCode after Write: 0 no error, 20002 the file cannot be opened,
    !   20005 no image or not one of the kinds above, 20006 no file name,
    !   20007 no space on the disk, 20008 another error in writing.
    ! - SetCompressionLevel: 0 is a large file, 9 a small one. The default is 5.
    type, extends(vtkObjectHandle) :: vtkPNGWriter
    contains
        procedure :: New => writer_new
        procedure :: SetFileName => set_file_name
        procedure :: SetInputData => set_input_data
        procedure :: SetCompressionLevel => set_compression_level
        procedure :: GetCompressionLevel => get_compression_level
        procedure :: Write => writer_write
        procedure :: GetErrorCode => get_error_code
    end type

    interface
        function new_c() bind(c, name="vtkPNGWriter_New") result(p)
            import :: c_ptr
            type(c_ptr) :: p
        end function
        subroutine set_file_name_c(p, name) bind(c, name="vtkPNGWriter_SetFileName")
            import :: c_ptr, c_char
            type(c_ptr), value :: p
            character(kind=c_char), intent(in) :: name(*)
        end subroutine
        subroutine set_input_data_c(p, image) bind(c, name="vtkPNGWriter_SetInputData")
            import :: c_ptr
            type(c_ptr), value :: p, image
        end subroutine
        subroutine set_level_c(p, level) bind(c, name="vtkPNGWriter_SetCompressionLevel")
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int), value :: level
        end subroutine
        function get_level_c(p) bind(c, name="vtkPNGWriter_GetCompressionLevel") result(level)
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int) :: level
        end function
        function write_c(p) bind(c, name="vtkPNGWriter_Write") result(ok)
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int) :: ok
        end function
        function get_error_code_c(p) bind(c, name="vtkPNGWriter_GetErrorCode") result(code)
            import :: c_ptr, c_int
            type(c_ptr), value :: p
            integer(c_int) :: code
        end function
    end interface
contains
    subroutine writer_new(this)
        class(vtkPNGWriter), intent(inout) :: this
        call this%AdoptInternalHandle(new_c())
    end subroutine

    subroutine set_file_name(this, name)
        class(vtkPNGWriter), intent(inout) :: this
        character(*), intent(in) :: name
        if (c_associated(this%GetInternalHandle())) &
            call set_file_name_c(this%GetInternalHandle(), trim(name)//c_null_char)
    end subroutine

    subroutine set_input_data(this, image)
        class(vtkPNGWriter), intent(inout) :: this
        type(vtkImageData), intent(in) :: image
        if (c_associated(this%GetInternalHandle()) .and. c_associated(image%GetInternalHandle())) &
            call set_input_data_c(this%GetInternalHandle(), image%GetInternalHandle())
    end subroutine

    subroutine set_compression_level(this, level)
        class(vtkPNGWriter), intent(inout) :: this
        integer(ip), intent(in) :: level
        if (c_associated(this%GetInternalHandle())) call set_level_c(this%GetInternalHandle(), int(level, c_int))
    end subroutine

    integer(ip) function get_compression_level(this) result(level)
        class(vtkPNGWriter), intent(in) :: this
        level = 0_ip
        if (c_associated(this%GetInternalHandle())) level = int(get_level_c(this%GetInternalHandle()), ip)
    end function

    integer(ip) function writer_write(this) result(ok)
        class(vtkPNGWriter), intent(inout) :: this
        ok = 0_ip
        if (c_associated(this%GetInternalHandle())) ok = int(write_c(this%GetInternalHandle()), ip)
    end function

    integer(ip) function get_error_code(this) result(code)
        class(vtkPNGWriter), intent(in) :: this
        code = 0_ip
        if (c_associated(this%GetInternalHandle())) code = int(get_error_code_c(this%GetInternalHandle()), ip)
    end function
end module
