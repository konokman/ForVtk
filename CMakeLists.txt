cmake_minimum_required(VERSION 3.24)
cmake_policy(SET CMP0131 NEW)
project(forvtk VERSION 0.1.13 LANGUAGES CXX Fortran)
set(FORVTK_RELEASE_VERSION "0.1.13-beta")
find_package(VTK 9.0 REQUIRED COMPONENTS
  CommonCore CommonDataModel CommonExecutionModel IOXML IOParallelXML
  IOLegacy IOGeometry RenderingCore RenderingFreeType RenderingOpenGL2 RenderingUI
  InteractionStyle FiltersCore FiltersFlowPaths FiltersVerdict FiltersGeometry FiltersParallel FiltersGeneral FiltersSources IOExodus IOImage IOPLY IOExport IOEnSight RenderingAnnotation)
add_library(forvtk SHARED
  src/ForVtk_exodus_link_anchor.cpp
  src/vtkPoints_bridge.cpp
  src/vtkDoubleArray_bridge.cpp
  src/vtkUnsignedCharArray_bridge.cpp
  src/vtkCellArray_bridge.cpp
  src/vtkUnstructuredGrid_bridge.cpp
  src/vtkXMLUnstructuredGridReader_bridge.cpp
  src/vtkXMLUnstructuredGridWriter_bridge.cpp
  src/vtkPolyData_bridge.cpp
  src/vtkXMLPolyDataReader_bridge.cpp
  src/vtkXMLPolyDataWriter_bridge.cpp
  src/vtkRectilinearGrid_bridge.cpp
  src/ForVtkStructuredData_bridge.cpp
  src/ForVtkXMLStructuredReader_bridge.cpp
  src/ForVtkXMLStructuredWriter_bridge.cpp
  src/vtkMultiBlockDataSet_bridge.cpp
  src/vtkXMLMultiBlockDataReader_bridge.cpp
  src/vtkXMLMultiBlockDataWriter_bridge.cpp
  src/ForVtkDataSetAttributes_bridge.cpp
  src/vtkContourFilter_bridge.cpp
  src/vtkThreshold_bridge.cpp
  src/vtkReflectionFilter_bridge.cpp
  src/vtkActor_bridge.cpp
  src/vtkDataSetMapper_bridge.cpp
  src/vtkImplicitFunction_bridge.cpp
  src/vtkPlane_bridge.cpp
  src/vtkBox_bridge.cpp
  src/vtkSphere_bridge.cpp
  src/vtkCylinder_bridge.cpp
  src/vtkImplicitBoolean_bridge.cpp
  src/vtkTableBasedClipDataSet_bridge.cpp
  src/vtkClipDataSet_bridge.cpp
  src/vtkClipPolyData_bridge.cpp
  src/vtkCutter_bridge.cpp
  src/vtkCamera_bridge.cpp
  src/vtkTextProperty_bridge.cpp
  src/vtkCubeAxesActor_bridge.cpp
  src/vtkPolarAxesActor_bridge.cpp
  src/vtkAxisActor2D_bridge.cpp
  src/vtkAxesActor_bridge.cpp
  src/vtkAxisActor_bridge.cpp
  src/vtkRenderer_bridge.cpp
  src/vtkRenderWindow_bridge.cpp
  src/vtkRenderWindowInteractor_bridge.cpp
  src/vtkInteractorStyleTrackballCamera_bridge.cpp
  src/vtkWindowToImageFilter_bridge.cpp
  src/vtkPNGWriter_bridge.cpp
  src/vtkArrowSource_bridge.cpp
  src/vtkSphereSource_bridge.cpp
  src/vtkGlyph3D_bridge.cpp
  src/vtkCellCenters_bridge.cpp
  src/vtkCompositeDataGeometryFilter_bridge.cpp
  src/vtkCompositePolyDataMapper_bridge.cpp
  src/vtkCellPicker_bridge.cpp
  src/vtkPointPicker_bridge.cpp
  src/vtkTextActor_bridge.cpp
  src/vtkCoordinate_bridge.cpp
  src/ForVtkMouseInteractor_bridge.cpp
  src/vtkScalarBarActor_bridge.cpp
  src/vtkLookupTable_bridge.cpp
  src/vtkDataSet_bridge.cpp
  src/vtkDataArray_bridge.cpp
  src/vtkFieldData_bridge.cpp
  src/ForVtkXMLParallelReader_bridge.cpp
  src/ForVtkXMLParallelStructuredReader_bridge.cpp
  src/ForVtkXMLParallelWriter_bridge.cpp
  src/ForVtkXMLParallelStructuredWriter_bridge.cpp
  src/vtkSTLReader_bridge.cpp
  src/vtkSTLWriter_bridge.cpp
  src/vtkPLYReader_bridge.cpp
  src/vtkPLYWriter_bridge.cpp
  src/vtkOBJReader_bridge.cpp
  src/vtkDataSetReader_bridge.cpp
  src/vtkDataSetWriter_bridge.cpp
  src/vtkEnSightGoldReader_bridge.cpp
  src/vtkPLYRGB_bridge.cpp
  src/vtkOBJExporter_bridge.cpp
  src/vtkPointData_bridge.cpp
  src/ForVtkParallelPiecePipeline_bridge.cpp
  src/ForVtkDisplayHotkeys_bridge.cpp
  src/ForVtkScalarHotkeys_bridge.cpp
  src/ForVtkContourDiagnostics_bridge.cpp
  src/ForVtkPVDSeriesViewer_bridge.cpp
  src/ForVtkObjectLifecycle_bridge.cpp
  src/ForVtkLegacyDemoCompatibility_bridge.cpp
  src/vtkPolyDataMapper_bridge.cpp
  src/vtkStringArray_bridge.cpp
  src/vtkProbeFilter_bridge.cpp
  src/vtkIntegrateAttributes_bridge.cpp
  src/vtkDataSetSurfaceFilter_bridge.cpp
  src/vtkTriangleFilter_bridge.cpp
  src/vtkPolyDataNormals_bridge.cpp
  src/vtkCleanPolyData_bridge.cpp
  src/vtkConnectivityFilter_bridge.cpp
  src/vtkMassProperties_bridge.cpp
  src/vtkMeshQuality_bridge.cpp
  src/vtkFeatureEdges_bridge.cpp
  src/vtkArrayCalculator_bridge.cpp
  src/vtkGradientFilter_bridge.cpp
  src/vtkStreamTracer_bridge.cpp
  src/vtkStreamSurface_bridge.cpp
  src/vtkEvenlySpacedStreamlines2D_bridge.cpp
  src/vtkParallelVectors_bridge.cpp
  src/vtkVortexCore_bridge.cpp
  src/vtkVectorFieldTopology_bridge.cpp
  src/ForVtkTemporalSource_bridge.cpp
  src/vtkParticleTracerBase_bridge.cpp
  src/vtkParticlePathFilter_bridge.cpp
  src/vtkStreaklineFilter_bridge.cpp
  src/vtkParticleTracer_bridge.cpp
  src/vtkTubeFilter_bridge.cpp
  src/vtkWarpVector_bridge.cpp
  src/vtkCellDataToPointData_bridge.cpp
  src/vtkProperty_bridge.cpp
)
add_library(forvtk_fortran STATIC
  src/vtkStringArray_m.f90
  src/vtkAbstractArray_m.f90
  src/vtkObjectHandle_m.f90
  src/vtkPoints_m.f90
  src/vtkDoubleArray_m.f90
  src/vtkUnsignedCharArray_m.f90
  src/vtkPointData_m.f90
  src/vtkCellData_m.f90
  src/vtk_structured_common_m.f90
  src/vtkImageData_m.f90
  src/vtkRectilinearGrid_m.f90
  src/vtkStructuredGrid_m.f90
  src/vtkXMLImageDataReader_m.f90
  src/vtkXMLImageDataWriter_m.f90
  src/vtkXMLRectilinearGridReader_m.f90
  src/vtkXMLRectilinearGridWriter_m.f90
  src/vtkXMLStructuredGridReader_m.f90
  src/vtkXMLStructuredGridWriter_m.f90
  src/vtkCellArray_m.f90
  src/vtkUnstructuredGrid_m.f90
  src/vtkPolyData_m.f90
  src/vtkXMLPolyDataReader_m.f90
  src/vtkXMLPolyDataWriter_m.f90
  src/vtkXMLUnstructuredGridReader_m.f90
  src/vtkXMLUnstructuredGridWriter_m.f90
  src/vtk_parallel_structured_abi_m.f90
  src/vtkXMLPImageDataReader_m.f90
  src/vtkXMLPRectilinearGridReader_m.f90
  src/vtkXMLPStructuredGridReader_m.f90
  src/vtk_parallel_xml_abi_m.f90
  src/vtkXMLPUnstructuredGridReader_m.f90
  src/vtkXMLPPolyDataReader_m.f90
  src/vtk_multiblock_abi_m.f90
  src/vtkMultiBlockDataSet_m.f90
  src/vtkXMLMultiBlockDataReader_m.f90
  src/vtkXMLMultiBlockDataWriter_m.f90
  src/vtkProbeFilter_m.f90
  src/vtkIntegrateAttributes_m.f90
  src/vtkDataSetSurfaceFilter_m.f90
  src/vtkTriangleFilter_m.f90
  src/vtkPolyDataNormals_m.f90
  src/vtkCleanPolyData_m.f90
  src/vtkConnectivityFilter_m.f90
  src/vtkMassProperties_m.f90
  src/vtkMeshQuality_m.f90
  src/vtkFeatureEdges_m.f90
  src/vtkArrayCalculator_m.f90
  src/vtkGradientFilter_m.f90
  src/vtkStreamTracer_m.f90
  src/vtkStreamSurface_m.f90
  src/vtkEvenlySpacedStreamlines2D_m.f90
  src/vtkParallelVectors_m.f90
  src/vtkVortexCore_m.f90
  src/vtkVectorFieldTopology_m.f90
  src/ForVtkTemporalSource_m.f90
  src/vtkParticleTracerBase_m.f90
  src/vtkParticlePathFilter_m.f90
  src/vtkStreaklineFilter_m.f90
  src/vtkParticleTracer_m.f90
  src/vtkTubeFilter_m.f90
  src/vtkWarpVector_m.f90
  src/vtk_parallel_writer_abi_m.f90
  src/vtkXMLPUnstructuredGridWriter_m.f90
  src/vtkXMLPPolyDataWriter_m.f90
  src/vtk_parallel_structured_writer_abi_m.f90
  src/vtkXMLPImageDataWriter_m.f90
  src/vtkXMLPRectilinearGridWriter_m.f90
  src/vtkXMLPStructuredGridWriter_m.f90
  src/vtk_legacy_abi_m.f90
  src/vtkDataSetReader_m.f90
  src/vtkDataSetWriter_m.f90
  src/vtk_stl_abi_m.f90
  src/vtkSTLReader_m.f90
  src/vtkSTLWriter_m.f90
  src/vtk_ply_abi_m.f90
  src/vtkPLYReader_m.f90
  src/vtkPLYWriter_m.f90
  src/vtk_ply_rgb_abi_m.f90
  src/ForVtkPLYRGB_m.f90
  src/vtk_obj_abi_m.f90
  src/vtkOBJReader_m.f90
  src/vtk_obj_export_abi_m.f90
  src/vtkOBJExporter_m.f90
  src/vtk_ensight_abi_m.f90
  src/vtkEnSightGoldReader_m.f90
  src/vtk_ensight_variables_abi_m.f90
  src/ForVtkEnSightGoldVariables_m.f90
  src/vtk_dataset_access_abi_m.f90
  src/vtkDataSet_m.f90
  src/vtk_generic_array_abi_m.f90
  src/vtkDataArray_m.f90
  src/vtk_precision_m.f90
  src/vtkCellType_m.f90
  src/vtkMapper_m.f90
  src/vtkType_m.f90
  src/vtkDataObject_m.f90
  src/vtkDataSetAttributes_m.f90
  src/vtkDataExtraction_m.f90
  src/vtkStructuredExtraction_m.f90
  src/ForVtkPrecision_m.f90
  src/ForVtkDataExtraction_m.f90
  src/ForVtkStructuredExtraction_m.f90
  src/ForVtkStructuredFields_m.f90
  src/vtkProperty_m.f90
  src/vtkDataSetMapper_m.f90
  src/vtkPolyDataMapper_m.f90
  src/vtkCompositePolyDataMapper_m.f90
  src/vtkCompositeDataGeometryFilter_m.f90
  src/vtkActor_m.f90
  src/vtkImplicitFunction_m.f90
  src/vtkPlane_m.f90
  src/vtkBox_m.f90
  src/vtkSphere_m.f90
  src/vtkCylinder_m.f90
  src/vtkImplicitBoolean_m.f90
  src/vtkTableBasedClipDataSet_m.f90
  src/vtkClipDataSet_m.f90
  src/vtkClipPolyData_m.f90
  src/vtkCutter_m.f90
  src/vtkCamera_m.f90
  src/vtkTextProperty_m.f90
  src/vtkCoordinate_m.f90
  src/vtkCubeAxesActor_m.f90
  src/vtkPolarAxesActor_m.f90
  src/vtkAxisActor2D_m.f90
  src/vtkAxesActor_m.f90
  src/vtkAxisActor_m.f90
  src/vtkRenderer_m.f90
  src/vtkRenderWindow_m.f90
  src/vtkInteractorStyle_m.f90
  src/vtkInteractorStyleTrackballCamera_m.f90
  src/vtkWindowToImageFilter_m.f90
  src/vtkPNGWriter_m.f90
  src/vtkArrowSource_m.f90
  src/vtkSphereSource_m.f90
  src/vtkGlyph3D_m.f90
  src/vtkCellCenters_m.f90
  src/vtkRenderWindowInteractor_m.f90
  src/vtkCellPicker_m.f90
  src/vtkPointPicker_m.f90
  src/vtkTextActor_m.f90
  src/ForVtkMouseInteractor_m.f90
  src/ForVtkDisplayHotkeys_m.f90
  src/ForVtkLifecycleDiagnostics_m.f90
  src/vtkLookupTable_m.f90
  src/vtkScalarBarActor_m.f90
  src/ForVtkScalarHotkeys_m.f90
  src/vtkContourFilter_m.f90
  src/vtkThreshold_m.f90
  src/vtkReflectionFilter_m.f90
  src/vtkCellDataToPointData_m.f90
)
# Public build-tree targets for independent CMake consumers.
add_library(ForVtk::bridge ALIAS forvtk)
add_library(ForVtk::fortran ALIAS forvtk_fortran)
target_link_libraries(forvtk_fortran PUBLIC forvtk)

