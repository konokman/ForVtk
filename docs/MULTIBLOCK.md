# Multi-block data / Çok bloklu veri

Many solvers write one part of the model in each block. `vtkCompositePolyDataMapper` draws all blocks with one actor; each block can have its own color, opacity and visibility. `vtkCompositeDataGeometryFilter` joins the outer surfaces of all blocks. Example: [example_blocks.f90](../examples/example_blocks.f90).

Birçok çözücü modelin her parçasını ayrı bloğa yazar. `vtkCompositePolyDataMapper` bütün blokları tek aktörle çizer; her bloğun kendi rengi, saydamlığı ve görünürlüğü olabilir. `vtkCompositeDataGeometryFilter` bütün blokların dış yüzeylerini birleştirir. Örnek: [example_blocks.f90](../examples/example_blocks.f90).

```fortran
call mapper%New()
call mapper%SetInputDataObject(blocks, ok)      ! a vtkMultiBlockDataSet of surfaces
call mapper%SetBlockColor(1_ip, 0.85_rp, 0.25_rp, 0.20_rp)
call mapper%SetBlockOpacity(2_ip, 0.35_rp)
call mapper%SetBlockVisibility(4_ip, .false., ok)
call actor%SetMapper(mapper)
```

## Block numbers / Blok numaraları

Number 0 is the whole data set. The blocks follow from 1, also the empty ones; a nested block comes before its own blocks. Without nested blocks, block `i` of `SetBlock` has the number `i+1`. A setting of number 0 or of a nested block also holds for the blocks inside it.

0 numarası bütün veridir. Bloklar, boş olanlar da sayılarak, 1'den başlar; iç içe blokta önce dış blok, sonra içindekiler gelir. İç içe blok yoksa `SetBlock` içindeki `i` numaralı blok burada `i+1` olur. 0 numarasına veya dış bloğa verilen ayar içindeki bloklar için de geçerlidir.

## Rules / Kurallar

- **Input first.** A block setting needs the input. Before `SetInputDataObject`, or for a number without a block, `ok` is false and nothing changes.
- **Surfaces only.** The mapper draws `vtkPolyData`. For another type `SetInputDataObject` gives false and a message, and the earlier input stays. Put the output of `vtkDataSetSurfaceFilter` for each block into a new `vtkMultiBlockDataSet`, or use `vtkCompositeDataGeometryFilter` if single blocks are not needed. Do not change a block to another type after the call.
- **The settings belong to the block objects.** If you replace the blocks, call the `Remove...` methods before the change and set the values again after it. The same object in two places has the same settings.
- `GetBlockColor` gives white and `GetBlockOpacity` gives 0 for a block without its own value.
- `SetScalarRange`, `SetLookupTable` and `SelectColorArray` work as in `vtkPolyDataMapper` and hold for all blocks. Where a block has the chosen array, the array wins over the color of the block. Call `ScalarVisibilityOff` to see the block colors.
- `vtkCompositeDataGeometryFilter` keeps only the arrays that all blocks have. `Update(ok)` gives false and an empty output if a cell or an array of a block is not valid. The message has the number of the block.

- **Önce girdi.** Blok ayarı için girdi gerekir. `SetInputDataObject` çağrılmadan önce veya olmayan bir numara için `ok` yanlıştır ve hiçbir şey değişmez.
- **Yalnız yüzeyler.** Mapper `vtkPolyData` çizer. Başka türde `SetInputDataObject` yanlış döndürür, ileti yazar ve önceki girdi kalır. Her blok için `vtkDataSetSurfaceFilter` çıktısını yeni bir `vtkMultiBlockDataSet` içine koyun; blokları ayrı yönetmeniz gerekmiyorsa `vtkCompositeDataGeometryFilter` kullanın. Çağrıdan sonra bir bloğu başka türe çevirmeyin.
- **Ayarlar blok nesnesine aittir.** Blokları değiştirecekseniz önce `Remove...` metotlarını çağırın, sonra değerleri yeniden verin. Aynı nesne iki yerdeyse ikisinin ayarı da aynıdır.
- Kendi değeri olmayan blok için `GetBlockColor` beyaz, `GetBlockOpacity` 0 verir.
- `SetScalarRange`, `SetLookupTable` ve `SelectColorArray`, `vtkPolyDataMapper` ile aynı çalışır ve bütün bloklar için geçerlidir. Seçilen dizi blokta varsa blok rengi yerine dizi kullanılır. Blok renklerini görmek için `ScalarVisibilityOff` çağırın.
- `vtkCompositeDataGeometryFilter` yalnız bütün bloklarda bulunan dizileri korur. Bir bloğun hücresi veya dizisi geçersizse `Update(ok)` yanlış döndürür ve çıktı boş kalır. İletide bloğun numarası yazar.

[API](CLASS_METHOD_MATRIX_TR_EN.md)
