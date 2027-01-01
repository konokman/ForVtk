# Arrows and spheres at points / Noktalarda oklar ve küreler

`vtkGlyph3D` puts a copy of a small shape on each point of a data set. It can turn, scale and color the copies with the data. `vtkArrowSource` and `vtkSphereSource` make the shapes. The names are those of VTK.

`vtkGlyph3D`, veri kümesinin her noktasına küçük bir şeklin kopyasını koyar. Kopyaları verilere göre döndürebilir, ölçekleyebilir ve renklendirebilir. Şekilleri `vtkArrowSource` ve `vtkSphereSource` üretir. Adlar VTK'dakilerle aynıdır.

```fortran
use vtk_precision_m, only: ip, rp
use vtkArrowSource_m, only: vtkArrowSource
use vtkDataObject_m, only: FIELD_ASSOCIATION_POINTS
use vtkGlyph3D_m, only: vtkGlyph3D
use vtkPolyData_m, only: vtkPolyData
type(vtkArrowSource) :: arrow
type(vtkGlyph3D) :: glyph
type(vtkPolyData) :: shape, arrows
logical :: ok

call arrow%New()
call arrow%Update()
call arrow%GetOutput(shape)
call glyph%New()
call glyph%SetInputData(grid)
call glyph%SetSourceData(shape)
call glyph%SetInputArrayToProcess(1_ip,0_ip,0_ip,FIELD_ASSOCIATION_POINTS,'Velocity')
call glyph%SetScaleModeToScaleByVector()     ! length
call glyph%SetColorModeToColorByVector()     ! color
call glyph%SetScaleFactor(0.1_rp)
call glyph%Update(ok)
if (.not. ok) error stop 'no arrows'
call glyph%GetOutput(arrows)                 ! for vtkPolyDataMapper
```

Complete programs / Tam programlar: [example_vector_arrows.f90](../examples/example_vector_arrows.f90), [example_sphere_glyphs.f90](../examples/example_sphere_glyphs.f90).

## Input and arrays / Girdi ve diziler

The input can be `vtkPolyData`, `vtkUnstructuredGrid`, `vtkImageData`, `vtkRectilinearGrid`, `vtkStructuredGrid` or `vtkDataSet`. The first argument of `SetInputArrayToProcess` selects the purpose of the array:

Girdi `vtkPolyData`, `vtkUnstructuredGrid`, `vtkImageData`, `vtkRectilinearGrid`, `vtkStructuredGrid` veya `vtkDataSet` olabilir. `SetInputArrayToProcess` çağrısının ilk argümanı dizinin amacını seçer:

| Index / Sıra | Array / Dizi |
|---|---|
| 0 | scalars for the size / boyut için skaler |
| 1 | vectors for the direction and the size / yön ve boyut için vektör |
| 2 | normals, with `SetVectorModeToUseNormal` / normaller, `SetVectorModeToUseNormal` ile |
| 3 | scalars for the color, with `SetColorModeToColorByScalar` / renk için skaler, `SetColorModeToColorByScalar` ile |

Without this call VTK uses the active arrays of the point data. / Bu çağrı yapılmazsa VTK, nokta verisinin etkin dizilerini kullanır.

## Size, color and direction / Boyut, renk ve yön

| Method / Metot | Size of a copy / Kopyanın boyutu |
|---|---|
| `SetScaleModeToScaleByScalar` (default / varsayılan) | scalar × `ScaleFactor` |
| `SetScaleModeToScaleByVector` | length of the vector / vektörün uzunluğu × `ScaleFactor` |
| `SetScaleModeToScaleByVectorComponents` | each component for its own axis / her bileşen kendi ekseninde |
| `SetScaleModeToDataScalingOff` | `ScaleFactor` for all / hepsi için `ScaleFactor` |

- `ClampingOn` maps the values from `SetRange` to 0…1 before they are multiplied with `ScaleFactor`. `ScalingOff` keeps the shape as it is.
- The output has the color values as active scalars: `SetColorModeToColorByVector` gives the array `VectorMagnitude`, `SetColorModeToColorByScalar` the array of index 3. The default, `SetColorModeToColorByScale`, uses the size, but writes no colors for a vector size if there are no scalars. For arrows use `SetColorModeToColorByVector`.
- A negative scalar mirrors the shape.
- `GeneratePointIdsOn` adds the array `InputPointIds` with the number of the input point.
- With `SetSourceData(id,shape)` for several shapes, `SetIndexModeToScalar` or `SetIndexModeToVector` selects the shape by the value in `SetRange`. Set the numbers in order, from 0.

- `ClampingOn`, değerleri `ScaleFactor` ile çarpılmadan önce `SetRange` aralığından 0…1 aralığına taşır. `ScalingOff` şekli olduğu gibi bırakır.
- Çıktının etkin skalerleri renk değerleridir: `SetColorModeToColorByVector` `VectorMagnitude` dizisini, `SetColorModeToColorByScalar` 3 sıralı diziyi verir. Varsayılan `SetColorModeToColorByScale` boyutu kullanır; ancak boyut vektörden geliyorsa ve skaler yoksa renk yazmaz. Oklar için `SetColorModeToColorByVector` kullanın.
- Negatif skaler şekli aynalar.
- `GeneratePointIdsOn`, girdi noktasının numarasını `InputPointIds` dizisiyle ekler.
- Birden çok şekil `SetSourceData(id,shape)` ile verildiğinde `SetIndexModeToScalar` veya `SetIndexModeToVector`, şekli değerin `SetRange` içindeki yerine göre seçer. Numaraları 0'dan başlayarak sırayla verin.

