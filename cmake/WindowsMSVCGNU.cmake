# Ninja, MSVC-built VTK and MinGW-w64 gfortran in the same x64 environment.
set(CMAKE_CXX_COMPILER cl)
find_program(CMAKE_Fortran_COMPILER NAMES gfortran REQUIRED)
set(CMAKE_USER_MAKE_RULES_OVERRIDE_Fortran "${CMAKE_CURRENT_LIST_DIR}/WindowsGNUFortranRules.cmake")
set(CMAKE_EXE_LINKER_FLAGS "" CACHE STRING "Executable linker flags")
set(CMAKE_EXE_LINKER_FLAGS_RELEASE "" CACHE STRING "Release executable linker flags")
set(CMAKE_Fortran_FLAGS_INIT "-ffree-line-length-none -cpp")
