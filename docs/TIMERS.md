# Timers and keys / Zamanlayıcılar ve tuşlar

`vtkRenderWindowInteractor` can call your code again and again, for example to play an animation, and can give the names of keys. No Windows functions, `bind(C)` procedures or C pointers are needed.

`vtkRenderWindowInteractor`, örneğin bir animasyonu oynatmak için kodunuzu düzenli aralıklarla çağırabilir ve tuş adlarını verebilir. Windows işlevleri, `bind(C)` yordamları veya C işaretçileri gerekmez.

## Use / Kullanım

Extend `ForVtkInteractorObserver`, put your data in the new type and write `Execute`: / `ForVtkInteractorObserver` türünü genişletin, verilerinizi yeni türe koyun ve `Execute` yordamını yazın:

```fortran
module player_m
    use vtk_precision_m, only: ip
    use vtkRenderWindowInteractor_m, only: vtkRenderWindowInteractor, ForVtkInteractorObserver
    implicit none
    type, extends(ForVtkInteractorObserver) :: player
        integer(ip) :: timer = 0_ip
        integer :: step = 0
    contains
        procedure :: Execute => handle_event
    end type
contains
    recursive subroutine handle_event(this, interactor, event, timer_id)
        class(player), intent(inout) :: this
        class(vtkRenderWindowInteractor), intent(inout) :: interactor
        character(*), intent(in) :: event
        integer(ip), intent(in) :: timer_id
        if (event == 'TimerEvent') then
            if (timer_id == this%timer) this%step = this%step + 1   ! draw the step here
        else if (interactor%GetKeySym() == 'Escape') then
            call interactor%TerminateApp()
        end if
    end subroutine
end module
```

```fortran
type(player), target :: my_player   ! target: the interactor uses this object, not a copy
! ... window and interactor
call interactor%Initialize()
timer_tag = interactor%ForVtkAddObserver('TimerEvent', my_player)
key_tag = interactor%ForVtkAddObserver('KeyPressEvent', my_player)
my_player%timer = interactor%CreateRepeatingTimer(40_ip)   ! milliseconds
call interactor%Start()
call interactor%DestroyTimer(my_player%timer)
call interactor%RemoveObserver(timer_tag)
call interactor%RemoveObserver(key_tag)
! my_player must exist until here.
```

[example_animation_timer.f90](../examples/example_animation_timer.f90) plays, pauses and steps through the time steps of a wave. / Bir dalganın zaman adımlarını oynatır, duraklatır ve tek tek gösterir.

```powershell
example_animation_timer
```

## Timers / Zamanlayıcılar

| Method / Metot | Result / Sonuç |
|---|---|
| `CreateRepeatingTimer(duration)` | Id of a timer that repeats / Yinelenen zamanlayıcının kimliği |
| `CreateOneShotTimer(duration)` | Id of a timer that runs once / Bir kez çalışan zamanlayıcının kimliği |
| `DestroyTimer(timer_id [, ok])` | `ok` is false for an unknown id / Bilinmeyen kimlikte `ok` false olur |

- **Call `Initialize` first.** Before it, and for a duration below 1, both functions return 0. / **Önce `Initialize` çağırın.** Öncesinde ve 1'den küçük sürede iki işlev de 0 döndürür.
- The interactor owns its timers. An id is never used again in the same program. A one-shot timer keeps its id after its event, until `DestroyTimer` or the deletion of the interactor. / Zamanlayıcıların sahibi interactor'dur. Bir kimlik aynı programda yeniden kullanılmaz. Tek seferlik zamanlayıcı, olayından sonra da `DestroyTimer` çağrısına veya interactor silinene kadar kimliğini korur.
- Any number of timers can run at the same time. Compare `timer_id` with your ids: the mouse control of VTK can also use timers. / Aynı anda istenen sayıda zamanlayıcı çalışabilir. `timer_id` değerini kendi kimliklerinizle karşılaştırın; VTK'nın fare denetimi de zamanlayıcı kullanabilir.
- Events come only while `Start` runs. Late events of one timer come together as one event on Windows. **Use the measured time, not the number of events,** for the speed of an animation. / Olaylar yalnız `Start` çalışırken gelir. Windows'ta bir zamanlayıcının geciken olayları tek olay olarak gelir. Animasyon hızı için **olay sayısını değil, ölçülen süreyi kullanın.**

### Differences from VTK on Windows / Windows'ta VTK'dan farklar

VTK 9.6.2 has three problems with timers on Windows. ForVtk handles them: / VTK 9.6.2'nin Windows zamanlayıcılarında üç sorunu vardır. ForVtk bunları giderir:

| Case / Durum | VTK 9.6.2 | ForVtk |
|---|---|---|
| The interactor is deleted while a timer runs / Zamanlayıcı çalışırken interactor silinir | The timer is not stopped and can read freed memory / Zamanlayıcı durmaz, silinmiş belleği okuyabilir | Destroys the timers first / Önce zamanlayıcıları siler |
| A timer is created before `Initialize` / `Initialize` öncesinde zamanlayıcı oluşturulur | Returns an id, but no event comes / Kimlik döner, olay gelmez | Returns 0 / 0 döner |
| The event of a destroyed timer is still in the queue / Silinen zamanlayıcının olayı kuyrukta kalmıştır | The event still comes / Olay yine gelir | `ForVtkInteractorObserver` does not get it / `ForVtkInteractorObserver` bu olayı almaz |