# The Intel Visual Studio integration appends the configuration itself.
# Use the same resolved directory for build consumers and installation.
function(forvtk_module_directory target directory)
  set(output "${CMAKE_CURRENT_BINARY_DIR}/${directory}")
  set_target_properties(${target} PROPERTIES Fortran_MODULE_DIRECTORY "${output}")
  if(CMAKE_GENERATOR MATCHES "^Visual Studio" AND CMAKE_Fortran_COMPILER_ID MATCHES "^Intel")
    string(APPEND output "/$<CONFIG>")
  endif()
  set_property(TARGET ${target} PROPERTY FORVTK_MODULE_OUTPUT "${output}")
  target_include_directories(${target} INTERFACE "$<BUILD_INTERFACE:${output}>")
endfunction()
forvtk_module_directory(forvtk_fortran forvtk_mod)

target_compile_features(forvtk PRIVATE cxx_std_17)
target_link_libraries(forvtk PRIVATE ${VTK_LIBRARIES})
vtk_module_autoinit(TARGETS forvtk MODULES ${VTK_LIBRARIES})
set_target_properties(forvtk PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
add_library(forvtk_pvd_collection STATIC src/ForVtkPVDCollection_m.f90)
add_library(ForVtk::pvd ALIAS forvtk_pvd_collection)
forvtk_module_directory(forvtk_pvd_collection forvtk_pvd_mod)
target_link_libraries(forvtk_pvd_collection PUBLIC forvtk_fortran)
add_library(forvtk_pvd_viewer_api STATIC src/ForVtkPVDSeriesViewer_m.f90)
target_link_libraries(forvtk_pvd_viewer_api PUBLIC forvtk_pvd_collection forvtk_fortran forvtk)
option(FORVTK_BUILD_TUTORIALS "Build curated examples" ON)
option(FORVTK_BUILD_XML_REGRESSION "Build XML and ownership regression tests" ON)
option(FORVTK_ENABLE_RELEASE_INSTALL "Install core SDK" OFF)
if(FORVTK_BUILD_TUTORIALS OR FORVTK_BUILD_XML_REGRESSION)
  add_executable(example_surface_flux examples/example_surface_flux.f90)
  target_link_libraries(example_surface_flux PRIVATE forvtk_fortran forvtk)
  set_target_properties(example_surface_flux PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_executable(example_isovolume_comparison examples/example_isovolume_comparison.f90)
  target_link_libraries(example_isovolume_comparison PRIVATE forvtk_fortran forvtk)
  set_target_properties(example_isovolume_comparison PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_executable(example_vtu_to_stl examples/example_vtu_to_stl.f90)
  target_link_libraries(example_vtu_to_stl PRIVATE forvtk_fortran forvtk)
  set_target_properties(example_vtu_to_stl PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_executable(example_warp_vector examples/example_warp_vector.f90)
  target_link_libraries(example_warp_vector PRIVATE forvtk_fortran forvtk)
  set_target_properties(example_warp_vector PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_executable(example_probe_history examples/example_probe_history.f90)
  target_link_libraries(example_probe_history PRIVATE forvtk_fortran forvtk forvtk_pvd_collection)
  set_target_properties(example_probe_history PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_executable(example_temperature_gradient examples/example_temperature_gradient.f90)
  target_link_libraries(example_temperature_gradient PRIVATE forvtk_fortran forvtk)
  set_target_properties(example_temperature_gradient PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_executable(example_calculator_speed examples/example_calculator_speed.f90)
  target_link_libraries(example_calculator_speed PRIVATE forvtk_fortran forvtk)
  set_target_properties(example_calculator_speed PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_executable(example_probe_profile examples/example_probe_profile.f90)
  target_link_libraries(example_probe_profile PRIVATE forvtk_fortran forvtk)
  set_target_properties(example_probe_profile PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_executable(example_stl_roundtrip examples/example_stl_roundtrip.f90)
  target_link_libraries(example_stl_roundtrip PRIVATE forvtk_fortran forvtk)
  set_target_properties(example_stl_roundtrip PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
endif()
if(FORVTK_BUILD_TUTORIALS)
  add_executable(example_streamlines examples/example_streamlines.f90)
  target_link_libraries(example_streamlines PRIVATE ForVtk::fortran)
  set_target_properties(example_streamlines PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_executable(example_unsteady_flow examples/example_unsteady_flow.f90)
  target_link_libraries(example_unsteady_flow PRIVATE ForVtk::fortran)
  set_target_properties(example_unsteady_flow PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  if(BUILD_TESTING)
    add_test(NAME example_unsteady_flow COMMAND example_unsteady_flow unsteady_flow)
  endif()
  add_executable(example_solver_tracking examples/example_solver_tracking.f90)
  target_link_libraries(example_solver_tracking PRIVATE ForVtk::fortran)
  set_target_properties(example_solver_tracking PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  if(BUILD_TESTING)
    add_test(NAME example_solver_tracking COMMAND example_solver_tracking solver_tracking.vtp)
  endif()
  add_executable(example_moving_mesh examples/example_moving_mesh.f90)
  target_link_libraries(example_moving_mesh PRIVATE ForVtk::fortran)
  set_target_properties(example_moving_mesh PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  if(BUILD_TESTING)
    add_test(NAME example_moving_mesh COMMAND example_moving_mesh moving_mesh.vtp)
  endif()
  add_executable(example_changing_mesh examples/example_changing_mesh.f90)
  target_link_libraries(example_changing_mesh PRIVATE ForVtk::fortran)
  set_target_properties(example_changing_mesh PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  if(BUILD_TESTING)
    add_test(NAME example_changing_mesh COMMAND example_changing_mesh changing_mesh.vtp)
  endif()
  add_executable(example_stream_surface examples/example_stream_surface.f90)
  target_link_libraries(example_stream_surface PRIVATE ForVtk::fortran)
  set_target_properties(example_stream_surface PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_executable(example_vortex_core examples/example_vortex_core.f90)
  target_link_libraries(example_vortex_core PRIVATE ForVtk::fortran)
  set_target_properties(example_vortex_core PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_subdirectory(examples/tutorials)
  add_executable(example_axes_2d examples/example_axes_2d.f90)
  target_link_libraries(example_axes_2d PRIVATE forvtk_fortran forvtk)
  set_target_properties(example_axes_2d PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_executable(example_polar_axes examples/example_polar_axes.f90)
  target_link_libraries(example_polar_axes PRIVATE forvtk_fortran forvtk)
  set_target_properties(example_polar_axes PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_executable(example_axes_3d examples/example_axes_3d.f90)
  target_link_libraries(example_axes_3d PRIVATE forvtk_fortran forvtk)
  set_target_properties(example_axes_3d PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_executable(example_reflection examples/example_reflection.f90)
  target_link_libraries(example_reflection PRIVATE forvtk_fortran forvtk)
  set_target_properties(example_reflection PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_executable(example_clip examples/example_clip.f90)
  target_link_libraries(example_clip PRIVATE forvtk_fortran forvtk)
  set_target_properties(example_clip PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_executable(example_clip_geometry examples/example_clip_geometry.f90)
  target_link_libraries(example_clip_geometry PRIVATE forvtk_fortran forvtk)
  set_target_properties(example_clip_geometry PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_executable(example_slice_geometry examples/example_slice_geometry.f90)
  target_link_libraries(example_slice_geometry PRIVATE forvtk_fortran forvtk)
  set_target_properties(example_slice_geometry PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_executable(example_slice_directions examples/example_slice_directions.f90)
  target_link_libraries(example_slice_directions PRIVATE forvtk_fortran forvtk)
  set_target_properties(example_slice_directions PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")

  add_executable(example_camera_interactive examples/example_camera_interactive.f90)
  target_link_libraries(example_camera_interactive PRIVATE forvtk_fortran forvtk)
  set_target_properties(example_camera_interactive PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_executable(example_camera_directions examples/example_camera_directions.f90)
  target_link_libraries(example_camera_directions PRIVATE forvtk_fortran forvtk)
  set_target_properties(example_camera_directions PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_executable(example_threshold examples/example_threshold.f90)
  target_link_libraries(example_threshold PRIVATE forvtk_fortran forvtk)
  set_target_properties(example_threshold PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_executable(example_background examples/example_background.f90)
  target_link_libraries(example_background PRIVATE forvtk_fortran forvtk)
  set_target_properties(example_background PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_executable(example_scalar_bar examples/example_scalar_bar.f90)
  target_link_libraries(example_scalar_bar PRIVATE forvtk_fortran forvtk)
  set_target_properties(example_scalar_bar PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_executable(example_mesh_and_contour examples/example_mesh_and_contour.f90)
  target_link_libraries(example_mesh_and_contour PRIVATE forvtk_fortran forvtk)
  set_target_properties(example_mesh_and_contour PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_executable(example_tetra_volume_contour examples/example_tetra_volume_contour.f90)
  target_link_libraries(example_tetra_volume_contour PRIVATE forvtk_fortran forvtk)
  set_target_properties(example_tetra_volume_contour PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_executable(example_vtu_topology examples/example_vtu_topology.f90)
  target_link_libraries(example_vtu_topology PRIVATE forvtk_fortran forvtk)
  set_target_properties(example_vtu_topology PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_executable(example_mixed_vtu_topology examples/example_mixed_vtu_topology.f90)
  target_link_libraries(example_mixed_vtu_topology PRIVATE forvtk_fortran forvtk)
  set_target_properties(example_mixed_vtu_topology PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_executable(example_structured_vectors_cells examples/example_structured_vectors_cells.f90)
  target_link_libraries(example_structured_vectors_cells PRIVATE forvtk_fortran forvtk)
  set_target_properties(example_structured_vectors_cells PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_executable(example_offscreen_render examples/example_offscreen_render.f90)
  target_link_libraries(example_offscreen_render PRIVATE forvtk_fortran forvtk)
  set_target_properties(example_offscreen_render PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_executable(example_animation_timer examples/example_animation_timer.f90)
  target_link_libraries(example_animation_timer PRIVATE ForVtk::fortran)
  set_target_properties(example_animation_timer PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  if(BUILD_TESTING)
    add_test(NAME pick_animation COMMAND example_animation_timer --auto)
  endif()
  add_executable(example_mouse_events examples/example_mouse_events.f90)
  target_link_libraries(example_mouse_events PRIVATE ForVtk::fortran)
  set_target_properties(example_mouse_events PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  if(BUILD_TESTING)
    add_test(NAME pick_mouse_example COMMAND example_mouse_events --auto)
  endif()
  add_executable(example_camera_style examples/example_camera_style.f90)
  target_link_libraries(example_camera_style PRIVATE ForVtk::fortran)
  set_target_properties(example_camera_style PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  if(BUILD_TESTING)
    add_test(NAME pick_camera_style_example COMMAND example_camera_style --auto)
  endif()
  add_executable(example_vector_arrows examples/example_vector_arrows.f90)
  target_link_libraries(example_vector_arrows PRIVATE ForVtk::fortran)
  set_target_properties(example_vector_arrows PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  if(BUILD_TESTING)
    add_test(NAME pick_vector_arrows_example COMMAND example_vector_arrows WORKING_DIRECTORY "${CMAKE_CURRENT_BINARY_DIR}")
  endif()
  add_executable(example_sphere_glyphs examples/example_sphere_glyphs.f90)
  target_link_libraries(example_sphere_glyphs PRIVATE ForVtk::fortran)
  set_target_properties(example_sphere_glyphs PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  if(BUILD_TESTING)
    add_test(NAME pick_sphere_glyphs_example COMMAND example_sphere_glyphs WORKING_DIRECTORY "${CMAKE_CURRENT_BINARY_DIR}")
  endif()
  add_executable(example_beam_bending examples/example_beam_bending.f90)
  target_link_libraries(example_beam_bending PRIVATE ForVtk::fortran)
  set_target_properties(example_beam_bending PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  if(BUILD_TESTING)
    add_test(NAME pick_beam_bending_example COMMAND example_beam_bending WORKING_DIRECTORY "${CMAKE_CURRENT_BINARY_DIR}")
  endif()
  add_executable(example_cell_vectors examples/example_cell_vectors.f90)
  target_link_libraries(example_cell_vectors PRIVATE ForVtk::fortran)
  set_target_properties(example_cell_vectors PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  if(BUILD_TESTING)
    add_test(NAME pick_cell_vectors_example COMMAND example_cell_vectors WORKING_DIRECTORY "${CMAKE_CURRENT_BINARY_DIR}")
  endif()
  add_executable(example_blocks examples/example_blocks.f90)
  target_link_libraries(example_blocks PRIVATE ForVtk::fortran)
  set_target_properties(example_blocks PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  if(BUILD_TESTING)
    add_test(NAME pick_blocks_example COMMAND example_blocks WORKING_DIRECTORY "${CMAKE_CURRENT_BINARY_DIR}")
  endif()
  add_executable(example_save_png examples/example_save_png.f90)
  target_link_libraries(example_save_png PRIVATE ForVtk::fortran)
  set_target_properties(example_save_png PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  if(BUILD_TESTING)
    add_test(NAME pick_save_png_example COMMAND example_save_png WORKING_DIRECTORY "${CMAKE_CURRENT_BINARY_DIR}")
  endif()
  add_executable(example_interactive_hotkeys examples/example_interactive_hotkeys.f90)
  target_link_libraries(example_interactive_hotkeys PRIVATE forvtk_fortran forvtk)
  set_target_properties(example_interactive_hotkeys PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_executable(example_point_cell_coloring examples/example_point_cell_coloring.f90)
  target_link_libraries(example_point_cell_coloring PRIVATE forvtk_fortran forvtk)
  set_target_properties(example_point_cell_coloring PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_executable(example_lookup_table examples/example_lookup_table.f90)
  target_link_libraries(example_lookup_table PRIVATE forvtk_fortran forvtk)
  set_target_properties(example_lookup_table PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_executable(example_array_metadata examples/example_array_metadata.f90)
  target_link_libraries(example_array_metadata PRIVATE forvtk_fortran forvtk)
  set_target_properties(example_array_metadata PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_executable(example_cell_contour_gui examples/example_cell_contour_gui.f90)
  target_link_libraries(example_cell_contour_gui PRIVATE forvtk_fortran forvtk)
  set_target_properties(example_cell_contour_gui PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_executable(example_multicomponent_dataarray examples/example_multicomponent_dataarray.f90)
  target_link_libraries(example_multicomponent_dataarray PRIVATE forvtk_fortran forvtk)
  set_target_properties(example_multicomponent_dataarray PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_executable(example_pvd_arrays examples/example_pvd_arrays.f90)
  target_link_libraries(example_pvd_arrays PRIVATE forvtk_fortran forvtk forvtk_pvd_collection)
  set_target_properties(example_pvd_arrays PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_executable(example_pvd_interactive_gui examples/example_pvd_interactive_gui.f90)
  target_link_libraries(example_pvd_interactive_gui PRIVATE forvtk_fortran forvtk forvtk_pvd_collection)
  set_target_properties(example_pvd_interactive_gui PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_executable(example_fbs_classes examples/example_fbs_classes.f90)
  target_link_libraries(example_fbs_classes PRIVATE forvtk_fortran forvtk)
  set_target_properties(example_fbs_classes PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_executable(example_standard_arrays examples/example_standard_arrays.f90)
  target_link_libraries(example_standard_arrays PRIVATE forvtk_fortran forvtk)
  set_target_properties(example_standard_arrays PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_executable(example_cell_to_point examples/example_cell_to_point.f90)
  target_link_libraries(example_cell_to_point PRIVATE forvtk_fortran forvtk)
  set_target_properties(example_cell_to_point PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_custom_target(forvtk_release_examples DEPENDS
    example_image_data
    example_multiblock
    example_polydata
    example_rectilinear_grid
    example_structured_grid
    example_unstructured_grid
    example_background
    example_threshold
    example_clip
    example_stl_roundtrip
    example_probe_profile
    example_calculator_speed
    example_temperature_gradient
    example_warp_vector
    example_probe_history
    example_vtu_to_stl
    example_isovolume_comparison
    example_surface_flux
    example_clip_geometry
    example_slice_geometry
    example_slice_directions
    example_camera_directions
    example_camera_interactive
    example_reflection
    example_axes_3d
    example_axes_2d
    example_polar_axes
    example_scalar_bar
    example_mesh_and_contour
    example_tetra_volume_contour
    example_vtu_topology
    example_mixed_vtu_topology
    example_structured_vectors_cells
    example_offscreen_render
    example_interactive_hotkeys
    example_point_cell_coloring
    example_lookup_table
    example_array_metadata
    example_cell_contour_gui
    example_multicomponent_dataarray
    example_pvd_arrays
    example_pvd_interactive_gui
    example_fbs_classes
    example_standard_arrays
    example_cell_to_point
  )
endif()
if(FORVTK_BUILD_XML_REGRESSION)
  add_library(forvtk_test_support SHARED
    tests/vtm_roundtrip_test.cpp
    tests/vtp_roundtrip_compare.cpp
    tests/vtr_roundtrip_compare.cpp
    tests/vts_roundtrip_compare.cpp
    tests/vtu_roundtrip_compare.cpp
    tests/vti_roundtrip_compare.cpp)
  target_compile_features(forvtk_test_support PRIVATE cxx_std_17)
  target_link_libraries(forvtk_test_support PRIVATE VTK::CommonCore VTK::CommonDataModel VTK::CommonMath VTK::IOXML)
  set_target_properties(forvtk_test_support PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_executable(test_vti_roundtrip tests/test_vti_roundtrip.f90)
  target_link_libraries(test_vti_roundtrip PRIVATE forvtk_fortran forvtk forvtk_test_support)
  set_target_properties(test_vti_roundtrip PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_executable(test_vtu_roundtrip tests/test_vtu_roundtrip.f90)
  target_link_libraries(test_vtu_roundtrip PRIVATE forvtk_fortran forvtk forvtk_test_support)
  set_target_properties(test_vtu_roundtrip PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_executable(test_vtp_roundtrip tests/test_vtp_roundtrip.f90)
  target_link_libraries(test_vtp_roundtrip PRIVATE forvtk_fortran forvtk forvtk_test_support)
  set_target_properties(test_vtp_roundtrip PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_executable(test_vtr_roundtrip tests/test_vtr_roundtrip.f90)
  target_link_libraries(test_vtr_roundtrip PRIVATE forvtk_fortran forvtk forvtk_test_support)
  set_target_properties(test_vtr_roundtrip PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_executable(test_vts_roundtrip tests/test_vts_roundtrip.f90)
  target_link_libraries(test_vts_roundtrip PRIVATE forvtk_fortran forvtk forvtk_test_support)
  set_target_properties(test_vts_roundtrip PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_executable(test_vtm_roundtrip tests/test_vtm_roundtrip.f90)
  target_link_libraries(test_vtm_roundtrip PRIVATE forvtk_fortran forvtk forvtk_test_support)
  set_target_properties(test_vtm_roundtrip PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
endif()
if(FORVTK_BUILD_XML_REGRESSION)
  include(cmake/XmlRegression.cmake)
  if(BUILD_TESTING)
    add_executable(test_pass_cell_data tests/test_pass_cell_data.f90)
    target_link_libraries(test_pass_cell_data PRIVATE forvtk_fortran forvtk)
    set_target_properties(test_pass_cell_data PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
    add_test(NAME test_pass_cell_data COMMAND test_pass_cell_data)
  endif()
  if(BUILD_TESTING AND TARGET example_scalar_bar)
    add_test(NAME test_scalar_bar_fields COMMAND example_scalar_bar --check)
  endif()
  if(BUILD_TESTING AND TARGET example_multicomponent_dataarray)
    add_test(NAME test_multicomponent_dataarray COMMAND example_multicomponent_dataarray)
  endif()

  add_executable(test_feature_angle tests/test_feature_angle.f90)
  target_link_libraries(test_feature_angle PRIVATE ForVtk::fortran)
  set_target_properties(test_feature_angle PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_feature_angle COMMAND test_feature_angle "${CMAKE_CURRENT_SOURCE_DIR}/tests/data/folded_patch.vtp")
  add_executable(test_flip_normals tests/test_flip_normals.f90)
  target_link_libraries(test_flip_normals PRIVATE ForVtk::fortran)
  set_target_properties(test_flip_normals PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_flip_normals COMMAND test_flip_normals
    "${CMAKE_CURRENT_SOURCE_DIR}/tests/data/tilted_patch.vtp")
  add_executable(test_auto_orient_normals tests/test_auto_orient_normals.f90)
  target_link_libraries(test_auto_orient_normals PRIVATE ForVtk::fortran)
  set_target_properties(test_auto_orient_normals PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_auto_orient_normals COMMAND test_auto_orient_normals
    "${CMAKE_CURRENT_SOURCE_DIR}/tests/data/inward_tetra.vtp")
  add_executable(test_normals_traversal tests/test_normals_traversal.f90)
  target_link_libraries(test_normals_traversal PRIVATE ForVtk::fortran)
  set_target_properties(test_normals_traversal PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_normals_traversal COMMAND test_normals_traversal
    "${CMAKE_CURRENT_SOURCE_DIR}/tests/data/branched_patch.vtp")
  add_library(pick_pixels SHARED "${CMAKE_CURRENT_SOURCE_DIR}/tests/test_pick_pixels.cpp")
  target_compile_features(pick_pixels PRIVATE cxx_std_17)
  target_link_libraries(pick_pixels PRIVATE VTK::CommonCore VTK::CommonDataModel VTK::RenderingCore VTK::RenderingAnnotation)
  add_executable(test_pick "${CMAKE_CURRENT_SOURCE_DIR}/tests/test_pick_clicks_m.f90" "${CMAKE_CURRENT_SOURCE_DIR}/tests/test_pick.f90")
  target_link_libraries(test_pick PRIVATE ForVtk::fortran pick_pixels)
  foreach(pick_mode IN ITEMS point cell clicks fields overlay)
    add_test(NAME pick_${pick_mode} COMMAND test_pick ${pick_mode})
    set_property(TEST pick_${pick_mode} PROPERTY ENVIRONMENT_MODIFICATION
      "PATH=path_list_prepend:$<TARGET_FILE_DIR:pick_pixels>"
      "PATH=path_list_prepend:$<TARGET_FILE_DIR:ForVtk::bridge>")
  endforeach()
  add_executable(test_display "${CMAKE_CURRENT_SOURCE_DIR}/tests/test_display.f90")
  target_link_libraries(test_display PRIVATE ForVtk::fortran pick_pixels)
  add_test(NAME pick_display COMMAND test_display)
  set_property(TEST pick_display PROPERTY ENVIRONMENT_MODIFICATION
    "PATH=path_list_prepend:$<TARGET_FILE_DIR:pick_pixels>"
    "PATH=path_list_prepend:$<TARGET_FILE_DIR:ForVtk::bridge>")
  add_executable(test_display_objects "${CMAKE_CURRENT_SOURCE_DIR}/tests/test_display_objects.f90")
  target_link_libraries(test_display_objects PRIVATE ForVtk::fortran pick_pixels)
  add_test(NAME display_objects COMMAND test_display_objects)
  set_property(TEST display_objects PROPERTY ENVIRONMENT_MODIFICATION
    "PATH=path_list_prepend:$<TARGET_FILE_DIR:pick_pixels>"
    "PATH=path_list_prepend:$<TARGET_FILE_DIR:ForVtk::bridge>")

  # The pick_ tests open a window and need OpenGL. The other two do not.
  add_executable(test_interactor_timer tests/test_interactor_timer.f90)
  target_link_libraries(test_interactor_timer PRIVATE ForVtk::fortran pick_pixels)
  add_test(NAME interactor_observer COMMAND test_interactor_timer)
  add_test(NAME pick_timer COMMAND test_interactor_timer window)
  add_executable(test_interactor_native tests/test_interactor_native.cpp)
  target_compile_features(test_interactor_native PRIVATE cxx_std_17)
  target_link_libraries(test_interactor_native PRIVATE ForVtk::bridge VTK::RenderingCore VTK::RenderingUI)
  add_test(NAME interactor_native COMMAND test_interactor_native)
  add_test(NAME pick_timer_native COMMAND test_interactor_native window)
  add_executable(test_mouse_events tests/test_mouse_events.f90)
  target_link_libraries(test_mouse_events PRIVATE ForVtk::fortran pick_pixels)
  add_test(NAME interactor_mouse COMMAND test_mouse_events)
  add_test(NAME pick_mouse COMMAND test_mouse_events window)
  add_executable(test_mouse_native tests/test_mouse_native.cpp)
  target_compile_features(test_mouse_native PRIVATE cxx_std_17)
  target_link_libraries(test_mouse_native PRIVATE ForVtk::bridge VTK::RenderingCore VTK::RenderingUI VTK::InteractionStyle)
  add_test(NAME interactor_mouse_native COMMAND test_mouse_native)
  add_test(NAME pick_mouse_native COMMAND test_mouse_native window)
  add_executable(test_interactor_style tests/test_interactor_style.f90)
  target_link_libraries(test_interactor_style PRIVATE ForVtk::fortran pick_pixels)
  add_test(NAME interactor_style COMMAND test_interactor_style)
  add_test(NAME pick_style COMMAND test_interactor_style window)
  add_executable(test_style_native tests/test_style_native.cpp)
  target_compile_features(test_style_native PRIVATE cxx_std_17)
  target_link_libraries(test_style_native PRIVATE ForVtk::bridge VTK::RenderingCore VTK::RenderingUI VTK::InteractionStyle)
  add_test(NAME interactor_style_native COMMAND test_style_native)
  add_test(NAME pick_style_native COMMAND test_style_native window)
  add_executable(test_glyph tests/test_glyph.f90)
  target_link_libraries(test_glyph PRIVATE ForVtk::fortran)
  add_test(NAME glyph COMMAND test_glyph)
  add_executable(test_glyph_native tests/test_glyph_native.cpp)
  target_compile_features(test_glyph_native PRIVATE cxx_std_17)
  target_link_libraries(test_glyph_native PRIVATE ForVtk::bridge VTK::FiltersCore VTK::FiltersSources)
  add_test(NAME glyph_native COMMAND test_glyph_native)
  set_property(TEST glyph glyph_native PROPERTY ENVIRONMENT_MODIFICATION
    "PATH=path_list_prepend:$<TARGET_FILE_DIR:ForVtk::bridge>")
  add_executable(test_structured_grids tests/test_structured_grids.f90)
  target_link_libraries(test_structured_grids PRIVATE ForVtk::fortran)
  add_test(NAME structured_grids COMMAND test_structured_grids)
  add_executable(test_structured_grids_native tests/test_structured_grids_native.cpp)
  target_compile_features(test_structured_grids_native PRIVATE cxx_std_17)
  target_link_libraries(test_structured_grids_native PRIVATE
    ForVtk::bridge VTK::FiltersCore VTK::FiltersGeneral VTK::FiltersFlowPaths)
  add_test(NAME structured_grids_native COMMAND test_structured_grids_native)
  set_property(TEST structured_grids structured_grids_native PROPERTY ENVIRONMENT_MODIFICATION
    "PATH=path_list_prepend:$<TARGET_FILE_DIR:ForVtk::bridge>")
  add_executable(test_finite_elements tests/test_finite_elements.f90)
  target_link_libraries(test_finite_elements PRIVATE ForVtk::fortran)
  add_test(NAME finite_elements COMMAND test_finite_elements)
  add_executable(test_finite_elements_native tests/test_finite_elements_native.cpp)
  target_compile_features(test_finite_elements_native PRIVATE cxx_std_17)
  target_link_libraries(test_finite_elements_native PRIVATE
    ForVtk::bridge VTK::FiltersCore VTK::FiltersGeneral VTK::FiltersGeometry VTK::IOXML)
  add_test(NAME finite_elements_native COMMAND test_finite_elements_native)
  set_property(TEST finite_elements finite_elements_native PROPERTY ENVIRONMENT_MODIFICATION
    "PATH=path_list_prepend:$<TARGET_FILE_DIR:ForVtk::bridge>")
  add_executable(test_blocks tests/test_blocks.f90)
  target_link_libraries(test_blocks PRIVATE ForVtk::fortran)
  add_test(NAME blocks COMMAND test_blocks)
  add_executable(test_blocks_native tests/test_blocks_native.cpp)
  target_compile_features(test_blocks_native PRIVATE cxx_std_17)
  target_link_libraries(test_blocks_native PRIVATE
    ForVtk::bridge VTK::FiltersGeometry VTK::FiltersSources VTK::RenderingCore VTK::RenderingOpenGL2)
  vtk_module_autoinit(TARGETS test_blocks_native MODULES VTK::RenderingCore VTK::RenderingOpenGL2)
  add_test(NAME blocks_native COMMAND test_blocks_native)
  add_test(NAME pick_blocks_native COMMAND test_blocks_native draw)
  set_property(TEST blocks blocks_native pick_blocks_native PROPERTY ENVIRONMENT_MODIFICATION
    "PATH=path_list_prepend:$<TARGET_FILE_DIR:ForVtk::bridge>")
  add_executable(test_window_image tests/test_window_image.f90)
  target_link_libraries(test_window_image PRIVATE ForVtk::fortran)
  add_test(NAME window_image COMMAND test_window_image)
  add_test(NAME pick_window_image COMMAND test_window_image window)
  add_executable(test_window_image_native tests/test_window_image_native.cpp)
  target_compile_features(test_window_image_native PRIVATE cxx_std_17)
  target_link_libraries(test_window_image_native PRIVATE
    ForVtk::bridge VTK::RenderingCore VTK::RenderingFreeType VTK::RenderingOpenGL2 VTK::RenderingUI VTK::IOImage)
  vtk_module_autoinit(TARGETS test_window_image_native
    MODULES VTK::RenderingCore VTK::RenderingFreeType VTK::RenderingOpenGL2 VTK::RenderingUI)
  add_test(NAME window_image_native COMMAND test_window_image_native)
  add_test(NAME pick_window_image_native COMMAND test_window_image_native window)
  foreach(dpi_mode IN ITEMS unaware system monitor)
    add_test(NAME pick_dpi_${dpi_mode} COMMAND test_mouse_native dpi ${dpi_mode})
  endforeach()
  set_property(TEST interactor_observer pick_timer interactor_native pick_timer_native
    interactor_mouse pick_mouse interactor_mouse_native pick_mouse_native
    interactor_style pick_style interactor_style_native pick_style_native
    window_image pick_window_image window_image_native pick_window_image_native pick_dpi_unaware pick_dpi_system pick_dpi_monitor PROPERTY ENVIRONMENT_MODIFICATION
    "PATH=path_list_prepend:$<TARGET_FILE_DIR:pick_pixels>"
    "PATH=path_list_prepend:$<TARGET_FILE_DIR:ForVtk::bridge>")

  add_executable(test_stream_tracer "${CMAKE_CURRENT_SOURCE_DIR}/tests/test_stream_tracer.f90")
  target_link_libraries(test_stream_tracer PRIVATE ForVtk::fortran)
  foreach(mode IN ITEMS forward backward multi rot_forward rot_backward both steps stagnation rk45 rk45_limits units vorticity)
    set(field uniform)
    if(mode MATCHES "^rot_|^vorticity$")
      set(field rotation)
    endif()
    add_test(NAME stream_${mode} COMMAND test_stream_tracer
      "${CMAKE_CURRENT_SOURCE_DIR}/tests/data/stream_${field}.vtu" "${mode}")
    set_property(TEST stream_${mode} PROPERTY ENVIRONMENT_MODIFICATION
      "PATH=path_list_prepend:$<TARGET_FILE_DIR:ForVtk::bridge>")
  endforeach()
  add_executable(test_stream_surface "${CMAKE_CURRENT_SOURCE_DIR}/tests/test_stream_surface.f90")
  target_link_libraries(test_stream_surface PRIVATE ForVtk::fortran)
  foreach(mode IN ITEMS cylinder contract refine iterative_cylinder)
    set(field rotation)
    if(mode STREQUAL "refine")
      set(field uniform)
    endif()
    add_test(NAME surface_${mode} COMMAND test_stream_surface
      "${CMAKE_CURRENT_SOURCE_DIR}/tests/data/stream_${field}.vtu" "${mode}")
    set_property(TEST surface_${mode} PROPERTY ENVIRONMENT_MODIFICATION
      "PATH=path_list_prepend:$<TARGET_FILE_DIR:ForVtk::bridge>")
  endforeach()
  add_executable(test_evenly_spaced_streamlines "${CMAKE_CURRENT_SOURCE_DIR}/tests/test_evenly_spaced_streamlines.f90")
  target_link_libraries(test_evenly_spaced_streamlines PRIVATE ForVtk::fortran)
  foreach(mode IN ITEMS uniform rotation contract)
    add_test(NAME evenly_${mode} COMMAND test_evenly_spaced_streamlines
      "${CMAKE_CURRENT_SOURCE_DIR}/tests/data/stream_planar.vtu" "${mode}")
    set_tests_properties(evenly_${mode} PROPERTIES TIMEOUT 120)
    set_property(TEST evenly_${mode} PROPERTY ENVIRONMENT_MODIFICATION
      "PATH=path_list_prepend:$<TARGET_FILE_DIR:ForVtk::bridge>")
  endforeach()
  add_executable(test_parallel_vectors "${CMAKE_CURRENT_SOURCE_DIR}/tests/test_parallel_vectors.f90")
  target_link_libraries(test_parallel_vectors PRIVATE ForVtk::fortran)
  foreach(mode IN ITEMS curve contract)
    add_test(NAME parallel_${mode} COMMAND test_parallel_vectors
      "${CMAKE_CURRENT_SOURCE_DIR}/tests/data/vector_core.vtu" "${mode}")
    set_tests_properties(parallel_${mode} PROPERTIES TIMEOUT 120)
    set_property(TEST parallel_${mode} PROPERTY ENVIRONMENT_MODIFICATION
      "PATH=path_list_prepend:$<TARGET_FILE_DIR:ForVtk::bridge>")
  endforeach()
  add_executable(test_vortex_core "${CMAKE_CURRENT_SOURCE_DIR}/tests/test_vortex_core.f90")
  target_link_libraries(test_vortex_core PRIVATE ForVtk::fortran)
  foreach(mode IN ITEMS axis contract)
    add_test(NAME vortex_${mode} COMMAND test_vortex_core
      "${CMAKE_CURRENT_SOURCE_DIR}/tests/data/vector_core.vtu" "${mode}")
    set_tests_properties(vortex_${mode} PROPERTIES TIMEOUT 120)
    set_property(TEST vortex_${mode} PROPERTY ENVIRONMENT_MODIFICATION
      "PATH=path_list_prepend:$<TARGET_FILE_DIR:ForVtk::bridge>")
  endforeach()
  add_executable(test_vector_field_topology "${CMAKE_CURRENT_SOURCE_DIR}/tests/test_vector_field_topology.f90")
  target_link_libraries(test_vector_field_topology PRIVATE ForVtk::fortran)
  foreach(mode IN ITEMS planar solid contract)
    add_test(NAME topology_${mode} COMMAND test_vector_field_topology
      "${CMAKE_CURRENT_SOURCE_DIR}/tests/data/" "${mode}")
    set_tests_properties(topology_${mode} PROPERTIES TIMEOUT 120)
    set_property(TEST topology_${mode} PROPERTY ENVIRONMENT_MODIFICATION
      "PATH=path_list_prepend:$<TARGET_FILE_DIR:ForVtk::bridge>")
  endforeach()
  add_executable(test_tube_filter "${CMAKE_CURRENT_SOURCE_DIR}/tests/test_tube_filter.f90")
  target_link_libraries(test_tube_filter PRIVATE ForVtk::fortran)
  foreach(mode IN ITEMS geometry contract)
    add_test(NAME tube_${mode} COMMAND test_tube_filter "${mode}")
    set_property(TEST tube_${mode} PROPERTY ENVIRONMENT_MODIFICATION
      "PATH=path_list_prepend:$<TARGET_FILE_DIR:ForVtk::bridge>")
  endforeach()
  add_executable(test_calculator_scalar "${CMAKE_CURRENT_SOURCE_DIR}/tests/test_calculator_scalar.f90")
  target_link_libraries(test_calculator_scalar PRIVATE ForVtk::fortran)
  add_test(NAME calculator_scalar COMMAND test_calculator_scalar)
  set_property(TEST calculator_scalar PROPERTY ENVIRONMENT_MODIFICATION
    "PATH=path_list_prepend:$<TARGET_FILE_DIR:ForVtk::bridge>")
  add_executable(test_gradient_names "${CMAKE_CURRENT_SOURCE_DIR}/tests/test_gradient_names.f90")
  target_link_libraries(test_gradient_names PRIVATE ForVtk::fortran)
  foreach(mode IN ITEMS fields contract)
    add_test(NAME gradient_${mode} COMMAND test_gradient_names "${mode}")
    set_property(TEST gradient_${mode} PROPERTY ENVIRONMENT_MODIFICATION
      "PATH=path_list_prepend:$<TARGET_FILE_DIR:ForVtk::bridge>")
  endforeach()
  add_executable(test_particle_paths "${CMAKE_CURRENT_SOURCE_DIR}/tests/test_particle_paths.f90")
  target_link_libraries(test_particle_paths PRIVATE ForVtk::fortran)
  foreach(mode IN ITEMS analytic requests ownership limits streaklines particles solver)
    add_test(NAME particle_paths_${mode} COMMAND test_particle_paths "${mode}")
    set_property(TEST particle_paths_${mode} PROPERTY ENVIRONMENT_MODIFICATION
      "PATH=path_list_prepend:$<TARGET_FILE_DIR:ForVtk::bridge>")
  endforeach()
  foreach(mode IN ITEMS limits streaklines particles solver)
    add_test(NAME particle_threads_${mode} COMMAND test_particle_paths "${mode}")
    set_property(TEST particle_threads_${mode} PROPERTY ENVIRONMENT "VTK_SMP_BACKEND_IN_USE=STDThread" "VTK_SMP_MAX_THREADS=4")
    set_property(TEST particle_threads_${mode} PROPERTY ENVIRONMENT_MODIFICATION
      "PATH=path_list_prepend:$<TARGET_FILE_DIR:ForVtk::bridge>")
  endforeach()
  add_executable(test_moving_mesh "${CMAKE_CURRENT_SOURCE_DIR}/tests/test_moving_mesh.f90")
  target_link_libraries(test_moving_mesh PRIVATE ForVtk::fortran)
  foreach(mode IN ITEMS analytic piston limits solver cells remesh remesh_solver remesh_piston remesh_limits)
    add_test(NAME moving_mesh_${mode} COMMAND test_moving_mesh "${mode}")
    set_property(TEST moving_mesh_${mode} PROPERTY ENVIRONMENT_MODIFICATION
      "PATH=path_list_prepend:$<TARGET_FILE_DIR:ForVtk::bridge>")
  endforeach()
  add_test(NAME moving_mesh_threads COMMAND test_moving_mesh solver)
  add_test(NAME moving_mesh_remesh_threads COMMAND test_moving_mesh remesh_solver)
  set_property(TEST moving_mesh_threads moving_mesh_remesh_threads PROPERTY ENVIRONMENT "VTK_SMP_BACKEND_IN_USE=STDThread" "VTK_SMP_MAX_THREADS=4")
  set_property(TEST moving_mesh_threads moving_mesh_remesh_threads PROPERTY ENVIRONMENT_MODIFICATION
    "PATH=path_list_prepend:$<TARGET_FILE_DIR:ForVtk::bridge>")
  add_executable(test_polydata_lines "${CMAKE_CURRENT_SOURCE_DIR}/tests/test_polydata_lines.f90")
  target_link_libraries(test_polydata_lines PRIVATE ForVtk::fortran)
  add_test(NAME polydata_lines COMMAND test_polydata_lines polydata_lines.vtp)
  set_property(TEST polydata_lines PROPERTY ENVIRONMENT_MODIFICATION
    "PATH=path_list_prepend:$<TARGET_FILE_DIR:ForVtk::bridge>")
  add_executable(test_display_state "${CMAKE_CURRENT_SOURCE_DIR}/tests/test_display_state.f90")
  target_link_libraries(test_display_state PRIVATE ForVtk::fortran)
  add_test(NAME display_state COMMAND test_display_state)
  set_property(TEST display_state PROPERTY ENVIRONMENT_MODIFICATION
    "PATH=path_list_prepend:$<TARGET_FILE_DIR:ForVtk::bridge>")
  add_executable(test_feature_edges tests/test_feature_edges.f90)
  target_link_libraries(test_feature_edges PRIVATE ForVtk::fortran)
  set_target_properties(test_feature_edges PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_feature_edges COMMAND test_feature_edges
    "${CMAKE_CURRENT_SOURCE_DIR}/tests/data/folded_patch.vtp"
    "${CMAKE_CURRENT_SOURCE_DIR}/tests/data/inward_tetra.vtp"
    "${CMAKE_CURRENT_SOURCE_DIR}/tests/data/branched_patch.vtp")
  add_executable(test_clean_polydata tests/test_clean_polydata.f90)
  target_link_libraries(test_clean_polydata PRIVATE ForVtk::fortran)
  set_target_properties(test_clean_polydata PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_clean_polydata COMMAND test_clean_polydata
    "${CMAKE_CURRENT_SOURCE_DIR}/tests/data/clean_patch.vtp")

  add_executable(test_connectivity tests/test_connectivity.f90)
  target_link_libraries(test_connectivity PRIVATE ForVtk::fortran)
  set_target_properties(test_connectivity PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_connectivity COMMAND test_connectivity
    "${CMAKE_CURRENT_SOURCE_DIR}/tests/data/islands.vtp")

  add_executable(test_mass_properties tests/test_mass_properties.f90)
  target_link_libraries(test_mass_properties PRIVATE ForVtk::fortran)
  set_target_properties(test_mass_properties PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_mass_properties COMMAND test_mass_properties
    "${CMAKE_CURRENT_SOURCE_DIR}/tests/data/closed_box.vtp")

  add_executable(test_mesh_quality tests/test_mesh_quality.f90)
  target_link_libraries(test_mesh_quality PRIVATE ForVtk::fortran)
  set_target_properties(test_mesh_quality PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_mesh_quality COMMAND test_mesh_quality
    "${CMAKE_CURRENT_SOURCE_DIR}/tests/data/quality_cells.vtu")

  add_executable(test_mesh_quality_mixed tests/test_mesh_quality_mixed.f90)
  target_link_libraries(test_mesh_quality_mixed PRIVATE ForVtk::fortran)
  set_target_properties(test_mesh_quality_mixed PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_mesh_quality_mixed COMMAND test_mesh_quality_mixed
    "${CMAKE_CURRENT_SOURCE_DIR}/tests/data/quality_mixed.vtu")

  add_executable(example_inverted_cells examples/example_inverted_cells.f90)
  target_link_libraries(example_inverted_cells PRIVATE ForVtk::fortran)
  set_target_properties(example_inverted_cells PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_inverted_cells COMMAND example_inverted_cells
    "${CMAKE_CURRENT_SOURCE_DIR}/tests/data/quality_signed.vtu"
    "${CMAKE_CURRENT_BINARY_DIR}/inverted_cells.vtu" --check)

  add_executable(test_surface_normals tests/test_surface_normals.f90)
  target_link_libraries(test_surface_normals PRIVATE ForVtk::fortran)
  set_target_properties(test_surface_normals PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_surface_normals COMMAND test_surface_normals
    "${CMAKE_CURRENT_SOURCE_DIR}/tests/data/tilted_patch.vtp")
  foreach(name IN ITEMS point_size mapper_visibility property_lighting)
    add_executable(test_${name} tests/test_${name}.f90)
    target_link_libraries(test_${name} PRIVATE ForVtk::fortran)
    set_target_properties(test_${name} PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
    add_test(NAME test_${name} COMMAND test_${name})
  endforeach()

  add_executable(test_actor_mapper tests/test_actor_mapper.f90)
  target_link_libraries(test_actor_mapper PRIVATE ForVtk::fortran)
  set_target_properties(test_actor_mapper PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_actor_mapper COMMAND test_actor_mapper)
  add_executable(test_actor_mapper_identity tests/test_actor_mapper_identity.cpp)
  target_link_libraries(test_actor_mapper_identity PRIVATE ForVtk::bridge VTK::RenderingCore)
  target_compile_features(test_actor_mapper_identity PRIVATE cxx_std_17)
  set_target_properties(test_actor_mapper_identity PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_actor_mapper_identity COMMAND test_actor_mapper_identity)
  add_executable(test_particle_native tests/test_particle_native.cpp)
  target_link_libraries(test_particle_native PRIVATE ForVtk::bridge VTK::FiltersFlowPaths)
  target_compile_features(test_particle_native PRIVATE cxx_std_17)
  set_target_properties(test_particle_native PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME particle_native COMMAND test_particle_native)
  add_test(NAME particle_native_threads COMMAND test_particle_native threads)
  add_test(NAME particle_native_moving COMMAND test_particle_native moving)
  add_test(NAME particle_native_moving_threads COMMAND test_particle_native moving threads)
  add_test(NAME particle_native_moving_tetra COMMAND test_particle_native moving_tetra)
  add_test(NAME particle_native_moving_mixed COMMAND test_particle_native moving_mixed)
  add_test(NAME particle_native_remesh COMMAND test_particle_native remesh)
  add_test(NAME particle_native_remesh_threads COMMAND test_particle_native remesh threads)
  set_property(TEST particle_native_threads particle_native_moving_threads particle_native_remesh_threads PROPERTY ENVIRONMENT "VTK_SMP_BACKEND_IN_USE=STDThread" "VTK_SMP_MAX_THREADS=4")
  add_executable(test_pvd_precision tests/test_pvd_precision.f90)
  target_link_libraries(test_pvd_precision PRIVATE forvtk_pvd_collection)
  set_target_properties(test_pvd_precision PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_pvd_precision COMMAND $<TARGET_FILE:test_pvd_precision>)
  add_executable(test_cell_types tests/test_cell_types.f90)
  target_link_libraries(test_cell_types PRIVATE forvtk_fortran)
  set_target_properties(test_cell_types PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_cell_types COMMAND $<TARGET_FILE:test_cell_types>)
  # A DLL keeps the MSVC C++ runtime out of the GNU Fortran link step.
  add_library(forvtk_native_enum_test SHARED tests/native_enum_values.cpp)
  set_target_properties(forvtk_native_enum_test PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  target_link_libraries(forvtk_native_enum_test PRIVATE VTK::CommonCore VTK::CommonDataModel VTK::RenderingCore)
  add_executable(test_native_enum_values tests/test_native_enum_values.f90)
  target_link_libraries(test_native_enum_values PRIVATE forvtk_fortran forvtk_native_enum_test)
  set_target_properties(test_native_enum_values PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_native_enum_values COMMAND $<TARGET_FILE:test_native_enum_values>)
  add_executable(test_threshold_basic tests/test_threshold_basic.f90)
  target_link_libraries(test_threshold_basic PRIVATE forvtk_fortran forvtk)
  set_target_properties(test_threshold_basic PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_threshold_basic COMMAND $<TARGET_FILE:test_threshold_basic>)
  add_executable(test_threshold_data tests/test_threshold_data.f90)
  target_link_libraries(test_threshold_data PRIVATE forvtk_fortran forvtk)
  set_target_properties(test_threshold_data PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_threshold_data COMMAND $<TARGET_FILE:test_threshold_data>)
  add_executable(test_threshold_options tests/test_threshold_options.f90)
  target_link_libraries(test_threshold_options PRIVATE forvtk_fortran forvtk)
  set_target_properties(test_threshold_options PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_threshold_options COMMAND $<TARGET_FILE:test_threshold_options>)
  add_executable(test_threshold_selection tests/test_threshold_selection.f90)
  target_link_libraries(test_threshold_selection PRIVATE forvtk_fortran forvtk)
  set_target_properties(test_threshold_selection PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_threshold_selection COMMAND $<TARGET_FILE:test_threshold_selection>)
  add_executable(test_threshold_integrity tests/test_threshold_integrity.f90)
  target_link_libraries(test_threshold_integrity PRIVATE forvtk_fortran forvtk)
  set_target_properties(test_threshold_integrity PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_threshold_integrity COMMAND $<TARGET_FILE:test_threshold_integrity>)
  add_executable(test_cube_axes_basic tests/test_cube_axes_basic.f90)
  target_link_libraries(test_cube_axes_basic PRIVATE forvtk_fortran forvtk)
  set_target_properties(test_cube_axes_basic PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_cube_axes_basic COMMAND $<TARGET_FILE:test_cube_axes_basic>)
  add_executable(test_scalar_bar_custom_labels tests/test_scalar_bar_custom_labels.f90)
  target_link_libraries(test_scalar_bar_custom_labels PRIVATE ForVtk::fortran)
  set_target_properties(test_scalar_bar_custom_labels PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_scalar_bar_custom_labels COMMAND test_scalar_bar_custom_labels)

  add_executable(test_cube_axes_axis_labels tests/test_cube_axes_axis_labels.f90)
  target_link_libraries(test_cube_axes_axis_labels PRIVATE forvtk_fortran forvtk)
  set_target_properties(test_cube_axes_axis_labels PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_cube_axes_axis_labels COMMAND $<TARGET_FILE:test_cube_axes_axis_labels>)


  add_executable(test_plane_basic tests/test_plane_basic.f90)
  target_link_libraries(test_plane_basic PRIVATE forvtk_fortran forvtk)
  set_target_properties(test_plane_basic PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_plane_basic COMMAND $<TARGET_FILE:test_plane_basic>)

  add_executable(test_clip_shapes_basic tests/test_clip_shapes_basic.f90)
  target_link_libraries(test_clip_shapes_basic PRIVATE forvtk_fortran forvtk)
  set_target_properties(test_clip_shapes_basic PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_clip_shapes_basic COMMAND $<TARGET_FILE:test_clip_shapes_basic>)

  add_executable(test_clip_cylinder_basic tests/test_clip_cylinder_basic.f90)
  target_link_libraries(test_clip_cylinder_basic PRIVATE forvtk_fortran forvtk)
  set_target_properties(test_clip_cylinder_basic PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_clip_cylinder_basic COMMAND $<TARGET_FILE:test_clip_cylinder_basic>)

  add_executable(test_clip_boolean_basic tests/test_clip_boolean_basic.f90)
  target_link_libraries(test_clip_boolean_basic PRIVATE forvtk_fortran forvtk)
  set_target_properties(test_clip_boolean_basic PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_clip_boolean_basic COMMAND $<TARGET_FILE:test_clip_boolean_basic>)

  add_executable(test_clip_table_basic tests/test_clip_table_basic.f90)
  target_link_libraries(test_clip_table_basic PRIVATE forvtk_fortran forvtk)
  set_target_properties(test_clip_table_basic PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_clip_table_basic COMMAND $<TARGET_FILE:test_clip_table_basic>)

  add_executable(test_clip_table_outputs tests/test_clip_table_outputs.f90)
  target_link_libraries(test_clip_table_outputs PRIVATE forvtk_fortran forvtk)
  set_target_properties(test_clip_table_outputs PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_clip_table_outputs COMMAND $<TARGET_FILE:test_clip_table_outputs>)

  add_executable(test_clip_table_options tests/test_clip_table_options.f90)
  target_link_libraries(test_clip_table_options PRIVATE forvtk_fortran forvtk)
  set_target_properties(test_clip_table_options PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_clip_table_options COMMAND $<TARGET_FILE:test_clip_table_options>)

  add_executable(test_clip_table_scalars tests/test_clip_table_scalars.f90)
  target_link_libraries(test_clip_table_scalars PRIVATE forvtk_fortran forvtk)
  set_target_properties(test_clip_table_scalars PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_clip_table_scalars COMMAND $<TARGET_FILE:test_clip_table_scalars>)

  add_executable(test_clip_table_volume tests/test_clip_table_volume.f90)
  target_link_libraries(test_clip_table_volume PRIVATE forvtk_fortran forvtk)
  set_target_properties(test_clip_table_volume PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_clip_table_volume COMMAND $<TARGET_FILE:test_clip_table_volume>)

  add_executable(test_clip_table_geometry tests/test_clip_table_geometry.f90)
  target_link_libraries(test_clip_table_geometry PRIVATE forvtk_fortran forvtk)
  set_target_properties(test_clip_table_geometry PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_clip_table_geometry COMMAND $<TARGET_FILE:test_clip_table_geometry>)
  add_executable(test_clip_dataset_basic tests/test_clip_dataset_basic.f90)
  target_link_libraries(test_clip_dataset_basic PRIVATE forvtk_fortran forvtk)
  set_target_properties(test_clip_dataset_basic PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_clip_dataset_basic COMMAND $<TARGET_FILE:test_clip_dataset_basic>)

  add_executable(test_clip_dataset_outputs tests/test_clip_dataset_outputs.f90)
  target_link_libraries(test_clip_dataset_outputs PRIVATE forvtk_fortran forvtk)
  set_target_properties(test_clip_dataset_outputs PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_clip_dataset_outputs COMMAND $<TARGET_FILE:test_clip_dataset_outputs>)

  add_executable(test_clip_dataset_options tests/test_clip_dataset_options.f90)
  target_link_libraries(test_clip_dataset_options PRIVATE forvtk_fortran forvtk)
  set_target_properties(test_clip_dataset_options PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_clip_dataset_options COMMAND $<TARGET_FILE:test_clip_dataset_options>)

  add_executable(test_clip_dataset_scalars tests/test_clip_dataset_scalars.f90)
  target_link_libraries(test_clip_dataset_scalars PRIVATE forvtk_fortran forvtk)
  set_target_properties(test_clip_dataset_scalars PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_clip_dataset_scalars COMMAND $<TARGET_FILE:test_clip_dataset_scalars>)

  add_executable(test_clip_dataset_volume tests/test_clip_dataset_volume.f90)
  target_link_libraries(test_clip_dataset_volume PRIVATE forvtk_fortran forvtk)
  set_target_properties(test_clip_dataset_volume PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_clip_dataset_volume COMMAND $<TARGET_FILE:test_clip_dataset_volume>)

  add_executable(test_clip_dataset_geometry tests/test_clip_dataset_geometry.f90)
  target_link_libraries(test_clip_dataset_geometry PRIVATE forvtk_fortran forvtk)
  set_target_properties(test_clip_dataset_geometry PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_clip_dataset_geometry COMMAND $<TARGET_FILE:test_clip_dataset_geometry>)
  add_executable(test_clip_polydata_basic tests/test_clip_polydata_basic.f90)
  target_link_libraries(test_clip_polydata_basic PRIVATE forvtk_fortran forvtk)
  set_target_properties(test_clip_polydata_basic PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_clip_polydata_basic COMMAND $<TARGET_FILE:test_clip_polydata_basic>)
  add_executable(test_cutter_basic tests/test_cutter_basic.f90)
  target_link_libraries(test_cutter_basic PRIVATE forvtk_fortran forvtk)
  set_target_properties(test_cutter_basic PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_cutter_basic COMMAND $<TARGET_FILE:test_cutter_basic>)
  add_executable(test_cutter_options tests/test_cutter_options.f90)
  target_link_libraries(test_cutter_options PRIVATE forvtk_fortran forvtk)
  set_target_properties(test_cutter_options PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_cutter_options COMMAND $<TARGET_FILE:test_cutter_options>)
  add_executable(test_cutter_geometry tests/test_cutter_geometry.f90)
  target_link_libraries(test_cutter_geometry PRIVATE forvtk_fortran forvtk)
  set_target_properties(test_cutter_geometry PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_cutter_geometry COMMAND $<TARGET_FILE:test_cutter_geometry>)
  add_executable(test_camera_vectors tests/test_camera_vectors.f90)
  target_link_libraries(test_camera_vectors PRIVATE forvtk_fortran forvtk)
  set_target_properties(test_camera_vectors PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_camera_vectors COMMAND $<TARGET_FILE:test_camera_vectors>)
  add_executable(test_camera_projection tests/test_camera_projection.f90)
  target_link_libraries(test_camera_projection PRIVATE forvtk_fortran forvtk)
  set_target_properties(test_camera_projection PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_camera_projection COMMAND $<TARGET_FILE:test_camera_projection>)

  add_executable(test_camera_directions tests/test_camera_directions.f90)
  target_link_libraries(test_camera_directions PRIVATE forvtk_fortran forvtk)
  set_target_properties(test_camera_directions PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_camera_directions COMMAND $<TARGET_FILE:test_camera_directions>)

  add_executable(test_interactor_key_observer tests/test_interactor_key_observer.f90)
  target_link_libraries(test_interactor_key_observer PRIVATE forvtk_fortran forvtk)
  set_target_properties(test_interactor_key_observer PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_interactor_key_observer COMMAND $<TARGET_FILE:test_interactor_key_observer>)

  add_executable(test_clip_polydata_outputs tests/test_clip_polydata_outputs.f90)
  target_link_libraries(test_clip_polydata_outputs PRIVATE forvtk_fortran forvtk)
  set_target_properties(test_clip_polydata_outputs PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_clip_polydata_outputs COMMAND $<TARGET_FILE:test_clip_polydata_outputs>)

  add_executable(test_clip_polydata_options tests/test_clip_polydata_options.f90)
  target_link_libraries(test_clip_polydata_options PRIVATE forvtk_fortran forvtk)
  set_target_properties(test_clip_polydata_options PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_clip_polydata_options COMMAND $<TARGET_FILE:test_clip_polydata_options>)

  add_executable(test_clip_polydata_scalars tests/test_clip_polydata_scalars.f90)
  target_link_libraries(test_clip_polydata_scalars PRIVATE forvtk_fortran forvtk)
  set_target_properties(test_clip_polydata_scalars PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_clip_polydata_scalars COMMAND $<TARGET_FILE:test_clip_polydata_scalars>)

  add_executable(test_polar_axes_basic tests/test_polar_axes_basic.f90)
  target_link_libraries(test_polar_axes_basic PRIVATE forvtk_fortran forvtk)
  set_target_properties(test_polar_axes_basic PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_polar_axes_basic COMMAND $<TARGET_FILE:test_polar_axes_basic>)

  add_executable(test_polar_axes_geometry tests/test_polar_axes_geometry.f90)
  target_link_libraries(test_polar_axes_geometry PRIVATE forvtk_fortran forvtk)
  set_target_properties(test_polar_axes_geometry PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_polar_axes_geometry COMMAND $<TARGET_FILE:test_polar_axes_geometry>)

  add_executable(test_polar_axes_grid tests/test_polar_axes_grid.f90)
  target_link_libraries(test_polar_axes_grid PRIVATE forvtk_fortran forvtk)
  set_target_properties(test_polar_axes_grid PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_polar_axes_grid COMMAND $<TARGET_FILE:test_polar_axes_grid>)

  add_executable(test_polar_axes_visibility tests/test_polar_axes_visibility.f90)
  target_link_libraries(test_polar_axes_visibility PRIVATE forvtk_fortran forvtk)
  set_target_properties(test_polar_axes_visibility PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_polar_axes_visibility COMMAND $<TARGET_FILE:test_polar_axes_visibility>)

  add_executable(test_polar_axes_labels tests/test_polar_axes_labels.f90)
  target_link_libraries(test_polar_axes_labels PRIVATE forvtk_fortran forvtk)
  set_target_properties(test_polar_axes_labels PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_polar_axes_labels COMMAND $<TARGET_FILE:test_polar_axes_labels>)

  add_executable(test_polar_axes_properties tests/test_polar_axes_properties.f90)
  target_link_libraries(test_polar_axes_properties PRIVATE forvtk_fortran forvtk)
  set_target_properties(test_polar_axes_properties PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_polar_axes_properties COMMAND $<TARGET_FILE:test_polar_axes_properties>)

  add_executable(test_polar_axes_ticks tests/test_polar_axes_ticks.f90)
  target_link_libraries(test_polar_axes_ticks PRIVATE forvtk_fortran forvtk)
  set_target_properties(test_polar_axes_ticks PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_polar_axes_ticks COMMAND $<TARGET_FILE:test_polar_axes_ticks>)

  add_executable(test_cube_axes_ranges tests/test_cube_axes_ranges.f90)
  target_link_libraries(test_cube_axes_ranges PRIVATE forvtk_fortran forvtk)
  set_target_properties(test_cube_axes_ranges PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_cube_axes_ranges COMMAND $<TARGET_FILE:test_cube_axes_ranges>)
  add_executable(test_cube_axes_visibility tests/test_cube_axes_visibility.f90)
  target_link_libraries(test_cube_axes_visibility PRIVATE forvtk_fortran forvtk)
  set_target_properties(test_cube_axes_visibility PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_cube_axes_visibility COMMAND $<TARGET_FILE:test_cube_axes_visibility>)
  add_executable(test_cube_axes_modes tests/test_cube_axes_modes.f90)
  target_link_libraries(test_cube_axes_modes PRIVATE forvtk_fortran forvtk)
  set_target_properties(test_cube_axes_modes PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_cube_axes_modes COMMAND $<TARGET_FILE:test_cube_axes_modes>)
  add_executable(test_text_property tests/test_text_property.f90)
  target_link_libraries(test_text_property PRIVATE forvtk_fortran forvtk)
  set_target_properties(test_text_property PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_text_property COMMAND $<TARGET_FILE:test_text_property>)
  add_executable(test_cube_axes_text tests/test_cube_axes_text.f90)
  target_link_libraries(test_cube_axes_text PRIVATE forvtk_fortran forvtk)
  set_target_properties(test_cube_axes_text PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_cube_axes_text COMMAND $<TARGET_FILE:test_cube_axes_text>)
  add_executable(test_cube_axes_lines tests/test_cube_axes_lines.f90)
  target_link_libraries(test_cube_axes_lines PRIVATE forvtk_fortran forvtk)
  set_target_properties(test_cube_axes_lines PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_cube_axes_lines COMMAND $<TARGET_FILE:test_cube_axes_lines>)
  add_executable(test_axis_actor tests/test_axis_actor.f90)
  target_link_libraries(test_axis_actor PRIVATE forvtk_fortran forvtk)
  set_target_properties(test_axis_actor PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_axis_actor COMMAND $<TARGET_FILE:test_axis_actor>)
  add_executable(test_axis_actor_options tests/test_axis_actor_options.f90)
  target_link_libraries(test_axis_actor_options PRIVATE forvtk_fortran forvtk)
  set_target_properties(test_axis_actor_options PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_axis_actor_options COMMAND $<TARGET_FILE:test_axis_actor_options>)
  add_executable(test_axis_actor_style tests/test_axis_actor_style.f90)
  target_link_libraries(test_axis_actor_style PRIVATE forvtk_fortran forvtk)
  set_target_properties(test_axis_actor_style PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_axis_actor_style COMMAND $<TARGET_FILE:test_axis_actor_style>)
  add_executable(test_axes_actor tests/test_axes_actor.f90)
  target_link_libraries(test_axes_actor PRIVATE forvtk_fortran forvtk)
  set_target_properties(test_axes_actor PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_axes_actor COMMAND $<TARGET_FILE:test_axes_actor>)
  add_executable(test_axis_actor2d tests/test_axis_actor2d.f90)
  target_link_libraries(test_axis_actor2d PRIVATE forvtk_fortran forvtk)
  set_target_properties(test_axis_actor2d PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_axis_actor2d COMMAND $<TARGET_FILE:test_axis_actor2d>)
  add_executable(test_axis_visual_options tests/test_axis_visual_options.f90)
  target_link_libraries(test_axis_visual_options PRIVATE forvtk_fortran forvtk)
  set_target_properties(test_axis_visual_options PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_axis_visual_options COMMAND $<TARGET_FILE:test_axis_visual_options>)
  add_executable(test_axis_actor2d_style tests/test_axis_actor2d_style.f90)
  target_link_libraries(test_axis_actor2d_style PRIVATE forvtk_fortran forvtk)
  set_target_properties(test_axis_actor2d_style PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_axis_actor2d_style COMMAND $<TARGET_FILE:test_axis_actor2d_style>)
  add_executable(test_axes_actor_style tests/test_axes_actor_style.f90)
  target_link_libraries(test_axes_actor_style PRIVATE forvtk_fortran forvtk)
  set_target_properties(test_axes_actor_style PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_axes_actor_style COMMAND $<TARGET_FILE:test_axes_actor_style>)
  add_executable(test_reflection_basic tests/test_reflection_basic.f90)
  target_link_libraries(test_reflection_basic PRIVATE forvtk_fortran forvtk)
  set_target_properties(test_reflection_basic PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_reflection_basic COMMAND $<TARGET_FILE:test_reflection_basic>)
  add_executable(test_reflection_planes tests/test_reflection_planes.f90)
  target_link_libraries(test_reflection_planes PRIVATE forvtk_fortran forvtk)
  set_target_properties(test_reflection_planes PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_reflection_planes COMMAND $<TARGET_FILE:test_reflection_planes>)
  add_executable(test_reflection_integrity tests/test_reflection_integrity.f90)
  target_link_libraries(test_reflection_integrity PRIVATE forvtk_fortran forvtk)
  set_target_properties(test_reflection_integrity PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_reflection_integrity COMMAND $<TARGET_FILE:test_reflection_integrity>)
  add_executable(test_reflection_fields tests/test_reflection_fields.f90)
  target_link_libraries(test_reflection_fields PRIVATE forvtk_fortran forvtk)
  set_target_properties(test_reflection_fields PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_reflection_fields COMMAND $<TARGET_FILE:test_reflection_fields>)
  target_sources(forvtk_test_support PRIVATE tests/reflection_active_fixture.cpp)
  add_executable(test_reflection_active tests/test_reflection_active.f90)
  target_link_libraries(test_reflection_active PRIVATE forvtk_fortran forvtk forvtk_test_support)
  set_target_properties(test_reflection_active PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_reflection_active COMMAND $<TARGET_FILE:test_reflection_active>)
  add_executable(test_background_rgb tests/test_background_rgb.f90)
  target_link_libraries(test_background_rgb PRIVATE forvtk_fortran forvtk)
  set_target_properties(test_background_rgb PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_background_rgb COMMAND $<TARGET_FILE:test_background_rgb>)
  add_executable(test_background_gradient tests/test_background_gradient.f90)
  target_link_libraries(test_background_gradient PRIVATE forvtk_fortran forvtk)
  set_target_properties(test_background_gradient PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_background_gradient COMMAND $<TARGET_FILE:test_background_gradient>)
  add_executable(test_background_alpha tests/test_background_alpha.f90)
  target_link_libraries(test_background_alpha PRIVATE forvtk_fortran forvtk)
  set_target_properties(test_background_alpha PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_background_alpha COMMAND $<TARGET_FILE:test_background_alpha>)
  add_executable(test_getter_ownership tests/test_getter_ownership.f90)
  target_link_libraries(test_getter_ownership PRIVATE forvtk_fortran forvtk)
  set_target_properties(test_getter_ownership PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_getter_ownership COMMAND $<TARGET_FILE:test_getter_ownership>)
  add_executable(test_reference_ownership tests/test_reference_ownership.f90)
  target_link_libraries(test_reference_ownership PRIVATE forvtk_fortran forvtk)
  set_target_properties(test_reference_ownership PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_reference_ownership COMMAND $<TARGET_FILE:test_reference_ownership>)
  add_executable(test_assignment_hierarchy tests/test_assignment_hierarchy.f90)
  target_link_libraries(test_assignment_hierarchy PRIVATE forvtk_fortran forvtk)
  set_target_properties(test_assignment_hierarchy PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_assignment_hierarchy COMMAND $<TARGET_FILE:test_assignment_hierarchy>)
  add_executable(test_assignment_stress tests/test_assignment_stress.f90)
  target_link_libraries(test_assignment_stress PRIVATE forvtk_fortran forvtk)
  set_target_properties(test_assignment_stress PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_surface_flux COMMAND "${CMAKE_COMMAND}" -E env python
    "${CMAKE_CURRENT_SOURCE_DIR}/tests/check_surface_flux.py"
    "$<TARGET_FILE:example_surface_flux>" "${CMAKE_CURRENT_SOURCE_DIR}/examples/data/unequal_patches.vtp")
  add_test(NAME test_isovolume_comparison COMMAND $<TARGET_FILE:example_isovolume_comparison>
    "${CMAKE_CURRENT_SOURCE_DIR}/examples/data/isovolume_oblique.vtu" --no-gui)
  add_executable(test_isovolume_interval tests/test_isovolume_interval.f90)
  target_link_libraries(test_isovolume_interval PRIVATE forvtk_fortran forvtk)
  set_target_properties(test_isovolume_interval PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_isovolume_interval COMMAND $<TARGET_FILE:test_isovolume_interval>
    "${CMAKE_CURRENT_SOURCE_DIR}/tests/data/isovolume_two_cells.vtu")
  add_executable(test_integrate_attributes tests/test_integrate_attributes.f90)
  target_link_libraries(test_integrate_attributes PRIVATE forvtk_fortran forvtk)
  set_target_properties(test_integrate_attributes PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_integrate_attributes COMMAND $<TARGET_FILE:test_integrate_attributes>
    "${CMAKE_CURRENT_SOURCE_DIR}/examples/data/probe_two_cells.vtu")
  include(cmake/ForVtkSTLSurfaceTests.cmake)
  include(cmake/ForVtkPLYColors.cmake)
  include(cmake/ForVtkOBJSurface.cmake)
  include(cmake/ForVtkVelocityGradient.cmake)
  add_test(NAME test_vtu_to_stl COMMAND "${CMAKE_COMMAND}" -E env python
    "${CMAKE_CURRENT_SOURCE_DIR}/tests/check_vtu_to_stl.py" "$<TARGET_FILE:example_vtu_to_stl>"
    "${CMAKE_CURRENT_SOURCE_DIR}/examples/data/probe_two_cells.vtu")
  add_test(NAME test_probe_statistics COMMAND "${CMAKE_COMMAND}" -E env python
    "${CMAKE_CURRENT_SOURCE_DIR}/tests/check_probe_statistics.py" "$<TARGET_FILE:example_probe_history>"
    "${CMAKE_CURRENT_SOURCE_DIR}/examples/data/probe_series" "${PROJECT_BINARY_DIR}/probe_statistics.csv")
  add_test(NAME test_probe_history COMMAND "${CMAKE_COMMAND}" -E env python
    "${CMAKE_CURRENT_SOURCE_DIR}/tests/check_probe_history.py" "$<TARGET_FILE:example_probe_history>"
    "${CMAKE_CURRENT_SOURCE_DIR}/examples/data/probe_series/temperature.pvd" "${PROJECT_BINARY_DIR}/probe_history.csv")
  add_test(NAME test_warp_vector COMMAND $<TARGET_FILE:example_warp_vector>
    "${CMAKE_CURRENT_SOURCE_DIR}/examples/data/beam_displacement.vtu" "${PROJECT_BINARY_DIR}/beam_warped.vtu" --check)
  add_test(NAME test_temperature_gradient COMMAND $<TARGET_FILE:example_temperature_gradient>
    "${CMAKE_CURRENT_SOURCE_DIR}/examples/data/probe_two_cells.vtu" --check)
  add_test(NAME test_calculator_speed COMMAND $<TARGET_FILE:example_calculator_speed>
    "${CMAKE_CURRENT_SOURCE_DIR}/examples/data/unequal_patches.vtp" --check)
  add_test(NAME test_probe_profile COMMAND "${CMAKE_COMMAND}" -E env python
    "${CMAKE_CURRENT_SOURCE_DIR}/tests/check_probe_profile.py"
    "$<TARGET_FILE:example_probe_profile>"
    "${CMAKE_CURRENT_SOURCE_DIR}/examples/data/probe_two_cells.vtu")
  add_test(NAME test_stl_roundtrip COMMAND "${CMAKE_COMMAND}" -E env python
    "${CMAKE_CURRENT_SOURCE_DIR}/tests/check_stl_roundtrip.py"
    "$<TARGET_FILE:example_stl_roundtrip>"
    "${CMAKE_CURRENT_SOURCE_DIR}/examples/data/stl_offset_pyramid.stl")
  add_test(NAME test_assignment_stress COMMAND $<TARGET_FILE:test_assignment_stress>)
  add_executable(test_defined_assignment tests/test_defined_assignment.f90)
  target_link_libraries(test_defined_assignment PRIVATE forvtk_fortran forvtk)
  set_target_properties(test_defined_assignment PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_defined_assignment COMMAND $<TARGET_FILE:test_defined_assignment>)
  add_executable(test_derived_assignment_lifetime tests/test_derived_assignment_lifetime.f90)
  target_link_libraries(test_derived_assignment_lifetime PRIVATE forvtk_fortran forvtk)
  set_target_properties(test_derived_assignment_lifetime PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_derived_assignment_lifetime COMMAND $<TARGET_FILE:test_derived_assignment_lifetime>)
endif()
if(BUILD_TESTING)
  add_executable(test_legacy_demo_abi tests/test_legacy_demo_abi.cpp)
  target_link_libraries(test_legacy_demo_abi PRIVATE ForVtk::bridge ${VTK_LIBRARIES})
  set_target_properties(test_legacy_demo_abi PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_legacy_demo_abi COMMAND $<TARGET_FILE:test_legacy_demo_abi>)

  add_executable(test_mixed_cell_types tests/test_mixed_cell_types.f90)
  target_link_libraries(test_mixed_cell_types PRIVATE ForVtk::fortran)
  set_target_properties(test_mixed_cell_types PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_mixed_cell_types COMMAND test_mixed_cell_types)

  add_executable(test_cell_array_bulk tests/test_cell_array_bulk.f90)
  target_link_libraries(test_cell_array_bulk PRIVATE ForVtk::fortran)
  set_target_properties(test_cell_array_bulk PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_cell_array_bulk COMMAND test_cell_array_bulk)

  add_executable(test_grid_initialize tests/test_grid_initialize.f90)
  target_link_libraries(test_grid_initialize PRIVATE ForVtk::fortran)
  set_target_properties(test_grid_initialize PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_grid_initialize COMMAND test_grid_initialize)

  add_executable(test_unsigned_char_array tests/test_unsigned_char_array.f90)
  target_link_libraries(test_unsigned_char_array PRIVATE ForVtk::fortran)
  set_target_properties(test_unsigned_char_array PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_unsigned_char_array COMMAND test_unsigned_char_array)

  add_executable(test_transient_access tests/test_transient_access.f90)
  target_link_libraries(test_transient_access PRIVATE ForVtk::fortran)
  set_target_properties(test_transient_access PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_transient_access COMMAND test_transient_access)
  add_executable(test_transient_mtime tests/test_transient_mtime.f90)
  target_link_libraries(test_transient_mtime PRIVATE ForVtk::fortran)
  set_target_properties(test_transient_mtime PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
  add_test(NAME test_transient_mtime COMMAND test_transient_mtime)
endif()
if(FORVTK_ENABLE_RELEASE_INSTALL)
  include(cmake/ForVtkReleaseInstall.cmake)
endif()
