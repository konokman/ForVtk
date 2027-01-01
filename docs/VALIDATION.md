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

The release stops if one of these fails or is missing. All of them ran on the source archive of the release candidate. After that, only documentation was changed. / Bunlardan biri başarısız veya eksikse yayın durur. Tümü yayın adayının kaynak arşivinde çalıştırıldı. Sonrasında yalnız belgeler değiştirildi.

| Check / Denetim | Intel ifx 2026.0.0 | GNU Fortran 16.2.0 |
|---|---|---|
| Standalone CTest (Ninja) | 262/262 | 262/262 |
| Installed SDK consumer / Kurulu SDK tüketicisi | 101/101 | 101/101 |
| SDK moved to another directory / Başka dizine taşınmış SDK | 101/101 | 101/101 |
| SOURCE consumer / SOURCE tüketicisi | 100/100 | 100/100 |
| SDK Fortran modules / modülleri | 153 | 153 |
| DLL exports: total / required (toplam / zorunlu) | 1529 / 1509 | 1529 / 1509 |
| Other compiler's SDK rejected / Diğer derleyicinin SDK'sı reddedildi | PASS | PASS |
| v0.1.12-beta programs with the new DLL only / Yalnız yeni DLL ile v0.1.12-beta programları | 91/91 tests / test | 91/91 tests / test |
| Seven new examples / Yedi yeni örnek | 7/7 | 7/7 |
| Timer, mouse, style and window tests, 12 times / Zamanlayıcı, fare, stil ve pencere testleri, 12 kez | 34/34 | 34/34 |
| Native projects without CMake / CMake'siz native projeler | `ForVtk.sln`, 9/9 | Code::Blocks scripts / betikleri, 9/9 |
| Six XML tutorials, `nogui` / Altı XML öğreticisi | 6/6 | 6/6 |

The tests that create a render window ran with a software OpenGL library, which is not part of the source package or SDK: 27 in the standalone count and 11 in each consumer count. Each of the 34 timer, mouse, style and window tests passed 12 times in a row.

Çizim penceresi açan testler yazılımsal OpenGL kitaplığıyla koştu; bu kitaplık kaynak pakette veya SDK'da yer almaz. Bunlar standalone sayısında 27, her tüketici sayısında 11 testtir. 34 zamanlayıcı, fare, stil ve pencere testinin her biri art arda 12 kez geçti.

The v0.1.12-beta check used 43 programs per compiler, built with the v0.1.12-beta SDK; only the ForVtk DLL was replaced. No export of the v0.1.12-beta DLL is missing in the new DLL. Rebuild your code for the new SDK as the [ABI policy](ABI_POLICY.md) requires.

v0.1.12-beta denetimi, derleyici başına v0.1.12-beta SDK'sıyla derlenmiş 43 program kullandı; yalnız ForVtk DLL'i değiştirildi. v0.1.12-beta DLL'inin hiçbir export adı yeni DLL'de eksik değildir. Yeni SDK için kodunuzu [ABI politikasının](ABI_POLICY.md) istediği gibi yeniden derleyin.

Six of the seven new examples write PNG files without a window on the screen; the files were read again and are complete. `example_beam_bending` also compares the stress with the exact solution of pure bending and stops if it differs. `example_camera_style` ran with `--auto`.

Yedi yeni örneğin altısı, ekranda pencere açmadan PNG dosyası yazar; dosyalar yeniden okundu ve eksiksizdir. `example_beam_bending` ayrıca gerilmeyi saf eğilmenin kesin çözümüyle karşılaştırır ve fark varsa durur. `example_camera_style`, `--auto` ile koştu.

The native Visual Studio solution is built with `devenv /Build`; this does not cover the CMake Visual Studio generator. The Code::Blocks route is checked through its PowerShell build scripts, not inside the IDE.

Native Visual Studio çözümü `devenv /Build` ile derlenir; bu, CMake Visual Studio üretecini kapsamaz. Code::Blocks yolu IDE içinden değil, PowerShell derleme betikleriyle denetlenir.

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
