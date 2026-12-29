# Window size and mouse / Pencere boyutu ve fare

Your code can read the size of the window, get an event when it changes, and watch or consume mouse events. The observer objects are the same as in [TIMERS.md](TIMERS.md).

Kodunuz pencere boyutunu okuyabilir, boyut değişince olay alabilir, fare olaylarını izleyebilir veya tüketebilir. Gözlemci nesneleri [TIMERS.md](TIMERS.md) içindekilerle aynıdır.

[example_mouse_events.f90](../examples/example_mouse_events.f90) has a button that stays in its corner, and tells a click from a drag. / Köşesinde kalan bir düğme içerir ve tıklamayı sürüklemeden ayırır.

```powershell
example_mouse_events
```

## Window size / Pencere boyutu

```fortran
integer(ip) :: size(2)
call window%GetSize(size)     ! width and height of the drawing area
tag = interactor%ForVtkAddObserver('ConfigureEvent', my_observer)
```

- `GetSize` gives the drawing area without the frame. This can differ from `SetSize`: Windows limits the size, and the user can change it. / `GetSize`, çerçeve dışındaki çizim alanını verir. `SetSize` değerinden farklı olabilir: Windows boyutu sınırlar, kullanıcı da değiştirebilir.
- `ConfigureEvent` comes after each change, also after `SetSize` and when the window is maximized or minimized. `GetSize` already gives the new size in it. / `ConfigureEvent` her değişiklikten sonra gelir; `SetSize`, ekranı kaplama ve simge durumuna küçültme de buna dahildir. `GetSize` bu olayda yeni boyutu verir.
- **A minimized window has the size 0 x 0, and a very low window the height 0.** Do not divide by the size without a test. / **Simge durumundaki pencerenin boyutu 0 x 0, çok alçak pencerenin yüksekliği 0'dır.** Sınamadan boyuta bölmeyin.
- The event comes only after `Initialize`. / Olay yalnız `Initialize` çağrısından sonra gelir.

## Positions / Konumlar

`GetEventPosition` gives x and y in pixels from the **lower left** corner of the drawing area, as in the display coordinates of VTK (`SetDisplayPosition`, pickers). The highest line is `size(2)-1`. So a control at the upper edge needs the present height: compute its place again in `ConfigureEvent`.

`GetEventPosition`, x ve y değerlerini çizim alanının **sol alt** köşesinden piksel olarak verir; VTK'nın ekran koordinatları (`SetDisplayPosition`, seçiciler) da böyledir. En üst satır `size(2)-1` olur. Bu yüzden üst kenardaki bir denetim güncel yüksekliğe gerek duyar: yerini `ConfigureEvent` içinde yeniden hesaplayın.

**Display scale (DPI) / Ekran ölçeği (DPI).** VTK does not set the DPI mode of the program. A program without this setting is scaled by Windows: at 125 % a window of 700 x 500 covers 875 x 625 pixels of the screen. `GetSize`, `SetSize`, mouse positions and images use the same pixels in every mode, so no conversion is needed. Only the number of these pixels and the sharpness change. A program that calls Windows functions with screen pixels must convert them itself. / VTK programın DPI kipini ayarlamaz. Bu ayarı olmayan programı Windows ölçekler: %125 ölçekte 700 x 500 pencere ekranda 875 x 625 piksel kaplar. `GetSize`, `SetSize`, fare konumları ve görüntüler her kipte aynı pikselleri kullanır, dönüşüm gerekmez. Yalnız bu piksellerin sayısı ve keskinlik değişir. Windows işlevlerini ekran pikselleriyle çağıran program dönüşümü kendisi yapmalıdır.

## Mouse events / Fare olayları

| Event / Olay | Read in it / İçinde okunur |
|---|---|
| `MouseMoveEvent` | `GetEventPosition` |
| `LeftButtonPressEvent`, `LeftButtonReleaseEvent` | `GetEventPosition`, `GetShiftKey`, `GetControlKey`, `GetAltKey`, `GetRepeatCount` |
| `MiddleButtonPressEvent`, `MiddleButtonReleaseEvent` | Same / Aynı |
| `RightButtonPressEvent`, `RightButtonReleaseEvent` | Same / Aynı |
| `MouseWheelForwardEvent`, `MouseWheelBackwardEvent` | `GetEventPosition`, keys / tuşlar |

