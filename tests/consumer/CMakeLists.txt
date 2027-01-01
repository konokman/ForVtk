cmake_minimum_required(VERSION 3.24)
project(CoreContract LANGUAGES CXX Fortran)
enable_testing()
if(MODE STREQUAL "SOURCE")
  set(FORVTK_BUILD_TUTORIALS OFF)
  set(FORVTK_BUILD_XML_REGRESSION OFF)
  set(FORVTK_ENABLE_RELEASE_INSTALL OFF)
  add_subdirectory("${CORE}" core)
elseif(MODE STREQUAL "SDK")
  find_package(ForVtk CONFIG REQUIRED)
  if(NOT ForVtk_RELEASE_VERSION STREQUAL EXPECTED_RELEASE)
    message(FATAL_ERROR "SDK release mismatch: ${ForVtk_RELEASE_VERSION}")
  endif()
  # Link the installed import library directly, without VTK headers or targets.
  add_executable(sdk_bridge sdk_bridge.cpp)
  target_link_libraries(sdk_bridge PRIVATE ForVtk::bridge)
  add_test(NAME sdk_bridge COMMAND sdk_bridge)
  set_property(TEST sdk_bridge PROPERTY ENVIRONMENT_MODIFICATION
    "PATH=path_list_prepend:${VTK_BIN}"
    "PATH=path_list_prepend:$<TARGET_FILE_DIR:ForVtk::bridge>")
else()
  message(FATAL_ERROR "Select SOURCE or SDK")
endif()
foreach(name IN ITEMS bridge fortran pvd)
  if(NOT TARGET ForVtk::${name})
    message(FATAL_ERROR "Missing ForVtk::${name}")
  endif()
endforeach()
if(MODE STREQUAL "SDK")
  get_target_property(modules ForVtk::fortran INTERFACE_INCLUDE_DIRECTORIES)
  list(LENGTH modules module_paths)
  if(NOT module_paths EQUAL 1 OR NOT EXISTS "${modules}/vtk_precision_m.mod"
      OR NOT EXISTS "${modules}/forvtkpvdcollection_m.mod")
    message(FATAL_ERROR "Expected one installed core and PVD module directory: ${modules}")
  endif()
endif()
foreach(name IN ITEMS actor_mapper point_size mapper_visibility property_lighting pvd_precision scalar_bar_custom_labels transient_mtime transient_access unsigned_char_array grid_initialize cell_array_bulk mixed_cell_types pass_cell_data)
  add_executable(${name} "${CORE}/tests/test_${name}.f90")
  target_link_libraries(${name} PRIVATE ForVtk::pvd)
  add_test(NAME ${name} COMMAND ${name})
  set_property(TEST ${name} PROPERTY ENVIRONMENT_MODIFICATION
    "PATH=path_list_prepend:${VTK_BIN}"
    "PATH=path_list_prepend:$<TARGET_FILE_DIR:ForVtk::bridge>")
endforeach()

if(EXISTS "${CORE}/tests/test_flip_normals.f90")
add_executable(flip_normals "${CORE}/tests/test_flip_normals.f90")
target_link_libraries(flip_normals PRIVATE ForVtk::fortran)
add_test(NAME flip_normals COMMAND flip_normals "${CORE}/tests/data/tilted_patch.vtp")
set_property(TEST flip_normals PROPERTY ENVIRONMENT_MODIFICATION
  "PATH=path_list_prepend:${VTK_BIN}"
  "PATH=path_list_prepend:$<TARGET_FILE_DIR:ForVtk::bridge>")
endif()
add_executable(auto_orient_normals "${CORE}/tests/test_auto_orient_normals.f90")
target_link_libraries(auto_orient_normals PRIVATE ForVtk::fortran)
add_test(NAME auto_orient_normals COMMAND auto_orient_normals "${CORE}/tests/data/inward_tetra.vtp")
set_property(TEST auto_orient_normals PROPERTY ENVIRONMENT_MODIFICATION
  "PATH=path_list_prepend:${VTK_BIN}"
  "PATH=path_list_prepend:$<TARGET_FILE_DIR:ForVtk::bridge>")
add_executable(normals_traversal "${CORE}/tests/test_normals_traversal.f90")
target_link_libraries(normals_traversal PRIVATE ForVtk::fortran)
add_test(NAME normals_traversal COMMAND normals_traversal "${CORE}/tests/data/branched_patch.vtp")
set_property(TEST normals_traversal PROPERTY ENVIRONMENT_MODIFICATION
  "PATH=path_list_prepend:${VTK_BIN}"
  "PATH=path_list_prepend:$<TARGET_FILE_DIR:ForVtk::bridge>")
