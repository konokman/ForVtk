# v0.1.13-beta validation / Doğrulama

Windows x64, Visual Studio 2022, Intel ifx, VTK 9.6, Release. Run from the repository root in PowerShell. Adjust the VTK path for your installation.

PowerShell komutlarını depo kökünde çalıştırın. VTK yolunu kurulumunuza göre ayarlayın.

```powershell
$vtk = 'C:/Program Files (x86)/VTK'
$env:Path = "$vtk/bin;" + $env:Path
cmake -S . -B check-core -G "Visual Studio 17 2022" -A x64 -T fortran=ifx "-DVTK_DIR=$vtk/lib/cmake/vtk-9.6" -DBUILD_TESTING=ON -DFORVTK_ENABLE_RELEASE_INSTALL=ON -DFORVTK_BUILD_XML_REGRESSION=ON -DFORVTK_BUILD_TUTORIALS=ON
cmake --build check-core --config Release --parallel 4
ctest --test-dir check-core -C Release --output-on-failure --no-tests=error
cmake --install check-core --config Release --prefix "$PWD/sdk"
cmake -S tests/consumer -B check-sdk -G "Visual Studio 17 2022" -A x64 -T fortran=ifx -DMODE=SDK "-DCORE=$PWD" "-DForVtk_DIR=$PWD/sdk/lib/cmake/ForVtk" -DEXPECTED_RELEASE=0.1.13-beta "-DVTK_DIR=$vtk/lib/cmake/vtk-9.6" "-DVTK_BIN=$vtk/bin" -DFORVTK_DISPLAY_CHECKS=ON
cmake --build check-sdk --config Release --parallel 4
ctest --test-dir check-sdk -C Release --output-on-failure --no-tests=error
cmake -S tests/consumer -B check-source -G "Visual Studio 17 2022" -A x64 -T fortran=ifx -DMODE=SOURCE "-DCORE=$PWD" "-DVTK_DIR=$vtk/lib/cmake/vtk-9.6" "-DVTK_BIN=$vtk/bin" -DFORVTK_DISPLAY_CHECKS=ON
cmake --build check-source --config Release --parallel 4
ctest --test-dir check-source -C Release --output-on-failure --no-tests=error
```

## Release candidate evidence / Yayın adayı kanıtı

Windows Server 2025 x64, MSVC 19.44 (Visual Studio 2022), VTK 9.6.2, Release. Each compiler uses its own build and install directories. / Her derleyici ayrı derleme ve kurulum dizini kullanır.

### Required / Zorunlu

The release stops if one of these fails or is missing. `PENDING`: not yet run on the source archive of the release candidate. / Bunlardan biri başarısız veya eksikse yayın durur. `PENDING`: yayın adayının kaynak arşivinde henüz çalıştırılmadı.

| Check / Denetim | Intel ifx 2026.0.0 | GNU Fortran 16.2.0 |
|---|---|---|
| Standalone CTest (Ninja) | PENDING | PENDING |
| Installed SDK consumer / Kurulu SDK tüketicisi | PENDING | PENDING |
| SDK moved to another directory / Başka dizine taşınmış SDK | PENDING | PENDING |
| SOURCE consumer / SOURCE tüketicisi | PENDING | PENDING |
| SDK Fortran modules, DLL exports / SDK Fortran modülleri, DLL exportları | PENDING | PENDING |
| Other compiler's SDK rejected / Diğer derleyicinin SDK'sı reddedildi | PENDING | PENDING |
| v0.1.12-beta programs with the new DLL only / Yalnız yeni DLL ile v0.1.12-beta programları | PENDING | PENDING |
| Seven new examples / Yedi yeni örnek | PENDING | PENDING |
| Timer, mouse, style and window tests, 12 times / Zamanlayıcı, fare, stil ve pencere testleri, 12 kez | PENDING | PENDING |
| Native projects without CMake / CMake'siz native projeler | PENDING | PENDING |
| Six XML tutorials, `nogui` / Altı XML öğreticisi | PENDING | PENDING |

### Optional, not run / İsteğe bağlı, çalıştırılmadı

These checks were left out before the validation started. They do not stop the release, and no result is claimed. / Bu denetimler doğrulama başlamadan önce kapsam dışında bırakıldı. Yayını durdurmazlar ve sonuç bildirilmez.

| Check / Denetim | Status / Durum |
|---|---|
| Hardware OpenGL / Donanım OpenGL | NOT_RUN |
| Interactive use by hand / Elle etkileşimli kullanım | NOT_RUN |
| CMake Visual Studio generator commands above / Yukarıdaki CMake Visual Studio üreteci komutları | NOT_RUN |
| Build and run inside the Code::Blocks IDE / Code::Blocks IDE içinden derleme ve koşu | NOT_RUN |
| Debug, Linux, macOS | NOT_RUN |
| Data of a real solver; polyhedra; particle tracking with cells of higher order or several blocks / Gerçek çözücü verisi; polihedronlar; yüksek mertebeli hücrelerle veya çok blokla parçacık izleme | NOT_RUN |
| Strain in pyramids, `VTK_QUADRATIC_LINEAR_WEDGE`, Bezier cells and quadratic surface cells / Piramitlerde, `VTK_QUADRATIC_LINEAR_WEDGE`, Bezier ve ikinci derece yüzey hücrelerinde şekil değiştirme | NOT_RUN |
| `vtkThreshold` with `UseContinuousCellRange` when all values are negative / Bütün değerler negatifken `UseContinuousCellRange` ile `vtkThreshold` | NOT_RUN |
| PNG file on a full disk, picture of a window on two monitors / Dolu diske PNG yazma, iki ekrana yayılan pencerenin görüntüsü | NOT_RUN |
| Move between monitors with different scales, scale change while a program runs, touch input / Farklı ölçekli ekranlar arasında taşıma, çalışırken ölçek değişikliği, dokunmatik giriş | NOT_RUN |
| Time step refused for lack of memory / Bellek yetersizliğinden reddedilen zaman adımı | NOT_RUN |
