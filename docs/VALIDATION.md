# v0.1.10-beta validation / Doğrulama

Windows x64, Visual Studio 2022, Intel ifx, VTK 9.6, Release. Run from the repository root in PowerShell. Adjust the VTK path for your installation.

PowerShell komutlarını depo kökünde çalıştırın. VTK yolunu kurulumunuza göre ayarlayın.

```powershell
$vtk = 'C:/Program Files (x86)/VTK'
$env:Path = "$vtk/bin;" + $env:Path
cmake -S . -B check-core -G "Visual Studio 17 2022" -A x64 -T fortran=ifx "-DVTK_DIR=$vtk/lib/cmake/vtk-9.6" -DBUILD_TESTING=ON -DFORVTK_ENABLE_RELEASE_INSTALL=ON -DFORVTK_BUILD_XML_REGRESSION=ON -DFORVTK_BUILD_TUTORIALS=ON
cmake --build check-core --config Release --parallel 4
ctest --test-dir check-core -C Release --output-on-failure --no-tests=error
cmake --install check-core --config Release --prefix "$PWD/sdk"
cmake -S tests/consumer -B check-sdk -G "Visual Studio 17 2022" -A x64 -T fortran=ifx -DMODE=SDK "-DCORE=$PWD" "-DForVtk_DIR=$PWD/sdk/lib/cmake/ForVtk" -DEXPECTED_RELEASE=0.1.10-beta "-DVTK_DIR=$vtk/lib/cmake/vtk-9.6" "-DVTK_BIN=$vtk/bin" -DFORVTK_DISPLAY_CHECKS=ON
cmake --build check-sdk --config Release --parallel 4
ctest --test-dir check-sdk -C Release --output-on-failure --no-tests=error
cmake -S tests/consumer -B check-source -G "Visual Studio 17 2022" -A x64 -T fortran=ifx -DMODE=SOURCE "-DCORE=$PWD" "-DVTK_DIR=$vtk/lib/cmake/vtk-9.6" "-DVTK_BIN=$vtk/bin" -DFORVTK_DISPLAY_CHECKS=ON
cmake --build check-source --config Release --parallel 4
ctest --test-dir check-source -C Release --output-on-failure --no-tests=error
```

## Release candidate evidence / Yayın adayı kanıtı

Windows Server 2025 x64, MSVC 19.44 (Visual Studio 2022), VTK 9.6.2, Release. Each compiler used its own build and install directories. CTest runs used the Ninja generator. / Her derleyici ayrı derleme ve kurulum dizini kullandı. CTest koşuları Ninja üreteciyle yapıldı.

### Verified / Doğrulanan

| Check / Denetim | Intel ifx 2026.0.0 | GNU Fortran 16.2.0 |
|---|---|---|
| Standalone CTest | 170/170 | 170/170 |
| Installed SDK consumer / Kurulu SDK tüketicisi | 40/40 | 40/40 |
| SOURCE consumer / SOURCE tüketicisi | 39/39 | 39/39 |
| SDK Fortran modules / modülleri | 132 | 132 |
| DLL exports: total / required (toplam / zorunlu) | 1242 / 1222 | 1242 / 1222 |
| Other compiler's SDK rejected / Diğer derleyicinin SDK'sı reddedildi | PASS | PASS |
| `example_streamlines`, `example_stream_surface` | PASS | PASS |
| Native projects without CMake / CMake'siz native projeler | `ForVtk.sln`, 9/9 | Code::Blocks scripts / betikleri, 9/9 |
| Six XML tutorials, `nogui` / Altı XML öğreticisi | 6/6 | 6/6 |

The five picking tests in the standalone count ran with a software OpenGL library, which is not part of the source package or SDK. The two streamline examples were run separately and are not CTest entries. The native Visual Studio solution was built with `devenv /Build`; this does not cover the CMake Visual Studio generator. The Code::Blocks route was checked through its PowerShell build scripts, not inside the IDE.

Standalone sayısındaki beş picking testi yazılımsal OpenGL kitaplığıyla koştu; bu kitaplık kaynak pakette veya SDK'da yer almaz. İki akım örneği ayrıca çalıştırıldı, CTest kaydı değildir. Native Visual Studio çözümü `devenv /Build` ile derlendi; bu, CMake Visual Studio üretecini kapsamaz. Code::Blocks yolu IDE içinden değil, PowerShell derleme betikleriyle denetlendi.

### Partial / Kısmi

Earlier clients: five ifx executables from each of v0.1.8-beta and v0.1.9-beta were run with the new CMake/Ninja ifx DLL, using software OpenGL. None had missing imports. Four of five per version ran to completion; `example_scalar_bar` is interactive, so only its imports and start-up were checked. This is a sample, not full compatibility certification. By name comparison, all 1177 required exports of v0.1.9-beta remain.

Eski istemciler: v0.1.8-beta ve v0.1.9-beta sürümlerinin her birinden beş ifx programı, yeni CMake/Ninja ifx DLL'i ve yazılımsal OpenGL ile çalıştırıldı. Hiçbirinde eksik simge yok. Her sürümde beş programdan dördü sonuna kadar çalıştı. `example_scalar_bar` etkileşimlidir; yalnız simgeleri ve başlangıcı denetlendi. Bu bir örneklemdir, tam uyumluluk doğrulaması değildir. Ad karşılaştırmasına göre v0.1.9-beta'nın 1177 zorunlu export adının tümü korunur.

### Not run / Çalıştırılmadı

| Check / Denetim | Status / Durum |
|---|---|
| Hardware OpenGL / Donanım OpenGL | NOT_RUN |
| Interactive GUI / Etkileşimli GUI | NOT_RUN |
| CMake Visual Studio generator commands above / Yukarıdaki CMake Visual Studio üreteci komutları | NOT_RUN |
| Build and run inside the Code::Blocks IDE / Code::Blocks IDE içinden derleme ve koşu | NOT_RUN |
| GNU clients of earlier releases / Önceki sürümlerin GNU istemcileri | NOT_RUN |
| Debug, Linux | NOT_RUN |
