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

`PENDING`: not yet run on the source archive of the release candidate. / Yayın adayının kaynak arşivinde henüz çalıştırılmadı.

| Check / Denetim | Intel ifx 2026.0.0 | GNU Fortran 16.2.0 |
|---|---|---|
| Standalone CTest (Ninja) | PENDING | PENDING |
| Installed SDK consumer / Kurulu SDK tüketicisi | PENDING | PENDING |
| SOURCE consumer / SOURCE tüketicisi | PENDING | PENDING |
| SDK modules and DLL exports / SDK modülleri ve DLL exportları | PENDING | PENDING |
| Other compiler's SDK rejected / Diğer derleyicinin SDK'sı reddedildi | PENDING | PENDING |
| `example_streamlines`, `example_stream_surface`, `example_vortex_core` | PENDING | PENDING |
| v0.1.10-beta programs with the new DLL only / Yalnız yeni DLL ile v0.1.10-beta programları | PENDING | PENDING |
| Native projects without CMake / CMake'siz native projeler | `ForVtk.sln`, 9/9 | Code::Blocks scripts / betikleri, 9/9 |
| Six XML tutorials, `nogui` / Altı XML öğreticisi | 6/6 | 6/6 |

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
