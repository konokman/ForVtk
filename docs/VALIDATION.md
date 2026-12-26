# v0.1.11-beta validation / Doğrulama

Windows x64, Visual Studio 2022, Intel ifx, VTK 9.6, Release. Run from the repository root in PowerShell. Adjust the VTK path for your installation.

PowerShell komutlarını depo kökünde çalıştırın. VTK yolunu kurulumunuza göre ayarlayın.

```powershell
$vtk = 'C:/Program Files (x86)/VTK'
$env:Path = "$vtk/bin;" + $env:Path
cmake -S . -B check-core -G "Visual Studio 17 2022" -A x64 -T fortran=ifx "-DVTK_DIR=$vtk/lib/cmake/vtk-9.6" -DBUILD_TESTING=ON -DFORVTK_ENABLE_RELEASE_INSTALL=ON -DFORVTK_BUILD_XML_REGRESSION=ON -DFORVTK_BUILD_TUTORIALS=ON
cmake --build check-core --config Release --parallel 4
ctest --test-dir check-core -C Release --output-on-failure --no-tests=error
cmake --install check-core --config Release --prefix "$PWD/sdk"
cmake -S tests/consumer -B check-sdk -G "Visual Studio 17 2022" -A x64 -T fortran=ifx -DMODE=SDK "-DCORE=$PWD" "-DForVtk_DIR=$PWD/sdk/lib/cmake/ForVtk" -DEXPECTED_RELEASE=0.1.11-beta "-DVTK_DIR=$vtk/lib/cmake/vtk-9.6" "-DVTK_BIN=$vtk/bin" -DFORVTK_DISPLAY_CHECKS=ON
cmake --build check-sdk --config Release --parallel 4
ctest --test-dir check-sdk -C Release --output-on-failure --no-tests=error
cmake -S tests/consumer -B check-source -G "Visual Studio 17 2022" -A x64 -T fortran=ifx -DMODE=SOURCE "-DCORE=$PWD" "-DVTK_DIR=$vtk/lib/cmake/vtk-9.6" "-DVTK_BIN=$vtk/bin" -DFORVTK_DISPLAY_CHECKS=ON
cmake --build check-source --config Release --parallel 4
ctest --test-dir check-source -C Release --output-on-failure --no-tests=error
```

## Release candidate evidence / Yayın adayı kanıtı

Windows Server 2025 x64, MSVC 19.44 (Visual Studio 2022), VTK 9.6.2, Release. Each compiler uses its own build and install directories. / Her derleyici ayrı derleme ve kurulum dizini kullanır.

The tests ran on files extracted from the Git archive of the release candidate. Later changes are in documents only. / Testler, yayın adayının Git arşivinden çıkarılan dosyalarla koştu. Sonraki değişiklikler yalnız belgelerdedir.

### Verified / Doğrulanan

| Check / Denetim | Intel ifx 2026.0.0 | GNU Fortran 16.2.0 |
|---|---|---|
| Standalone CTest (Ninja) | 187/187 | 187/187 |
| Installed SDK consumer / Kurulu SDK tüketicisi | 63/63 | 63/63 |
| SOURCE consumer / SOURCE tüketicisi | 62/62 | 62/62 |
| SDK Fortran modules / modülleri | 137 | 137 |
| DLL exports: total / required (toplam / zorunlu) | 1335 / 1315 | 1335 / 1315 |
| Other compiler's SDK rejected / Diğer derleyicinin SDK'sı reddedildi | PASS | PASS |
| `example_streamlines`, `example_stream_surface`, `example_vortex_core` | PASS | PASS |
| v0.1.10-beta programs with the new DLL only / Yalnız yeni DLL ile v0.1.10-beta programları | 39/39 tests / test | 39/39 tests / test |
| Native projects without CMake / CMake'siz native projeler | `ForVtk.sln`, 9/9 | Code::Blocks scripts / betikleri, 9/9 |
| Six XML tutorials, `nogui` / Altı XML öğreticisi | 6/6 | 6/6 |

The tests that create a render window ran with a software OpenGL library, which is not part of the source package or SDK: 6 in the standalone count and 7 in each consumer count. The output geometry of the three flow examples was compared with the exact solution; they are not CTest entries. The v0.1.10-beta check used 27 programs per compiler, built with the v0.1.10-beta SDK; only the ForVtk DLL was replaced. Rebuild your code for the new SDK as the [ABI policy](ABI_POLICY.md) requires.

Çizim penceresi açan testler yazılımsal OpenGL kitaplığıyla koştu; bu kitaplık kaynak pakette veya SDK'da yer almaz. Bunlar standalone sayısında 6, her tüketici sayısında 7 testtir. Üç akış örneğinin çıktı geometrisi kesin çözümle karşılaştırıldı; bunlar CTest kaydı değildir. v0.1.10-beta denetimi, derleyici başına v0.1.10-beta SDK'sıyla derlenmiş 27 program kullandı; yalnız ForVtk DLL'i değiştirildi. Yeni SDK için kodunuzu [ABI politikasının](ABI_POLICY.md) istediği gibi yeniden derleyin.

The native projects were built from the commit before the release preparation. The preparation did not change `src`, `ide` or the tutorials. The native Visual Studio solution is built with `devenv /Build`; this does not cover the CMake Visual Studio generator. The Code::Blocks route is checked through its PowerShell build scripts, not inside the IDE.

Native projeler yayın hazırlığından önceki commit'ten derlendi. Hazırlık `src`, `ide` ve öğretici içeriğini değiştirmedi. Native Visual Studio çözümü `devenv /Build` ile derlenir; bu, CMake Visual Studio üretecini kapsamaz. Code::Blocks yolu IDE içinden değil, PowerShell derleme betikleriyle denetlenir.

### Not run / Çalıştırılmadı

| Check / Denetim | Status / Durum |
|---|---|
| Hardware OpenGL / Donanım OpenGL | NOT_RUN |
| Interactive GUI / Etkileşimli GUI | NOT_RUN |
| CMake Visual Studio generator commands above / Yukarıdaki CMake Visual Studio üreteci komutları | NOT_RUN |
| Build and run inside the Code::Blocks IDE / Code::Blocks IDE içinden derleme ve koşu | NOT_RUN |
| Debug, Linux | NOT_RUN |
