# Finite element results / Sonlu eleman sonuçları

Stress, strain and deformed shapes with VTK classes: `vtkGradientFilter`, `vtkArrayCalculator`, `vtkWarpVector` and `vtkDataSetSurfaceFilter`. The complete program is [example_beam_bending.f90](../examples/example_beam_bending.f90).

VTK sınıflarıyla gerilme, şekil değiştirme ve deforme olmuş şekil: `vtkGradientFilter`, `vtkArrayCalculator`, `vtkWarpVector` ve `vtkDataSetSurfaceFilter`. Tam program: [example_beam_bending.f90](../examples/example_beam_bending.f90).

## Von Mises stress / Von Mises gerilmesi

For a tensor with the components xx, yy, zz, xy, yz, xz in one array. `AddScalarVariable` gives a component a name; the first component is 0. The input is a `vtkUnstructuredGrid` or a `vtkPolyData`.

Bileşenleri xx, yy, zz, xy, yz, xz sırasıyla tek dizide duran tensör için. `AddScalarVariable` bileşene ad verir; ilk bileşen 0'dır. Girdi `vtkUnstructuredGrid` veya `vtkPolyData` olabilir.

```fortran
type(vtkArrayCalculator) :: calculator
character(2), parameter :: names(0:5) = ['xx','yy','zz','xy','yz','xz']

call calculator%New()
call calculator%SetInputData(grid)
call calculator%SetAttributeTypeToCellData()        ! or SetAttributeTypeToPointData
do k = 0, 5
    call calculator%AddScalarVariable(names(k),'Stress',int(k,ip))
end do
call calculator%SetFunction('sqrt(0.5*((xx-yy)^2+(yy-zz)^2+(zz-xx)^2)+3*(xy^2+yz^2+xz^2))')
call calculator%SetResultArrayName('Mises')
call calculator%Update(ok)                          ! false: no result
call calculator%GetOutput(result)                   ! same type as the input
```

- `Update(ok)` is false if an array or a component does not exist, if the array belongs to the other kind of data (points or cells), and if the formula is wrong. VTK itself reports success then.
- Solvers use different orders of the components. Check yours.
- `vtkCellDataToPointData` gives the mean value of the cells around each point. The von Mises value of a mean tensor is not the mean of the von Mises values: decide which one you need.

- Dizi veya bileşen yoksa, dizi öteki veri türündeyse (nokta veya hücre) ya da formül hatalıysa `Update(ok)` yanlış döndürür. VTK bu durumda başarı bildirir.
- Çözücüler bileşenleri farklı sıralarda yazar. Kendi sıranızı denetleyin.
- `vtkCellDataToPointData` her noktada çevredeki hücrelerin ortalamasını verir. Ortalama tensörün von Mises değeri, von Mises değerlerinin ortalaması değildir; hangisinin gerektiğine karar verin.

## Strain from the displacement / Yer değiştirmeden şekil değiştirme

`vtkGradientFilter` writes the nine derivatives of a point vector to the array `Gradients`: ux,x ux,y ux,z uy,x uy,y uy,z uz,x uz,y uz,z. The strain tensor for small deformation is the symmetric part.

`vtkGradientFilter`, bir nokta vektörünün dokuz türevini `Gradients` dizisine yazar: ux,x ux,y ux,z uy,x uy,y uy,z uz,x uz,y uz,z. Küçük deformasyonda şekil değiştirme tensörü bunun simetrik bölümüdür.

```fortran
character(2), parameter :: names(0:8) = ['xx','xy','xz','yx','yy','yz','zx','zy','zz']

call gradient%New()
call gradient%SetInputData(grid)
call gradient%SetInputScalars(FIELD_ASSOCIATION_POINTS,'Displacement')
call gradient%Update()
call gradient%GetOutput(strained)
! AddScalarVariable(names(k),'Gradients',k) for k = 0...8, then for example
!   strain   xx                    0.5*(xy+yx)
!   stress   E/(1+nu)*(xx+nu/(1-2*nu)*(xx+yy+zz))       isotropic, linear elastic
!   Mises    E/(1+nu)*sqrt(0.5*((xx-yy)^2+(yy-zz)^2+(zz-xx)^2)
!                          +0.75*((xy+yx)^2+(yz+zy)^2+(zx+xz)^2))
```

Write the numbers of E and nu into the formula. / E ve nu değerlerini formüle sayı olarak yazın.

- **Small cells.** VTK 9.6 takes two points of a cell for the same one if they are closer than about 0.00035, in the unit of the coordinates. The strain is then wrong, without a message. As a temporary workaround use a unit in which the distances are larger, for example mm in place of m. This does not solve the problem in VTK. [Structured grids](STRUCTURED_GRIDS.md) do not have it.
- At a point VTK uses the mean of the cells around it. At the border of two materials the strain is therefore smoothed.
- The strain is as exact as the element: a quadratic element gives the exact result for pure bending, a linear one does not.

- **Küçük hücreler.** VTK 9.6, bir hücrenin iki noktası koordinat biriminde yaklaşık 0,00035'ten yakınsa onları aynı nokta sayar. Şekil değiştirme bu durumda ileti verilmeden yanlış çıkar. Geçici çözüm olarak uzaklıkların daha büyük olduğu bir birim kullanın; örneğin m yerine mm. Bu, VTK'daki sorunu gidermez. [Yapısal ağlarda](STRUCTURED_GRIDS.md) bu sorun yoktur.
- VTK bir noktada çevredeki hücrelerin ortalamasını kullanır. Bu nedenle iki malzemenin sınırında şekil değiştirme yumuşatılır.
- Sonuç eleman kadar doğrudur: ikinci derece eleman saf eğilmede tam sonucu verir, doğrusal eleman vermez.

