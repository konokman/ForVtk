# v0.1.12-beta — Release notes / Sürüm notları

Source-only pre-release / Yalnız kaynak kodlu ön sürüm. MIT license; VTK and compiler runtimes are separate dependencies. No SDK binaries are published: build the SDK for [Intel ifx or GNU Fortran](SDK.md) from the sources. / Hazır SDK dosyası yayımlanmaz: SDK'yı kaynaklardan [Intel ifx veya GNU Fortran](SDK.md) için derleyin.

## English

### Before you upgrade

ForVtk has two binary interfaces with different rules:

| You have | What to do |
|---|---|
| Fortran code that uses ForVtk modules | **Do a clean rebuild of all of it.** Delete old object files, `.mod` files and static libraries first |
| A linked program that uses only the ForVtk DLL by name | The DLL keeps all required names of v0.1.11-beta. See [validation](VALIDATION.md) for the tested case |

This release adds methods to existing Fortran types. Old object files linked with the new static libraries can crash or give wrong results without a message. A compatible DLL does not change this. See the [ABI policy](ABI_POLICY.md).

No public method and no required DLL export of v0.1.11-beta was removed.

### Particle tracking in unsteady flow

- `ForVtkTemporalSource` gives time steps from memory to the filters; no files are needed. It is a ForVtk helper, not a VTK class.
- `vtkParticlePathFilter`, `vtkStreaklineFilter` and `vtkParticleTracer`: pathlines, streaklines and particles.
- **Two steps in memory:** `SetNoPriorTemporalAccessInformationKey` keeps only the last two steps, so tracking can run together with a solver.
- **Moving mesh:** give the points with each time step. **New mesh:** give a grid with the time step; the number of points, the cells and their types can change. Particles keep their number, age and path.
- A time step that cannot be used is refused, with the reason in `message`. The steps before it stay as they are.

