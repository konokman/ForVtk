# v0.1.13-beta — Release notes / Sürüm notları

Source-only pre-release / Yalnız kaynak kodlu ön sürüm. MIT license; VTK and compiler runtimes are separate dependencies. No SDK binaries are published: build the SDK for [Intel ifx or GNU Fortran](SDK.md) from the sources. / Hazır SDK dosyası yayımlanmaz: SDK'yı kaynaklardan [Intel ifx veya GNU Fortran](SDK.md) için derleyin.

## English

### Before you upgrade

ForVtk has two binary interfaces with different rules:

| You have | What to do |
|---|---|
| Fortran code that uses ForVtk modules | **Do a clean rebuild of all of it.** Delete old object files, `.mod` files and static libraries first |
| A linked program that uses only the ForVtk DLL by name | The DLL keeps all required names of v0.1.12-beta. See [validation](VALIDATION.md) for the tested case |

This release adds methods to existing Fortran types. Old object files linked with the new static libraries can crash or give wrong results without a message. A compatible DLL does not change this. See the [ABI policy](ABI_POLICY.md).

No public method and no required DLL export of v0.1.12-beta was removed.

**Changed behavior: input that does not fit is refused.** `vtkGradientFilter`, `vtkThreshold`, `vtkStreamTracer`, `vtkStreamSurface`, `vtkArrayCalculator`, `vtkWarpVector` and `vtkDataSetSurfaceFilter` now check the input before VTK reads it. If an array is missing or too short, or a cell has a wrong number of points or a point that does not exist, the update fails: the output is empty or does not have the requested result. Earlier versions could read outside the memory. The optional argument of `Update(ok)` is then false; existing calls without it still compile.

### Arrows, spheres and pictures

- `vtkGlyph3D`, `vtkArrowSource` and `vtkSphereSource`: a shape at each point, with size, direction and color from the data. See [arrows and spheres](GLYPHS.md).
- `vtkCellCenters`: one point in each cell, for an arrow with the exact value of the cell.
- `vtkWindowToImageFilter` and `vtkPNGWriter`: the picture of a window as an image or a PNG file, also without a window on the screen. See [pictures](IMAGES.md).

### Finite element results

- `vtkArrayCalculator`: `AddScalarVariable` gives one component of an array a name, for example for the von Mises stress. The input can also be a `vtkPolyData`.
- `vtkWarpVector`: `vtkPolyData` as input, `GetScaleFactor`.
- `vtkDataSetSurfaceFilter`: `SetNonlinearSubdivisionLevel` draws curved sides of quadratic and higher order cells.

See [finite element results](FINITE_ELEMENTS.md) for stress, strain, accuracy and the tested cell types.

### Structured grids

`vtkGradientFilter`, `vtkThreshold`, `vtkStreamTracer` and `vtkStreamSurface` also accept `vtkImageData`, `vtkRectilinearGrid` and `vtkStructuredGrid`. See [structured grids](STRUCTURED_GRIDS.md).

### Multi-block data

- `vtkCompositePolyDataMapper`: all blocks with one actor; color, opacity and visibility for each block.
- `vtkCompositeDataGeometryFilter`: the outer surfaces of all blocks in one surface.

See [multi-block data](MULTIBLOCK.md).

### Camera control

