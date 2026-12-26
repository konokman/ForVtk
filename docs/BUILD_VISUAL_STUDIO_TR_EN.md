# Visual Studio 2022 / Intel oneAPI — Build / Derleme

## English
Install Visual Studio 2022 with Desktop development with C++, Intel oneAPI ifx with Visual Studio integration, and VTK 9.6 built with MSVC. Set the VTK_ROOT environment variable if VTK is installed outside the default location. Open `ide/visual_studio/ForVtk.sln`, select Release|x64 and Build Solution. The solution contains three libraries and six XML tutorials. CMake is not required. Other examples and regression tests remain available through CMake. Libraries and executables are in `build_vs/bin/Release`; Fortran modules are in the respective `build_vs/obj/<project>/Release` directories. Ensure the VTK bin and Intel runtime directories are on PATH. Run from the repository root with the commands below. Use `nogui` for data checks or `gui` for visualization. Use separate writable output files. The native library builds, offscreen rendering and tetrahedral contour were verified on Windows; all six native tutorial projects passed data and GUI tests when launched from PowerShell.

## Türkçe
Visual Studio 2022 C++ masaüstü geliştirme bileşenini, Visual Studio entegrasyonlu Intel oneAPI ifx ve MSVC ile derlenmiş VTK 9.6 kurun. VTK varsayılan dizin dışında kuruluysa VTK_ROOT ortam değişkenini ayarlayın. `ide/visual_studio/ForVtk.sln` dosyasını açın, Release|x64 seçin ve Build Solution uygulayın. Solution üç kütüphane ve altı XML öğreticisi içerir. CMake gerekmez. Diğer örnekler ve regresyon testleri CMake üzerinden kullanılabilir. Kütüphane ve EXE çıktıları `build_vs/bin/Release`, modüller ilgili `build_vs/obj/<project>/Release` dizinindedir. VTK bin ve Intel çalışma zamanı dizinleri PATH üzerinde erişilebilir olmalıdır. Aşağıdaki komutları depo kökünden çalıştırın. Veri denetimi için `nogui`, görselleştirme için `gui` kullanın. Ayrı yazılabilir çıktı dosyaları seçin. Windows üzerinde kütüphaneler, ekran dışı görselleştirme ve tetrahedral kontur doğrulandı; altı native öğretici projesi PowerShell üzerinden veri ve GUI testlerini geçti.

## Tutorial commands / Öğretici komutları

```powershell
.\build_vs\bin\Release\example_unstructured_grid.exe examples/tutorials/data/unstructured_grid.vtu build_vs/output.vtu nogui
.\build_vs\bin\Release\example_polydata.exe examples/tutorials/data/polydata.vtp build_vs/output.vtp nogui
.\build_vs\bin\Release\example_rectilinear_grid.exe examples/tutorials/data/rectilinear_grid.vtr build_vs/output.vtr nogui
.\build_vs\bin\Release\example_structured_grid.exe examples/tutorials/data/structured_grid.vts build_vs/output.vts nogui
.\build_vs\bin\Release\example_image_data.exe examples/tutorials/data/image_data.vti build_vs/output.vti nogui
.\build_vs\bin\Release\example_multiblock.exe examples/tutorials/data/multiblock.vtm build_vs/output.vtm nogui
```

Optional developer export comparison / İsteğe bağlı geliştirici export karşılaştırması: `powershell -NoProfile -ExecutionPolicy Bypass -File .\ide\visual_studio\verify_exports.ps1`. Run from the repository root after building both configurations. The default reference is `build/bin/Release/forvtk.dll`; override it with `-Reference` for a different CMake build directory. Requires dumpbin (the script attempts discovery). / Depo kökünden, her iki derleme tamamlandıktan sonra çalıştırın. Varsayılan referans `build/bin/Release/forvtk.dll`; farklı CMake dizini için `-Reference` kullanın. Name equality is not full ABI verification. / Export adlarının eşitliği tam ABI doğrulaması değildir.

