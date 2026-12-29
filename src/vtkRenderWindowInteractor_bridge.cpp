// Native vtkRenderWindowInteractor ABI.
#include <vtkRenderWindowInteractor.h>
#include <vtkRenderWindow.h>
#include <vtkSmartPointer.h>
#define API __declspec(dllexport)

extern "C" {
__declspec(dllexport) void* fv_interactor_new() { return vtkRenderWindowInteractor::New(); }
}

extern "C" {
__declspec(dllexport) void fv_interactor_set_window(void* i, void* w) {
    if(i && w) static_cast<vtkRenderWindowInteractor*>(i)->SetRenderWindow(static_cast<vtkRenderWindow*>(w));
}
}

extern "C" {
__declspec(dllexport) int fv_interactor_has_window(void* i) {
    return i && static_cast<vtkRenderWindowInteractor*>(i)->GetRenderWindow() ? 1 : 0;
}
}

extern "C" {
__declspec(dllexport) void fv_interactor_initialize(void* i) {
    if(i) static_cast<vtkRenderWindowInteractor*>(i)->Initialize();
}
}

extern "C" {
__declspec(dllexport) void fv_interactor_start(void* i) {
    if(!i) return;
    // A callback can delete the interactor. Keep it until the event loop ends.
    vtkSmartPointer<vtkRenderWindowInteractor> interactor = static_cast<vtkRenderWindowInteractor*>(i);
    interactor->Start();
}
}


#include <vtkCallbackCommand.h>
#include <vtkCommand.h>
#include <vtkNew.h>
#include <cmath>
#include <cstdint>
#include <new>

namespace {
using KeyCallback = void (*)(int, void*);
struct KeyObserverState {
    KeyCallback callback;
    void* context;
};
}

extern "C" {
API std::int64_t fv_interactor_add_key_observer(void* i, KeyCallback callback, void* context) {
    if (!i || !callback) return 0;
    auto* state = new (std::nothrow) KeyObserverState{callback, context};
    if (!state) return 0;
    vtkNew<vtkCallbackCommand> command;
    command->SetClientData(state);
    command->SetClientDataDeleteCallback([](void* p) { delete static_cast<KeyObserverState*>(p); });
    command->SetCallback([](vtkObject* caller, unsigned long, void* data, void*) {
        auto* interactor = static_cast<vtkRenderWindowInteractor*>(caller);
        auto* state = static_cast<KeyObserverState*>(data);
        state->callback(static_cast<unsigned char>(interactor->GetKeyCode()), state->context);
    });
    return static_cast<std::int64_t>(static_cast<vtkRenderWindowInteractor*>(i)->AddObserver(
        vtkCommand::KeyPressEvent, command));
}
API void fv_interactor_remove_observer(void* i, std::int64_t tag) {
    if (i && tag > 0 && static_cast<std::uint64_t>(tag) <= static_cast<unsigned long>(-1))
        static_cast<vtkRenderWindowInteractor*>(i)->RemoveObserver(static_cast<unsigned long>(tag));
}
API void fv_interactor_key_press_event(void* i) {
    if (i) static_cast<vtkRenderWindowInteractor*>(i)->KeyPressEvent();
}
API void fv_interactor_invoke_key_event(void* i) {
    if (i) static_cast<vtkRenderWindowInteractor*>(i)->InvokeEvent(vtkCommand::KeyPressEvent);
}
API void fv_interactor_set_key_code(void* i, int key) {
    if (i) static_cast<vtkRenderWindowInteractor*>(i)->SetKeyCode(static_cast<char>(key));
}
}

// Character events are distinct from KeyPressEvent in native VTK.
namespace {
using CharCallback = int (*)(int, void*);
class CharObserver final : public vtkCommand {
public:
    static CharObserver* New() { return new CharObserver; }
    CharCallback callback = nullptr;
    void* context = nullptr;
    void Execute(vtkObject* caller, unsigned long, void*) override {
        this->SetAbortFlag(0);
        auto* interactor = static_cast<vtkRenderWindowInteractor*>(caller);
        if (callback(static_cast<unsigned char>(interactor->GetKeyCode()), context) != 0)
            this->SetAbortFlag(1);
    }
};
}
extern "C" {
API std::int64_t fv_interactor_add_char_observer(void* i, CharCallback callback, void* context) {
    if (!i || !callback) return 0;
    vtkNew<CharObserver> command;
    command->callback = callback;
    command->context = context;
    return static_cast<std::int64_t>(static_cast<vtkRenderWindowInteractor*>(i)->AddObserver(
        vtkCommand::CharEvent, command, 1.0f));
}
API int fv_interactor_invoke_char_event(void* i) {
    return i ? static_cast<vtkRenderWindowInteractor*>(i)->InvokeEvent(vtkCommand::CharEvent) : 0;
}
}