- `GetRepeatCount` is 1 in the second press of a double click, else 0. / `GetRepeatCount`, çift tıklamanın ikinci basışında 1, diğerlerinde 0'dır.
- While a button is down, moves come also from outside the window, with positions below 0 or above the size. / Düğme basılıyken pencere dışından da hareket gelir; konum 0'dan küçük veya boyuttan büyük olabilir.
- VTK has no drag event. Keep the position of the press and compare it in the moves and in the release; the example does this. / VTK'da sürükleme olayı yoktur. Basış konumunu saklayın, hareketlerde ve bırakmada karşılaştırın; örnek bunu yapar.
- If another program takes the mouse in a drag, the release may not come. Clear your state at the next press. / Sürükleme sırasında fareyi başka bir program alırsa bırakma gelmeyebilir. Durumunuzu sonraki basışta sıfırlayın.

## Watch or consume / İzlemek veya tüketmek

`ForVtkAddObserver(event, observer [, priority] [, passive])`

| Observer / Gözlemci | Use / Kullanım | During a camera drag / Kamera sürüklenirken |
|---|---|---|
| `passive=.true.` | Watch. The camera works as before. / İzler. Kamera önceki gibi çalışır. | Gets all events / Bütün olayları alır |
| `priority=1._rp` and `call this%AbortFlagOn()` | Consume, for example a press on a button. The camera and later observers do not get this event. / Tüketir, örneğin düğme üzerindeki basışı. Kamera ve sonraki gözlemciler bu olayı almaz. | Gets the press, but not the moves and the release / Basışı alır, hareketleri ve bırakmayı almaz |
| Default / Varsayılan | Runs after the camera / Kameradan sonra çalışır | As above / Yukarıdaki gibi |

- **Decide in each event.** Without `AbortFlagOn` the event goes on, so a press beside your button still turns the camera. / **Her olayda karar verin.** `AbortFlagOn` çağrılmazsa olay devam eder; düğmenizin dışındaki basış kamerayı döndürür.
- In a drag, VTK gives the moves and the release only to the camera. **Use a passive observer to see them.** After a consumed press there is no camera drag, and all observers get them. / Sürükleme sırasında VTK, hareketleri ve bırakmayı yalnız kameraya verir. **Bunları görmek için pasif gözlemci kullanın.** Tüketilen basıştan sonra kamera sürüklemesi başlamaz ve bütün gözlemciler bunları alır.
- Passive observers run first and see also events that another observer consumes later. `AbortFlagOn` has no effect in them. / Pasif gözlemciler önce çalışır ve sonradan başka gözlemcinin tükettiği olayları da görür. İçlerinde `AbortFlagOn` etkisizdir.
- Do not add or remove observers in a passive observer, and do not create the first timer of an interactor there. It works, but VTK writes a warning, on Windows in a separate window. / Pasif gözlemci içinde gözlemci eklemeyin, kaldırmayın ve bir interactor'un ilk zamanlayıcısını oluşturmayın. İşlem çalışır, ancak VTK uyarı yazar; Windows'ta ayrı bir pencerede.
- A higher priority runs first. The camera has 0. NaN is refused. / Yüksek öncelik önce çalışır. Kameranınki 0'dır. NaN reddedilir.
- The rules for the life of an observer are in [TIMERS.md](TIMERS.md). / Gözlemcinin ömrüyle ilgili kurallar [TIMERS.md](TIMERS.md) içindedir.

`ForVtkAddLeftButtonPressObserver` works as before: it consumes **every** left press, so the camera does not turn. Use the observers above in new programs. / Önceki gibi çalışır: **her** sol basışı tüketir, bu yüzden kamera dönmez. Yeni programlarda yukarıdaki gözlemcileri kullanın.

## Camera control / Kamera denetimi

