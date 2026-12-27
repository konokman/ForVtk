// Compares the timer, key name and observer functions of ForVtk with VTK.
// Without an argument no window is needed. "window" uses a real window.
#include <vtkCommand.h>
#include <vtkGenericRenderWindowInteractor.h>
#include <vtkNew.h>
#include <vtkRenderWindow.h>
#include <vtkRenderWindowInteractor.h>
#include <vtkRenderer.h>
#include <vtkSmartPointer.h>
#include <vtkWeakPointer.h>

#include <windows.h>

#include <chrono>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <functional>
#include <set>
#include <string>
#include <vector>

#define API extern "C" __declspec(dllimport)
API void* fv_interactor_new();
API void fv_interactor_start(void*);
API int fv_interactor_create_repeating_timer(void*, int);
API int fv_interactor_create_one_shot_timer(void*, int);
API int fv_interactor_destroy_timer(void*, int);
API void fv_interactor_terminate_app(void*);
API const char* fv_interactor_get_key_sym(void*);
API std::int64_t fv_interactor_add_observer(void*, int, void (*)(void*, int, int, void*), void (*)(void*), void*);
API void fv_interactor_remove_observer(void*, std::int64_t);

namespace {
void check(bool ok, const char* what) {
    if (ok) return;
    std::printf("FAILED: %s\n", what);
    std::fflush(stdout);
    std::exit(1);
}

using Action = std::function<void(vtkRenderWindowInteractor*, unsigned long, int)>;

struct Observer {
    Action action;
    int released = 0;
    static void Call(void* caller, int event, int timer, void* context) {
        // The action can remove the observer.
        Action action = static_cast<Observer*>(context)->action;
        action(static_cast<vtkRenderWindowInteractor*>(caller),
               event == 1 ? vtkCommand::TimerEvent : vtkCommand::KeyPressEvent, timer);
    }
    static void Release(void* context) { ++static_cast<Observer*>(context)->released; }
};
std::int64_t observe(void* interactor, int event, Observer& observer) {
    return fv_interactor_add_observer(interactor, event, Observer::Call, Observer::Release, &observer);
}

class NativeCommand : public vtkCommand {
public:
    static NativeCommand* New() { return new NativeCommand; }
    Action action;
    void Execute(vtkObject* caller, unsigned long event, void* data) override {
        action(static_cast<vtkRenderWindowInteractor*>(caller), event, data ? *static_cast<int*>(data) : 0);
    }
};

// The platform part of this interactor is only this list of running timers.
struct Platform {
    std::set<int> running;
    vtkNew<vtkGenericRenderWindowInteractor> interactor;
    Platform() {
        vtkNew<NativeCommand> command;
        command->action = [this](vtkRenderWindowInteractor*, unsigned long event, int id) {
            if (event == vtkCommand::CreateTimerEvent) running.insert(id);
            else check(running.erase(id) == 1, "timer destroyed twice");
        };
        interactor->AddObserver(vtkCommand::CreateTimerEvent, command);
        interactor->AddObserver(vtkCommand::DestroyTimerEvent, command);
    }
    void Fire(int id) { interactor->InvokeEvent(vtkCommand::TimerEvent, &id); }
};

void check_timers() {
    Platform p;
    auto* i = p.interactor.Get();
    check(fv_interactor_create_repeating_timer(nullptr, 10) == 0 && fv_interactor_create_one_shot_timer(nullptr, 10) == 0 &&
              fv_interactor_destroy_timer(nullptr, 1) == 0 && !fv_interactor_get_key_sym(nullptr), "null interactor");
    fv_interactor_terminate_app(nullptr);
    check(fv_interactor_create_repeating_timer(i, 10) == 0 && p.running.empty(), "timer before Initialize");
    i->Initialize();
    for (int duration : {0, -1, -2147483647})
        check(fv_interactor_create_repeating_timer(i, duration) == 0 && fv_interactor_create_one_shot_timer(i, duration) == 0,
              "duration");
    check(p.running.empty(), "refused timers");

    const int native = i->CreateRepeatingTimer(30);
    const int a = fv_interactor_create_repeating_timer(i, 20);
    const int b = fv_interactor_create_one_shot_timer(i, 50);
    const int c = fv_interactor_create_repeating_timer(i, 20);
    check(native > 0 && a > native && b > a && c > b, "timer ids");
    check(p.running == std::set<int>({native, a, b, c}), "running timers");
    check(!i->IsOneShotTimer(a) && i->IsOneShotTimer(b) && !i->IsOneShotTimer(c), "timer types");
    check(i->GetTimerDuration(a) == 20 && i->GetTimerDuration(b) == 50, "timer durations");

    std::vector<int> seen;
    Observer observer;
    observer.action = [&](vtkRenderWindowInteractor* caller, unsigned long event, int id) {
        check(caller == i && event == vtkCommand::TimerEvent, "timer event");
        seen.push_back(id);
    };
    const auto tag = observe(i, 1, observer);
    check(tag > 0, "timer observer");
    for (int id : {a, b, c, native}) p.Fire(id);
    check(seen == std::vector<int>({a, b, c, native}), "ids in the events");
    check(fv_interactor_destroy_timer(i, a) == 1 && fv_interactor_destroy_timer(i, a) == 0, "destroy twice");
    check(fv_interactor_destroy_timer(i, 0) == 0 && fv_interactor_destroy_timer(i, -5) == 0 &&
              fv_interactor_destroy_timer(i, c + 100) == 0, "unknown ids");
    check(p.running == std::set<int>({native, b, c}), "other timers go on");
    p.Fire(a);
    check(seen.size() == 4, "event of a destroyed timer");
    p.Fire(c);
    check(seen.size() == 5 && seen.back() == c, "event of another timer");
    fv_interactor_remove_observer(i, tag);
    check(observer.released == 1, "release after removal");
    p.Fire(c);
    check(seen.size() == 5, "event after removal");
}

void check_callbacks() {
    Platform p;
    auto* i = p.interactor.Get();
    i->Initialize();
    const int a = fv_interactor_create_repeating_timer(i, 10), b = fv_interactor_create_repeating_timer(i, 10);

    // Refused observers do not take the context.
    Observer refused;
    check(observe(nullptr, 1, refused) == 0 && observe(i, 0, refused) == 0 && observe(i, 3, refused) == 0 &&
              fv_interactor_add_observer(i, 1, nullptr, Observer::Release, &refused) == 0 && refused.released == 0,
          "refused observers");

    // The callback destroys its timer and removes itself.
    Observer once, always, added;
    std::int64_t tag = 0, added_tag = 0;
    int once_calls = 0, always_calls = 0, added_calls = 0, depth = 0, deepest = 0;
    added.action = [&](vtkRenderWindowInteractor*, unsigned long, int) { ++added_calls; };
    once.action = [&](vtkRenderWindowInteractor* caller, unsigned long, int id) {
        ++once_calls;
        check(fv_interactor_destroy_timer(caller, id) == 1, "destroy in the callback");
        fv_interactor_remove_observer(caller, tag);
        check(once.released == 0, "released while it runs");
        added_tag = observe(caller, 1, added);
    };
    always.action = [&](vtkRenderWindowInteractor* caller, unsigned long, int) {
        ++always_calls;
        if (++depth > deepest) deepest = depth;
        if (depth < 3) {
            int other = b;
            caller->InvokeEvent(vtkCommand::TimerEvent, &other);
        }
        --depth;
    };
    tag = observe(i, 1, once);
    observe(i, 1, always);
    p.Fire(a);
    // The timer does not exist any more for the second observer.
    check(once_calls == 1 && once.released == 1 && always_calls == 0 && added_calls == 0, "removal in the callback");
    p.Fire(b);
    check(once_calls == 1 && always_calls == 3 && deepest == 3 && added_calls == 3, "nested events");
    check(added_tag > 0 && always.released == 0 && added.released == 0, "observers go on");
    fv_interactor_remove_observer(i, added_tag);
    check(added.released == 1, "added observer");
}

void check_deletion() {
    Observer observer;
    observer.action = [](vtkRenderWindowInteractor*, unsigned long, int) {};
    std::set<int> running;
    {
        vtkNew<NativeCommand> command;
        command->action = [&](vtkRenderWindowInteractor*, unsigned long event, int id) {
            if (event == vtkCommand::CreateTimerEvent) running.insert(id);
            else running.erase(id);
        };
        vtkNew<vtkGenericRenderWindowInteractor> i, other;
        for (auto* x : {i.Get(), other.Get()}) {
            x->AddObserver(vtkCommand::CreateTimerEvent, command);
            x->AddObserver(vtkCommand::DestroyTimerEvent, command);
            x->Initialize();
        }
        const int kept = fv_interactor_create_repeating_timer(other, 10);
        vtkWeakPointer<vtkGenericRenderWindowInteractor> deleted;
        {
            auto third = vtkSmartPointer<vtkGenericRenderWindowInteractor>::New();
            third->AddObserver(vtkCommand::CreateTimerEvent, command);
            third->AddObserver(vtkCommand::DestroyTimerEvent, command);
            third->Initialize();
            observe(third, 1, observer);
            observe(third, 2, observer);
            for (int k = 0; k < 3; ++k) fv_interactor_create_repeating_timer(third, 10);
            fv_interactor_create_one_shot_timer(third, 10);
            check(running.size() == 5, "timers of two interactors");
            deleted = third;
        }
        check(!deleted, "interactor is deleted");
        check(running == std::set<int>({kept}), "the deletion stops only its own timers");
        check(observer.released == 2, "release after deletion");
    }
    check(running.empty(), "timers after deletion");
}

void check_key_names() {
    vtkNew<vtkGenericRenderWindowInteractor> i;
    check(!fv_interactor_get_key_sym(i), "no key");
    std::string name;
    Observer observer;
    observer.action = [&](vtkRenderWindowInteractor* caller, unsigned long event, int id) {
        check(event == vtkCommand::KeyPressEvent && id == 0, "key event");
        name = fv_interactor_get_key_sym(caller);
    };
    observe(i, 2, observer);
    for (const char* key : {"Left", "space", "a"}) {
        i->SetKeySym(key);
        i->InvokeEvent(vtkCommand::KeyPressEvent);
        check(name == key, "key name");
    }
}

// A script of keys and timers in a real event loop, with VTK or with ForVtk.
struct Log {
    std::vector<std::string> keys;
    int ticks[2] = {0, 0}, once = 0, late = 0;
    double seconds = 0;
};
const int kCodes[] = {VK_LEFT, VK_RIGHT, VK_UP, VK_DOWN, VK_PRIOR, VK_NEXT, VK_HOME, VK_END, VK_SPACE, VK_RETURN, VK_F2, 'A', '1'};
const char* kNames[] = {"Left", "Right", "Up", "Down", "Prior", "Next", "Home", "End", "space", "Return", "F2", "a", "1"};

Log run_loop(vtkRenderWindowInteractor* i, HWND window, bool forvtk) {
    Log log;
    int timers[2] = {0, 0}, once = 0;
    const auto create = [&](int ms, bool repeating) {
        if (forvtk) return repeating ? fv_interactor_create_repeating_timer(i, ms) : fv_interactor_create_one_shot_timer(i, ms);
        return repeating ? i->CreateRepeatingTimer(ms) : i->CreateOneShotTimer(ms);
    };
    const auto destroy = [&](int id) { return forvtk ? fv_interactor_destroy_timer(i, id) : i->DestroyTimer(id); };
    const Action action = [&](vtkRenderWindowInteractor* caller, unsigned long event, int id) {
        check(caller == i, "caller");
        if (event == vtkCommand::KeyPressEvent) {
            const char* name = forvtk ? fv_interactor_get_key_sym(i) : i->GetKeySym();
            log.keys.push_back(name ? name : "(null)");
        } else if (id == once) {
            ++log.once;
        } else if (id == timers[0]) {
            // Stop the first timer in its callback. The second one goes on.
            if (++log.ticks[0] == 5) check(destroy(id) == 1, "destroy in the loop");
            if (log.ticks[0] > 5) ++log.late;
        } else if (id == timers[1]) {
            if (++log.ticks[1] == 15) {
                if (forvtk) fv_interactor_terminate_app(i);
                else i->TerminateApp();
            }
        }
    };
    Observer observer;
    observer.action = action;
    vtkNew<NativeCommand> command;
    command->action = action;
    std::int64_t tags[2];
    for (int k = 0; k < 2; ++k)
        tags[k] = forvtk ? observe(i, k + 1, observer)
                         : static_cast<std::int64_t>(i->AddObserver(k ? vtkCommand::KeyPressEvent : vtkCommand::TimerEvent, command));
    timers[0] = create(20, true);
    timers[1] = create(30, true);
    once = create(40, false);
    check(timers[0] > 0 && timers[1] > timers[0] && once > timers[1], "timers in a window");
    for (int code : kCodes) check(PostMessage(window, WM_KEYDOWN, code, 0) != 0, "post a key");
    const auto start = std::chrono::steady_clock::now();
    if (forvtk) fv_interactor_start(i);
    else i->Start();
    log.seconds = std::chrono::duration<double>(std::chrono::steady_clock::now() - start).count();
    destroy(timers[1]);
    destroy(once);
    for (auto tag : tags) fv_interactor_remove_observer(i, tag);
    check(!forvtk || observer.released == 2, "release after the loop");
    return log;
}

void check_window() {
    auto window = vtkSmartPointer<vtkRenderWindow>::New();
    vtkNew<vtkRenderer> renderer;
    window->AddRenderer(renderer);
    window->SetSize(200, 200);
    auto i = vtkSmartPointer<vtkRenderWindowInteractor>::Take(static_cast<vtkRenderWindowInteractor*>(fv_interactor_new()));
    i->SetRenderWindow(window);
    check(fv_interactor_create_repeating_timer(i, 10) == 0, "timer before the window");
    i->Initialize();
    window->Render();
    const auto hwnd = static_cast<HWND>(window->GetGenericWindowId());
    check(IsWindow(hwnd) != 0, "window");
    std::printf("window visible %d, interactor %s\n", IsWindowVisible(hwnd) != 0, i->GetClassName());
    // The same interactor starts four times, VTK and ForVtk in turn.
    for (int round = 0; round < 4; ++round) {
        const Log log = run_loop(i, hwnd, round % 2 == 1);
        std::printf("%s: keys %zu, ticks %d %d, one-shot %d, %.3f s\n", round % 2 ? "ForVtk" : "VTK   ", log.keys.size(),
                    log.ticks[0], log.ticks[1], log.once, log.seconds);
        check(log.keys == std::vector<std::string>(std::begin(kNames), std::end(kNames)), "key names");
        check(log.ticks[0] >= 5 && log.ticks[1] >= 15 && log.once == 1, "timer events");
        // 15 events of 30 ms. The time can be longer, never clearly shorter.
        check(log.seconds > 0.4, "time of the loop");
        check(round % 2 == 0 || log.late == 0, "event after DestroyTimer");
    }

    // Delete the interactor and the window in a callback, while two timers run.
    vtkWeakPointer<vtkRenderWindowInteractor> weak = i;
    void* raw = i.Get();
    Observer last;
    last.action = [&](vtkRenderWindowInteractor* caller, unsigned long, int) {
        fv_interactor_terminate_app(caller);
        if (!window) return;
        i = nullptr;
        window = nullptr;
        check(weak != nullptr, "interactor deleted in its event loop");
    };
    observe(raw, 1, last);
    fv_interactor_create_repeating_timer(raw, 5);
    fv_interactor_create_repeating_timer(raw, 7);
    fv_interactor_start(raw);
    check(!window, "deleted in the callback");
    check(!weak && last.released == 1, "interactor deleted after the loop");
    Sleep(50); // time for a timer thread that was not stopped
}
}

int main(int argc, char** argv) {
    if (argc > 1 && std::string(argv[1]) == "window") {
        check_window();
    } else {
        check_timers();
        check_callbacks();
        check_deletion();
        check_key_names();
    }
    std::puts("INTERACTOR_NATIVE_PASS");
}