## Zero vectors and values that are not finite / Sıfır vektörler ve sonlu olmayan değerler

- A zero vector has no direction. With `SetScaleModeToScaleByVector` the copy shrinks to a point, so nothing is visible. In the other scale modes it keeps its full size and points along +x. This is how VTK works.
- ForVtk leaves out the points whose position, vector or size is NaN or infinite. VTK would write points that are not finite and spoil the bounds of the scene.

- Sıfır vektörün yönü yoktur. `SetScaleModeToScaleByVector` ile kopya bir noktaya küçülür, bu nedenle görünmez. Öteki ölçek kiplerinde tam boyda kalır ve +x yönünü gösterir. VTK böyle çalışır.
- ForVtk, konumu, vektörü veya boyutu NaN ya da sonsuz olan noktalara kopya koymaz. VTK sonlu olmayan noktalar yazar ve sahnenin sınırlarını bozardı.

## Vectors of cells / Hücre vektörleri

`vtkGlyph3D` works with point arrays. For a cell array `Update` returns false; VTK would read it with point numbers. For one arrow at the center of each cell, with the exact value of the cell, use [vtkCellCenters](STRUCTURED_GRIDS.md#vectors-at-cell-centers--hücre-merkezlerinde-vektörler). For arrows at the points convert the array. The conversion averages the cells around each point:

`vtkGlyph3D` nokta dizileriyle çalışır. Hücre dizisi verilirse `Update` yanlış döndürür; VTK bu diziyi nokta numaralarıyla okurdu. Her hücrenin merkezinde, hücrenin kendi değeriyle bir ok için [vtkCellCenters](STRUCTURED_GRIDS.md#vectors-at-cell-centers--hücre-merkezlerinde-vektörler) kullanın. Oklar noktalarda olacaksa diziyi dönüştürün. Dönüşüm, her noktanın çevresindeki hücrelerin ortalamasını alır:

```fortran
use vtkCellDataToPointData_m, only: vtkCellDataToPointData
type(vtkCellDataToPointData) :: convert
type(vtkUnstructuredGrid) :: at_points

call convert%New()
call convert%SetInputData(grid)
call convert%Update()
call convert%GetOutput(at_points)
call glyph%SetInputData(at_points)
```

The arrows are then at the points, not at the centers of the cells. / Oklar bu durumda hücre merkezlerinde değil, noktalardadır.

## Errors / Hatalar

`Update(ok)` gives false and an empty output, with a VTK message, in these cases. VTK itself ignores a wrong name without a message, and reads outside the array in some of the others.

Aşağıdaki durumlarda `Update(ok)` yanlış döndürür, çıktı boş kalır ve VTK iletisi yazılır. VTK yanlış adı ileti vermeden yok sayar; ötekilerin bir bölümünde dizinin dışını okur.

- a named array that does not exist or is not numeric / adı verilen dizinin bulunmaması veya sayısal olmaması
- a cell array / hücre dizisi
- a vector or normal with more than 3 components / 3'ten çok bileşenli vektör veya normal
- a point array with fewer values than points / nokta sayısından az değeri olan nokta dizisi
- a shape without points, for example a source before its `Update` / noktası olmayan şekil, örneğin `Update` çağrılmamış kaynak
- `ScaleFactor` or `Range` that is not finite / sonlu olmayan `ScaleFactor` veya `Range`
- an output that does not fit in memory. The estimate is on the safe side, so an output close to the limit can also be refused / belleğe sığmayan çıktı. Tahmin güvenli yandadır; bu nedenle sınıra yakın bir çıktı da reddedilebilir

An input without points gives an empty output and true. / Noktası olmayan girdi boş çıktı ve doğru verir.

## The shapes / Şekiller

- The arrow has length 1 along +x and starts at the origin. `SetArrowOriginToCenter` puts its middle there. VTK limits the values: `TipLength` 0–1, `TipRadius` 0–10, `ShaftRadius` 0–5, `TipResolution` 1–128, `ShaftResolution` 3–128.
- The sphere has diameter 1, so the size in `vtkGlyph3D` is its diameter. More `ThetaResolution` and `PhiResolution` make it smoother. The number of output points is the number of input points times the points of the shape.
- Both `Update` methods give false for a size that is not finite.
- `GetOutput` keeps the data alive after `Delete` of the filter or the source.

- Ok +x yönünde 1 uzunluğundadır ve başlangıç noktasından başlar. `SetArrowOriginToCenter` ortasını oraya getirir. VTK değerleri sınırlar: `TipLength` 0–1, `TipRadius` 0–10, `ShaftRadius` 0–5, `TipResolution` 1–128, `ShaftResolution` 3–128.
- Kürenin çapı 1'dir; bu nedenle `vtkGlyph3D` içindeki boyut çaptır. `ThetaResolution` ve `PhiResolution` arttıkça yüzey pürüzsüzleşir. Çıktı noktası sayısı, girdi noktası sayısı ile şeklin nokta sayısının çarpımıdır.
- Boyut sonlu değilse iki `Update` metodu da yanlış döndürür.
- `GetOutput` ile alınan veri, filtre veya kaynak için `Delete` çağrıldıktan sonra da geçerlidir.

[API](CLASS_METHOD_MATRIX_TR_EN.md)
