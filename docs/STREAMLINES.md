# Streamlines and stream surfaces / Akım çizgileri ve yüzeyleri

Build with `FORVTK_BUILD_TUTORIALS=ON`. Run from the source root, with the build and VTK DLL directories on PATH. The following examples use the rotating point-vector field from the regression fixtures; adjust executable paths to the generator configuration.

`FORVTK_BUILD_TUTORIALS=ON` ile derleyin. Kaynak kökünden çalıştırın; derleme ve VTK DLL dizinlerini PATH üzerinde tutun. Örnekler regresyon verisindeki dönel nokta vektör alanını kullanır. Yürütülebilir dosya yollarını üretece göre uyarlayın.

```powershell
example_streamlines tests/data/stream_rotation.vtu streamlines.vtp
example_stream_surface tests/data/stream_rotation.vtu surface.vtp
```

`vtkStreamTracer` supports forward, backward and both directions, RK2/RK4/RK45 and adaptive step/error controls for RK45. `vtkStreamSurface` inherits tracer settings but VTK 9.6 does not forward all of them. Use ordered seeds via `SetSourceData`, not `SetStartPosition`.

`vtkStreamTracer` ileri, geri ve çift yönü, RK2/RK4/RK45 ve RK45 için adaptif adım/hata kontrolünü destekler. `vtkStreamSurface` kalıtılan tüm ayarları iç tracer'a aktarmaz. Sıralı tohumlar için `SetSourceData` kullanın.

| Mode / Mod | Limits / Sınırlar |
|---|---|
| Simple / Basit | Triangle strips; maximum steps also controls strip count. Both directions can join unrelated lines; use separate filters. / Üçgen şeritler; adım sınırı şerit sayısını da belirler. Çift yön ilgisiz çizgileri birleştirebilir; ayrı filtre kullanın. |
| Iterative / İteratif | `SetUseIterativeSeeding(.true.)`; point vectors required; propagation limits each step, not total length; repeated points and unmatched edges may occur. / Nokta vektörleri gerekir; ilerleme sınırı her adım içindir; yinelenen noktalar ve eşleşmeyen kenarlar oluşabilir. |

`vtkEvenlySpacedStreamlines2D` covers a flat input (constant z) with streamlines at a given distance. Set the first seed with `SetStartPosition` and the distance, in cell lengths, with `SetSeparatingDistance`. Use at least one cell length. An invalid distance, a missing vector array or a start position outside the input gives a VTK error and an empty output. The array names `IntegrationTime`, `Vorticity`, `Rotation` and `AngularVelocity` cannot be used for the vectors.

`vtkEvenlySpacedStreamlines2D` düz bir girdiyi (sabit z) verilen aralıkta akım çizgileriyle doldurur. İlk tohumu `SetStartPosition`, hücre uzunluğu cinsinden aralığı `SetSeparatingDistance` belirler. En az bir hücre uzunluğu kullanın. Geçersiz aralık, eksik vektör dizisi veya girdi dışındaki başlangıç konumu VTK hatası ve boş çıktı verir. `IntegrationTime`, `Vorticity`, `Rotation` ve `AngularVelocity` adları vektör dizisi için kullanılamaz.

For both surface modes, terminal speed, maximum error, minimum/maximum integration step and start position have no effect in VTK 9.6. / Her iki yüzey modunda terminal hız, maksimum hata, minimum/maksimum integrasyon adımı ve başlangıç konumu etkisizdir.

## Vector field analysis / Vektör alanı analizi

These classes read point vectors with three components. An invalid setting gives a VTK error and empty outputs. / Bu sınıflar üç bileşenli nokta vektörlerini okur. Geçersiz ayar VTK hatası ve boş çıktı verir.