add_executable(feature_edges "${CORE}/tests/test_feature_edges.f90")
target_link_libraries(feature_edges PRIVATE ForVtk::fortran)
add_test(NAME feature_edges COMMAND feature_edges
    "${CORE}/tests/data/folded_patch.vtp"
    "${CORE}/tests/data/inward_tetra.vtp"
    "${CORE}/tests/data/branched_patch.vtp")
set_property(TEST feature_edges PROPERTY ENVIRONMENT_MODIFICATION
  "PATH=path_list_prepend:${VTK_BIN}"
  "PATH=path_list_prepend:$<TARGET_FILE_DIR:ForVtk::bridge>")
add_executable(clean_polydata "${CORE}/tests/test_clean_polydata.f90")
target_link_libraries(clean_polydata PRIVATE ForVtk::fortran)
add_test(NAME clean_polydata COMMAND clean_polydata "${CORE}/tests/data/clean_patch.vtp")
set_property(TEST clean_polydata PROPERTY ENVIRONMENT_MODIFICATION
  "PATH=path_list_prepend:${VTK_BIN}"
  "PATH=path_list_prepend:$<TARGET_FILE_DIR:ForVtk::bridge>")

add_executable(connectivity "${CORE}/tests/test_connectivity.f90")
target_link_libraries(connectivity PRIVATE ForVtk::fortran)
add_test(NAME connectivity COMMAND connectivity "${CORE}/tests/data/islands.vtp")
set_property(TEST connectivity PROPERTY ENVIRONMENT_MODIFICATION
  "PATH=path_list_prepend:${VTK_BIN}"
  "PATH=path_list_prepend:$<TARGET_FILE_DIR:ForVtk::bridge>")

add_executable(mass_properties "${CORE}/tests/test_mass_properties.f90")
target_link_libraries(mass_properties PRIVATE ForVtk::fortran)
add_test(NAME mass_properties COMMAND mass_properties "${CORE}/tests/data/closed_box.vtp")
set_property(TEST mass_properties PROPERTY ENVIRONMENT_MODIFICATION
  "PATH=path_list_prepend:${VTK_BIN}"
  "PATH=path_list_prepend:$<TARGET_FILE_DIR:ForVtk::bridge>")

add_executable(mesh_quality "${CORE}/tests/test_mesh_quality.f90")
target_link_libraries(mesh_quality PRIVATE ForVtk::fortran)
add_test(NAME mesh_quality COMMAND mesh_quality "${CORE}/tests/data/quality_cells.vtu")
set_property(TEST mesh_quality PROPERTY ENVIRONMENT_MODIFICATION
  "PATH=path_list_prepend:${VTK_BIN}"
  "PATH=path_list_prepend:$<TARGET_FILE_DIR:ForVtk::bridge>")

add_executable(mesh_quality_mixed "${CORE}/tests/test_mesh_quality_mixed.f90")
target_link_libraries(mesh_quality_mixed PRIVATE ForVtk::fortran)
add_test(NAME mesh_quality_mixed COMMAND mesh_quality_mixed "${CORE}/tests/data/quality_mixed.vtu")
set_property(TEST mesh_quality_mixed PROPERTY ENVIRONMENT_MODIFICATION
  "PATH=path_list_prepend:${VTK_BIN}"
  "PATH=path_list_prepend:$<TARGET_FILE_DIR:ForVtk::bridge>")

add_executable(inverted_cells "${CORE}/examples/example_inverted_cells.f90")
target_link_libraries(inverted_cells PRIVATE ForVtk::fortran)
add_test(NAME inverted_cells COMMAND inverted_cells
  "${CORE}/tests/data/quality_signed.vtu"
  "${CMAKE_CURRENT_BINARY_DIR}/inverted_cells.vtu" --check)
set_property(TEST inverted_cells PROPERTY ENVIRONMENT_MODIFICATION
  "PATH=path_list_prepend:${VTK_BIN}"
  "PATH=path_list_prepend:$<TARGET_FILE_DIR:ForVtk::bridge>")

