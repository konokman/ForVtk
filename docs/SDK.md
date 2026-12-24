# Windows x64 Release SDKs with Ninja

Use the source root and a fresh x64 developer shell for each build. Both
profiles use MSVC C++ and the same compatible MSVC build of VTK. Initialize
oneAPI for ifx. For GNU, start in a Visual Studio developer shell and append
the MinGW-w64 UCRT64 bin directory to PATH so that MSVC link.exe stays first.
The GNU toolchain uses the archiver and ranlib next to gfortran.

Her derleyici için yeni bir x64 geliştirici oturumu açın. Kaynak kökünden
çalışın. Her iki profil de MSVC C++ ve MSVC ile derlenmiş VTK kullanır.
ifx için oneAPI ortamını hazırlayın. GNU için Visual Studio geliştirici
oturumunda MinGW-w64 UCRT64 bin dizinini PATH sonuna ekleyin. Böylece
MSVC link.exe önceliğini korur.

Choose one profile per shell. Set the VTK and work paths for your system.
Use new directories when changing compiler version or generator.

Her oturumda bir profil seçin. VTK ve çalışma yollarını uyarlayın.
Derleyici sürümü veya üreteç değiştiğinde yeni dizinler kullanın.

```powershell
# ifx
$profileName = 'ifx'
$compiler = @('-DCMAKE_CXX_COMPILER=cl', '-DCMAKE_Fortran_COMPILER=ifx')
```

```powershell
# GNU Fortran
$env:Path += ';C:\msys64\ucrt64\bin'
$profileName = 'gnu'
$compiler = @('--toolchain', "$PWD/cmake/WindowsMSVCGNU.cmake")
```

```powershell
$vtk = 'C:/VTK'
$work = "C:/build/forvtk/$profileName"
$sdk = "$work/sdk"
cmake -S . -B "$work/core" -G Ninja @compiler -DCMAKE_BUILD_TYPE=Release `
  "-DVTK_DIR=$vtk/lib/cmake/vtk-9.6" "-DCMAKE_INSTALL_PREFIX=$sdk" `
  -DFORVTK_ENABLE_RELEASE_INSTALL=ON -DFORVTK_BUILD_TUTORIALS=OFF `
  -DFORVTK_BUILD_XML_REGRESSION=OFF -DBUILD_TESTING=OFF
cmake --build "$work/core" --target forvtk_pvd_collection
cmake --install "$work/core" --config Release

cmake -S tests/consumer -B "$work/consumer" -G Ninja @compiler `
  -DCMAKE_BUILD_TYPE=Release -DMODE=SDK "-DCORE=$PWD" "-DVTK_BIN=$vtk/bin" `
  "-DForVtk_DIR=$sdk/lib/cmake/ForVtk" -DEXPECTED_RELEASE=0.1.10-beta
cmake --build "$work/consumer" --target sdk_bridge actor_mapper pvd_precision feature_angle
ctest --test-dir "$work/consumer" --output-on-failure --no-tests=error `
  -R '^(sdk_bridge|actor_mapper|pvd_precision|feature_angle)$'
```

In an application, enable Fortran before `find_package(ForVtk CONFIG REQUIRED)`.
Link `ForVtk::pvd` for PVD support or `ForVtk::fortran` for the core. Both
bring in `ForVtk::bridge` and the installed module directory. Keep the SDK
bin directory, VTK bin directory and compiler runtimes on PATH at run time.
The SDK manifest in `lib/cmake/ForVtk/ForVtkSDK.txt` records the compiler,
generator, build ID and SHA-256 hashes. The package checks the Fortran
compiler ID, exact version and module hashes when loaded.

Uygulamada `find_package(ForVtk CONFIG REQUIRED)` çağrısından önce Fortran
dilini etkinleştirin. PVD için `ForVtk::pvd`, çekirdek için
`ForVtk::fortran` hedefine bağlanın. İkisi de `ForVtk::bridge` hedefini ve
modül dizinini aktarır. Çalıştırırken SDK ve VTK bin dizinlerini ve derleyici
çalışma zamanı kitaplıklarını PATH üzerinde tutun. Paket yüklenirken Fortran
derleyicisinin kimliği, tam sürümü ve modül özetleri denetlenir. Farklı
derleyicilerin arşivlerini veya modüllerini aynı dizinde birleştirmeyin.
