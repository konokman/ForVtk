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

| Class / Sınıf | Result / Sonuç | Limits / Sınırlar |
|---|---|---|
| `vtkParallelVectors` | Lines where two vector fields are parallel. Set both names with `SetFirstVectorFieldName` and `SetSecondVectorFieldName`. / İki vektör alanının paralel olduğu çizgiler. Adları `SetFirstVectorFieldName` ve `SetSecondVectorFieldName` verir. | Linear 3D cells only. VTK 9.6 can interrupt a line at cell edges, at face diagonals and on faces where both fields vary in one direction only. / Yalnız doğrusal 3B hücreler. VTK 9.6 çizgiyi hücre kenarlarında, yüz köşegenlerinde ve iki alanın da tek yönde değiştiği yüzlerde kesebilir. |
| `vtkVortexCore` | Vortex core lines with vortex criteria as point arrays. / Girdap çekirdeği çizgileri ve nokta dizisi olarak girdap ölçütleri. | The limits above apply. Criteria have the scaling of VTK, not of the literature. The names `jacobian`, `vorticity` and `acceleration` cannot be used for the velocity. `HigherOrderMethod` is not available because VTK 9.6 returns wrong lines. / Yukarıdaki sınırlar geçerlidir. Ölçütler literatürün değil VTK'nın ölçeğindedir. `jacobian`, `vorticity` ve `acceleration` adları hız dizisi için kullanılamaz. VTK 9.6 yanlış çizgi ürettiği için `HigherOrderMethod` yoktur. |
| `vtkVectorFieldTopology` | `GetOutput(data, port)`: 0 critical points, 1 separating lines, 2 separating surfaces (`SetComputeSurfaces`). / 0 kritik noktalar, 1 ayırıcı çizgiler, 2 ayırıcı yüzeyler (`SetComputeSurfaces`). | Flat 2D input (constant z) or 3D cells. Use a new filter when changing from 3D to 2D. Steps and distances are in cell lengths; use values below 1 on coarse grids. / Düz 2B girdi (sabit z) veya 3B hücreler. 3B'den 2B'ye geçerken yeni filtre kullanın. Adım ve uzaklık hücre uzunluğu cinsindendir; kaba ağlarda 1'den küçük değer kullanın. |