// Timers, key names and observers that are Fortran objects.
namespace {
// VTK 9.6 does not stop the timers when it deletes an interactor. On Windows a
// timer thread then reads freed memory. So stop them before the deletion. All
// interactors share this command. Timer ids are unique in the process.
class TimerGuard final : public vtkCommand {
public:
    static TimerGuard* New() { return new TimerGuard; }
    int last = 0;
    void Execute(vtkObject* caller, unsigned long, void*) override {
        auto* interactor = static_cast<vtkRenderWindowInteractor*>(caller);
        for (int id = 1; id <= last; ++id) interactor->DestroyTimer(id);
    }
};

int create_timer(void* i, int duration, bool repeating) {
    // Before Initialize there is no window that can receive the events, but VTK
    // returns a valid id on Windows.
    auto* interactor = static_cast<vtkRenderWindowInteractor*>(i);
    if (!interactor || duration < 1 || !interactor->GetInitialized()) return 0;
    static TimerGuard* guard = TimerGuard::New(); // kept until the program ends
    const auto milliseconds = static_cast<unsigned long>(duration);
    const int id = repeating ? interactor->CreateRepeatingTimer(milliseconds)
                             : interactor->CreateOneShotTimer(milliseconds);
    if (id == 0) return 0;
    if (id > guard->last) guard->last = id;
    if (!interactor->HasObserver(vtkCommand::DeleteEvent, guard))
        interactor->AddObserver(vtkCommand::DeleteEvent, guard);
    return id;
}

using ObserverCallback = void (*)(void* caller, int event, int timer, void* context);
using ObserverRelease = void (*)(void* context);

// The numbers of the events for the callback are 1, 2, ... in this order.
constexpr unsigned long kEvents[] = {
    vtkCommand::TimerEvent, vtkCommand::KeyPressEvent, vtkCommand::ConfigureEvent, vtkCommand::MouseMoveEvent,
    vtkCommand::LeftButtonPressEvent, vtkCommand::LeftButtonReleaseEvent,
    vtkCommand::MiddleButtonPressEvent, vtkCommand::MiddleButtonReleaseEvent,
    vtkCommand::RightButtonPressEvent, vtkCommand::RightButtonReleaseEvent,
    vtkCommand::MouseWheelForwardEvent, vtkCommand::MouseWheelBackwardEvent};
constexpr int kEventCount = sizeof(kEvents)/sizeof(kEvents[0]);

// One running callback. An event can start in the callback of another one, also
// with the same command, so each call has its own abort flag.
struct RunningCall {
    RunningCall* outer;
    bool abort = false;
};
thread_local RunningCall* running_call = nullptr;

// VTK keeps a command while it runs, also if the callback removes it.
class FortranObserver final : public vtkCommand {
public:
    static FortranObserver* New() { return new FortranObserver; }
    ObserverCallback callback = nullptr;
    ObserverRelease release = nullptr;
    void* context = nullptr;
    int number = 0;
    void Execute(vtkObject* caller, unsigned long event, void* data) override {
        int timer = 0;
        if (event == vtkCommand::TimerEvent && data) {
            // On Windows the event of a destroyed timer can still be in the queue.
            auto* interactor = static_cast<vtkRenderWindowInteractor*>(caller);
            timer = *static_cast<int*>(data);
            if (!interactor->IsOneShotTimer(timer) && interactor->GetTimerDuration(timer) == 0) return;
        }
        RunningCall call{running_call};
        running_call = &call;
        callback(caller, number, timer, context);
        running_call = call.outer;
        this->SetAbortFlag(call.abort);
    }
protected:
    ~FortranObserver() override {
        if (release) release(context);
    }
};

std::int64_t add_fortran_observer(void* i, int event, float priority, bool passive, ObserverCallback callback,
                                  ObserverRelease release, void* context) {
    // VTK sorts the observers by priority. This does not work with NaN.
    if (!i || !callback || event < 1 || event > kEventCount || std::isnan(priority)) return 0;
    vtkNew<FortranObserver> command;
    command->callback = callback;
    command->release = release;
    command->context = context;
    command->number = event;
    command->SetPassiveObserver(passive);
    return static_cast<std::int64_t>(static_cast<vtkRenderWindowInteractor*>(i)->AddObserver(
        kEvents[event-1], command, priority));
}
}