`SetInteractorStyle` of `vtkRenderWindowInteractor`, with `vtkInteractorStyleTrackballCamera`: the view follows the mouse, and no actor is needed. See [camera control](MOUSE.md#camera-control--kamera-denetimi).

New examples: `example_vector_arrows`, `example_sphere_glyphs`, `example_cell_vectors`, `example_save_png`, `example_beam_bending`, `example_blocks` and `example_camera_style`. The [method index](CLASS_METHOD_MATRIX_TR_EN.md) lists all names.

### Known limits

- **Strain in small cells.** In a `vtkUnstructuredGrid`, VTK 9.6 takes two points of a cell for the same one if they are closer than about 0.00035 in the unit of the coordinates. The gradient is then wrong, without a message. A smaller unit, for example mm in place of m, is only a workaround. See [small cells](FINITE_ELEMENTS.md#strain-from-the-displacement--yer-değiştirmeden-şekil-değiştirme).
- `vtkIntegrateAttributes` and `vtkCellDataToPointData` do not accept structured grids yet.
- The settings of a block belong to the block object. Remove them before you replace the blocks. An array that the mapper shows wins over the color of the block.
- `vtkCompositePolyDataMapper` draws `vtkPolyData` blocks only. Arrays, textures and scalar modes for single blocks are not available.
- The limits of particle tracking and timers in the [notes of v0.1.12-beta](RELEASE_NOTES_v0.1.12-beta.md#known-limits) still hold.
- Not tested: data of a real solver, polyhedra, hardware OpenGL, Linux, macOS. The [validation](VALIDATION.md) lists all checks that were not run.

## Türkçe

### Yükseltmeden önce

ForVtk'nın kuralları farklı iki ikili arayüzü vardır:

| Elinizdeki | Yapılması gereken |
|---|---|
| ForVtk modüllerini kullanan Fortran kodu | **Tümünü temiz olarak yeniden derleyin.** Önce eski nesne dosyalarını, `.mod` dosyalarını ve statik kitaplıkları silin |
| ForVtk DLL'ini yalnız adla kullanan, bağlanmış program | DLL, v0.1.12-beta sürümünün zorunlu adlarının tümünü korur. Sınanan durum için bkz. [doğrulama](VALIDATION.md) |

Bu sürüm var olan Fortran türlerine yeni metotlar ekler. Eski nesne dosyaları yeni statik kitaplıklarla bağlanırsa program çökebilir veya uyarı vermeden yanlış sonuç üretebilir. DLL'in uyumlu olması bunu değiştirmez. Bkz. [ABI politikası](ABI_POLICY.md).

v0.1.12-beta sürümündeki hiçbir public metot ve zorunlu DLL export adı kaldırılmadı.

**Değişen davranış: uymayan girdi reddedilir.** `vtkGradientFilter`, `vtkThreshold`, `vtkStreamTracer`, `vtkStreamSurface`, `vtkArrayCalculator`, `vtkWarpVector` ve `vtkDataSetSurfaceFilter` artık girdiyi VTK okumadan önce denetler. Dizi yoksa veya kısaysa, hücrenin nokta sayısı yanlışsa ya da hücre olmayan bir noktaya başvuruyorsa güncelleme başarısız olur: çıktı boş kalır veya istenen sonucu içermez. Önceki sürümler belleğin dışını okuyabiliyordu. `Update(ok)` çağrısının isteğe bağlı argümanı bu durumda yanlış döner; bu argümanı kullanmayan eski çağrılar yine derlenir.

### Oklar, küreler ve görüntüler

- `vtkGlyph3D`, `vtkArrowSource` ve `vtkSphereSource`: her noktaya bir şekil; boyut, yön ve renk veriden gelir. Bkz. [oklar ve küreler](GLYPHS.md).
- `vtkCellCenters`: her hücreye bir nokta; hücrenin kendi değeriyle ok çizmek için.
- `vtkWindowToImageFilter` ve `vtkPNGWriter`: pencere görüntüsünü görüntü nesnesi veya PNG dosyası olarak alma; ekranda pencere açmadan da çalışır. Bkz. [görüntüler](IMAGES.md).

### Sonlu eleman sonuçları

- `vtkArrayCalculator`: `AddScalarVariable` dizinin bir bileşenine ad verir; örneğin von Mises gerilmesi için. Girdi `vtkPolyData` da olabilir.
- `vtkWarpVector`: girdi olarak `vtkPolyData` ve `GetScaleFactor`.
- `vtkDataSetSurfaceFilter`: `SetNonlinearSubdivisionLevel`, ikinci ve daha yüksek dereceli hücrelerin eğri kenarlarını çizer.

Gerilme, şekil değiştirme, doğruluk ve sınanan hücre türleri için bkz. [sonlu eleman sonuçları](FINITE_ELEMENTS.md).

### Yapısal ağlar

`vtkGradientFilter`, `vtkThreshold`, `vtkStreamTracer` ve `vtkStreamSurface` artık `vtkImageData`, `vtkRectilinearGrid` ve `vtkStructuredGrid` de kabul eder. Bkz. [yapısal ağlar](STRUCTURED_GRIDS.md).

### Çok bloklu veri

- `vtkCompositePolyDataMapper`: bütün bloklar tek aktörle; her blok için renk, saydamlık ve görünürlük.
- `vtkCompositeDataGeometryFilter`: bütün blokların dış yüzeyleri tek yüzeyde.

Bkz. [çok bloklu veri](MULTIBLOCK.md).

### Kamera denetimi

`vtkRenderWindowInteractor` için `SetInteractorStyle` ve `vtkInteractorStyleTrackballCamera`: görünüm fareyi izler, aktör gerekmez. Bkz. [kamera denetimi](MOUSE.md#camera-control--kamera-denetimi).

Yeni örnekler: `example_vector_arrows`, `example_sphere_glyphs`, `example_cell_vectors`, `example_save_png`, `example_beam_bending`, `example_blocks` ve `example_camera_style`. Tüm adlar [metot dizinindedir](CLASS_METHOD_MATRIX_TR_EN.md).

### Bilinen sınırlar

- **Küçük hücrelerde şekil değiştirme.** VTK 9.6, `vtkUnstructuredGrid` içindeki bir hücrenin iki noktası koordinat biriminde yaklaşık 0,00035'ten yakınsa onları aynı nokta sayar. Gradyan bu durumda ileti verilmeden yanlış çıkar. Daha küçük birim kullanmak, örneğin m yerine mm, yalnız geçici çözümdür. Bkz. [küçük hücreler](FINITE_ELEMENTS.md#strain-from-the-displacement--yer-değiştirmeden-şekil-değiştirme).
- `vtkIntegrateAttributes` ve `vtkCellDataToPointData` henüz yapısal ağ kabul etmez.
- Blok ayarları blok nesnesine aittir. Blokları değiştirmeden önce ayarları kaldırın. Mapper'ın gösterdiği dizi, blok renginden önce gelir.
- `vtkCompositePolyDataMapper` yalnız `vtkPolyData` bloklarını çizer. Tek bloğa özgü dizi, doku ve skaler kipi yoktur.
- Parçacık izleme ve zamanlayıcılar için [v0.1.12-beta notlarındaki](RELEASE_NOTES_v0.1.12-beta.md#bilinen-sınırlar) sınırlar geçerlidir.
- Sınanmadı: gerçek bir çözücünün verisi, polihedronlar, donanımsal OpenGL, Linux, macOS. Çalıştırılmayan tüm denetimler [doğrulama](VALIDATION.md) belgesindedir.

[SDK](SDK.md) · [ABI](ABI_POLICY.md) · [Validation / Doğrulama](VALIDATION.md)
