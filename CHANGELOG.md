# Changelog / Değişiklik günlüğü

## v0.1.13-beta

- Arrows and spheres at points, PNG pictures of a window, trackball camera without an actor, finite element stress and deformed shapes, gradient, threshold and streamlines on structured grids, and multi-block data with one mapper. Filters refuse input that does not fit the mesh. The ABI policy requires a clean rebuild of Fortran code with each new SDK.
- Noktalarda oklar ve küreler, pencere görüntüsünü PNG olarak yazma, aktör gerektirmeyen trackball kamera, sonlu eleman gerilmesi ve deforme olmuş şekil, yapısal ağlarda gradyan, eşik ve akım çizgileri, tek mapper ile çok bloklu veri. Filtreler ağa uymayan girdiyi reddeder. ABI politikası, her yeni SDK ile Fortran kodunun temiz olarak yeniden derlenmesini gerektirir.
- [Release notes / Sürüm notları](docs/RELEASE_NOTES_v0.1.13-beta.md)

## v0.1.12-beta

- Particle tracking in unsteady flow from time steps in memory, with fixed, moving and new meshes; timers, key names, mouse events and window size; text positions that follow the window size. The ABI policy requires a clean rebuild of Fortran code with each new SDK.
- Bellekteki zaman adımlarından zamana bağlı akışta parçacık izleme; sabit, hareketli ve yeniden kurulan ağlar; zamanlayıcılar, tuş adları, fare olayları ve pencere boyutu; pencere boyutunu izleyen metin konumları. ABI politikası, her yeni SDK ile Fortran kodunun temiz olarak yeniden derlenmesini gerektirir.
- [Release notes / Sürüm notları](docs/RELEASE_NOTES_v0.1.12-beta.md)

## v0.1.11-beta

- Vector field analysis, evenly spaced streamlines, tubes, and scene, mapper and scalar bar controls. The ABI policy requires a clean rebuild of Fortran code with each new SDK.
- Vektör alanı analizi, eşit aralıklı akım çizgileri, tüpler ve sahne, eşleyici ve renk çubuğu ayarları. ABI politikası, her yeni SDK ile Fortran kodunun temiz olarak yeniden derlenmesini gerektirir.
- [Release notes / Sürüm notları](docs/RELEASE_NOTES_v0.1.11-beta.md)

## v0.1.10-beta

- Transient mesh updates, mixed connectivity, adaptive stream tracing, stream surfaces and separate compiler-specific SDKs.
- Zamana bağlı ağ güncellemesi, karma bağlantılar, adaptif akım çizgileri, akım yüzeyleri ve derleyiciye özgü ayrı SDK kurulumları.
- [Release notes / Sürüm notları](docs/RELEASE_NOTES_v0.1.10-beta.md)

## v0.1.9-beta

- Mesh cleanup, connectivity, mass properties, mesh quality, display controls, stream tracing and point/cell picking.
- Ağ temizleme, bağlantılı bölgeler, kütle özellikleri, ağ kalitesi, görüntü ayarları, akım çizgileri ve nokta/hücre seçimi.
- [Release notes / Sürüm notları](docs/RELEASE_NOTES_v0.1.9-beta.md)

## v0.1.8-beta

- Surface I/O, normal and edge filters, time-dependent sampling, integration, gradients, mesh deformation and custom labels. [Release notes](docs/RELEASE_NOTES_v0.1.8-beta.md)
- Yüzey dosyaları, normal ve kenar filtreleri, zamana bağlı örnekleme, integral, gradyan, ağ deformasyonu ve özel etiketler. [Sürüm notları](docs/RELEASE_NOTES_v0.1.8-beta.md)

## v0.1.7-beta

- Central numeric kinds and PVD precision checks. [Release notes](docs/RELEASE_NOTES_v0.1.7-beta.md)
- Merkezi sayısal türler ve PVD hassasiyet kontrolleri. [Sürüm notları](docs/RELEASE_NOTES_v0.1.7-beta.md)

## v0.1.6-beta

### English

- Polar axes: circular and elliptical sectors, labels, ticks and styling.
- Clip: native implicit functions and three clipping filters, with geometric and scalar examples.
- Slice: native vtkCutter, single and multiple sections, geometry and field interpolation tests.
- Camera: vector and projection controls, eight fixed and interactive views, keyboard observer adapters.
- Windows Release x64: 82/82 CTest (11.92 s), 1000 matching export names, GNU 113 main sources and camera/callback runtime tests passed. Callback character codes use C int / integer(c_int) at the ABI boundary.
- Source-only MIT beta; Isovolume remains deferred. PVD helper libraries are CMake-specific; export parity is not full ABI certification. See docs/VALIDATION.md.

### Türkçe

- Polar eksenler: dairesel ve eliptik sektörler, etiketler, işaretler ve biçimlendirme.
- Clip: native örtük fonksiyonlar ve üç kesme filtresi; geometrik ve skaler örnekler.
- Slice: native vtkCutter, tekli ve çoklu kesitler, geometri ve alan interpolasyonu testleri.
- Kamera: vektör ve projeksiyon ayarları, sekiz sabit ve etkileşimli yön, klavye observer yardımcıları.
- Windows Release x64: 82/82 CTest (11,92 s), 1000 eşleşen export adı, GNU 113 ana kaynak ve kamera/callback çalışma zamanı testleri başarılı. Callback karakter kodları ABI sınırında C int / integer(c_int) kullanır.
- Yalnızca kaynak kodu, MIT beta; Isovolume ertelendi. PVD yardımcı kütüphaneleri CMake'e özgüdür; export eşitliği tam ABI doğrulaması değildir. Bkz. docs/VALIDATION.md.

## v0.1.5-beta

### English

- Added solid/gradient backgrounds, alpha and dithering controls.
- Added vtkThreshold and vtkReflectionFilter bindings and examples.
- Added vtkCamera, vtkTextProperty, vtkCubeAxesActor, vtkAxisActor, vtkAxesActor and vtkAxisActor2D; extended renderer and property bindings.
- Added five CMake examples and 28 regression tests/fixture files.
- Windows Release x64: 48/48 CTest passed (IFX); native VS rebuild 9/9; GNU 102 sources and general OOP/offscreen smoke test passed; 729 identical DLL export names across three build routes.
- Isovolume and Polar Axis are deferred. GNU smoke testing is not Axis-specific; export parity is not full ABI certification. Source-only beta, MIT for original contributions.

### Türkçe

- Düz/gradyan arka plan, alfa ve dithering ayarları eklendi.
- vtkThreshold ve vtkReflectionFilter binding ve örnekleri eklendi.
- vtkCamera, vtkTextProperty, vtkCubeAxesActor, vtkAxisActor, vtkAxesActor ve vtkAxisActor2D eklendi; renderer ve property genişletildi.
- Beş CMake örneği ve 28 regresyon test/fixture dosyası eklendi.
- Windows Release x64: IFX ile 48/48 CTest, native VS 9/9 rebuild, GNU 102 kaynak ve genel OOP/offscreen smoke testi başarılı; üç derleme yolunda 729 export adı eşleşti.
- Isovolume ve Polar Axis ertelendi. GNU smoke testi Axis'e özel değildir; export eşitliği tam ABI doğrulaması değildir. Yalnızca kaynak kodu beta yayını; özgün katkılar MIT lisanslıdır.

## v0.1.4-beta

Code::Blocks and GNU Fortran support / Code::Blocks ve GNU Fortran desteği.