See [use, accuracy, memory and limits](STREAMLINES.md#pathlines-from-time-steps-in-memory--bellekteki-zaman-adımlarından-yörünge-çizgileri).

### Window, mouse and keys

- `vtkRenderWindowInteractor`: repeating and one-shot timers, key names, mouse position, modifier keys and `TerminateApp`. See [timers and keys](TIMERS.md).
- `ForVtkInteractorObserver`: a Fortran object that gets timer, key, mouse and window size events. It can watch a mouse event or stop it before the camera control gets it. See [window size and mouse](MOUSE.md).
- `vtkRenderWindow`: `GetSize`.
- `vtkCoordinate`, and `GetPositionCoordinate` and `SetTextScaleModeToNone` of `vtkTextActor`: a text can keep its place when the window size changes.

### Data and filters

- `vtkGradientFilter`: names of the divergence, vorticity and Q-criterion arrays, and gradient computation on or off.
- `VTK_POLY_LINE` cells in `vtkPolyData` can have two points; earlier versions needed three.

New examples: `example_unsteady_flow`, `example_solver_tracking`, `example_moving_mesh`, `example_changing_mesh`, `example_animation_timer` and `example_mouse_events`. The [method index](CLASS_METHOD_MATRIX_TR_EN.md) lists all names.

### Known limits

- Give the velocity of the flow in space. The relative velocity of an ALE solver gives wrong paths, and ForVtk cannot see this.
- A particle that is in only one of the two meshes of an interval gets the velocity of this mesh, without an error code. This is how VTK 9.6.2 works. The error is therefore larger at a moving wall, and half the time step only halves it there.
- VTK interpolates the velocity linearly between two steps, at a fixed point in space.
- With the same cells in all steps, ForVtk cannot see a mesh with the same number of points in another order.
- On Windows, VTK does not wait for a running timer thread when a timer is destroyed. See [the limit](TIMERS.md#differences-from-vtk-on-windows--windowsta-vtkdan-farklar).
- Not tested: data of a real solver, cells of higher order, polyhedra, meshes in several blocks. The [validation](VALIDATION.md) lists all checks that were not run.

## Türkçe

### Yükseltmeden önce

ForVtk'nın kuralları farklı iki ikili arayüzü vardır:

| Elinizdeki | Yapılması gereken |
|---|---|
| ForVtk modüllerini kullanan Fortran kodu | **Tümünü temiz olarak yeniden derleyin.** Önce eski nesne dosyalarını, `.mod` dosyalarını ve statik kitaplıkları silin |
| ForVtk DLL'ini yalnız adla kullanan, bağlanmış program | DLL, v0.1.11-beta sürümünün zorunlu adlarının tümünü korur. Sınanan durum için bkz. [doğrulama](VALIDATION.md) |

Bu sürüm var olan Fortran türlerine yeni metotlar ekler. Eski nesne dosyaları yeni statik kitaplıklarla bağlanırsa program çökebilir veya uyarı vermeden yanlış sonuç üretebilir. DLL'in uyumlu olması bunu değiştirmez. Bkz. [ABI politikası](ABI_POLICY.md).

v0.1.11-beta sürümündeki hiçbir public metot ve zorunlu DLL export adı kaldırılmadı.

### Zamana bağlı akışta parçacık izleme

- `ForVtkTemporalSource`, zaman adımlarını filtrelere bellekten sunar; dosya gerekmez. VTK sınıfı değil, ForVtk yardımcısıdır.
- `vtkParticlePathFilter`, `vtkStreaklineFilter` ve `vtkParticleTracer`: yörünge çizgileri, iz çizgileri ve parçacıklar.
- **Bellekte iki adım:** `SetNoPriorTemporalAccessInformationKey` yalnız son iki adımı tutar; böylece izleme çözücüyle birlikte çalışabilir.
- **Hareketli ağ:** noktaları her zaman adımıyla verin. **Yeni ağ:** zaman adımıyla bir ağ verin; nokta sayısı, hücreler ve hücre türleri değişebilir. Parçacıklar numarasını, yaşını ve yörüngesini korur.
- Kullanılamayan zaman adımı reddedilir, nedeni `message` içindedir. Önceki adımlar olduğu gibi kalır.

Bkz. [kullanım, doğruluk, bellek ve sınırlar](STREAMLINES.md#pathlines-from-time-steps-in-memory--bellekteki-zaman-adımlarından-yörünge-çizgileri).

### Pencere, fare ve tuşlar

- `vtkRenderWindowInteractor`: yinelenen ve tek seferlik zamanlayıcılar, tuş adları, fare konumu, değiştirici tuşlar ve `TerminateApp`. Bkz. [zamanlayıcılar ve tuşlar](TIMERS.md).
- `ForVtkInteractorObserver`: zamanlayıcı, tuş, fare ve pencere boyutu olaylarını alan Fortran nesnesi. Fare olayını izleyebilir veya kamera denetimine ulaşmadan durdurabilir. Bkz. [pencere boyutu ve fare](MOUSE.md).
- `vtkRenderWindow`: `GetSize`.
- `vtkCoordinate` ile `vtkTextActor` için `GetPositionCoordinate` ve `SetTextScaleModeToNone`: pencere boyutu değişince metin yerini koruyabilir.

### Veri ve filtreler

- `vtkGradientFilter`: ıraksama, girdap ve Q ölçütü dizilerinin adları; gradyan hesabını açma ve kapatma.
- `vtkPolyData` içindeki `VTK_POLY_LINE` hücreleri iki noktalı olabilir; önceki sürümler üç nokta isterdi.

Yeni örnekler: `example_unsteady_flow`, `example_solver_tracking`, `example_moving_mesh`, `example_changing_mesh`, `example_animation_timer` ve `example_mouse_events`. Tüm adlar [metot dizinindedir](CLASS_METHOD_MATRIX_TR_EN.md).

### Bilinen sınırlar

- Akışın uzaydaki hızını verin. ALE çözücünün bağıl hızı yanlış yörünge verir ve ForVtk bunu fark edemez.
- Bir aralığın iki ağından yalnız birinin içinde olan parçacık, bu ağın hızını hata kodu olmadan alır. VTK 9.6.2 böyle çalışır. Bu nedenle hareketli duvarda hata daha büyüktür ve zaman adımı yarıya inince yalnız yarıya iner.
- VTK, hızı iki adım arasında uzayda sabit bir noktada doğrusal ara değerler.
- Hücreler bütün adımlarda aynıysa ForVtk, aynı sayıda noktası başka sırada olan ağı fark edemez.
- Windows'ta VTK, zamanlayıcı silinirken çalışan zamanlayıcı iş parçacığını beklemez. Bkz. [sınır](TIMERS.md#differences-from-vtk-on-windows--windowsta-vtkdan-farklar).
- Sınanmadı: gerçek bir çözücünün verisi, yüksek mertebeli hücreler, polihedronlar, çok bloklu ağlar. Çalıştırılmayan tüm denetimler [doğrulama](VALIDATION.md) belgesindedir.

[SDK](SDK.md) · [ABI](ABI_POLICY.md) · [Validation / Doğrulama](VALIDATION.md)