## IDE launch / IDE üzerinden çalıştırma

Close Visual Studio. Run `powershell -NoProfile -ExecutionPolicy Bypass -File .\ide\visual_studio\open_visual_studio.ps1` from the repository root. The script creates or updates six local Intel Fortran user files for Release|x64 using the current username, repository root and VTK_ROOT. Existing launch arguments, working directory and environment for this configuration are replaced; other settings are retained. Set VTK_ROOT in the environment before launching if needed. Use `-ConfigureOnly` to generate settings without opening Visual Studio. Select a tutorial as startup project and press Ctrl+F5. Direct IDE launch and GUI operation were verified on Windows. Do not commit user files.

Visual Studio'yu kapatın. Depo kökünden yukarıdaki betiği çalıştırın. Betik mevcut kullanıcı adı, depo kökü ve VTK_ROOT ile altı yerel Intel Fortran kullanıcı dosyasını Release|x64 için oluşturur veya günceller. Bu yapılandırmanın argümanları, çalışma dizini ve ortamı değiştirilir; diğer ayarlar korunur. Gerekirse VTK_ROOT ortam değişkenini önceden ayarlayın. `-ConfigureOnly` ile IDE açılmadan ayarlar oluşturulur. Bir tutorial'ı başlangıç projesi seçip Ctrl+F5 kullanın. IDE içinden başlatma ve GUI çalışması Windows üzerinde doğrulandı. Kullanıcı dosyalarını Git'e eklemeyin.

## Supported configuration / Desteklenen yapılandırma

Release x64 only: Windows 10 x64, Visual Studio 2022, Intel ifx 2025.2.1 and MSVC-built VTK 9.6 were used for validation. For v0.1.11-beta, the native solution build and `nogui` runs were repeated on Windows Server 2025 with ifx 2026.0.0. Debug, other compilers and other VTK configurations are not validated. VTK and compiler runtimes are external dependencies, not bundled.

Yalnızca Release x64: Windows 10 x64, Visual Studio 2022, Intel ifx 2025.2.1 ve MSVC ile derlenmiş VTK 9.6 doğrulamada kullanılmıştır. v0.1.11-beta için native çözüm derlemesi ve `nogui` koşuları Windows Server 2025 üzerinde ifx 2026.0.0 ile yinelenmiştir. Debug, diğer derleyiciler ve diğer VTK yapılandırmaları doğrulanmamıştır. VTK ve derleyici çalışma zamanı dış bağımlılıklardır; dağıtıma dahil değildir.

For a non-default VTK installation / Varsayılan dışındaki VTK kurulumu için:

```powershell
$env:VTK_ROOT = 'D:\Libraries\VTK'
powershell -NoProfile -ExecutionPolicy Bypass -File .\ide\visual_studio\open_visual_studio.ps1
```

Replace the illustrative path with your actual installation. Build Solution, select a tutorial as startup project and press Ctrl+F5. For PowerShell execution, first add the native build and VTK bin directories to PATH; ensure the Intel runtime is available.

Örnek yolu gerçek kurulum dizininizle değiştirin. Build Solution ile derleyin, bir öğreticiyi başlangıç projesi seçin ve Ctrl+F5 kullanın. PowerShell üzerinden çalıştırmadan önce native derleme ve VTK bin dizinlerini PATH'e ekleyin; Intel çalışma zamanının erişilebilir olduğundan emin olun.

```powershell
if (-not $env:VTK_ROOT) { $env:VTK_ROOT = 'C:\Program Files (x86)\VTK' }
$env:Path = "$PWD\build_vs\bin\Release;$env:VTK_ROOT\bin;" + $env:Path
```

Local `.user`, `.u2d`, `.vs` and `.suo` files must not be committed. / Yerel `.user`, `.u2d`, `.vs` ve `.suo` dosyaları Git'e eklenmemelidir.