add_executable(surface_normals "${CORE}/tests/test_surface_normals.f90")
target_link_libraries(surface_normals PRIVATE ForVtk::fortran)
add_test(NAME surface_normals COMMAND surface_normals "${CORE}/tests/data/tilted_patch.vtp")
set_property(TEST surface_normals PROPERTY ENVIRONMENT_MODIFICATION
  "PATH=path_list_prepend:${VTK_BIN}"
  "PATH=path_list_prepend:$<TARGET_FILE_DIR:ForVtk::bridge>")

add_executable(feature_angle "${CORE}/tests/test_feature_angle.f90")
target_link_libraries(feature_angle PRIVATE ForVtk::fortran)
add_test(NAME feature_angle COMMAND feature_angle "${CORE}/tests/data/folded_patch.vtp")
set_property(TEST feature_angle PROPERTY ENVIRONMENT_MODIFICATION
  "PATH=path_list_prepend:${VTK_BIN}"
  "PATH=path_list_prepend:$<TARGET_FILE_DIR:ForVtk::bridge>")

# Optional native checks require the VTK development files only for this test.
if(FORVTK_DISPLAY_CHECKS)
  find_package(VTK REQUIRED COMPONENTS CommonCore CommonDataModel RenderingAnnotation RenderingCore RenderingOpenGL2)
  add_executable(display_contract "${CORE}/tests/test_display_contract.cpp")
  target_compile_features(display_contract PRIVATE cxx_std_17)
  target_link_libraries(display_contract PRIVATE ForVtk::bridge ${VTK_LIBRARIES})
  vtk_module_autoinit(TARGETS display_contract MODULES ${VTK_LIBRARIES})
  add_test(NAME display_contract COMMAND display_contract)
  set_property(TEST display_contract PROPERTY ENVIRONMENT_MODIFICATION
    "PATH=path_list_prepend:${VTK_BIN}"
    "PATH=path_list_prepend:$<TARGET_FILE_DIR:ForVtk::bridge>")
endif()

add_executable(test_stream_tracer "${CORE}/tests/test_stream_tracer.f90")
target_link_libraries(test_stream_tracer PRIVATE ForVtk::fortran)
foreach(mode IN ITEMS forward backward multi rot_forward rot_backward both steps stagnation rk45 rk45_limits units vorticity)
  set(field uniform)
  if(mode MATCHES "^rot_|^vorticity$")
    set(field rotation)
  endif()
  add_test(NAME stream_${mode} COMMAND test_stream_tracer
    "${CORE}/tests/data/stream_${field}.vtu" "${mode}")
  set_property(TEST stream_${mode} PROPERTY ENVIRONMENT_MODIFICATION
    "PATH=path_list_prepend:${VTK_BIN}"
    "PATH=path_list_prepend:$<TARGET_FILE_DIR:ForVtk::bridge>")
endforeach()

add_executable(test_stream_surface "${CORE}/tests/test_stream_surface.f90")
target_link_libraries(test_stream_surface PRIVATE ForVtk::fortran)
foreach(mode IN ITEMS cylinder contract refine iterative_cylinder)
  set(field rotation)
  if(mode STREQUAL "refine")
    set(field uniform)
  endif()
  add_test(NAME surface_${mode} COMMAND test_stream_surface
    "${CORE}/tests/data/stream_${field}.vtu" "${mode}")
  set_property(TEST surface_${mode} PROPERTY ENVIRONMENT_MODIFICATION
    "PATH=path_list_prepend:${VTK_BIN}"
    "PATH=path_list_prepend:$<TARGET_FILE_DIR:ForVtk::bridge>")
endforeach()

add_executable(test_evenly_spaced_streamlines "${CORE}/tests/test_evenly_spaced_streamlines.f90")
target_link_libraries(test_evenly_spaced_streamlines PRIVATE ForVtk::fortran)
foreach(mode IN ITEMS uniform rotation contract)
  add_test(NAME evenly_${mode} COMMAND test_evenly_spaced_streamlines
    "${CORE}/tests/data/stream_planar.vtu" "${mode}")
  set_tests_properties(evenly_${mode} PROPERTIES TIMEOUT 120)
  set_property(TEST evenly_${mode} PROPERTY ENVIRONMENT_MODIFICATION
    "PATH=path_list_prepend:${VTK_BIN}"
    "PATH=path_list_prepend:$<TARGET_FILE_DIR:ForVtk::bridge>")
endforeach()

