# v0.1.12-beta validation / Doğrulama

Windows x64, Visual Studio 2022, Intel ifx, VTK 9.6, Release. Run from the repository root in PowerShell. Adjust the VTK path for your installation.

PowerShell komutlarını depo kökünde çalıştırın. VTK yolunu kurulumunuza göre ayarlayın.

```powershell
$vtk = 'C:/Program Files (x86)/VTK'
$env:Path = "$vtk/bin;" + $env:Path
cmake -S . -B check-core -G "Visual Studio 17 2022" -A x64 -T fortran=ifx "-DVTK_DIR=$vtk/lib/cmake/vtk-9.6" -DBUILD_TESTING=ON -DFORVTK_ENABLE_RELEASE_INSTALL=ON -DFORVTK_BUILD_XML_REGRESSION=ON -DFORVTK_BUILD_TUTORIALS=ON
cmake --build check-core --config Release --parallel 4
ctest --test-dir check-core -C Release --output-on-failure --no-tests=error
cmake --install check-core --config Release --prefix "$PWD/sdk"
cmake -S tests/consumer -B check-sdk -G "Visual Studio 17 2022" -A x64 -T fortran=ifx -DMODE=SDK "-DCORE=$PWD" "-DForVtk_DIR=$PWD/sdk/lib/cmake/ForVtk" -DEXPECTED_RELEASE=0.1.12-beta "-DVTK_DIR=$vtk/lib/cmake/vtk-9.6" "-DVTK_BIN=$vtk/bin" -DFORVTK_DISPLAY_CHECKS=ON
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
| Standalone CTest (Ninja) | 237/237 | 237/237 |
| Installed SDK consumer / Kurulu SDK tüketicisi | 92/92 | 92/92 |
| SDK moved to another directory / Başka dizine taşınmış SDK | 92/92 | 92/92 |
| SOURCE consumer / SOURCE tüketicisi | 91/91 | 91/91 |
| SDK Fortran modules / modülleri | 143 | 143 |
| DLL exports: total / required (toplam / zorunlu) | 1382 / 1362 | 1382 / 1362 |
| Other compiler's SDK rejected / Diğer derleyicinin SDK'sı reddedildi | PASS | PASS |
| v0.1.11-beta programs with the new DLL only / Yalnız yeni DLL ile v0.1.11-beta programları | 62/62 tests / test | 62/62 tests / test |
| Six new examples / Altı yeni örnek | 6/6 | 6/6 |
| Timer, mouse and window tests, 12 times / Zamanlayıcı, fare ve pencere testleri, 12 kez | 20/20 | 20/20 |
| Native projects without CMake / CMake'siz native projeler | `ForVtk.sln`, 9/9 | Code::Blocks scripts / betikleri, 9/9 |
| Six XML tutorials, `nogui` / Altı XML öğreticisi | 6/6 | 6/6 |

The tests that create a render window ran with a software OpenGL library, which is not part of the source package or SDK: 15 in the standalone count and 9 in each consumer count. Each of the 20 timer, mouse and window tests passed 12 times in a row.

Çizim penceresi açan testler yazılımsal OpenGL kitaplığıyla koştu; bu kitaplık kaynak pakette veya SDK'da yer almaz. Bunlar standalone sayısında 15, her tüketici sayısında 9 testtir. 20 zamanlayıcı, fare ve pencere testinin her biri art arda 12 kez geçti.

The v0.1.11-beta check used 37 programs per compiler, built with the v0.1.11-beta SDK; only the ForVtk DLL was replaced. No export of the v0.1.11-beta DLL is missing in the new DLL. Rebuild your code for the new SDK as the [ABI policy](ABI_POLICY.md) requires.

v0.1.11-beta denetimi, derleyici başına v0.1.11-beta SDK'sıyla derlenmiş 37 program kullandı; yalnız ForVtk DLL'i değiştirildi. v0.1.11-beta DLL'inin hiçbir export adı yeni DLL'de eksik değildir. Yeni SDK için kodunuzu [ABI politikasının](ABI_POLICY.md) istediği gibi yeniden derleyin.

The particle positions of the four flow examples were compared with the exact solution. The largest error was 1.5e-3 for `example_unsteady_flow` and `example_solver_tracking`, in a flow 4 units long. It comes from the linear interpolation in time between 60 steps, and smaller steps reduce it. It was 1.7e-4 for `example_moving_mesh` and 7.3e-5 for `example_changing_mesh`. `example_animation_timer` and `example_mouse_events` ran with `--auto`. The examples are not CTest entries.

Dört akış örneğinin parçacık konumları kesin çözümle karşılaştırıldı. En büyük hata, 4 birim uzunluğundaki akışta `example_unsteady_flow` ve `example_solver_tracking` için 1,5e-3 oldu. Bu hata 60 adım arasında zamanda doğrusal aradeğerlemeden gelir; daha küçük adımlar hatayı azaltır. Hata `example_moving_mesh` için 1,7e-4, `example_changing_mesh` için 7,3e-5 oldu. `example_animation_timer` ve `example_mouse_events`, `--auto` ile koştu. Örnekler CTest kaydı değildir.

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
| Data of a real solver, cells of higher order, polyhedra, meshes in several blocks / Gerçek çözücü verisi, yüksek mertebeli hücreler, polihedronlar, çok bloklu ağlar | NOT_RUN |
| Move between monitors with different scales, scale change while a program runs, touch input / Farklı ölçekli ekranlar arasında taşıma, çalışırken ölçek değişikliği, dokunmatik giriş | NOT_RUN |
| Time step refused for lack of memory / Bellek yetersizliğinden reddedilen zaman adımı | NOT_RUN |
