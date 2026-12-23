get_filename_component(_gnu_bin "${CMAKE_Fortran_COMPILER}" DIRECTORY)
find_program(_gnu_ar NAMES gcc-ar ar HINTS "${_gnu_bin}" NO_DEFAULT_PATH REQUIRED)
find_program(_gnu_ranlib NAMES gcc-ranlib ranlib HINTS "${_gnu_bin}" NO_DEFAULT_PATH REQUIRED)

# Keep lib.exe for C++ and /machine:x64 out of the GNU linker command.
set(CMAKE_Fortran_ARCHIVE_CREATE "\"${_gnu_ar}\" qc <TARGET> <OBJECTS>")
set(CMAKE_Fortran_ARCHIVE_APPEND "\"${_gnu_ar}\" q <TARGET> <OBJECTS>")
set(CMAKE_Fortran_ARCHIVE_FINISH "\"${_gnu_ranlib}\" <TARGET>")
