# v0.1.10-beta — Release notes / Sürüm notları

Source-only pre-release / Yalnız kaynak kodlu ön sürüm. MIT license; VTK and compiler runtimes are separate dependencies.

## English

- Transient mesh updates, mixed cell connectivity, and native `vtkCellArray` and `vtkUnsignedCharArray` bindings.
- `vtkStreamTracer`: bidirectional integration, step limits, terminal speed, RK2/RK4/RK45 selection and adaptive error/step controls.
- `vtkStreamSurface`: ordered seed curves, simple and iterative seeding. See [limitations and examples](STREAMLINES.md).
- Separate Windows x64 Release SDK installations for Intel ifx and GNU Fortran; compiler identity, version and module hashes are checked.
- Legacy demo DLL symbols `ForVtkDemoScalars_Apply` and `fv_ld3_make_velocity_array` are retained as compatibility shims; removed demo Fortran modules are not restored. DLL ordinals are not stable; use name imports and rebuild with matching modules.
- Native Visual Studio and Code::Blocks project files now list all sources and the required VTK FiltersGeometry and FiltersParallel libraries.

### Validation status

- Verified with ifx 2026.0.0 and GNU Fortran 16.2.0: standalone, SDK and SOURCE tests (CMake with Ninja), and native projects without CMake. Picking tests used software OpenGL.
- Partial: a sample of five v0.1.8-beta and five v0.1.9-beta ifx clients; one per version was checked only at start-up.
- Not run: hardware OpenGL, interactive GUI, the CMake Visual Studio generator, the Code::Blocks IDE itself, GNU clients of earlier releases, Debug and Linux.

## Türkçe

- Zamana bağlı ağ güncellemesi, karma hücre bağlantıları, native `vtkCellArray` ve `vtkUnsignedCharArray` binding'leri.
- `vtkStreamTracer`: çift yönlü integrasyon, adım sınırı, terminal hız, RK2/RK4/RK45 seçimi ve adaptif hata/adım kontrolleri.
- `vtkStreamSurface`: sıralı tohum eğrileri, basit ve iteratif tohumlama. [Sınırlar ve örnekler](STREAMLINES.md).
- Intel ifx ve GNU Fortran için ayrı Windows x64 Release SDK kurulumu; derleyici kimliği, sürümü ve modül özetleri denetlenir.
- İki eski demo DLL simgesi uyumluluk amacıyla korunur; kaldırılan demo Fortran modülleri geri getirilmez. DLL sıra numaraları kararlı değildir; isimle bağlanın ve uyumlu modüllerle yeniden derleyin.
- Native Visual Studio ve Code::Blocks proje dosyaları tüm kaynakları ve gerekli VTK FiltersGeometry ile FiltersParallel kitaplıklarını içerir.

### Doğrulama durumu

- ifx 2026.0.0 ve GNU Fortran 16.2.0 ile doğrulanan: standalone, SDK ve SOURCE testleri (CMake ve Ninja) ile CMake'siz native projeler. Picking testleri yazılımsal OpenGL kullandı.
- Kısmi: beş v0.1.8-beta ve beş v0.1.9-beta ifx istemcisinden oluşan örneklem; her sürümde biri yalnız başlangıçta denetlendi.
- Çalıştırılmadı: donanım OpenGL, etkileşimli GUI, CMake Visual Studio üreteci, Code::Blocks IDE'sinin kendisi, önceki sürümlerin GNU istemcileri, Debug ve Linux.

[SDK](SDK.md) · [ABI](ABI_POLICY.md) · [Validation / Doğrulama](VALIDATION.md)
