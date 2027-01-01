# Streamlines and stream surfaces / Akım çizgileri ve yüzeyleri

Build with `FORVTK_BUILD_TUTORIALS=ON`. Run from the source root, with the build and VTK DLL directories on PATH. The following examples use the rotating point-vector field from the regression fixtures; adjust executable paths to the generator configuration.

`FORVTK_BUILD_TUTORIALS=ON` ile derleyin. Kaynak kökünden çalıştırın; derleme ve VTK DLL dizinlerini PATH üzerinde tutun. Örnekler regresyon verisindeki dönel nokta vektör alanını kullanır. Yürütülebilir dosya yollarını üretece göre uyarlayın.

```powershell
example_streamlines tests/data/stream_rotation.vtu streamlines.vtp
example_stream_surface tests/data/stream_rotation.vtu surface.vtp
```

`vtkStreamTracer` supports forward, backward and both directions, RK2/RK4/RK45 and adaptive step/error controls for RK45. `vtkStreamSurface` inherits tracer settings but VTK 9.6 does not forward all of them. Use ordered seeds via `SetSourceData`, not `SetStartPosition`. Both accept unstructured and [structured grids](STRUCTURED_GRIDS.md). `Update(ok)` gives false if there are no such vectors; seeds outside of the grid give no lines and true.

`vtkStreamTracer` ileri, geri ve çift yönü, RK2/RK4/RK45 ve RK45 için adaptif adım/hata kontrolünü destekler. `vtkStreamSurface` kalıtılan tüm ayarları iç tracer'a aktarmaz. Sıralı tohumlar için `SetSourceData` kullanın. İkisi de yapısal olmayan ve [yapısal ağları](STRUCTURED_GRIDS.md) kabul eder. Vektör dizisi yoksa `Update(ok)` yanlış döndürür; ağ dışındaki tohumlar çizgi vermez, sonuç doğrudur.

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
| Analysis classes / Analiz sınıfları | Input other than `vtkUnstructuredGrid`. / `vtkUnstructuredGrid` dışındaki girdiler. |
| `vtkEvenlySpacedStreamlines2D` | Solver, step size, step unit and `Get` methods. / Çözücü, adım boyu, adım birimi ve `Get` metotları. |
| `vtkVortexCore` | `HigherOrderMethod` (left out because of the VTK error above) and `FasterApproximation`. / `HigherOrderMethod` (yukarıdaki VTK hatası nedeniyle eklenmedi) ve `FasterApproximation`. |
| `vtkVectorFieldTopology` | Boundary switch points, iterative seeding, step unit and `Get` methods. / Sınır geçiş noktaları, yinelemeli tohumlama, adım birimi ve `Get` metotları. |

ForVtk stops with a VTK error where the input would make VTK 9.6 crash or return a wrong result without a message. / ForVtk, VTK 9.6'yı çökertecek veya uyarısız yanlış sonuç verdirecek girdilerde VTK hatasıyla durur.

## Pathlines from time steps in memory / Bellekteki zaman adımlarından yörünge çizgileri

`vtkParticlePathFilter` follows particles through a flow that changes with time. A streamline from `vtkStreamTracer` belongs to one instant; in unsteady flow the two are different.

