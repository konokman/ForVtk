# Pictures of a window / Pencere görüntüsü

`vtkWindowToImageFilter` copies the picture of a render window into a `vtkImageData`. `vtkPNGWriter` writes an image as a PNG file. The names are those of VTK.

`vtkWindowToImageFilter`, çizim penceresinin görüntüsünü bir `vtkImageData` nesnesine kopyalar. `vtkPNGWriter`, görüntüyü PNG dosyasına yazar. Adlar VTK'dakilerle aynıdır.

```fortran
use vtk_precision_m, only: ip
use vtkImageData_m, only: vtkImageData
use vtkPNGWriter_m, only: vtkPNGWriter
use vtkWindowToImageFilter_m, only: vtkWindowToImageFilter
type(vtkWindowToImageFilter) :: picture
type(vtkImageData) :: image
type(vtkPNGWriter) :: writer
logical :: ok

call picture%New()
call picture%SetInput(window)
call picture%Update(ok)                      ! renders the window
if (.not. ok) error stop 'no picture'
call picture%GetOutput(image)
call writer%New()
call writer%SetFileName('scene.png')
call writer%SetInputData(image)
if (writer%Write() /= 1_ip) print *, 'error', writer%GetErrorCode()
```

[example_save_png.f90](../examples/example_save_png.f90) is a complete program. / Tam bir programdır.

## The picture / Görüntü

- **Call `Modified` before `Update` after a change of the scene.** The filter sees only its own settings; without `Modified` the old picture stays. / **Sahne değiştikten sonra `Update` öncesinde `Modified` çağırın.** Filtre yalnız kendi ayarlarını izler; `Modified` olmadan eski görüntü kalır.
- No window on the screen: `call window%SetOffScreenRendering(.true.)` before the first `Render`. OpenGL is still needed. / Ekranda pencere açmamak için ilk `Render` öncesinde `call window%SetOffScreenRendering(.true.)` çağırın. OpenGL yine gereklidir.
- `SetInputBufferTypeToRGB` is the default. With `SetInputBufferTypeToRGBA` the background is transparent; `call renderer%SetBackgroundAlpha(1._rp)` makes it opaque. / Varsayılan `SetInputBufferTypeToRGB`'dir. `SetInputBufferTypeToRGBA` ile arka plan saydamdır; `call renderer%SetBackgroundAlpha(1._rp)` onu opak yapar.
- The image has the size of the window times `SetScale(n)` or `SetScale(nx, ny)`. For a scale above 1 the scene is rendered in parts: text, scalar bars and lines keep their size in pixels and look smaller, and an open window needs a `Render` afterwards. Different scales in x and y do not stretch the scene: a larger nx shows more at the sides, a larger ny enlarges the scene and cuts its sides. / Görüntü boyutu, pencere boyutu ile `SetScale(n)` veya `SetScale(nx, ny)` çarpımıdır. 1'den büyük ölçekte sahne parça parça çizilir: yazılar, renk çubukları ve çizgiler piksel boyutunu korur ve küçük görünür; açık pencereye sonra `Render` gerekir. x ve y için farklı ölçekler sahneyi esnetmez: büyük nx yanlarda daha fazlasını gösterir, büyük ny sahneyi büyütür ve yanlarını keser.
- `FixBoundaryOn` overlaps the parts, against visible seams. / `FixBoundaryOn`, görünür ek yerlerine karşı parçaları örtüştürür.
- `ShouldRerenderOff` copies the present picture without a new render. It has no effect for a scale above 1. / `ShouldRerenderOff`, yeniden çizmeden var olan görüntüyü kopyalar. 1'den büyük ölçekte etkisizdir.
- `ok` is false if there is no picture: no window, a minimized window, or an image that is too large for the memory. The output is then empty, and the filter can be used again. / Görüntü yoksa `ok` yanlıştır: pencere yok, pencere simge durumunda veya görüntü belleğe sığmıyor. Çıktı o zaman boştur ve filtre yeniden kullanılabilir.
- The filter keeps the window, and the writer keeps the image: both can be deleted earlier. The next `Update` changes the same image. / Filtre pencereyi, yazıcı görüntüyü tutar: ikisi de daha önce silinebilir. Sonraki `Update` aynı görüntüyü değiştirir.

**Two differences from VTK**, both only for the first picture: / **VTK'dan iki fark**, ikisi de yalnız ilk görüntü için:

- Without a camera, VTK uses one that does not look at the actors if no `Render` came before. Here the camera sees all actors, as after a `Render`. / Önce `Render` çağrılmadıysa ve kamera yoksa VTK, aktörlere yönelmemiş bir kamera kullanır. Burada kamera, `Render` sonrasındaki gibi bütün aktörleri görür.
- With an interactor, VTK gives a black or old picture before `Initialize`. Here the window is rendered. / Interactor varsa VTK, `Initialize` öncesinde siyah veya eski görüntü verir. Burada pencere çizilir.

## The file / Dosya

- `Write` returns 1 if the file is complete, else 0. It replaces an old file and does not make directories. / `Write`, dosya tamamsa 1, değilse 0 döndürür. Eski dosyanın üzerine yazar, dizin oluşturmaz.
- The image needs one layer and active scalars of 8 or 16 bits without sign, with 1 to 4 components. Other images are refused with an error code; VTK itself writes no file and reports no error. / Görüntü tek katmanlı olmalı, etkin skalerleri işaretsiz 8 veya 16 bit ve 1–4 bileşenli olmalıdır. Diğerleri hata koduyla reddedilir; VTK ise dosya yazmaz ve hata bildirmez.
- The file name is UTF-8. Spaces at its end are removed. / Dosya adı UTF-8'dir. Sonundaki boşluklar atılır.
- `SetCompressionLevel`: 0 to 9, the default is 5. The pixels are the same. / 0–9, varsayılan 5. Pikseller değişmez.

| `GetErrorCode` | Meaning / Anlamı |
| --- | --- |
| 0 | No error / Hata yok |
| 20002 | The file cannot be opened: directory, name or access / Dosya açılamıyor: dizin, ad veya erişim |
| 20005 | No image, or a kind that PNG does not have / Görüntü yok veya PNG'de olmayan bir tür |
| 20006 | No file name / Dosya adı yok |
| 20007 | No space on the disk / Diskte yer yok |
| 20008 | Another error in writing / Yazmada başka bir hata |

For 20002 VTK also writes a message, on Windows in a separate window. / 20002 için VTK ayrıca ileti yazar; Windows'ta ayrı bir pencerede.

## Tested / Sınanan

Windows, Intel ifx and GNU Fortran, software OpenGL, on the screen and off-screen. The tests compare all pixels, the size of the image and the bytes of the PNG files with VTK used directly, and read the files again. Not tested: a full disk, hardware OpenGL, a window on two monitors, Linux, macOS.

Windows, Intel ifx ve GNU Fortran, yazılımsal OpenGL, ekranda ve ekran dışında. Testler bütün pikselleri, görüntü boyutunu ve PNG dosyalarının baytlarını doğrudan kullanılan VTK ile karşılaştırır ve dosyaları yeniden okur. Sınanmadı: dolu disk, donanımsal OpenGL, iki ekrana yayılan pencere, Linux, macOS.