## Deformed shape / Deforme olmuş şekil

```fortran
call warp%New()
call warp%SetInputData(grid)                        ! or a vtkPolyData
call warp%SetInputArrayToProcess(0_ip,0_ip,0_ip,FIELD_ASSOCIATION_POINTS,'Displacement')
call warp%SetScaleFactor(15._rp)                    ! 1 is the true shape
call warp%Update(ok)
call warp%GetOutput(bent)
```

- A useful factor is about 0.1 × size of the model / largest displacement. Tell the reader the factor.
- The arrays do not change. Compute strain and stress before the warp: a gradient on the scaled shape is wrong.
- `Update(ok)` is false for a cell array, vectors that do not have 3 components, too few vectors, and a factor that is not finite. For an unknown name it is also false, and the output has the original shape.
- Displacements that are NaN or infinite go to the output, as in VTK. The scene can then be empty.

- Yararlı bir katsayı yaklaşık 0,1 × model boyutu / en büyük yer değiştirmedir. Katsayıyı okuyucuya bildirin.
- Diziler değişmez. Gerilme ve şekil değiştirmeyi deformasyondan önce hesaplayın; ölçeklenmiş şekil üzerindeki gradyan yanlıştır.
- Hücre dizisi, 3 bileşenli olmayan vektör, eksik vektör ve sonlu olmayan katsayı için `Update(ok)` yanlış döndürür. Bilinmeyen adda da yanlış döndürür ve çıktı ilk şekli taşır.
- NaN veya sonsuz yer değiştirme VTK'daki gibi çıktıya geçer. Sahne bu durumda boş görünebilir.

## Quadratic and higher order cells / İkinci ve daha yüksek dereceli hücreler

A mapper draws straight pieces between the points of a cell. For smooth sides divide them first:

Mapper, hücrenin noktaları arasını düz parçalarla çizer. Düzgün kenarlar için önce parçalara ayırın:

```fortran
call surface%New()
call surface%SetInputData(grid)
call surface%SetNonlinearSubdivisionLevel(3_ip)     ! 0 corners, 1 all points, then 4 times more
call surface%Update(ok)
call surface%GetOutput(skin)                        ! for vtkPolyDataMapper
```

The best order is gradient, surface, calculator, warp. The von Mises stress is then computed at the new points. If it is computed first, VTK interpolates it between the points of the cell, which gives false spots.

En iyi sıra gradyan, yüzey, hesaplayıcı, deformasyondur. Von Mises gerilmesi böylece yeni noktalarda hesaplanır. Önce hesaplanırsa VTK onu hücre noktaları arasında ara değerler ve gerçek olmayan lekeler oluşur.

| Cells / Hücreler | Surface / Yüzey | Strain, compared with the exact solution / Tam çözümle karşılaştırılan şekil değiştirme |
|---|---|---|
| `VTK_QUADRATIC_TETRA`, `_HEXAHEDRON`, `_WEDGE` | yes / var | exact / tam |
| `VTK_TRIQUADRATIC_HEXAHEDRON`, `VTK_BIQUADRATIC_QUADRATIC_HEXAHEDRON`, `_WEDGE` | yes / var | exact / tam |
| `VTK_LAGRANGE_TETRAHEDRON`, `_HEXAHEDRON` (degree / derece 2–4), `_WEDGE` (2–3) | yes / var | exact / tam |
| quadratic and Lagrange triangles and quadrilaterals / ikinci derece ve Lagrange üçgen ve dörtgenler | yes / var | not tested / sınanmadı |
| `VTK_QUADRATIC_PYRAMID`, `VTK_TRIQUADRATIC_PYRAMID`, `VTK_QUADRATIC_LINEAR_WEDGE`, `VTK_BEZIER_*` | yes / var | not tested / sınanmadı |
| `VTK_LAGRANGE_PYRAMID`, `VTK_BEZIER_PYRAMID`, `VTK_HIGHER_ORDER_*` | no: VTK 9.6 has no such cell / yok: VTK 9.6'da bu hücre yok | – |

- The order of a Lagrange cell comes from its number of points, for example 64 for a cubic hexahedron. Different degrees in the three directions need the attribute `HigherOrderDegrees`, which ForVtk reads from a file but cannot set.
- The point order must be that of VTK. ForVtk cannot find a wrong order.
- `Update(ok)` is false, and the output empty, if the number of points of a cell does not belong to its type. VTK would read outside the cell.
- With curved cells VTK writes the surface points in single precision.
- A level that is too large for the memory is refused. Each level needs about 4 times more memory and time; 3 or 4 is enough for most pictures.

- Lagrange hücresinin derecesi nokta sayısından bulunur; örneğin kübik altı yüzlü için 64. Üç yönde farklı derece `HigherOrderDegrees` özniteliğini gerektirir; ForVtk bunu dosyadan okur, kendisi ayarlayamaz.
- Nokta sırası VTK'nın sırası olmalıdır. ForVtk yanlış sırayı bulamaz.
- Bir hücrenin nokta sayısı türüne uymuyorsa `Update(ok)` yanlış döndürür ve çıktı boş kalır. VTK hücrenin dışını okurdu.
- Eğri hücrelerde VTK yüzey noktalarını tek duyarlıkla yazar.
- Belleğe sığmayacak düzey reddedilir. Her düzey yaklaşık 4 kat bellek ve süre ister; çoğu görüntü için 3 veya 4 yeterlidir.

[API](CLASS_METHOD_MATRIX_TR_EN.md)