`ForVtkTemporalSource` gives the time steps to the filter. **It is a ForVtk helper. VTK has no class with this name.** It keeps one mesh and one velocity field for each time step in memory. The points of the mesh can [move](#moving-meshes--hareketli-ağlar), and the solver can [make a new mesh](#new-meshes--yeni-ağlar). No VTU or PVD file is needed.

`vtkParticlePathFilter`, parçacıkları zamanla değişen akışta izler. `vtkStreamTracer` akım çizgisi tek bir ana aittir; zamana bağlı akışta ikisi farklıdır.

`ForVtkTemporalSource`, zaman adımlarını filtreye sunar. **ForVtk'ye özgü yardımcı bir sınıftır. VTK'da bu adda bir sınıf yoktur.** Bellekte bir ağ ve her zaman adımı için bir hız alanı tutar. Ağın noktaları [hareket edebilir](#moving-meshes--hareketli-ağlar), çözücü [yeni ağ kurabilir](#new-meshes--yeni-ağlar). VTU veya PVD dosyası gerekmez.

```fortran
call source%New()
call source%SetMesh(grid)
do step = 1, steps
    ! ... the solver computes time and velocity(3,points)
    call source%AddTimeStep(time, velocity)
end do
call path%New()
call path%ForVtkSetInputSource(source)
call path%SetInputData(1_ip, seeds)
call path%UpdateTimeStep(time)
call path%GetOutput(lines)
```

### Data and memory / Veri ve bellek

- `SetMesh` copies points and cells once. All time steps share them. The mesh and the source of a filter cannot be replaced; use new objects.
- `AddTimeStep` copies the velocity. The solver can change its array after the call. VTK gets a separate data object for each time step.
- Source, filter, seeds and output can be deleted in any order. All time steps stay in memory until the source and its filters are deleted, or two steps [while the solver runs](#tracking-while-the-solver-runs--çözücü-çalışırken-izleme).
- `SetMesh` noktaları ve hücreleri bir kez kopyalar. Tüm zaman adımları bunları paylaşır. Ağ ve filtrenin kaynağı değiştirilemez; yeni nesne kullanın.
- `AddTimeStep` hızı kopyalar. Çözücü, çağrıdan sonra kendi dizisini değiştirebilir. VTK her zaman adımı için ayrı bir veri nesnesi alır.
- Kaynak, filtre, tohumlar ve çıktı istenen sırayla silinebilir. Tüm zaman adımları, kaynak ve filtreleri silinene kadar bellekte kalır; [çözücü çalışırken izlemede](#tracking-while-the-solver-runs--çözücü-çalışırken-izleme) yalnız iki adım kalır.

| 1,000,000 points, 970,299 hexahedra / nokta, altı yüzlü | Calculated / Hesap | Measured / Ölçüm |
|---|---|---|
| Each time step / Her zaman adımı | 24.0 MB | 24.05 MB |
| `SetMesh`: points, cells, search structure / noktalar, hücreler, arama yapısı | - | 174.5 MB |

Measured as private memory of a Windows process with 20 time steps (1 MB = 10^6 bytes). / 20 zaman adımlı bir Windows sürecinin özel belleği olarak ölçüldü.

### Time values / Zaman değerleri

| Call / Çağrı | Result / Sonuç |
|---|---|
| `AddTimeStep`: repeated, earlier, NaN or infinite time; wrong array size / yinelenen, daha erken, NaN veya sonsuz zaman; yanlış dizi boyutu | Refused, nothing changes. `ok` is false; without `ok` the program stops. / Reddedilir, hiçbir şey değişmez. `ok` yanlış olur; `ok` yoksa program durur. |
| `UpdateTimeStep` between two steps / iki adım arasında | The paths end at the earlier step. / Yörüngeler önceki adımda biter. |
| Before the first step / İlk adımdan önce | Only the start points. / Yalnız başlangıç noktaları. |
| After the last step / Son adımdan sonra | The paths end at the last step; no extrapolation. / Yörüngeler son adımda biter; dışdeğerleme yapılmaz. |
| NaN or infinity / NaN veya sonsuz | Refused, the output does not change. / Reddedilir, çıktı değişmez. |

An earlier time than in the last call is allowed. The filter then repeats the **forward** tracking from the first step. This is not tracking backward in time, which the filter cannot do. A new time step also starts the tracking again, if the source keeps all steps.

Son çağrıdakinden daha erken bir zaman istenebilir. Filtre bu durumda **ileri** izlemeyi ilk adımdan yineler. Bu, zamanda geriye doğru izleme değildir; filtre bunu yapamaz. Kaynak tüm adımları tutuyorsa yeni bir zaman adımı eklendiğinde de izleme baştan başlar.

### Accuracy and limits / Doğruluk ve sınırlar

- VTK interpolates the velocity linearly between two time steps and makes two Runge-Kutta 4 steps in each interval. The accuracy depends on the size of the time steps, see the table below. / VTK, hızı iki zaman adımı arasında doğrusal ara değerler ve her aralıkta iki Runge-Kutta 4 adımı atar. Doğruluk zaman adımlarının büyüklüğüne bağlıdır; aşağıdaki tabloya bakın.
- A path has one point for each time step. It ends at the last step inside the mesh, or when the velocity becomes zero. A seed outside the mesh gives no path; equal seeds give one. / Yörüngede her zaman adımı için bir nokta vardır. Yörünge ağ içindeki son adımda veya hız sıfır olunca biter. Ağ dışındaki tohum yörünge vermez; eşit tohumlar tek yörünge verir.
- ForVtk corrects two VTK 9.6 results of `vtkParticlePathFilter`: wrong cell points when one path has a single point and another has more, and mixed paths with threads. The filter therefore tracks the particles in one thread. This is a setting of the filter object; other filters and the thread settings of VTK do not change. Using the same source or filter from several threads at the same time is not tested. / ForVtk, `vtkParticlePathFilter` için iki VTK 9.6 sonucunu düzeltir: bir yörünge tek, diğeri çok noktalı olduğunda yanlış hücre noktaları ve iş parçacıklarıyla karışan yörüngeler. Bu nedenle filtre parçacıkları tek iş parçacığında izler. Bu, filtre nesnesinin ayarıdır; diğer filtreler ve VTK iş parçacığı ayarları değişmez. Aynı kaynağın veya filtrenin birden çok iş parçacığından aynı anda kullanılması sınanmadı.
- Cells that change with time need a grid in the time step: see [new meshes](#new-meshes--yeni-ağlar). / Zamanla değişen hücreler için zaman adımında ağ verin: bkz. [yeni ağlar](#new-meshes--yeni-ağlar).

| Measured distance from the exact end point / Kesin uç noktaya ölçülen uzaklık | Time steps / Zaman adımı | Error / Hata |
|---|---|---|
| Velocity cos(t), time 0 to 1.2, path length 0.93 / Hız cos(t), zaman 0-1,2, yol uzunluğu 0,93 | 4, 8, 128 | 7.0e-3, 1.7e-3, 6.9e-6 |
| Steady rotation, radius 1, angle 6 rad / Durağan dönme, yarıçap 1, açı 6 rad | 6, 12, 96 | 3.1e-3, 2.0e-4, 5.3e-8 |

Half the time step gives about a quarter of the interpolation error. A velocity that is linear in time has no interpolation error, also with unequal time steps. Compare two step sizes to check your own data.

Zaman adımı yarıya inince ara değerleme hatası yaklaşık dörtte bire iner. Zamanda doğrusal değişen hızda, eşit olmayan adımlarda da ara değerleme hatası oluşmaz. Kendi verinizi iki farklı adım büyüklüğüyle karşılaştırarak denetleyin.

### Streaklines and particles / İz çizgileri ve parçacıklar

`vtkStreaklineFilter` and `vtkParticleTracer` use the same source, seeds and time rules as `vtkParticlePathFilter`. Only the result is different:

`vtkStreaklineFilter` ve `vtkParticleTracer`; kaynak, tohumlar ve zaman kuralları bakımından `vtkParticlePathFilter` ile aynıdır. Yalnız sonuç farklıdır:

| Class / Sınıf | Result at the given time / Verilen zamandaki sonuç |
|---|---|
| `vtkStreamTracer` | Streamline: a line along the velocity of one instant. / Akım çizgisi: tek bir andaki hız boyunca çizgi. |
| `vtkParticlePathFilter` | Pathline: where one particle was in each time step. / Yörünge çizgisi: bir parçacığın her zaman adımındaki yeri. |
| `vtkStreaklineFilter` | Streakline: where all particles released from one seed are now, like dye in water. / İz çizgisi: bir tohumdan bırakılan tüm parçacıkların şimdiki yeri; suya bırakılan boya gibi. |
| `vtkParticleTracer` | The particles as points, without cells. / Nokta olarak parçacıklar, hücre yok. |

```fortran
call streak%New()
call streak%ForVtkSetInputSource(source)
call streak%SetInputData(1_ip, seeds)
call streak%UpdateTimeStep(time)
call streak%GetOutput(lines)
```

- **Streaklines:** each seed releases a particle in every time step. A line goes from the oldest particle to the seed. Particles that left the mesh are not in the line, and the line joins their neighbours. / **İz çizgileri:** her tohum her zaman adımında bir parçacık bırakır. Çizgi en eski parçacıktan tohuma gider. Ağdan çıkan parçacıklar çizgide yoktur; çizgi komşularını birleştirir.
- **Lines, difference from VTK:** `vtkStreaklineFilter` of VTK 9.6.2 joins particles of the same age from different seeds. It also uses the age as an array index, so its lines are wrong when the time steps are not 1 apart, and it can read or write outside the array and stop the program. ForVtk takes the particles from VTK and joins those of one seed, in the order of their release. The positions are those of VTK; the lines and the order of the points are different. / **Çizgiler, VTK'dan farkı:** VTK 9.6.2 `vtkStreaklineFilter` sınıfı farklı tohumların aynı yaştaki parçacıklarını birleştirir. Ayrıca yaşı dizi indeksi olarak kullanır; bu nedenle zaman adımlarının aralığı 1 değilse çizgiler yanlıştır, dizi dışına erişip programı durdurabilir. ForVtk parçacıkları VTK'dan alır ve aynı tohumun parçacıklarını bırakılma sırasıyla birleştirir. Konumlar VTK'nınkidir; çizgiler ve nokta sırası farklıdır.
- **Particles:** `SetForceReinjectionEveryNSteps(n)` of `vtkParticleTracer` releases new particles in every n-th time step. With 0, the default, only the first step has them. Add vertices with `ForVtkInsertNextVertex` to draw the points. / **Parçacıklar:** `vtkParticleTracer` sınıfının `SetForceReinjectionEveryNSteps(n)` metodu her n. zaman adımında yeni parçacık bırakır. Varsayılan 0 değerinde yalnız ilk adımda bırakılır. Noktaları çizmek için `ForVtkInsertNextVertex` ile köşe hücresi ekleyin.
- **Threads:** these two filters can use the threads of VTK from 100 particles, so the order of the particles in `vtkParticleTracer` can change. Find a particle with `InjectedPointId` (seed) and `InjectionStepId` (time step of its release). / **İş parçacıkları:** bu iki filtre 100 parçacıktan itibaren VTK iş parçacıklarını kullanabilir; bu nedenle `vtkParticleTracer` çıktısında parçacık sırası değişebilir. Parçacığı `InjectedPointId` (tohum) ve `InjectionStepId` (bırakıldığı zaman adımı) ile bulun.
- **Rotation arrays, difference from VTK:** for a fixed mesh VTK 9.6.2 has a static mode (`MeshOverTime`). In this mode it computes `Vorticity`, `AngularVelocity` and `Rotation` with the velocity of the previous time step. ForVtk uses the same-topology mode for all three filters, which takes the current time step. The arrays therefore differ from those of a VTK program in static mode; the positions do not. / **Dönme dizileri, VTK'dan farkı:** VTK 9.6.2, sabit ağ için statik bir kip (`MeshOverTime`) sunar. Bu kipte `Vorticity`, `AngularVelocity` ve `Rotation` önceki zaman adımının hızıyla hesaplanır. ForVtk üç filtrede de geçerli zaman adımını kullanan aynı topoloji kipini seçer. Bu nedenle diziler statik kipteki bir VTK programından farklıdır; konumlar aynıdır.
- **Only x in `Vorticity`:** this comes from VTK 9.6.2, not from ForVtk. VTK computes the three components but does not set the number of components of the output array, so the array keeps only x. ForVtk does not change it. `AngularVelocity` uses the full vector. Use `vtkGradientFilter` for the full vorticity. / **`Vorticity` içinde yalnız x:** bu, ForVtk'dan değil VTK 9.6.2'den kaynaklanır. VTK üç bileşeni hesaplar, ancak çıktı dizisinin bileşen sayısını ayarlamadığı için dizide yalnız x kalır. ForVtk bunu değiştirmez. `AngularVelocity` tam vektörü kullanır. Tam girdaplılık için `vtkGradientFilter` kullanın.

[example_unsteady_flow.f90](../examples/example_unsteady_flow.f90) writes pathlines, streaklines and particles of one unsteady flow from time steps in memory. / Bellekteki zaman adımlarından aynı akışın yörünge çizgilerini, iz çizgilerini ve parçacıklarını yazar.

```powershell
example_unsteady_flow flow
```

### Tracking while the solver runs / Çözücü çalışırken izleme

Call `SetNoPriorTemporalAccessInformationKey` before the first time step. The source then keeps the velocity of **two time steps** and drops older ones, and the filters go on from their last step. The three filters give the same results as with all steps in memory.

**This method does more than the VTK method of the same name.** In VTK it only tells the filters not to ask for earlier steps, and it frees no memory. In ForVtk it also makes the source drop old steps and refuse calls that need them.

İlk zaman adımından önce `SetNoPriorTemporalAccessInformationKey` çağırın. Kaynak bu durumda yalnız **iki zaman adımının** hızını tutar, eskileri bırakır; filtreler son adımlarından devam eder. Üç filtre de tüm adımlar bellekteyken verdikleri sonuçları verir.

**Bu metot, aynı adlı VTK metodundan fazlasını yapar.** VTK'da yalnız filtrelere önceki adımları istememelerini bildirir, bellek boşaltmaz. ForVtk'de ayrıca kaynağın eski adımları bırakmasını ve onları gerektiren çağrıları reddetmesini sağlar.

```fortran
call source%New()
call source%SetMesh(grid)
call source%SetNoPriorTemporalAccessInformationKey()
call streak%New()
call streak%ForVtkSetInputSource(source)
call streak%SetInputData(1_ip, seeds)
do step = 1, steps
    ! ... the solver computes time and velocity(3,points)
    call source%AddTimeStep(time, velocity)
    call streak%UpdateTimeStep(time)
end do
call streak%GetOutput(lines)
```

- **Update each filter after each `AddTimeStep`.** `AddTimeStep` is refused if it would drop a step that a connected filter did not use yet. A refused call changes nothing in the source or the filters. Update or delete that filter, then add the step again. A filter cannot be disconnected in another way. / **Her `AddTimeStep` sonrasında her filtreyi güncelleyin.** `AddTimeStep`, bağlı bir filtrenin henüz kullanmadığı adımı düşürecekse reddedilir. Reddedilen çağrı kaynakta ve filtrelerde hiçbir şeyi değiştirmez. O filtreyi güncelleyin veya silin, sonra adımı yeniden ekleyin. Filtrenin bağlantısı başka yolla kaldırılamaz.
- Connect the filters before the third step. Later the first step is gone, and the source is refused. / Filtreleri üçüncü adımdan önce bağlayın. Daha sonra ilk adım bulunmadığından kaynak reddedilir.
- After the first `UpdateTimeStep`, an earlier time and other seeds are refused, because the old steps are gone. A new value of `SetForceReinjectionEveryNSteps` is used from the next step. / İlk `UpdateTimeStep` sonrasında daha erken zaman ve başka tohumlar reddedilir, çünkü eski adımlar yoktur. `SetForceReinjectionEveryNSteps` için yeni değer sonraki adımdan başlayarak kullanılır.
- `GetNumberOfTimeSteps` counts all added steps. VTK adds the field array `time_steps` with the used times to the output. / `GetNumberOfTimeSteps` eklenen tüm adımları sayar. VTK, kullanılan zamanları içeren `time_steps` alan dizisini çıktıya ekler.

**Memory of the velocity fields** / **Hız alanlarının belleği.** 1,000,000 points, 40 time steps, one particle / nokta, zaman adımı, tek parçacık:

| Source / Kaynak | Filter update / Filtre güncellemesi | Largest / En büyük |
|---|---|---|
| All steps / Tüm adımlar | After the last step / Son adımdan sonra | 962.0 MB |
| Two steps / İki adım | After each step / Her adımdan sonra | 48.1 MB (2 steps / adım) |
| Two steps / İki adım | After every second step / İki adımda bir | 72.2 MB (3 steps / adım) |
| Two steps / İki adım | Always one step behind / Hep bir adım geriden | 96.2 MB (4 steps / adım) |

The **source** always keeps two steps. A **filter** that is behind also holds the steps that it used last, until its next update. So a third or a fourth step can be in memory for a time, but not more, for any number of steps and filters. This is without the mesh and without the array of the solver. A moving mesh needs [more](#moving-meshes--hareketli-ağlar).

**Kaynak** her zaman iki adım tutar. Geride kalan bir **filtre**, son kullandığı adımları da bir sonraki güncellemesine kadar tutar. Bu nedenle adım ve filtre sayısından bağımsız olarak, bellekte bir süre üçüncü veya dördüncü bir adım bulunabilir, daha fazlası bulunmaz. Ağ ve çözücünün kendi dizisi dahil değildir. Hareketli ağ [daha fazlasını](#moving-meshes--hareketli-ağlar) ister.

**Memory of the particles** / **Parçacıkların belleği.** This part does not depend on the mesh, and dropping old steps does not make it smaller. 10,000 seeds, small mesh / Bu bölüm ağa bağlı değildir, eski adımların bırakılması onu azaltmaz. 10.000 tohum, küçük ağ:

| Filter / Filtre | 50 steps / adım | 100 steps / adım | Grows with / Neyle artar |
|---|---|---|---|
| `vtkParticleTracer`, no new particles / yeni parçacık yok | 3.7 MB | 3.6 MB | Particles / Parçacık |
| `vtkParticlePathFilter` | 98.9 MB | 192.9 MB | Seeds x steps / Tohum x adım |
| `vtkStreaklineFilter` | 213.5 MB | 422.3 MB | Seeds x steps / Tohum x adım |

Streaklines move all released particles in each step, so an update also takes longer as their number grows. Use fewer seeds for long runs. Measured as private memory of a Windows process (1 MB = 10^6 bytes). / İz çizgileri her adımda bırakılmış tüm parçacıkları taşır; bu nedenle sayıları arttıkça güncelleme süresi de uzar. Uzun hesaplarda daha az tohum kullanın. Ölçüm, bir Windows sürecinin özel belleğidir.

[example_solver_tracking.f90](../examples/example_solver_tracking.f90) tracks streaklines in a time loop and writes them at the end. / İz çizgilerini zaman döngüsü içinde izler ve sonunda yazar.

```powershell
example_solver_tracking streaklines.vtp
```

### Moving meshes / Hareketli ağlar

Give the positions of the mesh points with each time step. Use this if the points move and the cells stay the same, for example in an ALE solver.

Her zaman adımıyla birlikte ağ noktalarının konumlarını verin. Noktalar hareket ediyor ve hücreler aynı kalıyorsa, örneğin ALE çözücülerde, bunu kullanın.

```fortran
call source%SetMesh(grid)                             ! gives the cells
do step = 1, steps
    ! ... the solver computes time, velocity(3,points) and position(3,points)
    call source%AddTimeStep(time, velocity, position)
end do
```

**`velocity` is the velocity of the flow in space, not relative to the mesh.** Many ALE solvers have the relative velocity. Add the velocity of the mesh to it: `velocity = relative_velocity + mesh_velocity`. ForVtk and VTK do not compute or subtract the velocity of the mesh, and cannot see a wrong choice. If the mesh follows the flow, the relative velocity is zero and there are no paths. Positions and velocity must use the same fixed frame and the same units.

**`velocity`, akışın uzaydaki hızıdır, ağa göre bağıl hız değildir.** Birçok ALE çözücü bağıl hızı tutar. Ona ağ hızını ekleyin: `velocity = relative_velocity + mesh_velocity`. ForVtk ve VTK ağ hızını hesaplamaz, çıkarmaz ve yanlış seçimi fark edemez. Ağ akışı izliyorsa bağıl hız sıfırdır ve yörünge oluşmaz. Konumlar ve hız aynı sabit eksen takımını ve aynı birimleri kullanmalıdır.

| | Fixed mesh / Sabit ağ | Moving mesh / Hareketli ağ |
|---|---|---|
| Call / Çağrı | `AddTimeStep(time, velocity [, ok])` | `AddTimeStep(time, velocity, points [, ok])` |
| Arrays / Diziler | `velocity(3,n)` | `velocity(3,n)`, `points(3,n)` |
| Positions / Konumlar | From `SetMesh`, the same in all steps / `SetMesh` içinden, her adımda aynı | From `points`, new in each step / `points` içinden, her adımda yeni |
| Cells and `n` / Hücreler ve `n` | From `SetMesh` / `SetMesh` içinden | From `SetMesh` / `SetMesh` içinden |
| `velocity` | Velocity in space / Uzaydaki hız | Velocity in space / Uzaydaki hız |

Both calls copy the arrays. A refused call changes nothing: `ok` is false, and without `ok` the program stops. / İki çağrı da dizileri kopyalar. Reddedilen çağrı hiçbir şeyi değiştirmez: `ok` yanlış olur, `ok` yoksa program durur.

- **Every step or none.** The first step decides. A step of the other kind is refused, and so are a wrong array size and a position that is NaN or infinite. The positions of `SetMesh` are not used. / **Her adımda ya da hiçbirinde.** İlk adım belirler. Diğer türden adım reddedilir; yanlış dizi boyutu, NaN veya sonsuz konum da reddedilir. `SetMesh` içindeki konumlar kullanılmaz.
- **The cells stay the same after `SetMesh`.** `SetMesh` works one time only. A different number of points is refused. ForVtk **cannot** see a new mesh with the same number of points, or points in another order: the results are then wrong without a message. / **`SetMesh` sonrasında hücreler aynı kalır.** `SetMesh` yalnız bir kez çalışır. Farklı nokta sayısı reddedilir. ForVtk, aynı sayıda noktası olan yeni bir ağı veya sırası değişmiş noktaları **fark edemez**; sonuçlar uyarısız yanlış olur.
- **Order.** The points must have the order of `SetMesh`. ForVtk does not test the shape of the cells: a cell that is turned inside out can give wrong results. / **Sıra.** Noktalar `SetMesh` ile aynı sırada olmalıdır. ForVtk hücrelerin biçimini denetlemez; ters dönmüş hücre yanlış sonuç verebilir.
- **Between two steps** VTK takes the point in space, finds it in both meshes and interpolates the two velocities. It does not follow the mesh points. A pattern that moves with the mesh by more than a cell in one step is therefore smeared; use smaller time steps. / **İki adım arasında** VTK uzaydaki noktayı alır, iki ağda da bulur ve iki hızı ara değerler. Ağ noktalarını izlemez. Bu nedenle ağla birlikte bir adımda bir hücreden fazla ilerleyen yapılar bulanıklaşır; daha küçük zaman adımı kullanın.
- **At a moving wall** a point can be in only one of the two meshes. VTK then uses this one velocity, so the error is larger there, see the table. A particle stays while it is in one of the two meshes, so its last point can be outside the mesh of that time. / **Hareketli duvarda** nokta iki ağdan yalnız birinde olabilir. VTK o zaman yalnız bu hızı kullanır, bu yüzden hata orada daha büyüktür; tabloya bakın. Parçacık iki ağdan birinin içindeyken izlenir; bu nedenle son noktası o anın ağının dışında kalabilir.
- **Seeds do not move with the mesh.** A seed outside the mesh releases no particle. / **Tohumlar ağla birlikte hareket etmez.** Ağın dışında kalan tohum parçacık bırakmaz.
- Two steps in memory work as with a fixed mesh. / İki adımlı bellek kipi sabit ağdaki gibi çalışır.
- **New mesh.** If the solver can make a new mesh, do not use `SetMesh`: see [new meshes](#new-meshes--yeni-ağlar). / **Yeni ağ.** Çözücü yeni ağ kurabiliyorsa `SetMesh` kullanmayın: bkz. [yeni ağlar](#new-meshes--yeni-ağlar).

| Piston, length 1 to 1.6 / Piston, uzunluk 1'den 1,6'ya | 4 steps / adım | 8 | 16 |
|---|---|---|---|
| Error in the middle / Ortada hata | 9.1e-4 | 2.3e-4 | 5.7e-5 |
| Error at the moving wall / Hareketli duvarda hata | 3.5e-2 | 1.8e-2 | 8.8e-3 |

**Known limit of the numerical method.** Compare two step sizes, and use small steps if particles near a moving wall are important. / **Sayısal yöntemin bilinen sınırı.** İki adım büyüklüğünü karşılaştırın; hareketli duvara yakın parçacıklar önemliyse küçük adım kullanın.

These are distances from the exact solution. The ForVtk tests also compare with VTK used directly; there the difference is 0. This shows that ForVtk gives the result of VTK, not that the result is exact. / Bunlar kesin çözüme uzaklıklardır. ForVtk testleri ayrıca doğrudan kullanılan VTK ile karşılaştırır; orada fark 0'dır. Bu, ForVtk'nin VTK sonucunu verdiğini gösterir, sonucun kesin olduğunu değil.

Moving meshes are tested with hexahedra, tetrahedra, and a mix with wedges and pyramids. Not tested: data of a real ALE solver, cells of higher order, polyhedra. / Hareketli ağlar altı yüzlü, dört yüzlü ve bunların kama ve piramitlerle karışımı ile sınandı. Sınanmadı: gerçek bir ALE çözücünün verisi, yüksek mertebeli hücreler, polihedronlar.

Half the time step gives a quarter of the error inside, but only half of the error at the wall. / Zaman adımı yarıya inince hata içeride dörtte bire, duvarda ise yalnız yarıya iner.

**Memory** / **Bellek.** 1,000,000 points, 970,299 hexahedra, one particle / nokta, altı yüzlü, tek parçacık:

| Part / Bölüm | Memory / Bellek | Number / Sayı |
|---|---|---|
| Velocity / Hız | 24 MB | Each step in the source / Kaynaktaki her adım |
| Positions / Konumlar | 24 MB | Each step in the source / Kaynaktaki her adım |
| Search structure / Arama yapısı | about / yaklaşık 78 MB | The two steps that a filter uses; filters at the same step share it / Filtrenin kullandığı iki adım; aynı adımdaki filtreler paylaşır |
| Cells / Hücreler | 71 MB | One time / Bir kez |

| Moving mesh / Hareketli ağ | Largest / En büyük |
|---|---|
| Two steps, update after each step / İki adım, her adımdan sonra güncelleme | 349 MB |
| Two steps, always one step behind / İki adım, hep bir adım geriden | 420 MB |
| All of 20 steps / 20 adımın tümü | 1190 MB |

VTK needs a new search structure for each step. This took about 0.14 s per step here; with a fixed mesh it is made once. An earlier time makes them again. The memory of the particles does not depend on this, see the table above. / VTK her adım için yeni arama yapısı ister. Bu, burada adım başına yaklaşık 0,14 s sürdü; sabit ağda yalnız bir kez kurulur. Daha erken bir zaman istenirse yeniden kurulurlar. Parçacıkların belleği bundan bağımsızdır; yukarıdaki tabloya bakın.

[example_moving_mesh.f90](../examples/example_moving_mesh.f90) follows particles in a cylinder with a moving piston and changes the relative velocity of an ALE solver to the velocity in space. / Hareketli pistonlu bir silindirde parçacıkları izler ve ALE çözücünün bağıl hızını uzaydaki hıza çevirir.

```powershell
example_moving_mesh paths.vtp
```

### New meshes / Yeni ağlar

Give the mesh with the time step if the solver makes a new one: after remeshing, refinement, or when layers of cells are added or removed. The number of points, the cells and their types can change. Particles keep their number, age and path.

Çözücü yeni bir ağ kurduğunda ağı zaman adımıyla birlikte verin: yeniden ağ oluşturma, sıklaştırma, hücre katmanı ekleme veya çıkarma sonrasında. Nokta sayısı, hücreler ve hücre türleri değişebilir. Parçacıklar numarasını, yaşını ve yörüngesini korur.

```fortran
call source%New()                                      ! no SetMesh
call source%AddTimeStep(time, velocity, grid)          ! first step: always a vtkUnstructuredGrid
call source%AddTimeStep(time, velocity)                ! the mesh of the step before it
call source%AddTimeStep(time, velocity, position)      ! its cells, with moved points
call source%AddTimeStep(time, velocity, grid, ok, message)   ! a new mesh
```

- **`velocity(:,i)` belongs to point `i-1` of the last mesh.** It is the velocity of the flow in space, also after a new mesh; see [moving meshes](#moving-meshes--hareketli-ağlar) for ALE solvers. ForVtk copies points and cells. It does not use the arrays of the grid. / **`velocity(:,i)`, son ağın `i-1` numaralı noktasına aittir.** Yeni ağdan sonra da akışın uzaydaki hızıdır; ALE çözücüler için [hareketli ağlar](#moving-meshes--hareketli-ağlar) bölümüne bakın. ForVtk noktaları ve hücreleri kopyalar, ağın dizilerini kullanmaz.
- **The first step decides.** After `SetMesh` a step with a grid is refused, and after a grid `SetMesh` is refused. / **İlk adım belirler.** `SetMesh` sonrasında ağ içeren adım, ağ içeren adımdan sonra da `SetMesh` reddedilir.
- **No fields are moved from the old mesh to the new one.** Between two steps VTK finds the point in space in both meshes and interpolates the two velocities. / **Eski ağdan yeni ağa alan aktarılmaz.** VTK iki adım arasında uzaydaki noktayı iki ağda da bulur ve iki hızı ara değerler.
- Two steps in memory work here too. / İki adımlı bellek kipi burada da çalışır.

**A particle that is in only one of the two meshes gets the velocity of this one mesh, and VTK gives no error code.** This is the behaviour of VTK 9.6.2, and ForVtk does not change it. It happens at a moving wall, and where the new mesh has a hole or is smaller. A particle outside the new mesh stays to the end of the interval and is then removed: its path ends. Compare the number of particles if this is important.

**İki ağdan yalnız birinin içinde olan parçacık bu ağın hızını alır ve VTK hata kodu vermez.** Bu, VTK 9.6.2'nin davranışıdır, ForVtk değiştirmez. Hareketli duvarda ve yeni ağın delikli ya da daha küçük olduğu yerde görülür. Yeni ağın dışında kalan parçacık aralığın sonuna kadar kalır, sonra çıkarılır: yörüngesi biter. Bu önemliyse parçacık sayısını karşılaştırın.

**Refused steps.** A refused step changes nothing. `ok` is false and `message` has the reason; without `ok` the program stops with it. `message` works with all forms of `AddTimeStep`. / **Reddedilen adımlar.** Reddedilen adım hiçbir şeyi değiştirmez. `ok` yanlış olur, `message` nedeni verir; `ok` yoksa program bu nedenle durur. `message`, `AddTimeStep`'in her biçiminde kullanılabilir.

| Refused / Reddedilen | Why / Neden |
|---|---|
| No points or no cells / Nokta veya hücre yok | Nothing to track in / İzlenecek yer yok |
| A cell with a point number that the grid does not have / Ağda olmayan nokta numarası içeren hücre | VTK would read outside its arrays / VTK dizilerin dışını okurdu |
| A position that is NaN or infinite / NaN veya sonsuz konum | VTK cannot search such a mesh / VTK böyle bir ağda arama yapamaz |
| Other number of velocities than points / Nokta sayısından farklı hız sayısı | Often the array of the old mesh / Çoğu zaman eski ağın dizisi |
| Cells of another dimension than in the first step / İlk adımdakinden farklı boyutta hücreler | For example a surface in place of the volume / Örneğin hacim yerine yüzey |
| A mesh whose box does not touch the box of the mesh before it / Kutusu önceki ağın kutusuna değmeyen ağ | No particle could go on; often wrong units / Hiçbir parçacık devam edemezdi; çoğu zaman yanlış birim |
| A cell with more than 512 points / 512'den çok noktalı hücre | Limit of VTK / VTK sınırı |

ForVtk **cannot** see velocities in a wrong order, a relative velocity, cells that are turned inside out, or cells that overlap. / ForVtk yanlış sıralı hızları, bağıl hızı, ters dönmüş veya birbiriyle çakışan hücreleri **fark edemez**.

**Accuracy** / **Doğruluk.** The piston of the table above, with a new mesh in each step (hexahedra and tetrahedra in turn, 10 to 16 layers), has the same errors as with the same cells. The velocity is linear in space there; for other flows each mesh adds its own interpolation error. / Yukarıdaki tablodaki piston, her adımda yeni ağla (sırayla altı yüzlü ve dört yüzlü, 10–16 katman) hücrelerin aynı kaldığı durumla aynı hataları verir. Orada hız uzayda doğrusaldır; başka akışlarda her ağ kendi ara değerleme hatasını ekler.

**Memory** / **Bellek.** 1,000,000 points, one particle / nokta, tek parçacık:

| Part, for each step / Bölüm, her adım için | 970,299 hexahedra / altı yüzlü | 5,821,794 tetrahedra / dört yüzlü |
|---|---|---|
| Velocity / Hız | 24 MB | 24 MB |
| Positions / Konumlar | 24 MB | 24 MB |
| Cells / Hücreler | 71 MB | 239 MB |
| Search structure, only the two steps in use / Arama yapısı, yalnız kullanılan iki adım | 78 MB | 614 MB |

| Two steps in memory, largest / İki adımlı bellek, en büyük | Hexahedra / Altı yüzlü | Tetrahedra / Dört yüzlü |
|---|---|---|
| New mesh in each step / Her adımda yeni ağ | 490 MB | 2066 MB |
| Points move, same cells / Noktalar hareketli, aynı hücreler | 348 MB | |
| Same mesh / Aynı ağ | 222 MB | |

A new mesh is copied before the oldest one is released, so there are three meshes for a short time. Give a grid only in the steps with a new mesh. All steps in memory: 1110 MB for 8 steps with new hexahedra, 2063 MB for 16. The history of the particles does not depend on the mesh: 99 MB for 10,000 paths with 50 steps, as with a fixed mesh. The search structure took 0.13 s for each new mesh with hexahedra and 1.25 s with tetrahedra. / Yeni ağ, en eskisi bırakılmadan önce kopyalanır; bu nedenle kısa süre üç ağ bulunur. Ağı yalnız yeni ağ kurulan adımlarda verin. Tüm adımlar bellekteyken yeni altı yüzlü ağla 8 adım 1110 MB, 16 adım 2063 MB tutar. Parçacık geçmişi ağa bağlı değildir: 50 adımlı 10.000 yörünge, sabit ağdaki gibi 99 MB. Arama yapısı her yeni ağ için altı yüzlülerde 0,13 s, dört yüzlülerde 1,25 s sürdü.

Not tested: data of a real solver, cells of higher order, polyhedra, meshes in several blocks. / Sınanmadı: gerçek bir çözücünün verisi, yüksek mertebeli hücreler, polihedronlar, çok bloklu ağlar.

[example_changing_mesh.f90](../examples/example_changing_mesh.f90) moves the mesh with a piston and makes a new one when the cells become too long or too short. / Ağı pistonla birlikte hareket ettirir, hücreler çok uzayınca veya kısalınca yeni ağ kurar.

```powershell
example_changing_mesh paths.vtp
```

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
