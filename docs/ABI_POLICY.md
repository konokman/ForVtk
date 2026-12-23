# ForVtk DLL ABI policy

## Export names

ForVtk DLL compatibility is based on exported symbol names and each symbol's
C ABI contract. Export ordinals are not guaranteed to remain stable between
releases. Consumers must link or resolve functions by name.

Compatibility review preserves exact symbol spelling, calling convention,
argument order and types, value versus reference passing, return behavior,
null handling, and documented ownership. Matching names alone do not prove
that complete contract. When ordinals change, record the change and identify
any known consumers that import by ordinal. Do not silently remove or rename
existing exports.

## Fortran modules

Fortran `.mod` files are compiler-specific build interfaces. DLL symbol-name
compatibility does not make module files portable between compiler families
or versions. Consumers must use the matching compiler-specific SDK modules
and libraries.

## Basis

FBS-1.0 draft.2, section 4, requires exact `bind(C, name=...)` correspondence
with the external symbol. This policy adds no promise of stable ordinals.
Visual Studio export verification compares names. Code::Blocks generates
its GNU import library from the exported names without an ordinal `NONAME`
directive.

During C1, B and C1 each retained 1,224 existing export names, and C1 added
`vtkStreamTracer_SetIntegrationDirectionToBoth` as the 1,225th name. Adding
it shifted 119 ordinal values. The reviewed B and C1 SDK import libraries
contain name imports. The policy therefore keeps symbol-name and C ABI
compatibility as the public contract and does not guarantee ordinal stability.
