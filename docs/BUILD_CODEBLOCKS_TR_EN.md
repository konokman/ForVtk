# Code::Blocks / GNU Fortran — build guide / derleme kılavuzu

## English

### Requirements

Validated baseline: Windows 10 x64, Code::Blocks 25.03, GNU Fortran 15.2.0 (x86_64-w64-mingw32), Visual Studio 2022 C++ tools (v143), MSBuild, and MSVC-built VTK 9.6. For v0.1.11-beta, the build scripts and `nogui` runs were repeated on Windows Server 2025 with GNU Fortran 16.2.0; the IDE itself was not. Install GNU `gfortran`, `make`, `ar`, `dlltool` and the GNU runtime. Install VTK headers, import libraries and runtime DLLs separately. CMake and Intel ifx are not required for this route. Configure Code::Blocks' GNU Fortran Compiler profile with the GNU installation directory and tools.

The C++ bridge is built by MSVC using the existing Visual Studio C++ project. GNU Fortran calls its C ABI through a GNU import library generated with dlltool. Do not link GNU C++ directly against MSVC VTK C++ libraries. Intel and GNU module files and static Fortran libraries are not interchangeable.

### Build and run

From the repository root, close existing Code::Blocks instances and run:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\ide\codeblocks\open_codeblocks.ps1
```

For different installation directories, specify all relevant roots (example paths):

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\ide\codeblocks\open_codeblocks.ps1 -CodeBlocksRoot 'D:\CodeBlocks' -GnuRoot 'D:\gcc' -VtkRoot 'D:\VTK'
```

The launcher passes VTK_ROOT, FORVTK_GNU_ROOT and runtime PATH to the IDE process; it does not permanently change system settings. Configure the IDE compiler profile to match GnuRoot. For standalone PowerShell builds set the same environment variables and add GNU bin to PATH. Clean and rebuild when changing toolchains or VTK installations.

Select Release. Build each project with Ctrl+F9 in this order: `forvtk`, `forvtk_fortran`, `forvtk_pvd_collection`, then the six tutorials. The workspace uses custom Makefiles; do not assume automatic inter-project dependency ordering. Activate a tutorial and press Ctrl+F10. Close its GUI to finish the test.

Outputs are under `build_cb/Release`: `bridge/forvtk.dll`, `bridge/libforvtk.dll.a`, `fortran/libforvtk_fortran.a`, `fortran/mod`, `pvd/libforvtk_pvd_collection.a`, and `tutorials/` executables. These are local build outputs, not a redistributable SDK. VTK and compiler runtime DLLs are not distributed.

### Validation

```powershell
foreach ($ext in @('vtu','vtp','vtr','vts','vti','vtm')) { powershell -NoProfile -ExecutionPolicy Bypass -File ".\ide\codeblocks\build_$ext.ps1" -Run nogui; if ($LASTEXITCODE -ne 0) { throw "$ext failed" } }
```

Expected data markers: TUTORIAL_VTU_DATA_PASS (81/128), VTP (12/7), VTR/VTS/VTI (60/24 each), VTM (5 leaves, 273/207). GUI mode also returns TUTORIAL_GUI_RETURNED. All nine projects and six direct IDE runs passed on the baseline before release configuration cleanup. Alternate installation roots, Debug, Linux and a GNU installed SDK are not certified. The `test_gnu_*` scripts are development probes, not required build steps; some require a previously built Visual Studio DLL.

## Türkçe

### Gereksinimler

Doğrulanan ortam: Windows 10 x64, Code::Blocks 25.03, GNU Fortran 15.2.0 (x86_64-w64-mingw32), Visual Studio 2022 C++ araçları (v143), MSBuild ve MSVC ile derlenmiş VTK 9.6. v0.1.11-beta için derleme betikleri ve `nogui` koşuları Windows Server 2025 üzerinde GNU Fortran 16.2.0 ile yinelenmiştir; IDE içinden koşu yinelenmemiştir. GNU `gfortran`, `make`, `ar`, `dlltool` ve çalışma zamanı bileşenlerini kurun. VTK başlıklarını, import library ve DLL dosyalarını ayrıca edinin. Bu yol için CMake ve Intel ifx gerekmez. Code::Blocks GNU Fortran Compiler profilinde GNU kurulum dizinini ve araçlarını tanımlayın.

C++ köprüsü mevcut Visual Studio C++ projesi üzerinden MSVC ile derlenir. GNU Fortran, dlltool ile oluşturulan GNU import library üzerinden C ABI'yi kullanır. GNU C++ ile MSVC VTK C++ kütüphanelerini doğrudan bağlamayın. Intel ve GNU Fortran modül dosyaları ve statik Fortran kütüphaneleri birbirinin yerine kullanılamaz.

### Derleme ve çalıştırma

Kaynak kökünde, Code::Blocks'un tüm açık örneklerini kapatarak çalıştırın:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\ide\codeblocks\open_codeblocks.ps1
```

Farklı kurulum dizinleri için örnek:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\ide\codeblocks\open_codeblocks.ps1 -CodeBlocksRoot 'D:\CodeBlocks' -GnuRoot 'D:\gcc' -VtkRoot 'D:\VTK'
```

Başlatıcı VTK_ROOT, FORVTK_GNU_ROOT ve çalışma zamanı PATH ayarlarını IDE sürecine aktarır; sistem ayarlarını kalıcı olarak değiştirmez. IDE derleyici profilini GnuRoot ile uyumlu yapılandırın. Bağımsız PowerShell derlemelerinde aynı ortam değişkenlerini ayarlayın ve GNU bin dizinini PATH'e ekleyin. Derleyici veya VTK kurulumu değiştiğinde temiz derleme yapın.

Release hedefini seçin. Ctrl+F9 ile sırasıyla `forvtk`, `forvtk_fortran`, `forvtk_pvd_collection` ve altı öğreticiyi derleyin. Workspace özel Makefile kullanır; otomatik projeler arası bağımlılık sırasına güvenmeyin. Bir öğreticiyi etkinleştirip Ctrl+F10 ile çalıştırın. Testin tamamlanması için GUI penceresini kapatın.

Çıktılar `build_cb/Release` altındadır: `bridge/forvtk.dll`, `bridge/libforvtk.dll.a`, `fortran/libforvtk_fortran.a`, `fortran/mod`, `pvd/libforvtk_pvd_collection.a` ve `tutorials/` çalıştırılabilir dosyaları. Bunlar yerel derleme çıktılarıdır; dağıtılabilir SDK değildir. VTK ve derleyici çalışma zamanı DLL'leri dağıtılmaz.

### Doğrulama

```powershell
foreach ($ext in @('vtu','vtp','vtr','vts','vti','vtm')) { powershell -NoProfile -ExecutionPolicy Bypass -File ".\ide\codeblocks\build_$ext.ps1" -Run nogui; if ($LASTEXITCODE -ne 0) { throw "$ext failed" } }
```

Beklenen nokta/hücre sayıları: VTU 81/128, VTP 12/7, VTR/VTS/VTI ayrı ayrı 60/24, VTM 5 alt veri kümesi ve 273/207. GUI kipinde TUTORIAL_GUI_RETURNED mesajı da beklenir. Yayın yapılandırması düzenlenmeden önce dokuz proje ve altı doğrudan IDE çalıştırma testi doğrulanmıştır. Alternatif kurulum yolları, Debug, Linux ve GNU kurulu SDK doğrulanmamıştır. `test_gnu_*` betikleri geliştirme testleridir; zorunlu derleme adımı değildir ve bazıları önceden derlenmiş Visual Studio DLL dosyasını gerektirir.
