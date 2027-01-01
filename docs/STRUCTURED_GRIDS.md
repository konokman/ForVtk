# Structured grids and cell centers / Yapısal ağlar ve hücre merkezleri

`vtkGradientFilter`, `vtkThreshold`, `vtkStreamTracer` and `vtkStreamSurface` accept `vtkImageData`, `vtkRectilinearGrid`, `vtkStructuredGrid` and `vtkUnstructuredGrid`. A conversion is not necessary. Example: [example_cell_vectors.f90](../examples/example_cell_vectors.f90).

`vtkGradientFilter`, `vtkThreshold`, `vtkStreamTracer` ve `vtkStreamSurface`; `vtkImageData`, `vtkRectilinearGrid`, `vtkStructuredGrid` ve `vtkUnstructuredGrid` kabul eder. Dönüştürme gerekmez. Örnek: [example_cell_vectors.f90](../examples/example_cell_vectors.f90).

| Filter / Filtre | Arrays / Diziler | Output / Çıktı |
|---|---|---|
| `vtkGradientFilter` | point or cell / nokta veya hücre | same type as the input / girdiyle aynı tür |
| `vtkThreshold` | point or cell / nokta veya hücre | `vtkUnstructuredGrid` |
| `vtkStreamTracer` | point or cell vectors / nokta veya hücre vektörleri | `vtkPolyData` |
| `vtkStreamSurface` | point vectors, for the simple method also cell vectors / nokta vektörleri, yalın yöntemde hücre vektörleri de | `vtkPolyData` |
| `vtkCellCenters` | cell / hücre | `vtkPolyData` |

```fortran
type(vtkStructuredGrid) :: grid, result
logical :: ok

call gradient%New()
call gradient%SetInputData(grid)
call gradient%SetInputScalars(FIELD_ASSOCIATION_POINTS,'Temperature')
call gradient%Update(ok)
call gradient%GetOutput(result)      ! an object of another type stays empty
```

`Update(ok)` gives false, a VTK message and an empty output if the array does not exist, an array is too short, or the number of points or coordinates does not fit the dimensions. VTK does not check the lengths and reads outside the memory. The checks also apply to `vtkUnstructuredGrid`.

Dizi yoksa, bir dizi kısaysa ya da nokta veya koordinat sayısı boyutlara uymuyorsa `Update(ok)` yanlış döndürür, VTK iletisi yazılır ve çıktı boş kalır. VTK uzunlukları denetlemez ve belleğin dışını okur. Denetimler `vtkUnstructuredGrid` için de geçerlidir.

## Accuracy of the gradient / Gradyanın doğruluğu

- On the three structured types VTK uses differences between neighbours. A linear field gives the exact gradient at all points and cells. For a curved field the error is larger on the outer sides: for x² with the step h it is 0 inside and h on the sides.
- The error of VTK for [small cells](FINITE_ELEMENTS.md#strain-from-the-displacement--yer-değiştirmeden-şekil-değiştirme) in a `vtkUnstructuredGrid` does not occur here. Tested with steps down to about 0.00000003.
- **One layer.** For dimensions (n,m,1) VTK assumes that nothing changes along z, for (n,1,m) along y. If a `vtkStructuredGrid` of dimensions (n,m,1) lies in a plane that contains z, the gradient is 0 without a message. Order the points so that the layer is in the matching index, for example (n,1,m) for a plane at constant y.
- Where cells collapse to zero size, the gradient is 0.

- Üç yapısal türde VTK komşular arasındaki farkları kullanır. Doğrusal alanda gradyan bütün nokta ve hücrelerde tamdır. Eğri alanda dış kenarlardaki hata daha büyüktür: h adımlı x² için içeride 0, kenarlarda h.
- VTK'nın `vtkUnstructuredGrid` içindeki [küçük hücre](FINITE_ELEMENTS.md#strain-from-the-displacement--yer-değiştirmeden-şekil-değiştirme) hatası burada oluşmaz. Yaklaşık 0,00000003'e kadar adımla sınandı.
- **Tek katman.** VTK, (n,m,1) boyutlarında z yönünde, (n,1,m) boyutlarında y yönünde değişim olmadığını varsayar. (n,m,1) boyutlu bir `vtkStructuredGrid`, z yönünü içeren bir düzlemdeyse gradyan ileti verilmeden 0 çıkar. Noktaları, katman uygun indekste olacak biçimde sıralayın; örneğin sabit y düzlemi için (n,1,m).
- Hücrelerin sıfır boyuta indiği yerde gradyan 0'dır.

## Vectors at cell centers / Hücre merkezlerinde vektörler

`vtkCellCenters` puts one point in each cell and passes the cell values to it without averaging. `vtkGlyph3D` then draws an arrow for each cell:

`vtkCellCenters` her hücreye bir nokta koyar ve hücre değerini ortalama almadan bu noktaya aktarır. `vtkGlyph3D` ardından her hücre için bir ok çizer:

```fortran
call middle%New()
call middle%SetInputData(grid)
call middle%Update(ok)
call middle%GetOutput(centers)
call glyph%SetInputData(centers)
call glyph%SetInputArrayToProcess(1_ip,0_ip,0_ip,FIELD_ASSOCIATION_POINTS,'Velocity')
```

- The cell array has become a point array, so use `FIELD_ASSOCIATION_POINTS`.
- The center is the middle of the cell parameters. In a distorted cell this is not the center of mass.
- The point arrays of the input are not in the output. The output has no cells unless `VertexCellsOn` is called.
- An empty cell gives no point. The input can also be a `vtkPolyData` or a `vtkDataSet`.

- Hücre dizisi artık nokta dizisidir; bu nedenle `FIELD_ASSOCIATION_POINTS` kullanın.
- Merkez, hücre parametrelerinin ortasıdır. Çarpık hücrede kütle merkezi değildir.
- Girdinin nokta dizileri çıktıda bulunmaz. `VertexCellsOn` çağrılmadıkça çıktıda hücre yoktur.
- Boş hücre nokta vermez. Girdi `vtkPolyData` veya `vtkDataSet` de olabilir.

[API](CLASS_METHOD_MATRIX_TR_EN.md)