**Known limit / Bilinen sınır.** `DestroyTimer` in VTK does not wait for a timer thread that runs at this moment. This thread can then still read the deleted timer data. The time for this is very short and the tests did not show it, but ForVtk cannot prevent it. The deletion of the interactor has the same limit. / VTK'daki `DestroyTimer`, o anda çalışan zamanlayıcı iş parçacığını beklemez. Bu iş parçacığı silinmiş zamanlayıcı verisini okuyabilir. Süre çok kısadır ve testlerde görülmedi, ancak ForVtk bunu önleyemez. Interactor'un silinmesinde de aynı sınır geçerlidir.

## Observers / Gözlemciler

- `ForVtkAddObserver(event, observer)` accepts `'TimerEvent'`, `'KeyPressEvent'`, and the window and mouse events in [MOUSE.md](MOUSE.md), which also explains `priority` and `passive`. It returns the tag for `RemoveObserver`, or 0 if it fails. / `ForVtkAddObserver(event, observer)`, `'TimerEvent'`, `'KeyPressEvent'` ve [MOUSE.md](MOUSE.md) içindeki pencere ve fare olaylarını kabul eder; `priority` ve `passive` de orada açıklanır. `RemoveObserver` için etiketi, başarısız olursa 0 döndürür.
- **The observer is not copied.** Declare it with `target` and keep it until `RemoveObserver` or the deletion of the interactor. / **Gözlemci kopyalanmaz.** `target` ile tanımlayın ve `RemoveObserver` çağrısına veya interactor silinene kadar koruyun.
- `Execute` can destroy timers, add and remove observers, delete the interactor and call `TerminateApp`. The interactor then exists until `Start` ends. / `Execute` içinde zamanlayıcı silinebilir, gözlemci eklenip kaldırılabilir, interactor silinebilir ve `TerminateApp` çağrılabilir. Interactor bu durumda `Start` bitene kadar var olur.
- **This is not thread safety.** `Execute` runs in the thread that called `Start`, so the deletion in it is a call in the same thread. Do not use the interactor, its timers or its observers from two threads at the same time. ForVtk has no locks for this, and it was not tested. / **Bu, iş parçacığı güvenliği değildir.** `Execute`, `Start` çağrısını yapan iş parçacığında çalışır; içindeki silme de aynı iş parçacığındaki bir çağrıdır. Interactor'u, zamanlayıcılarını veya gözlemcilerini aynı anda iki iş parçacığından kullanmayın. ForVtk'de bunun için kilit yoktur ve bu durum sınanmadı.
- The `interactor` argument is valid only during the call. / `interactor` argümanı yalnız çağrı süresince geçerlidir.
- Write `Execute` as `recursive`: if it opens a dialog box or processes events, the next event can come before it returns. Do not call `Start` in it. / `Execute` yordamını `recursive` yazın: iletişim kutusu açar veya olay işlerse, dönmeden önce sonraki olay gelebilir. İçinde `Start` çağırmayın.
- `TerminateApp` ends `Start`. The interactor and its timers stay, and `Start` can be called again. / `TerminateApp`, `Start` çağrısını bitirir. Interactor ve zamanlayıcıları kalır, `Start` yeniden çağrılabilir.

`ForVtkAddKeyPressObserver` and `ForVtkAddCharObserver` ([CAMERA.md](CAMERA.md)) work as before. / Önceki gibi çalışır.

## Key names / Tuş adları

`GetKeySym` returns the VTK name of the last key. Read it in a `KeyPressEvent`. It is empty before the first key, and on Windows also in a character event. / `GetKeySym`, son tuşun VTK adını verir. `KeyPressEvent` içinde okuyun. İlk tuştan önce, Windows'ta ayrıca karakter olayında boştur.

| Key / Tuş | Name / Ad |
|---|---|
| Arrows / Oklar | `Left`, `Right`, `Up`, `Down` |
| Page Up, Page Down | `Prior`, `Next` |
| Home, End | `Home`, `End` |
| Space, Enter, Esc | `space`, `Return`, `Escape` |
| Letters, digits / Harfler, rakamlar | `a`, `A` with Shift / Shift ile, `1` |
| Function keys / İşlev tuşları | `F1`, `F2`, ... |

- VTK follows the X11 names. On X11 the name comes from the system, on Windows and macOS from tables in VTK. The names above are the same in these three. **Names of the numeric keypad, of special characters and of keys with Ctrl or Alt can differ,** also with the keyboard layout. Print the name on each system before you use such a key. / VTK, X11 adlarını izler. Ad X11'de sistemden, Windows ve macOS'ta VTK içindeki tablolardan gelir. Yukarıdaki adlar üçünde aynıdır. **Sayısal tuş takımı, özel karakterler ve Ctrl veya Alt ile basılan tuşların adları farklı olabilir;** klavye düzeni de etkiler. Böyle bir tuşu kullanmadan önce adını her sistemde yazdırın.
- The default mouse control of VTK also uses some letters and `3`: `q` and `e` end `Start`, `w` and `s` change the display, `r` resets the camera. / VTK'nın varsayılan fare denetimi de bazı harfleri ve `3` tuşunu kullanır: `q` ve `e`, `Start` çağrısını bitirir; `w` ve `s` görünümü değiştirir; `r` kamerayı sıfırlar.

## Tested / Sınanan

The tests of ForVtk run on Windows with Intel ifx and GNU Fortran, in a real window with software OpenGL. The names on X11 and macOS are from the VTK 9.6.2 source and were not tested. / ForVtk testleri Windows'ta Intel ifx ve GNU Fortran ile, yazılımsal OpenGL kullanan gerçek bir pencerede koşar. X11 ve macOS adları VTK 9.6.2 kaynağından alınmıştır, sınanmamıştır.
