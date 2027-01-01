<p align="center">
  <img src="../assets/ForVtk.webp" alt="ForVtk logo" width="720">
</p>

[English](../README.md) | Türkçe

# ForVtk v0.1.12-beta

ForVtk, VTK 9.6 (Visualization Toolkit) için nesne yönelimli Fortran bağları sunarak bilimsel görselleştirme, ağ işleme ve sayısal veri analizinin doğrudan Fortran üzerinden gerçekleştirilmesini sağlar.

[Sürüm notları](RELEASE_NOTES_v0.1.12-beta.md) · [Doğrulama](VALIDATION.md)

## VTK Hakkında

ForVtk, bilimsel görselleştirme, görüntü işleme ve hesaplamalı geometri için geliştirilmiş açık kaynaklı Visualization Toolkit (VTK) kütüphanesinin bağımsız bir Fortran binding projesidir. VTK veya Kitware’in resmî bir bileşeni değildir.

- [Resmî web sitesi](https://vtk.org/)
- [Kaynak kodu deposu](https://gitlab.kitware.com/vtk/vtk)
- [İndirme sayfası](https://vtk.org/download/)
- [Dokümantasyon](https://docs.vtk.org/)
- [C++ API referansı (nightly)](https://vtk.org/doc/nightly/html/)
- [Örnekler](https://examples.vtk.org/)

Nightly API referansı, doğrulanan VTK 9.6 sürümünden farklılık gösterebilir.

## Yetenekler

- VTK 9.6 için nesne yönelimli Fortran API; özgün VTK sınıf ve metot adlarına öncelik.
- VTU, VTP, VTR, VTS, VTI ve VTM seri XML okuma/yazma.
- Geometri, topoloji, PointData ve CellData erişimi; seçili alanların Fortran dizilerine aktarılması ve bağımsız veri setlerinin oluşturulması.
- Mesh, kontur, scalar bar, lookup table, etkileşimli görüntüleme ve PVD zaman serisi örnekleri.
- Düz ve gradyan arka plan, threshold, yansıma ve 2B/3B eksenler. Bkz. [arka plan](BACKGROUND.md), [threshold](THRESHOLD.md), [yansıma](REFLECTION.md) ve [eksenler](AXIS.md).
- STL ve PLY okuma/yazma, OBJ okuma ve VTP dönüşümü, yüzey normalleri ve kenar sınıflandırması.
- Akım çizgileri (RK2/RK4/RK45, çift yön), akım yüzeyleri ve zamana bağlı ağ güncelleme desteği. [Akım çizgileri ve yüzeyleri](STREAMLINES.md).
- Zamana bağlı akışta yörünge çizgileri, iz çizgileri ve parçacıklar; bellekteki zaman adımlarından, sabit, hareketli ve yeniden kurulan ağlarla, çözücü çalışırken de. [Parçacık izleme](STREAMLINES.md#pathlines-from-time-steps-in-memory--bellekteki-zaman-adımlarından-yörünge-çizgileri).
- Vektör alanı analizi: kritik noktalar ve ayırıcı çizgiler, girdap çekirdeği çizgileri, paralel vektörler ve eşit aralıklı akım çizgileri; çizgilerin çevresinde tüpler. Bkz. [akım çizgileri](STREAMLINES.md#vector-field-analysis--vektör-alanı-analizi).
- Animasyon için zamanlayıcılar, tuş adları ve Fortran nesnesi olan gözlemciler. [Zamanlayıcılar ve tuşlar](TIMERS.md).
- Pencere boyutu ile izlenebilen veya tüketilebilen fare olayları ve trackball kamera denetimi. [Pencere boyutu ve fare](MOUSE.md).
- Noktalarda oklar ve küreler; yön, boyut ve renk vektör ve skalerlerden. [Oklar ve küreler](GLYPHS.md).
- Görüntü, dikdörtgen, eğrisel ve yapısal olmayan ağlarda gradyan, threshold ve akım çizgileri; her hücreye bir ok için hücre merkezleri. [Yapısal ağlar](STRUCTURED_GRIDS.md).
- Tek mapper ile çok bloklu veri: her blok için renk, saydamlık ve görünürlük. [Çok bloklu veri](MULTIBLOCK.md).
- Sonlu eleman sonuçları: nokta ve hücrelerde von Mises gerilmesi, noktalarda şekil değiştirme, deforme olmuş şekiller, ikinci ve daha yüksek dereceli hücrelerin eğri kenarları. [Sonlu elemanlar](FINITE_ELEMENTS.md).
- Pencere görüntüsünün RGB veya RGBA PNG dosyası olarak, ekranda pencere açmadan da kaydedilmesi. [Görüntüler](IMAGES.md).
- Sahne yönetimi: aktör kaldırma, gösterme ve gizleme; renk çubuğunun konum, boyut ve metin ayarları.
- Bu sürümün yayın adayı doğrulaması: [doğrulama](VALIDATION.md).


## Kütüphane mimarisi

Fortran uygulaması, derleyiciye özgü `forvtk_fortran.lib` static library ve `.mod` dosyalarını kullanır. C++ köprüsü `forvtk.dll` ve import library üzerinden ayrı kurulan VTK kütüphanelerine bağlanır. CMake ve bağımsız Visual Studio projeleri Intel ifx Release x64 yapılandırmasını destekler.

## Visual Studio 2022 – Intel oneAPI (CMake olmadan)

`ide/visual_studio/ForVtk.sln` üç kütüphane ve altı XML öğreticisi içerir. Visual Studio C++ araçları, Intel ifx Visual Studio entegrasyonu ve MSVC ile derlenmiş VTK 9.6 gerekir. Yalnızca Release x64 doğrulanmıştır. CMake bu yol için gerekli değildir.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\ide\visual_studio\open_visual_studio.ps1
```

Release | x64 seçin, Build Solution ile derleyin, bir öğreticiyi başlangıç projesi yapın ve Ctrl+F5 ile çalıştırın. Betik yerel başlatma ayarlarını oluşturur. Ayrıntılar: [Visual Studio derleme kılavuzu](BUILD_VISUAL_STUDIO_TR_EN.md).

## Code::Blocks 25.03 – GNU Fortran (CMake olmadan)

Dokuz projelik workspace, Fortran kütüphaneleri ve altı XML öğreticisi için GFortran; MSVC ile derlenmiş VTK 9.6 köprüsü için MSVC/MSBuild kullanır. Bu yol Intel ifx gerektirmez. Derleme betikleri Windows Release x64 ve GFortran 16.2.0 ile test edilmiştir.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\ide\codeblocks\open_codeblocks.ps1
```

Önce üç kütüphaneyi sırasıyla, ardından öğreticileri derleyin. Ayrıntılar: [Code::Blocks derleme kılavuzu](BUILD_CODEBLOCKS_TR_EN.md).

## Kurulum ve derleme (CMake)

Testleri çalıştırmak için Python 3 kullanın. GNU Fortran modüllerini ifx modüllerinden ayrı tutun. Windows x64, Visual Studio 2022 C++ araçları, Intel ifx (2026.0.0, Ninja üreteciyle test edildi), CMake 3.24+ ve uyumlu MSVC ile derlenmiş VTK 9.6 gerekir. Intel/Visual Studio ortamını başlatın; yolları kurulumunuza göre değiştirin. Komutları kaynak kökünde çalıştırın. VTK ve derleyici çalışma zamanı DLL dosyaları ayrıca edinilmelidir.

```powershell
cmake -S . -B build -G "Visual Studio 17 2022" -A x64 -DVTK_DIR="C:/Program Files (x86)/VTK/lib/cmake/vtk-9.6" -T "fortran=ifx" -DFORVTK_ENABLE_RELEASE_INSTALL=ON
cmake --build build --config Release
$env:Path = "$PWD\build\bin\Release;C:\Program Files (x86)\VTK\bin;" + $env:Path
ctest --test-dir build -C Release --output-on-failure
.\build\bin\Release\example_unstructured_grid.exe examples/tutorials/data/unstructured_grid.vtu output.vtu nogui
cmake --install build --config Release --prefix "$PWD/sdk"
cmake -S examples/sdk_consumer -B consumer-build -G "Visual Studio 17 2022" -A x64 -T "fortran=ifx" -DCMAKE_PREFIX_PATH="$PWD/sdk"
cmake --build consumer-build --config Release
$env:Path = "$PWD\sdk\bin;C:\Program Files (x86)\VTK\bin;" + $env:Path
.\consumer-build\Release\forvtk_installed_sdk_smoke.exe
```

### Ayrı Release SDK kurulumları

Her derleyici için ayrı bir derleme dizini ve boş bir kurulum dizini kullanın. [Ninja SDK kılavuzu](SDK.md) MSVC ile derlenmiş VTK üzerinde ifx ve GNU Fortran kullanımını gösterir. Yukarıdaki Visual Studio örneği ifx kullanır. Fortran tüketicisinin derleyici kimliği ve sürümü `lib/cmake/ForVtk/ForVtkSDK.txt` kaydıyla eşleşmelidir. SDK sürümünü değiştirdiğinizde Fortran kodunuzu temiz olarak yeniden derleyin. Bkz. [ABI politikası](ABI_POLICY.md).

## Kapsam

VTU, VTP, VTR, VTS, VTI, VTM seri XML okuma/yazma. Altı öğretici örnek seçili dizileri Fortran'a aktarır, bağımsız nesne oluşturur, yazar ve yeniden okur. Görselleştirme için `gui` kullanın. [Örnekler](EXAMPLES.md), [sınıf envanteri](CLASS_METHOD_MATRIX_TR_EN.md), [doğrulama](VALIDATION.md), [VTK sabitleri](VTK_CONSTANTS.md). SDK Windows x64 Release içindir. Linux ve diğer yapılandırmalar doğrulanmamıştır. Legacy ve paralel formatlar doğrulanmış yayın kapsamı dışındadır. VTK indeksleri sıfır tabanlıdır. Özgün ForVtk katkıları MIT lisanslıdır.

## Fortran Binding Standard (FBS-1.0)

ForVtk, C ve C++ kütüphaneleri için tutarlı ve özgün API semantiğine sadık Fortran binding'leri geliştirmeyi amaçlayan **Fortran Binding Standard (FBS-1.0)** taslağına mümkün olduğunca uyularak geliştirilmiştir. Standart; özgün API isimlendirmesini, nesne yönelimli tasarımı, birlikte çalışabilirliği, nesne sahipliğini ve yaşam süresi semantiğini önceliklendirir.

ForVtk ve FBS-1.0 gelişmeye devam etmektedir; taslağın tüm hükümlerine tam uyumluluk iddia edilmemektedir.

## Teşekkür ve yapay zekâ destekli geliştirme

ForVtk, ChatGPT (OpenAI) yardımıyla geliştirilmiştir. ChatGPT; mimari, Fortran binding’leri, C++ birlikte çalışabilirliği, kod üretimi, hata giderme, test ve dokümantasyon süreçlerine katkı sağlamıştır. Claude Code (Anthropic); Fortran binding’leri, C++ birlikte çalışabilirliği, regresyon testleri, hata giderme, yayın doğrulaması ve dokümantasyon çalışmalarına yardımcı olmuştur. Proje geliştiricisi hedefleri, tasarım kararlarını, teknik gereksinimleri, doğrulama ve yayın yönetimini yönlendirir.