extern "C" {
API int fv_interactor_create_repeating_timer(void* i, int duration) { return create_timer(i, duration, true); }
API int fv_interactor_create_one_shot_timer(void* i, int duration) { return create_timer(i, duration, false); }
API int fv_interactor_destroy_timer(void* i, int timer) {
    return i ? static_cast<vtkRenderWindowInteractor*>(i)->DestroyTimer(timer) : 0;
}
API void fv_interactor_terminate_app(void* i) {
    if (i) static_cast<vtkRenderWindowInteractor*>(i)->TerminateApp();
}
API const char* fv_interactor_get_key_sym(void* i) {
    return i ? static_cast<vtkRenderWindowInteractor*>(i)->GetKeySym() : nullptr;
}
// Event 1 is TimerEvent and 2 is KeyPressEvent. After success the observer owns
// the context and gives it to release. After a refused call the caller owns it.
API std::int64_t fv_interactor_add_observer(void* i, int event, ObserverCallback callback,
                                            ObserverRelease release, void* context) {
    return event > 2 ? 0 : add_fortran_observer(i, event, 0.0f, false, callback, release, context);
}
// All events of kEvents. A passive observer sees an event before all others and
// cannot stop it. The context has the same rules as above.
API std::int64_t fv_interactor_add_event_observer(void* i, int event, float priority, int passive,
                                                  ObserverCallback callback, ObserverRelease release, void* context) {
    return add_fortran_observer(i, event, priority, passive != 0, callback, release, context);
}
// Call this in a callback: the observers after this one do not get the event.
API void fv_interactor_abort_event() {
    if (running_call) running_call->abort = true;
}
// Pixels from the lower left corner of the drawing area.
API void fv_interactor_get_event_position(void* i, int* position) {
    if (!position) return;
    const int* current = i ? static_cast<vtkRenderWindowInteractor*>(i)->GetEventPosition() : nullptr;
    position[0] = current ? current[0] : 0;
    position[1] = current ? current[1] : 0;
}
API int fv_interactor_get_shift_key(void* i) {
    return i && static_cast<vtkRenderWindowInteractor*>(i)->GetShiftKey() ? 1 : 0;
}
API int fv_interactor_get_control_key(void* i) {
    return i && static_cast<vtkRenderWindowInteractor*>(i)->GetControlKey() ? 1 : 0;
}
API int fv_interactor_get_alt_key(void* i) {
    return i && static_cast<vtkRenderWindowInteractor*>(i)->GetAltKey() ? 1 : 0;
}
API int fv_interactor_get_repeat_count(void* i) {
    return i ? static_cast<vtkRenderWindowInteractor*>(i)->GetRepeatCount() : 0;
}
}

// The camera control.
#include <vtkInteractorStyle.h>
#include <vtkInteractorStyleSwitch.h>

namespace {
// VTK 9.6 does not end a drag when the style changes. The old style then keeps
// the focus and its timer, and goes on with the drag if it comes back. So end
// the drag as the release of the button does.
void end_drag(vtkInteractorObserver* observer) {
    auto* style = vtkInteractorStyle::SafeDownCast(observer);
    // The default style of VTK gives the events to one of its own styles.
    if (auto* styles = vtkInteractorStyleSwitch::SafeDownCast(style)) style = styles->GetCurrentStyle();
    if (!style || style->GetState() == VTKIS_NONE) return;
    auto* interactor = style->GetInteractor();
    if (!interactor || !interactor->GetRenderWindow()) return;
    style->OnLeftButtonUp();
    style->OnMiddleButtonUp();
    style->OnRightButtonUp();
}
}

extern "C" {
// A style works for one interactor. VTK leaves it registered in the previous
// one, which can later take it away from the new one. So remove it there first.
API void fv_interactor_set_interactor_style(void* i, void* s) {
    vtkSmartPointer<vtkRenderWindowInteractor> interactor = static_cast<vtkRenderWindowInteractor*>(i);
    vtkSmartPointer<vtkInteractorStyle> style = static_cast<vtkInteractorStyle*>(s);
    if (!interactor || !style || interactor->GetInteractorStyle() == style) return;
    vtkSmartPointer<vtkRenderWindowInteractor> previous = style->GetInteractor();
    if (previous && previous->GetInteractorStyle() == style) {
        end_drag(style);
        previous->SetInteractorStyle(nullptr);
    }
    end_drag(interactor->GetInteractorStyle());
    interactor->SetInteractorStyle(style);
}
}