add_executable(test_parallel_vectors "${CORE}/tests/test_parallel_vectors.f90")
target_link_libraries(test_parallel_vectors PRIVATE ForVtk::fortran)
foreach(mode IN ITEMS curve contract)
  add_test(NAME parallel_${mode} COMMAND test_parallel_vectors
    "${CORE}/tests/data/vector_core.vtu" "${mode}")
  set_tests_properties(parallel_${mode} PROPERTIES TIMEOUT 120)
  set_property(TEST parallel_${mode} PROPERTY ENVIRONMENT_MODIFICATION
    "PATH=path_list_prepend:${VTK_BIN}"
    "PATH=path_list_prepend:$<TARGET_FILE_DIR:ForVtk::bridge>")
endforeach()

add_executable(test_vortex_core "${CORE}/tests/test_vortex_core.f90")
target_link_libraries(test_vortex_core PRIVATE ForVtk::fortran)
foreach(mode IN ITEMS axis contract)
  add_test(NAME vortex_${mode} COMMAND test_vortex_core
    "${CORE}/tests/data/vector_core.vtu" "${mode}")
  set_tests_properties(vortex_${mode} PROPERTIES TIMEOUT 120)
  set_property(TEST vortex_${mode} PROPERTY ENVIRONMENT_MODIFICATION
    "PATH=path_list_prepend:${VTK_BIN}"
    "PATH=path_list_prepend:$<TARGET_FILE_DIR:ForVtk::bridge>")
endforeach()

add_executable(test_vector_field_topology "${CORE}/tests/test_vector_field_topology.f90")
target_link_libraries(test_vector_field_topology PRIVATE ForVtk::fortran)
foreach(mode IN ITEMS planar solid contract)
  add_test(NAME topology_${mode} COMMAND test_vector_field_topology
    "${CORE}/tests/data/" "${mode}")
  set_tests_properties(topology_${mode} PROPERTIES TIMEOUT 120)
  set_property(TEST topology_${mode} PROPERTY ENVIRONMENT_MODIFICATION
    "PATH=path_list_prepend:${VTK_BIN}"
    "PATH=path_list_prepend:$<TARGET_FILE_DIR:ForVtk::bridge>")
endforeach()

add_executable(test_finite_elements "${CORE}/tests/test_finite_elements.f90")
target_link_libraries(test_finite_elements PRIVATE ForVtk::fortran)
add_test(NAME finite_elements COMMAND test_finite_elements)
set_property(TEST finite_elements PROPERTY ENVIRONMENT_MODIFICATION
  "PATH=path_list_prepend:${VTK_BIN}"
  "PATH=path_list_prepend:$<TARGET_FILE_DIR:ForVtk::bridge>")
add_executable(test_structured_grids "${CORE}/tests/test_structured_grids.f90")
target_link_libraries(test_structured_grids PRIVATE ForVtk::fortran)
add_test(NAME structured_grids COMMAND test_structured_grids)
set_property(TEST structured_grids PROPERTY ENVIRONMENT_MODIFICATION
  "PATH=path_list_prepend:${VTK_BIN}"
  "PATH=path_list_prepend:$<TARGET_FILE_DIR:ForVtk::bridge>")
add_executable(test_blocks "${CORE}/tests/test_blocks.f90")
target_link_libraries(test_blocks PRIVATE ForVtk::fortran)
add_test(NAME blocks COMMAND test_blocks)
set_property(TEST blocks PROPERTY ENVIRONMENT_MODIFICATION
  "PATH=path_list_prepend:${VTK_BIN}"
  "PATH=path_list_prepend:$<TARGET_FILE_DIR:ForVtk::bridge>")
add_executable(test_glyph "${CORE}/tests/test_glyph.f90")
target_link_libraries(test_glyph PRIVATE ForVtk::fortran)
add_test(NAME glyph COMMAND test_glyph)
set_property(TEST glyph PROPERTY ENVIRONMENT_MODIFICATION
  "PATH=path_list_prepend:${VTK_BIN}"
  "PATH=path_list_prepend:$<TARGET_FILE_DIR:ForVtk::bridge>")
add_executable(test_tube_filter "${CORE}/tests/test_tube_filter.f90")
target_link_libraries(test_tube_filter PRIVATE ForVtk::fortran)
foreach(mode IN ITEMS geometry contract)
  add_test(NAME tube_${mode} COMMAND test_tube_filter "${mode}")
  set_property(TEST tube_${mode} PROPERTY ENVIRONMENT_MODIFICATION
    "PATH=path_list_prepend:${VTK_BIN}"
    "PATH=path_list_prepend:$<TARGET_FILE_DIR:ForVtk::bridge>")