The default camera control of VTK is "joystick": the view turns as long as the button is down. With "trackball" the view follows the mouse: left button turns, with Shift moves, with Control rolls; the middle button moves; right button and wheel zoom.

VTK'nın varsayılan kamera denetimi "joystick"tir: düğme basılı kaldıkça görünüm döner. "Trackball" denetiminde görünüm fareyi izler: sol düğme döndürür, Shift ile kaydırır, Control ile bakış ekseni çevresinde döndürür; orta düğme kaydırır; sağ düğme ve tekerlek yakınlaştırır.

```fortran
use vtkInteractorStyleTrackballCamera_m, only: vtkInteractorStyleTrackballCamera
type(vtkInteractorStyleTrackballCamera) :: style

call style%New()
call interactor%SetInteractorStyle(style)
call style%Delete()                         ! the interactor keeps its own reference
```

[example_camera_style.f90](../examples/example_camera_style.f90) is a complete program. / Tam bir programdır.

- `SetInteractorStyle` can be called before or after `Initialize`, and in an observer that is not passive. Observers and timers of the program stay. / `Initialize` öncesinde, sonrasında ve pasif olmayan gözlemci içinde çağrılabilir. Programın gözlemcileri ve zamanlayıcıları kalır.
- `SetMotionFactor` sets the sensitivity of turning and zooming. The default is 10. / `SetMotionFactor`, döndürme ve yakınlaştırma duyarlılığını ayarlar. Varsayılan 10'dur.
- A change of the style ends a running drag, as the release of the button does. **This differs from VTK**, where the old style keeps its drag and its timer. / Stil değişikliği, süren sürüklemeyi düğme bırakılmış gibi bitirir. **Bu, VTK'dan farklıdır:** VTK'da eski stil sürüklemesini ve zamanlayıcısını korur.
- A style works for one interactor. If a second one gets it, the first one has no camera control until it gets another style. / Bir stil tek interactor için çalışır. İkincisine verilirse ilkinin yeni bir stil alana kadar kamera denetimi olmaz.
- An observer with priority 0 that was added before the change now runs before the camera. Set the priority if the order matters. / Değişiklikten önce 0 önceliğiyle eklenen gözlemci artık kameradan önce çalışır. Sıra önemliyse önceliği belirtin.
- The styles of VTK also use keys: `q` and `e` end `Start`, `r` resets the camera, `w` and `s` show edges or surfaces, `3` switches stereo. An observer from `ForVtkAddCharObserver` can consume a key. / VTK stilleri tuş da kullanır: `q` ve `e` `Start` çağrısını bitirir, `r` kamerayı sıfırlar, `w` ve `s` kenarları veya yüzeyleri gösterir, `3` stereo görüntüyü değiştirir. `ForVtkAddCharObserver` ile eklenen gözlemci bir tuşu tüketebilir.

`ForVtkEnableDisplayModeHotkeys(interactor, actor)` works as before: it also selects a trackball style, and keys 1 to 4 change the display of the actor. The last call decides the style. If `SetInteractorStyle` comes later, keys 1 to 4 still work, but `3` also switches stereo. / Önceki gibi çalışır: o da trackball stilini seçer, 1–4 tuşları aktörün görünümünü değiştirir. Stili son çağrı belirler. `SetInteractorStyle` sonra çağrılırsa 1–4 tuşları çalışır, ancak `3` stereo görüntüyü de değiştirir.

## Tested / Sınanan

Windows, Intel ifx and GNU Fortran, a real window with software OpenGL at 125 % display scale, in three DPI modes. The tests compare the camera, the order of the observers and the positions with VTK used directly. Not tested: a move between monitors with different scales, a change of the scale while the program runs, touch input, Linux, macOS.

Windows, Intel ifx ve GNU Fortran, %125 ekran ölçeğinde yazılımsal OpenGL kullanan gerçek pencere, üç DPI kipi. Testler kamerayı, gözlemci sırasını ve konumları doğrudan kullanılan VTK ile karşılaştırır. Sınanmadı: farklı ölçekli ekranlar arasında taşıma, program çalışırken ölçek değişikliği, dokunmatik giriş, Linux, macOS.
