# Examples / Örnekler

Run from the source root. / Kaynak kökünden çalıştırın.

[Six XML tutorials / Altı XML öğreticisi](../examples/tutorials/README.md)

| Target | Source |
|---|---|
| `example_streamlines` | [source](../examples/example_streamlines.f90) |
| `example_stream_surface` | [source](../examples/example_stream_surface.f90) |
| `example_vortex_core` | [source](../examples/example_vortex_core.f90) |
| `example_inverted_cells` | [source](../examples/example_inverted_cells.f90) |
| `example_warp_vector` | [`example_warp_vector.f90`](../examples/example_warp_vector.f90) |
| `example_vtu_to_stl` | [`example_vtu_to_stl.f90`](../examples/example_vtu_to_stl.f90) |
| `example_velocity_gradient` | [`example_velocity_gradient.f90`](../examples/example_velocity_gradient.f90) |
| `example_temperature_gradient` | [`example_temperature_gradient.f90`](../examples/example_temperature_gradient.f90) |
| `example_surface_flux` | [`example_surface_flux.f90`](../examples/example_surface_flux.f90) |
| `example_stl_roundtrip` | [`example_stl_roundtrip.f90`](../examples/example_stl_roundtrip.f90) |
| `example_probe_profile` | [`example_probe_profile.f90`](../examples/example_probe_profile.f90) |
| `example_probe_history` | [`example_probe_history.f90`](../examples/example_probe_history.f90) |
| `example_obj_to_vtp` | [`example_obj_to_vtp.f90`](../examples/example_obj_to_vtp.f90) |
| `example_isovolume_comparison` | [`example_isovolume_comparison.f90`](../examples/example_isovolume_comparison.f90) |
| `example_calculator_speed` | [`example_calculator_speed.f90`](../examples/example_calculator_speed.f90) |
| `example_background` | [source](../examples/example_background.f90) |
| `example_reflection` | [source](../examples/example_reflection.f90) |
| `example_threshold` | [source](../examples/example_threshold.f90) |
| `example_array_metadata` | [source](../examples/example_array_metadata.f90) |
| `example_cell_contour_gui` | [source](../examples/example_cell_contour_gui.f90) |
| `example_cell_to_point` | [source](../examples/example_cell_to_point.f90) |
| `example_fbs_classes` | [source](../examples/example_fbs_classes.f90) |
| `example_animation_timer` | [source](../examples/example_animation_timer.f90) |
| `example_interactive_hotkeys` | [source](../examples/example_interactive_hotkeys.f90) |
| `example_lookup_table` | [source](../examples/example_lookup_table.f90) |
| `example_moving_mesh` | [source](../examples/example_moving_mesh.f90) |
| `example_changing_mesh` | [source](../examples/example_changing_mesh.f90) |
| `example_camera_style` | [source](../examples/example_camera_style.f90) |
| `example_mouse_events` | [source](../examples/example_mouse_events.f90) |
| `example_mesh_and_contour` | [source](../examples/example_mesh_and_contour.f90) |
| `example_mixed_vtu_topology` | [source](../examples/example_mixed_vtu_topology.f90) |
| `example_multicomponent_dataarray` | [source](../examples/example_multicomponent_dataarray.f90) |
| `example_vector_arrows` | [source](../examples/example_vector_arrows.f90) |
| `example_sphere_glyphs` | [source](../examples/example_sphere_glyphs.f90) |
| `example_beam_bending` | [source](../examples/example_beam_bending.f90) |
| `example_blocks` | [source](../examples/example_blocks.f90) |
| `example_cell_vectors` | [source](../examples/example_cell_vectors.f90) |
| `example_save_png` | [source](../examples/example_save_png.f90) |
| `example_offscreen_render` | [source](../examples/example_offscreen_render.f90) |
| `example_point_cell_coloring` | [source](../examples/example_point_cell_coloring.f90) |
| `example_pvd_arrays` | [source](../examples/example_pvd_arrays.f90) |
| `example_pvd_interactive_gui` | [source](../examples/example_pvd_interactive_gui.f90) |
| `example_scalar_bar` | [source](../examples/example_scalar_bar.f90) |
| `example_standard_arrays` | [source](../examples/example_standard_arrays.f90) |
| `example_structured_vectors_cells` | [source](../examples/example_structured_vectors_cells.f90) |
| `example_tetra_volume_contour` | [source](../examples/example_tetra_volume_contour.f90) |
| `example_vtu_topology` | [source](../examples/example_vtu_topology.f90) |

PVD examples require two distinct VTU paths with compatible Temperature arrays; use the tutorial input and its generated output. / PVD örnekleri uyumlu Temperature dizileri içeren iki farklı VTU yolu ister; öğretici girdi ve üretilen çıktıyı kullanın.