endforeach()
add_executable(test_calculator_scalar "${CORE}/tests/test_calculator_scalar.f90")
target_link_libraries(test_calculator_scalar PRIVATE ForVtk::fortran)
add_test(NAME calculator_scalar COMMAND test_calculator_scalar)
set_property(TEST calculator_scalar PROPERTY ENVIRONMENT_MODIFICATION
  "PATH=path_list_prepend:${VTK_BIN}"
  "PATH=path_list_prepend:$<TARGET_FILE_DIR:ForVtk::bridge>")
add_executable(test_gradient_names "${CORE}/tests/test_gradient_names.f90")
target_link_libraries(test_gradient_names PRIVATE ForVtk::fortran)
foreach(mode IN ITEMS fields contract)
  add_test(NAME gradient_${mode} COMMAND test_gradient_names "${mode}")
  set_property(TEST gradient_${mode} PROPERTY ENVIRONMENT_MODIFICATION
    "PATH=path_list_prepend:${VTK_BIN}"
    "PATH=path_list_prepend:$<TARGET_FILE_DIR:ForVtk::bridge>")
endforeach()
add_executable(test_moving_mesh "${CORE}/tests/test_moving_mesh.f90")
target_link_libraries(test_moving_mesh PRIVATE ForVtk::fortran)
foreach(mode IN ITEMS analytic piston limits solver cells remesh remesh_solver remesh_piston remesh_limits)
  add_test(NAME moving_mesh_${mode} COMMAND test_moving_mesh "${mode}")
  set_property(TEST moving_mesh_${mode} PROPERTY ENVIRONMENT_MODIFICATION
    "PATH=path_list_prepend:${VTK_BIN}"
    "PATH=path_list_prepend:$<TARGET_FILE_DIR:ForVtk::bridge>")
endforeach()
add_test(NAME moving_mesh_threads COMMAND test_moving_mesh solver)
add_test(NAME moving_mesh_remesh_threads COMMAND test_moving_mesh remesh_solver)
set_property(TEST moving_mesh_threads moving_mesh_remesh_threads PROPERTY ENVIRONMENT "VTK_SMP_BACKEND_IN_USE=STDThread" "VTK_SMP_MAX_THREADS=4")
set_property(TEST moving_mesh_threads moving_mesh_remesh_threads PROPERTY ENVIRONMENT_MODIFICATION
  "PATH=path_list_prepend:${VTK_BIN}"
  "PATH=path_list_prepend:$<TARGET_FILE_DIR:ForVtk::bridge>")
add_executable(test_particle_paths "${CORE}/tests/test_particle_paths.f90")
target_link_libraries(test_particle_paths PRIVATE ForVtk::fortran)
foreach(mode IN ITEMS analytic requests ownership limits streaklines particles solver)
  add_test(NAME particle_paths_${mode} COMMAND test_particle_paths "${mode}")
  set_property(TEST particle_paths_${mode} PROPERTY ENVIRONMENT_MODIFICATION
    "PATH=path_list_prepend:${VTK_BIN}"
    "PATH=path_list_prepend:$<TARGET_FILE_DIR:ForVtk::bridge>")
endforeach()
foreach(mode IN ITEMS limits streaklines particles solver)
  add_test(NAME particle_threads_${mode} COMMAND test_particle_paths "${mode}")
  set_property(TEST particle_threads_${mode} PROPERTY ENVIRONMENT "VTK_SMP_BACKEND_IN_USE=STDThread" "VTK_SMP_MAX_THREADS=4")
  set_property(TEST particle_threads_${mode} PROPERTY ENVIRONMENT_MODIFICATION
    "PATH=path_list_prepend:${VTK_BIN}"
    "PATH=path_list_prepend:$<TARGET_FILE_DIR:ForVtk::bridge>")
endforeach()
add_executable(test_polydata_lines "${CORE}/tests/test_polydata_lines.f90")
target_link_libraries(test_polydata_lines PRIVATE ForVtk::fortran)
add_test(NAME polydata_lines COMMAND test_polydata_lines polydata_lines.vtp)
set_property(TEST polydata_lines PROPERTY ENVIRONMENT_MODIFICATION
    "PATH=path_list_prepend:${VTK_BIN}"
  "PATH=path_list_prepend:$<TARGET_FILE_DIR:ForVtk::bridge>")
