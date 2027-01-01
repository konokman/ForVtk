# Threshold / Eşik filtresi

EN: `vtkThreshold` selects whole cells according to a point or cell array. The input is a `vtkUnstructuredGrid`, `vtkImageData`, `vtkRectilinearGrid` or `vtkStructuredGrid`; the output is always a `vtkUnstructuredGrid`. It does not cut cells at interpolated scalar boundaries.

TR: `vtkThreshold` nokta veya hücre dizisine göre bütün hücreleri seçer. Girdi `vtkUnstructuredGrid`, `vtkImageData`, `vtkRectilinearGrid` veya `vtkStructuredGrid`, çıktı her zaman `vtkUnstructuredGrid` türündedir. Hücreleri enterpolasyonlu skaler sınırlarda kesmez.

```fortran
call filter%New()
call filter%SetInputData(input_grid)
call filter%SetInputArrayToProcess(0, 0, 0, FIELD_ASSOCIATION_CELLS, 'Temperature')
call filter%SetLowerThreshold(20._rp)
call filter%SetUpperThreshold(40._rp)
call filter%SetThresholdFunction(THRESHOLD_BETWEEN)
call filter%Update(ok)      ! false: no such array, or an array does not fit the grid
call filter%GetOutput(output_grid)
```

EN: Select lower, upper or between threshold modes. Component mode controls multicomponent selection; AllScalars and UseContinuousCellRange affect point-data selection. Invert reverses the selection. Output precision is configurable. The returned output wrapper retains its own native reference.

TR: Alt, üst veya iki sınır arası eşik modu seçilebilir. Bileşen modu çok bileşenli dizi seçimini; AllScalars ve UseContinuousCellRange nokta verisi seçimini etkiler. Invert seçimi tersine çevirir. Çıktı hassasiyeti ayarlanabilir. Çıktı nesnesi kendi native referansını korur.

[Example / Örnek](../examples/example_threshold.f90) · [API](CLASS_METHOD_MATRIX_TR_EN.md)