SDK consumer: [build instructions](../README.md).

## Axis examples / Eksen örnekleri

| Target | Source | Description / Açıklama |
|---|---|---|
| `example_axes_3d` | [source](../examples/example_axes_3d.f90) | Cube axes, grid, independent ticks / Küp eksenleri, grid, bağımsız işaretler |
| `example_axes_2d` | [source](../examples/example_axes_2d.f90) | Screen axes and external Y title / Ekran eksenleri ve dış Y başlığı |
| `example_polar_axes` | [source](../examples/example_polar_axes.f90) | Circular and elliptical polar axes / Dairesel ve eliptik polar eksenler |

Axis examples are CMake targets. Polar axes are included in v0.1.6-beta. / Eksen örnekleri CMake hedefleridir. Polar eksenler v0.1.6-beta kapsamındadır. See [AXIS.md](AXIS.md) and [POLAR_AXIS.md](POLAR_AXIS.md).

## Clip examples / Kesme örnekleri

| Target | Source | Description / Açıklama |
|---|---|---|
| `example_clip` | [source](../examples/example_clip.f90) | Plane clipping / Düzlemle kesme |
| `example_clip_geometry` | [source](../examples/example_clip_geometry.f90) | Box, sphere, cylinder and Boolean clipping / Kutu, küre, silindir ve birleşik kesme |

See [CLIP.md](CLIP.md) for usage / Kullanım için CLIP.md.

## Slice examples / Kesit örnekleri

| Target | Source | Description / Açıklama |
|---|---|---|
| `example_slice_geometry` | [source](../examples/example_slice_geometry.f90) | Single X section / Tek X kesiti |
| `example_slice_directions` | [source](../examples/example_slice_directions.f90) | Multiple X, Y or Z sections / Çoklu X, Y veya Z kesitleri |

CMake targets only. See [SLICE.md](SLICE.md).

## Camera examples / Kamera örnekleri

| Target | Source | Description / Açıklama |
|---|---|---|
| `example_camera_directions` | [source](../examples/example_camera_directions.f90) | Eight fixed views / Sekiz sabit yön |
| `example_camera_interactive` | [source](../examples/example_camera_interactive.f90) | Keys 1–8, Fortran callback / Tuşlarla yön seçimi |

CMake targets only. See [CAMERA.md](CAMERA.md).

## Vector arrays / Vektör dizileri

`example_multicomponent_dataarray` builds a three-component `Velocity` array with
`vtkDoubleArray%InsertNextTuple`. It retrieves the array by name through
`vtkPointData%GetArray` and checks both tuples and all six components through
`vtkDataArray` after releasing the original array and point data.

Örnek, üç bileşenli hız dizisini Fortran tarafında oluşturur. İlk iki nesne
serbest bırakıldıktan sonra `vtkDataArray` üzerinden (1, 2, 3) ve (-4, 5.5, 6)
vektörlerini ve her bileşeni ayrı ayrı denetler.

`ctest --test-dir check-core -C Release -V -R "^test_multicomponent_dataarray$"`

## Scalar bar / Skaler renk çubuğu

`example_scalar_bar` creates temperature and pressure arrays in Fortran using
`vtkDoubleArray` and `vtkPointData%AddArray`. Choose 1 for temperature or 2 for
pressure. Use `--check` to verify both arrays without opening a window.

Sıcaklık için 1, basınç için 2 seçin. `--check` seçeneği dört noktadaki
sekiz değeri pencere açmadan doğrular.

`ctest --test-dir check-core -C Release -V -R "^test_scalar_bar_fields$"`

## Scene control / Sahne yönetimi

Move the scalar bar, hide it for a time, or remove it from the scene. `bar` and
`renderer` are the objects of `example_scalar_bar`. Render the window again to
see the change.

Renk çubuğunu taşıyın, geçici olarak gizleyin veya sahneden kaldırın. `bar` ve
`renderer`, `example_scalar_bar` içindeki nesnelerdir. Değişikliği görmek için
pencereyi yeniden çizdirin.

```fortran
call bar%SetOrientationToHorizontal()
call bar%SetPosition([0.2_rp, 0.05_rp])
call bar%SetWidth(0.6_rp)
call bar%SetHeight(0.12_rp)
call bar%SetVisibility(.false.)
call bar%SetVisibility(.true.)
call renderer%RemoveActor2D(bar)
```

See the [method notes](CLASS_METHOD_MATRIX_TR_EN.md#method-notes--metot-notları)
for the limits of `RemoveActor2D` and `GetLookupTable`. / Sınırlar için metot
notlarına bakın.
