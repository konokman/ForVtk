# Release SDK only. VTK and compiler runtimes remain external.
include(GNUInstallDirs)
include(CMakePackageConfigHelpers)
if(CMAKE_CONFIGURATION_TYPES AND NOT "Release" IN_LIST CMAKE_CONFIGURATION_TYPES)
  message(FATAL_ERROR "ForVtk SDK installation requires a Release configuration")
elseif(NOT CMAKE_CONFIGURATION_TYPES AND NOT CMAKE_BUILD_TYPE STREQUAL "Release")
  message(FATAL_ERROR "ForVtk SDK installation requires CMAKE_BUILD_TYPE=Release")
endif()

set(_package_dir "${CMAKE_INSTALL_LIBDIR}/cmake/ForVtk")
set(_module_dir "${CMAKE_INSTALL_INCLUDEDIR}/forvtk")
set_target_properties(forvtk PROPERTIES EXPORT_NAME bridge)
set_target_properties(forvtk_fortran PROPERTIES EXPORT_NAME fortran)
set_target_properties(forvtk_pvd_collection PROPERTIES EXPORT_NAME pvd)
target_include_directories(forvtk_fortran INTERFACE "$<INSTALL_INTERFACE:${_module_dir}>")

# Install exactly the modules provided by these two targets, including the
# second module declared in vtkObjectHandle_m.f90. Exclude stale/test modules.
set(_modules)
foreach(_target IN ITEMS forvtk_fortran forvtk_pvd_collection)
  get_target_property(_output ${_target} FORVTK_MODULE_OUTPUT)
  get_target_property(_sources ${_target} SOURCES)
  foreach(_source IN LISTS _sources)
    get_filename_component(_name "${_source}" NAME_WE)
    string(TOLOWER "${_name}" _name)
    list(APPEND _modules "${_output}/${_name}.mod")
    if(_name STREQUAL "vtkobjecthandle_m")
      list(APPEND _modules "${_output}/forvtkobjecthandleabi_m.mod")
    endif()
  endforeach()
endforeach()

configure_file(cmake/ForVtkManifest.cmake.in ForVtkManifest.cmake.in @ONLY)
file(GENERATE OUTPUT "${CMAKE_CURRENT_BINARY_DIR}/ForVtkManifest.cmake"
  INPUT "${CMAKE_CURRENT_BINARY_DIR}/ForVtkManifest.cmake.in" CONDITION "$<CONFIG:Release>")
install(SCRIPT "${CMAKE_CURRENT_BINARY_DIR}/ForVtkManifest.cmake")
install(TARGETS forvtk forvtk_fortran forvtk_pvd_collection EXPORT ForVtkTargets
  RUNTIME DESTINATION "${CMAKE_INSTALL_BINDIR}"
  LIBRARY DESTINATION "${CMAKE_INSTALL_LIBDIR}"
  ARCHIVE DESTINATION "${CMAKE_INSTALL_LIBDIR}")
install(FILES ${_modules} DESTINATION "${_module_dir}")
install(FILES LICENSE THIRD_PARTY_NOTICES.md README.md DESTINATION share/forvtk)
install(FILES docs/SDK.md DESTINATION share/forvtk/docs)
install(FILES LICENSES/VTK-BSD-3-Clause.txt DESTINATION share/forvtk/LICENSES)

list(LENGTH _modules FORVTK_MODULE_COUNT)
configure_package_config_file(cmake/ForVtkConfig.cmake.in
  "${CMAKE_CURRENT_BINARY_DIR}/ForVtkConfig.cmake"
  INSTALL_DESTINATION "${_package_dir}" PATH_VARS _module_dir)
write_basic_package_version_file("${CMAKE_CURRENT_BINARY_DIR}/ForVtkConfigVersion.cmake"
  VERSION "${PROJECT_VERSION}" COMPATIBILITY SameMajorVersion)
install(EXPORT ForVtkTargets NAMESPACE ForVtk:: DESTINATION "${_package_dir}")
install(FILES
  "${CMAKE_CURRENT_BINARY_DIR}/ForVtkConfig.cmake"
  "${CMAKE_CURRENT_BINARY_DIR}/ForVtkConfigVersion.cmake"
  "${CMAKE_CURRENT_BINARY_DIR}/ForVtkSDK.txt"
  DESTINATION "${_package_dir}")
