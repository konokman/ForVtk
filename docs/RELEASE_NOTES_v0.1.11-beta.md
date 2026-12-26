# v0.1.11-beta — Release notes / Sürüm notları

Source-only pre-release / Yalnız kaynak kodlu ön sürüm. MIT license; VTK and compiler runtimes are separate dependencies.

## English

### Before you upgrade

**Do a clean rebuild of all Fortran code that uses ForVtk modules.** Delete your old object files, `.mod` files and static libraries first. This release adds methods to existing types. Old object files linked with the new static libraries can crash or give wrong results without a message. See the [ABI policy](ABI_POLICY.md).

No public method and no required DLL export of v0.1.10-beta was removed.

### New classes

- `vtkVectorFieldTopology`: critical points, separating lines and separating surfaces.
- `vtkVortexCore` and `vtkParallelVectors`: vortex core lines, and lines where two vector fields are parallel.
- `vtkEvenlySpacedStreamlines2D`: streamlines at a given distance on a flat grid.
- `vtkTubeFilter`: tubes around lines, with constant or data-dependent radius.

See [usage and limits](STREAMLINES.md). These classes read `vtkUnstructuredGrid` input, except `vtkTubeFilter`, which reads `vtkPolyData`. New example: `example_vortex_core` writes vortex core lines as tubes.

### New methods

- `vtkStreamTracer`: integration step unit, vorticity arrays on or off, and three `Get` methods.
- `vtkRenderer`: `RemoveActor` and `RemoveActor2D`.
- `vtkActor`: visibility and `GetMapper`.
- `vtkPolyDataMapper` and `vtkDataSetMapper`: scalar visibility, interpolation before color mapping, and cell field data for `vtkPolyDataMapper`.
- `vtkScalarBarActor`: visibility, orientation, position, size, label format, text properties and `GetLookupTable`.

The [method index](CLASS_METHOD_MATRIX_TR_EN.md) lists all names.

### Known limits

- VTK has marked `RemoveActor2D` as deprecated since version 9.5. A later VTK version can remove it.
- `GetLookupTable` returns only `vtkLookupTable`. The result is empty for a bar without a table or with another color class. See the [method notes](CLASS_METHOD_MATRIX_TR_EN.md#method-notes--metot-notları).

## Türkçe

### Yükseltmeden önce

**ForVtk modüllerini kullanan tüm Fortran kodunuzu temiz olarak yeniden derleyin.** Önce eski nesne dosyalarını, `.mod` dosyalarını ve statik kitaplıkları silin. Bu sürüm var olan türlere yeni metotlar ekler. Eski nesne dosyaları yeni statik kitaplıklarla bağlanırsa program çökebilir veya uyarı vermeden yanlış sonuç üretebilir. Bkz. [ABI politikası](ABI_POLICY.md).

v0.1.10-beta sürümündeki hiçbir public metot ve zorunlu DLL export adı kaldırılmadı.

### Yeni sınıflar

- `vtkVectorFieldTopology`: kritik noktalar, ayırıcı çizgiler ve ayırıcı yüzeyler.
- `vtkVortexCore` ve `vtkParallelVectors`: girdap çekirdeği çizgileri ve iki vektör alanının paralel olduğu çizgiler.
- `vtkEvenlySpacedStreamlines2D`: düz bir ağda verilen aralıkta akım çizgileri.
- `vtkTubeFilter`: çizgilerin çevresinde sabit veya veriye bağlı yarıçaplı tüpler.

[Kullanım ve sınırlar](STREAMLINES.md). `vtkPolyData` okuyan `vtkTubeFilter` dışında bu sınıflar `vtkUnstructuredGrid` girdisi okur. Yeni örnek: `example_vortex_core`, girdap çekirdeği çizgilerini tüp olarak yazar.

### Yeni metotlar

- `vtkStreamTracer`: integrasyon adım birimi, girdap dizilerini açma veya kapatma ve üç `Get` metodu.
- `vtkRenderer`: `RemoveActor` ve `RemoveActor2D`.
- `vtkActor`: görünürlük ve `GetMapper`.
- `vtkPolyDataMapper` ve `vtkDataSetMapper`: skaler görünürlüğü, renk eşlemeden önce ara değerleme; `vtkPolyDataMapper` için hücre alan verisi.
- `vtkScalarBarActor`: görünürlük, yön, konum, boyut, etiket biçimi, metin özellikleri ve `GetLookupTable`.

Tüm adlar [metot dizinindedir](CLASS_METHOD_MATRIX_TR_EN.md).

### Bilinen sınırlar

- VTK, `RemoveActor2D` metodunu 9.5 sürümünden beri kullanımdan kaldırılacak olarak işaretler. Sonraki bir VTK sürümü metodu kaldırabilir.
- `GetLookupTable` yalnız `vtkLookupTable` döndürür. Tablosu olmayan veya başka renk sınıfı kullanan renk çubuğunda sonuç boştur. Bkz. [metot notları](CLASS_METHOD_MATRIX_TR_EN.md#method-notes--metot-notları).

[SDK](SDK.md) · [ABI](ABI_POLICY.md) · [Validation / Doğrulama](VALIDATION.md)