add_executable(test_display_state "${CORE}/tests/test_display_state.f90")
target_link_libraries(test_display_state PRIVATE ForVtk::fortran)
add_test(NAME display_state COMMAND test_display_state)
set_property(TEST display_state PROPERTY ENVIRONMENT_MODIFICATION
  "PATH=path_list_prepend:${VTK_BIN}"
  "PATH=path_list_prepend:$<TARGET_FILE_DIR:ForVtk::bridge>")

if(FORVTK_DISPLAY_CHECKS)
  add_library(pick_pixels SHARED "${CORE}/tests/test_pick_pixels.cpp")
  target_compile_features(pick_pixels PRIVATE cxx_std_17)
  target_link_libraries(pick_pixels PRIVATE VTK::CommonCore VTK::CommonDataModel VTK::RenderingCore VTK::RenderingAnnotation)
  add_executable(test_pick "${CORE}/tests/test_pick_clicks_m.f90" "${CORE}/tests/test_pick.f90")
  target_link_libraries(test_pick PRIVATE ForVtk::fortran pick_pixels)
  foreach(pick_mode IN ITEMS point cell clicks fields overlay)
    add_test(NAME pick_${pick_mode} COMMAND test_pick ${pick_mode})
    set_property(TEST pick_${pick_mode} PROPERTY ENVIRONMENT_MODIFICATION
      "PATH=path_list_prepend:${VTK_BIN}"
      "PATH=path_list_prepend:$<TARGET_FILE_DIR:pick_pixels>"
      "PATH=path_list_prepend:$<TARGET_FILE_DIR:ForVtk::bridge>")
  endforeach()
  add_executable(test_display "${CORE}/tests/test_display.f90")
  target_link_libraries(test_display PRIVATE ForVtk::fortran pick_pixels)
  add_test(NAME pick_display COMMAND test_display)
  set_property(TEST pick_display PROPERTY ENVIRONMENT_MODIFICATION
    "PATH=path_list_prepend:${VTK_BIN}"
    "PATH=path_list_prepend:$<TARGET_FILE_DIR:pick_pixels>"
    "PATH=path_list_prepend:$<TARGET_FILE_DIR:ForVtk::bridge>")
  add_executable(test_interactor_timer "${CORE}/tests/test_interactor_timer.f90")
  target_link_libraries(test_interactor_timer PRIVATE ForVtk::fortran pick_pixels)
  add_test(NAME interactor_observer COMMAND test_interactor_timer)
  add_test(NAME pick_timer COMMAND test_interactor_timer window)
  add_executable(test_mouse_events "${CORE}/tests/test_mouse_events.f90")
  target_link_libraries(test_mouse_events PRIVATE ForVtk::fortran pick_pixels)
  add_test(NAME interactor_mouse COMMAND test_mouse_events)
  add_test(NAME pick_mouse COMMAND test_mouse_events window)
  add_executable(test_interactor_style "${CORE}/tests/test_interactor_style.f90")
  target_link_libraries(test_interactor_style PRIVATE ForVtk::fortran pick_pixels)
  add_test(NAME interactor_style COMMAND test_interactor_style)
  add_test(NAME pick_style COMMAND test_interactor_style window)
  add_executable(test_window_image "${CORE}/tests/test_window_image.f90")
  target_link_libraries(test_window_image PRIVATE ForVtk::fortran)
  add_test(NAME window_image COMMAND test_window_image)
  add_test(NAME pick_window_image COMMAND test_window_image window)
  set_property(TEST interactor_observer pick_timer interactor_mouse pick_mouse interactor_style pick_style
    window_image pick_window_image PROPERTY ENVIRONMENT_MODIFICATION
    "PATH=path_list_prepend:${VTK_BIN}"
    "PATH=path_list_prepend:$<TARGET_FILE_DIR:pick_pixels>"
    "PATH=path_list_prepend:$<TARGET_FILE_DIR:ForVtk::bridge>")
  add_executable(test_display_objects "${CORE}/tests/test_display_objects.f90")
  target_link_libraries(test_display_objects PRIVATE ForVtk::fortran pick_pixels)
  add_test(NAME display_objects COMMAND test_display_objects)
  set_property(TEST display_objects PROPERTY ENVIRONMENT_MODIFICATION
    "PATH=path_list_prepend:${VTK_BIN}"
    "PATH=path_list_prepend:$<TARGET_FILE_DIR:pick_pixels>"
    "PATH=path_list_prepend:$<TARGET_FILE_DIR:ForVtk::bridge>")
endif()