| Class / Sınıf | Result / Sonuç |
|---|---|
| `vtkParallelVectors` | Lines where two vector fields are parallel. Set both names with `SetFirstVectorFieldName` and `SetSecondVectorFieldName`. / İki vektör alanının paralel olduğu çizgiler. Adları `SetFirstVectorFieldName` ve `SetSecondVectorFieldName` verir. |
| `vtkVortexCore` | Vortex core lines with vortex criteria as point arrays. / Girdap çekirdeği çizgileri ve nokta dizisi olarak girdap ölçütleri. |
| `vtkVectorFieldTopology` | `GetOutput(data, port)`: 0 critical points, 1 separating lines, 2 separating surfaces (`SetComputeSurfaces`). `SetMaxNumSteps(0)` gives the critical points only. / 0 kritik noktalar, 1 ayırıcı çizgiler, 2 ayırıcı yüzeyler (`SetComputeSurfaces`). `SetMaxNumSteps(0)` yalnız kritik noktaları verir. |

The following code finds the critical points, the separating lines and the vortex core lines of the array `Velocity`. `grid` is a `vtkUnstructuredGrid` with 3D cells. / Aşağıdaki kod `Velocity` dizisinin kritik noktalarını, ayırıcı çizgilerini ve girdap çekirdeği çizgilerini bulur. `grid`, 3B hücreli bir `vtkUnstructuredGrid` nesnesidir.

```fortran
type(vtkVectorFieldTopology) :: topology
type(vtkVortexCore) :: core
type(vtkPolyData) :: critical_points, separating_lines, core_lines

call topology%New()
call topology%SetInputData(grid)
call topology%SetInputArrayToProcess(0_ip, 0_ip, 0_ip, FIELD_ASSOCIATION_POINTS, 'Velocity')
call topology%SetIntegrationStepSize(0.25_rp)
call topology%Update()
call topology%GetOutput(critical_points, 0_ip)
call topology%GetOutput(separating_lines, 1_ip)

call core%New()
call core%SetInputData(grid)
call core%SetInputArrayToProcess(0_ip, 0_ip, 0_ip, FIELD_ASSOCIATION_POINTS, 'Velocity')
call core%Update()
call core%GetOutput(core_lines)
```

[`example_vortex_core`](../examples/example_vortex_core.f90) writes the core lines as tubes: / çekirdek çizgilerini tüp olarak yazar:

```powershell
example_vortex_core tests/data/vector_core.vtu vortex_core.vtp
```

The regression tests contain complete programs with known results: / Bilinen sonuçlu tam programlar regresyon testlerindedir: [`test_vector_field_topology`](../tests/test_vector_field_topology.f90), [`test_vortex_core`](../tests/test_vortex_core.f90), [`test_parallel_vectors`](../tests/test_parallel_vectors.f90), [`test_evenly_spaced_streamlines`](../tests/test_evenly_spaced_streamlines.f90), [`test_tube_filter`](../tests/test_tube_filter.f90).

### Limits of VTK 9.6 / VTK 9.6 kaynaklı sınırlar

These limits come from the VTK algorithms and also apply in C++. / Bu sınırlar VTK algoritmalarından gelir, C++ kullanımında da geçerlidir.

| Class / Sınıf | Limit / Sınır |
|---|---|
| `vtkEvenlySpacedStreamlines2D` | Flat input only. The names `IntegrationTime`, `Vorticity`, `Rotation` and `AngularVelocity` cannot be used for the vectors. / Yalnız düz girdi. `IntegrationTime`, `Vorticity`, `Rotation` ve `AngularVelocity` adları vektörler için kullanılamaz. |
| `vtkParallelVectors` | Linear 3D cells and point vectors only. A line can be interrupted at cell edges, at face diagonals and on faces where both fields vary in one direction only. / Yalnız doğrusal 3B hücreler ve nokta vektörleri. Çizgi hücre kenarlarında, yüz köşegenlerinde ve iki alanın da tek yönde değiştiği yüzlerde kesilebilir. |
| `vtkVortexCore` | The limits of `vtkParallelVectors` apply. Criteria have the scaling of VTK, not of the literature. The names `jacobian`, `vorticity` and `acceleration` cannot be used for the velocity. The higher-order method returns wrong lines. / `vtkParallelVectors` sınırları geçerlidir. Ölçütler literatürün değil VTK'nın ölçeğindedir. `jacobian`, `vorticity` ve `acceleration` adları hız için kullanılamaz. Yüksek mertebeli yöntem yanlış çizgi üretir. |
| `vtkVectorFieldTopology` | Flat 2D input (constant z) or 3D cells, point vectors only. A filter used with 3D cells cannot return to 2D; create a new one. Steps and distances are in cell lengths; use values below 1 on coarse grids. / Düz 2B girdi (sabit z) veya 3B hücreler, yalnız nokta vektörleri. 3B hücrelerle kullanılan filtre 2B'ye dönemez; yenisini oluşturun. Adım ve uzaklık hücre uzunluğu cinsindendir; kaba ağlarda 1'den küçük değer kullanın. |

