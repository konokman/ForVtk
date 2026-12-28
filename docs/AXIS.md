# Axis / Eksenler

## vtkCubeAxesActor

EN: Use `SetCamera`, `SetBounds` (xmin, xmax, ymin, ymax, zmin, zmax), and independent X/Y/Z axis ranges, titles, units and label formats. Bounds and ranges are independent. Real arrays use `real(rp)`; string getters return allocatable copies. Axis, label, tick, minor tick, gridline, inner gridline and grid polygon visibility are independently configurable. FlyMode, TickLocation and GridLineLocation control placement.

TR: Kamera, altı elemanlı geometrik sınırlar ve bağımsız X/Y/Z değer aralıkları, başlıklar, birimler ve etiket biçimleri ayarlanabilir. Geometrik sınırlar değer aralıklarından bağımsızdır. Reel diziler `real(rp)` türündedir; string getter metotları allocatable kopya döndürür. Eksen, etiket, ana/ara bölüntü, grid, iç grid ve grid yüzeyi görünürlüğü ayrı ayarlanabilir. FlyMode, TickLocation ve GridLineLocation yerleşimi belirler.

## Styling / Biçimlendirme

EN: `GetTitleTextProperty(axis, property)` and `GetLabelTextProperty(axis, property)` use indices 0–2. `vtkTextProperty` controls text and background color, opacity, font size/family, bold, italic, shadow, orientation, line spacing and justification. Axis line, gridline, inner gridline and grid polygon properties have native X/Y/Z Set/Get methods. Object getters retain references; numeric getters copy values.

TR: Başlık ve etiket metin özelliklerine 0–2 eksen indeksleriyle erişilir. `vtkTextProperty` renk, arka plan, opaklık, yazı boyutu/ailesi, kalınlık, italik, gölge, yön, satır aralığı ve hizalamayı ayarlar. Eksen ve grid çizgileri ile yüzeylerinin X/Y/Z Set/Get metotları vardır. Nesne getter metotları referans tutar; sayısal getter metotları değerleri kopyalar.

## vtkAxisActor

EN: Independent 3D axis with endpoints, bounds, camera, range, major/minor tick spacing and sizes, title, labels, text and line properties. Indexed MajorStart and DeltaMajor use zero-based axis indices. Use native VTK format strings (legacy `%.2f` may normalize to `{0:.2f}`).

TR: Uç noktaları, sınırları, kamerası, değer aralığı, ana/ara bölüntü aralıkları ve boyutları, başlığı, etiketleri, metin ve çizgi özellikleri ayarlanabilen bağımsız 3B eksen. MajorStart ve DeltaMajor sıfır tabanlı eksen indeksleri kullanır.

## vtkAxesActor

EN: Orientation arrows with configurable total and normalized lengths, shaft/tip types, radii, resolutions, label text and visibility, and six retained properties. The wrapper derives from `vtkObjectHandle`, not `vtkActor`; use the renderer AddActor overload. Custom geometry is not exposed.

TR: Uzunlukları, ok gövde/uç tipleri, yarıçapları, çözünürlükleri, etiketleri ve altı çizim özelliği ayarlanabilen yön okları. Wrapper `vtkObjectHandle` sınıfından türetilir; renderer AddActor overload kullanılır. Özel geometri desteklenmez.

## vtkAxisActor2D

EN: Viewport axes with endpoints, ranges, ruler, ticks, visibility, title, label format, font factors, text properties and adjusted range queries. Add using renderer AddActor2D. The coordinate objects of the axis and `vtkCaptionActor2D` are not exposed.

TR: Ekran düzleminde uç noktaları, aralıkları, cetvel, bölüntü, görünürlük, başlık, etiket biçimi, yazı ölçekleri ve metin özellikleri ayarlanabilen eksen. Renderer AddActor2D ile eklenir. Eksenin koordinat nesneleri ve `vtkCaptionActor2D` binding kapsamında değildir.

## Examples / Örnekler

- [3D axes / 3B eksenler](../examples/example_axes_3d.f90): cube axes, independent ticks and world-origin arrows / küp eksenleri, bağımsız bölüntüler ve orijin okları.
- [2D axes / 2B eksenler](../examples/example_axes_2d.f90): viewport axes and external Y title / ekran eksenleri ve dış Y başlığı.

EN: Direction captions are disabled in the 3D example; labels may overlap at some camera angles.

TR: 3B örnekte yön oklarının harfleri kapalıdır; bazı kamera açılarında etiketler örtüşebilir.

[API](CLASS_METHOD_MATRIX_TR_EN.md)
