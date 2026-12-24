# v0.1.10-beta — Release notes / Sürüm notları

Source-only pre-release / Yalnız kaynak kodlu ön sürüm. MIT license; VTK and compiler runtimes are separate dependencies.

## English

- Transient mesh updates, mixed cell connectivity, and native `vtkCellArray` and `vtkUnsignedCharArray` bindings.
- `vtkStreamTracer`: bidirectional integration, step limits, terminal speed, RK2/RK4/RK45 selection and adaptive error/step controls.
- `vtkStreamSurface`: ordered seed curves, simple and iterative seeding. See [limitations and examples](STREAMLINES.md).
- Separate Windows x64 Release SDK installations for Intel ifx and GNU Fortran; compiler identity, version and module hashes are checked.
- Legacy demo DLL symbols `ForVtkDemoScalars_Apply` and `fv_ld3_make_velocity_array` are retained as compatibility shims; removed demo Fortran modules are not restored. DLL ordinals are not stable; use name imports and rebuild with matching modules.

## Türkçe

- Zamana bağlı ağ güncellemesi, karma hücre bağlantıları, native `vtkCellArray` ve `vtkUnsignedCharArray` binding'leri.
- `vtkStreamTracer`: çift yönlü integrasyon, adım sınırı, terminal hız, RK2/RK4/RK45 seçimi ve adaptif hata/adım kontrolleri.
- `vtkStreamSurface`: sıralı tohum eğrileri, basit ve iteratif tohumlama. [Sınırlar ve örnekler](STREAMLINES.md).
- Intel ifx ve GNU Fortran için ayrı Windows x64 Release SDK kurulumu; derleyici kimliği, sürümü ve modül özetleri denetlenir.
- İki eski demo DLL simgesi uyumluluk amacıyla korunur; kaldırılan demo Fortran modülleri geri getirilmez. DLL sıra numaraları kararlı değildir; isimle bağlanın ve uyumlu modüllerle yeniden derleyin.

[SDK](SDK.md) · [ABI](ABI_POLICY.md) · [Validation / Doğrulama](VALIDATION.md)