### Limits of the ForVtk bindings / ForVtk binding sınırları

VTK offers more here. These parts are not bound yet. / VTK burada daha fazlasını sunar. Bu bölümler henüz bağlanmadı.

| Class / Sınıf | Not available / Henüz yok |
|---|---|
| Streamline, surface and analysis classes / Akım çizgisi, yüzey ve analiz sınıfları | Input other than `vtkUnstructuredGrid`. / `vtkUnstructuredGrid` dışındaki girdiler. |
| `vtkEvenlySpacedStreamlines2D` | Solver, step size, step unit and `Get` methods. / Çözücü, adım boyu, adım birimi ve `Get` metotları. |
| `vtkVortexCore` | `HigherOrderMethod` (left out because of the VTK error above) and `FasterApproximation`. / `HigherOrderMethod` (yukarıdaki VTK hatası nedeniyle eklenmedi) ve `FasterApproximation`. |
| `vtkVectorFieldTopology` | Boundary switch points, iterative seeding, step unit and `Get` methods. / Sınır geçiş noktaları, yinelemeli tohumlama, adım birimi ve `Get` metotları. |

ForVtk stops with a VTK error where the input would make VTK 9.6 crash or return a wrong result without a message. / ForVtk, VTK 9.6'yı çökertecek veya uyarısız yanlış sonuç verdirecek girdilerde VTK hatasıyla durur.

## Tubes and tracer output / Tüpler ve izleyici çıktısı

`vtkTubeFilter` puts a tube around each line of a `vtkPolyData`, for example the output of `vtkStreamTracer`. Use `SetRadius` and `SetNumberOfSides`, and `CappingOn` to close the ends. `SetVaryRadiusToVaryRadiusByScalar` scales the radius from `Radius` to `Radius*RadiusFactor` over the scalar range. `SetVaryRadiusToVaryRadiusByAbsoluteScalar` uses the scalar as the radius. Choose the point array with `SetInputArrayToProcess`.

`vtkTubeFilter`, `vtkPolyData` içindeki her çizginin çevresine tüp oluşturur; örneğin `vtkStreamTracer` çıktısı. `SetRadius` ve `SetNumberOfSides` boyutu, `CappingOn` kapalı uçları belirler. `SetVaryRadiusToVaryRadiusByScalar` yarıçapı skaler aralığı boyunca `Radius` ile `Radius*RadiusFactor` arasında değiştirir. `SetVaryRadiusToVaryRadiusByAbsoluteScalar` skaleri doğrudan yarıçap olarak kullanır. Nokta dizisini `SetInputArrayToProcess` seçer.

```fortran
call tube%New()
call tube%SetInputData(lines)
call tube%SetRadius(0.01_rp)
call tube%SetNumberOfSides(12_ip)
call tube%Update()
call tube%GetOutput(mesh)
```

`vtkStreamTracer` adds the arrays `Vorticity`, `Rotation` and `AngularVelocity` by default. They replace input arrays with the same names; `SetComputeVorticity(.false.)` keeps the input arrays. `SetIntegrationStepUnit` takes 1 for lengths or 2 for cell lengths.

`vtkStreamTracer` varsayılan olarak `Vorticity`, `Rotation` ve `AngularVelocity` dizilerini ekler. Bunlar aynı adlı girdi dizilerinin yerine geçer; `SetComputeVorticity(.false.)` girdi dizilerini korur. `SetIntegrationStepUnit` için 1 uzunluk, 2 hücre uzunluğudur.
