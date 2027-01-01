<p align="center">
  <img src="assets/ForVtk.webp" alt="ForVtk logo" width="720">
</p>

English | [Türkçe](docs/README_TR.md)

# ForVtk v0.1.13-beta

ForVtk provides object-oriented Fortran bindings for VTK 9.6 (Visualization Toolkit), enabling scientific visualization, mesh processing and numerical data analysis directly from Fortran.

[Release notes](docs/RELEASE_NOTES_v0.1.13-beta.md) · [Validation](docs/VALIDATION.md)

## About VTK

ForVtk is an independent Fortran binding for the Visualization Toolkit (VTK), an open-source library for scientific visualization, image processing, and computational geometry. It is not an official component of VTK or Kitware.

- [Official website](https://vtk.org/)
- [Source code repository](https://gitlab.kitware.com/vtk/vtk)
- [Downloads](https://vtk.org/download/)
- [Documentation](https://docs.vtk.org/)
- [C++ API reference (nightly)](https://vtk.org/doc/nightly/html/)
- [Examples](https://examples.vtk.org/)

The nightly API reference may differ from the validated VTK 9.6 release.

## Features

- Object-oriented Fortran API, prioritizing native VTK class and method names.
- Serial XML reading and writing: VTU, VTP, VTR, VTS, VTI and VTM.
- Geometry, topology, PointData and CellData access; extraction of selected fields into Fortran arrays and independent dataset reconstruction.
- Mesh, contour, scalar bar, lookup table, interactive visualization and PVD time-series examples.
- Solid and gradient backgrounds, threshold filtering, reflection, and 2D/3D axes. See [background](docs/BACKGROUND.md), [threshold](docs/THRESHOLD.md), [reflection](docs/REFLECTION.md) and [axes](docs/AXIS.md).
- STL and PLY I/O, OBJ input and VTP conversion, surface normals and edge classification.
- Streamlines (RK2/RK4/RK45, both directions), stream surfaces and transient mesh updates. [Flow paths](docs/STREAMLINES.md).
- Pathlines, streaklines and particles in unsteady flow, from time steps in memory: fixed, moving and new meshes, also while the solver runs. [Particle tracking](docs/STREAMLINES.md#pathlines-from-time-steps-in-memory--bellekteki-zaman-adımlarından-yörünge-çizgileri).
- Vector field analysis: critical points and separating lines, vortex core lines, parallel vectors and evenly spaced streamlines; tubes around lines. See [flow paths](docs/STREAMLINES.md#vector-field-analysis--vektör-alanı-analizi).
- Timers for animation, key names and observers that are Fortran objects. [Timers and keys](docs/TIMERS.md).
- Window size, and mouse events to watch or consume, and the trackball camera control. [Window size and mouse](docs/MOUSE.md).
- Arrows and spheres at points, with direction, size and color from vectors and scalars. [Arrows and spheres](docs/GLYPHS.md).
- Gradient, threshold and streamlines on image, rectilinear, curved and unstructured grids; cell centers for one arrow in each cell. [Structured grids](docs/STRUCTURED_GRIDS.md).
- Multi-block data with one mapper: color, opacity and visibility for each block. [Multi-block data](docs/MULTIBLOCK.md).
- Finite element results: von Mises stress at points and cells, strain at points, deformed shapes, and curved sides of quadratic and higher order cells. [Finite elements](docs/FINITE_ELEMENTS.md).
- Pictures of a window as PNG files, RGB or RGBA, also without a window on the screen. [Pictures](docs/IMAGES.md).
- Scene control: remove actors, show or hide actors, and set the position, size and text of the scalar bar.
- Release candidate verification: [validation](docs/VALIDATION.md).

## Library architecture

The Fortran application uses the compiler-specific `forvtk_fortran.lib` static library and `.mod` files. The C++ bridge uses `forvtk.dll` and its import library to access separately installed VTK libraries. Both CMake and native Visual Studio projects support Intel ifx, Release x64.

## Visual Studio 2022 – Intel oneAPI (without CMake)

`ide/visual_studio/ForVtk.sln` contains three libraries and six XML tutorials. Install Visual Studio C++ tools, Intel ifx with Visual Studio integration, and MSVC-built VTK 9.6. Only Release x64 has been validated. CMake is not required for this route.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\ide\visual_studio\open_visual_studio.ps1
```

Select Release | x64, build the solution, set a tutorial as startup project and press Ctrl+F5. The script generates local launch settings. See the [Visual Studio build guide](docs/BUILD_VISUAL_STUDIO_TR_EN.md).

## Code::Blocks 25.03 – GNU Fortran (without CMake)

The nine-project workspace uses GFortran for the Fortran libraries and six XML tutorials, and MSVC/MSBuild for the C++ bridge to MSVC-built VTK 9.6. Intel ifx is not required for this route. Its build scripts have been tested on Windows Release x64 with GFortran 16.2.0.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\ide\codeblocks\open_codeblocks.ps1
```

Build the three libraries in order, then the tutorials. See the [Code::Blocks build guide](docs/BUILD_CODEBLOCKS_TR_EN.md).

## Requirements and build (CMake)

Use Python 3 for the test suite. Keep GNU Fortran modules separate from ifx modules. Windows x64, Visual Studio 2022 with C++ tools, Intel ifx (2026.0.0 tested with the Ninja generator), CMake 3.24+, and compatible MSVC-built VTK 9.6 with the components requested in CMakeLists.txt. Use an initialized Intel/Visual Studio environment and adjust paths. Run from the source root. VTK and compiler runtime DLLs must be obtained separately.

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

### Separate Release SDKs

Use a fresh build directory and install prefix for each compiler. The [Ninja SDK guide](docs/SDK.md) covers ifx and GNU Fortran with an MSVC-built VTK. The Visual Studio example above uses ifx. Fortran consumers must use the compiler ID and version recorded in `lib/cmake/ForVtk/ForVtkSDK.txt`. When you change the SDK version, do a clean rebuild of your Fortran code. See the [ABI policy](docs/ABI_POLICY.md).

## Scope and limitations

Serial XML VTU, VTP, VTR, VTS, VTI and VTM read/write. Six tutorials extract selected arrays into Fortran, rebuild, write and reload; use `gui` for visualization. See [tutorials](examples/tutorials/README.md), [example guide](docs/EXAMPLES.md), [source inventory](docs/CLASS_METHOD_MATRIX_TR_EN.md), [validation](docs/VALIDATION.md) and [VTK constants](docs/VTK_CONSTANTS.md). The installed SDK targets Windows x64 Release. Linux and other configurations are not certified. Legacy and parallel formats are outside the validated release scope. VTK indices are zero-based. MIT license applies to original ForVtk contributions; see third-party notices.

## Fortran Binding Standard (FBS-1.0)

ForVtk has been developed with the aim of adhering, as closely as practicable, to the **Fortran Binding Standard (FBS-1.0)**, a proposed specification for consistent and semantically faithful Fortran bindings for C and C++ libraries. It emphasizes native API naming, object-oriented design, interoperability, ownership and lifetime semantics.

Both ForVtk and FBS-1.0 are evolving; full compliance with all provisions of the draft is not claimed.

## Acknowledgments and AI-assisted development

ForVtk was developed with the assistance of ChatGPT (OpenAI), including contributions to architecture, Fortran bindings, C++ interoperability, code generation, debugging, testing and documentation. Claude Code (Anthropic) assisted with Fortran bindings, C++ interoperability, regression tests, debugging, release verification and documentation. The project maintainer directs the objectives, design decisions, technical requirements, validation and release management.
