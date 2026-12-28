// Compares the window size, mouse events and observers of ForVtk with VTK.
// Without an argument no window is needed. "window" uses a real window.
// "dpi" with unaware, system or monitor sets how Windows scales the process.
#include <vtkCamera.h>
#include <vtkCommand.h>
#include <vtkGenericRenderWindowInteractor.h>
#include <vtkImageData.h>
#include <vtkInteractorStyleTrackballCamera.h>
#include <vtkNew.h>
#include <vtkOutputWindow.h>
#include <vtkRenderWindow.h>
#include <vtkRenderWindowInteractor.h>
#include <vtkRenderer.h>
#include <vtkSmartPointer.h>
#include <vtkWeakPointer.h>
#include <vtkWindowToImageFilter.h>

#include <windows.h>

#include <array>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <functional>
#include <limits>
#include <random>
#include <string>
#include <vector>

#define API extern "C" __declspec(dllimport)
using Callback = void (*)(void*, int, int, void*);
using Release = void (*)(void*);
API std::int64_t fv_interactor_add_observer(void*, int, Callback, Release, void*);
API std::int64_t fv_interactor_add_event_observer(void*, int, float, int, Callback, Release, void*);
API void fv_interactor_abort_event();
API void fv_interactor_remove_observer(void*, std::int64_t);
API void fv_interactor_get_event_position(void*, int*);
API int fv_interactor_get_shift_key(void*);
API int fv_interactor_get_control_key(void*);
API int fv_interactor_get_alt_key(void*);
API int fv_interactor_get_repeat_count(void*);
API void vtkRenderWindow_GetSize(void*, int*);
API std::int64_t fv_pick_add_left(void*, void (*)(int, int, void*), void*);

namespace {
void check(bool ok, const char* what) {
    if (ok) return;
    std::printf("FAILED: %s\n", what);
    std::fflush(stdout);
    std::exit(1);
}

// The numbers of ForVtk are 1, 2, ... in this order.
const unsigned long kEvents[] = {
    vtkCommand::TimerEvent, vtkCommand::KeyPressEvent, vtkCommand::ConfigureEvent, vtkCommand::MouseMoveEvent,
    vtkCommand::LeftButtonPressEvent, vtkCommand::LeftButtonReleaseEvent, vtkCommand::MiddleButtonPressEvent,
    vtkCommand::MiddleButtonReleaseEvent, vtkCommand::RightButtonPressEvent, vtkCommand::RightButtonReleaseEvent,
    vtkCommand::MouseWheelForwardEvent, vtkCommand::MouseWheelBackwardEvent};
const int kCount = 12;
enum { Configure = 3, Move = 4, LeftPress = 5, LeftRelease = 6, Wheel = 11 };

using Pair = std::array<int, 2>;
using Action = std::function<void(vtkRenderWindowInteractor*, int)>;

// It must live longer than the interactor: VTK calls Free when it deletes the command.
struct Observer {
    Action action;
    int released = 0;
    static void Call(void* caller, int event, int, void* context) {
        Action action = static_cast<Observer*>(context)->action; // the action can remove the observer
        action(static_cast<vtkRenderWindowInteractor*>(caller), event);
    }
    static void Free(void* context) { ++static_cast<Observer*>(context)->released; }
};
std::int64_t observe(void* i, int event, Observer& observer, float priority = 0, bool passive = false) {
    return fv_interactor_add_event_observer(i, event, priority, passive, Observer::Call, Observer::Free, &observer);
}

class NativeCommand : public vtkCommand {
public:
    static NativeCommand* New() { return new NativeCommand; }
    std::function<bool(unsigned long)> action; // true aborts the event
    void Execute(vtkObject*, unsigned long event, void*) override {
        if (action(event)) this->AbortFlagOn();
    }
};

// Counts the messages of VTK. Without it Windows shows them in a window.
class Messages : public vtkOutputWindow {
public:
    static Messages* New() { return new Messages; }
    int count = 0;
    void DisplayText(const char*) override { ++count; }
};

// Lets the test give the focus to a command.
class FocusInteractor : public vtkGenericRenderWindowInteractor {
public:
    static FocusInteractor* New() {
        auto* i = new FocusInteractor;
        i->InitializeObjectBase();
        return i;
    }
    using vtkRenderWindowInteractor::GrabFocus;
};

Pair position(void* i) {
    Pair p{-1, -1};
    fv_interactor_get_event_position(i, p.data());
    return p;
}

void check_events() {
    std::vector<int> seen;
    Observer all;
    vtkNew<vtkGenericRenderWindowInteractor> i;
    all.action = [&](vtkRenderWindowInteractor* caller, int event) {
        check(caller == i, "caller");
        seen.push_back(event);
    };
    for (int n = 1; n <= kCount; ++n) check(observe(i, n, all) > 0, "observer");
    int id = 1;
    for (int n = 2; n <= kCount; ++n) {
        i->InvokeEvent(kEvents[n - 1], &id);
        check(seen == std::vector<int>({n}), "number of the event");
        seen.clear();
    }
    for (auto event : {vtkCommand::ExposeEvent, vtkCommand::KeyReleaseEvent, vtkCommand::WindowResizeEvent, vtkCommand::EnterEvent})
        i->InvokeEvent(event);
    check(seen.empty(), "other events");

    Observer refused;
    const float nan = std::numeric_limits<float>::quiet_NaN();
    check(observe(nullptr, 1, refused) == 0 && observe(i, 0, refused) == 0 && observe(i, kCount + 1, refused) == 0 &&
              observe(i, 1, refused, nan) == 0 &&
              fv_interactor_add_event_observer(i, 1, 0, 0, nullptr, Observer::Free, &refused) == 0 &&
              fv_interactor_add_observer(i, Configure, Observer::Call, Observer::Free, &refused) == 0 && refused.released == 0,
          "refused observers");

    int size[2] = {5, 5};
    vtkRenderWindow_GetSize(nullptr, size);
    check(size[0] == 0 && size[1] == 0 && position(nullptr) == Pair({0, 0}), "calls without an object");
    vtkRenderWindow_GetSize(nullptr, nullptr);
    fv_interactor_get_event_position(i, nullptr);
    check(!fv_interactor_get_shift_key(nullptr) && !fv_interactor_get_control_key(nullptr) &&
              !fv_interactor_get_alt_key(nullptr) && !fv_interactor_get_repeat_count(nullptr), "keys without an object");
    fv_interactor_abort_event(); // no event runs
    for (int k = 0; k < 16; ++k) {
        i->SetEventInformation(10 * k - 30, 7 - k, k & 1, k & 2, 0, k & 4 ? 1 : 0);
        i->SetAltKey(k & 8);
        check(position(i) == Pair({10 * k - 30, 7 - k}) && fv_interactor_get_control_key(i) == (k & 1) &&
                  fv_interactor_get_shift_key(i) == (k >> 1 & 1) && fv_interactor_get_repeat_count(i) == (k >> 2 & 1) &&
                  fv_interactor_get_alt_key(i) == (k >> 3), "event information");
    }
}

// Random observers with priorities, passive and aborting ones, and a command that
// has the focus as the camera control has it in a drag. The order of the calls and
// the result of the event must be the same with commands of VTK and with ForVtk.
void check_order() {
    std::mt19937 random(20261227);
    const auto pick = [&](int n) { return static_cast<int>(random() % static_cast<unsigned>(n)); };
    int aborted = 0, focused = 0, passive_calls = 0;
    for (int round = 0; round < 500; ++round) {
        struct Item { float priority; bool passive, abort; };
        std::vector<Item> items(1 + pick(6));
        for (auto& x : items) x = {static_cast<float>(pick(4) - 1), pick(3) == 0, pick(4) == 0};
        const int focus = pick(3); // 0: no focus, 1: focus, 2: focus with abort
        std::vector<int> calls[2];
        int result[2];
        for (int side = 0; side < 2; ++side) {
            std::vector<Observer> observers(items.size());
            vtkNew<FocusInteractor> i;
            i->SetInteractorStyle(nullptr);
            vtkNew<NativeCommand> style;
            style->action = [&](unsigned long) { calls[side].push_back(-1); return focus == 2; };
            i->AddObserver(vtkCommand::MouseMoveEvent, style);
            if (focus) i->GrabFocus(style);
            for (int k = 0; k < static_cast<int>(items.size()); ++k) {
                if (side == 0) {
                    vtkNew<NativeCommand> command;
                    command->SetPassiveObserver(items[k].passive);
                    command->action = [&, k](unsigned long) { calls[0].push_back(k); return items[k].abort; };
                    i->AddObserver(vtkCommand::MouseMoveEvent, command, items[k].priority);
                } else {
                    observers[k].action = [&, k](vtkRenderWindowInteractor*, int) {
                        calls[1].push_back(k);
                        if (items[k].abort) fv_interactor_abort_event();
                    };
                    observe(i, Move, observers[k], items[k].priority, items[k].passive);
                }
            }
            result[side] = i->InvokeEvent(vtkCommand::MouseMoveEvent);
        }
        check(calls[0] == calls[1] && result[0] == result[1], "order of the observers");
        aborted += result[1];
        focused += focus != 0;
        for (int k : calls[1]) passive_calls += k >= 0 && items[k].passive;
    }
    std::printf("order: 500 cases, %d aborted, %d with focus, %d passive calls\n", aborted, focused, passive_calls);
    check(aborted > 50 && focused > 200 && passive_calls > 200, "cases");
}

void check_callbacks() {
    vtkNew<Messages> messages;
    vtkOutputWindow::SetInstance(messages);
    // Each call of an observer has its own abort flag, also in nested events.
    for (int which = 0; which < 4; ++which) {
        int depth = 0, later = 0, inner = -1;
        Observer nested, last;
        vtkNew<vtkGenericRenderWindowInteractor> i;
        i->SetInteractorStyle(nullptr);
        nested.action = [&](vtkRenderWindowInteractor* caller, int) {
            const bool outer = depth++ == 0;
            if (outer) inner = caller->InvokeEvent(vtkCommand::MouseMoveEvent);
            if (which & (outer ? 1 : 2)) fv_interactor_abort_event();
            --depth;
        };
        last.action = [&](vtkRenderWindowInteractor*, int) { ++later; };
        observe(i, Move, nested, 1);
        observe(i, Move, last);
        const int outer = i->InvokeEvent(vtkCommand::MouseMoveEvent);
        check(outer == (which & 1) && inner == which >> 1 && later == 2 - outer - inner, "abort in nested events");
        check(i->InvokeEvent(vtkCommand::MouseMoveEvent) == (which & 1), "the next event");
    }
    // The left press observer of older programs takes every press. A passive
    // observer still gets it, a normal one does not.
    {
        int old = 0, seen = 0, lost = 0;
        Observer passive, normal;
        vtkNew<vtkGenericRenderWindowInteractor> i;
        passive.action = [&](vtkRenderWindowInteractor*, int) { ++seen; };
        normal.action = [&](vtkRenderWindowInteractor*, int) { ++lost; };
        fv_pick_add_left(i, [](int x, int y, void* n) { *static_cast<int*>(n) += x == 12 && y == 34; }, &old);
        observe(i, LeftPress, passive, 0, true);
        observe(i, LeftPress, normal);
        i->SetEventPosition(12, 34);
        check(i->InvokeEvent(vtkCommand::LeftButtonPressEvent) == 1 && old == 1 && seen == 1 && lost == 0, "left press observer");
    }
    check(messages->count == 0, "messages");

    // A callback removes itself and adds another observer, or deletes the interactor.
    for (bool passive : {false, true}) {
        Observer once, other, added;
        {
            vtkNew<vtkGenericRenderWindowInteractor> i;
            i->SetInteractorStyle(nullptr);
            int calls = 0, others = 0, adds = 0;
            std::int64_t tag = 0;
            once.action = [&](vtkRenderWindowInteractor* caller, int) {
                ++calls;
                fv_interactor_remove_observer(caller, tag);
                check(once.released == 0, "released while it runs");
                observe(caller, Move, added);
            };
            other.action = [&](vtkRenderWindowInteractor*, int) { ++others; };
            added.action = [&](vtkRenderWindowInteractor*, int) { ++adds; };
            tag = observe(i, Move, once, 1, passive);
            observe(i, Move, other, 0, passive);
            messages->count = 0;
            i->InvokeEvent(vtkCommand::MouseMoveEvent);
            check(calls == 1 && others == 1 && adds == 0 && once.released == 1, "removal in the callback");
            // VTK does not like this in a passive observer and says so.
            check((messages->count > 0) == passive, "warning of VTK");
            i->InvokeEvent(vtkCommand::MouseMoveEvent);
            check(calls == 1 && others == 2 && adds == 1, "after the removal");
        }
        check(other.released == 1 && added.released == 1, "release with the interactor");
    }
    vtkOutputWindow::SetInstance(nullptr);
}

// A window with a red left and a green right half and the trackball camera.
struct Scene {
    vtkNew<vtkRenderWindow> window;
    vtkNew<vtkRenderer> left, right;
    vtkSmartPointer<vtkRenderWindowInteractor> i;
    HWND hwnd = nullptr;
    Scene() {
        left->SetViewport(0, 0, 0.5, 1);
        right->SetViewport(0.5, 0, 1, 1);
        left->SetBackground(1, 0, 0);
        right->SetBackground(0, 1, 0);
        window->AddRenderer(left);
        window->AddRenderer(right);
        window->SetPosition(60, 40);
        window->SetSize(400, 300);
        i = vtkSmartPointer<vtkRenderWindowInteractor>::New();
        i->SetRenderWindow(window);
        vtkNew<vtkInteractorStyleTrackballCamera> style;
        i->SetInteractorStyle(style);
        i->Initialize();
        window->Render();
        hwnd = static_cast<HWND>(window->GetGenericWindowId());
        check(IsWindow(hwnd) != 0, "window");
    }
    // Windows calls the window function before SendMessage returns, so the real
    // mouse cannot disturb the test. y goes down, as in Windows.
    void Send(UINT message, int x, int y, WPARAM keys = 0) { SendMessage(hwnd, message, keys, MAKELPARAM(x, y)); }
    void SendWheel(int x, int y, int delta) {
        POINT p{x, y};
        ClientToScreen(hwnd, &p);
        SendMessage(hwnd, WM_MOUSEWHEEL, MAKEWPARAM(0, delta), MAKELPARAM(p.x, p.y));
    }
    Pair Client() {
        RECT r;
        GetClientRect(hwnd, &r);
        return {static_cast<int>(r.right), static_cast<int>(r.bottom)};
    }
};
Pair size_of(vtkRenderWindow* window) {
    Pair s{-1, -1};
    vtkRenderWindow_GetSize(window, s.data());
    return s;
}

void check_size() {
    int events = 0;
    Pair in_event{-1, -1};
    Observer observer, press;
    Scene s;
    observer.action = [&](vtkRenderWindowInteractor* caller, int event) {
        check(caller == s.i && event == Configure, "size event");
        ++events;
        in_event = size_of(s.window);
    };
    Pair clicked{-1, -1};
    press.action = [&](vtkRenderWindowInteractor* caller, int) { clicked = position(caller); };
    observe(s.i, Configure, observer);
    observe(s.i, LeftPress, press, 1);

    const auto resize = [&](int w, int h) { // the outer size, as a user does it with the frame
        SetWindowPos(s.hwnd, nullptr, 0, 0, w, h, SWP_NOMOVE | SWP_NOZORDER | SWP_NOACTIVATE);
    };
    struct Step { const char* name; std::function<void()> run; };
    const std::vector<Step> steps = {
        {"start", [] {}},
        {"larger", [&] { resize(900, 640); }},
        {"smaller", [&] { resize(320, 260); }},
        {"SetSize", [&] { s.window->SetSize(500, 350); }},
        {"maximized", [&] { ShowWindow(s.hwnd, SW_MAXIMIZE); }},
        {"minimized", [&] { ShowWindow(s.hwnd, SW_SHOWMINNOACTIVE); }},
        {"restored", [&] { ShowWindow(s.hwnd, SW_SHOWNOACTIVATE); }},
        {"normal", [&] { ShowWindow(s.hwnd, SW_SHOWNORMAL); }},
        {"tiny", [&] { resize(1, 1); }},
        {"last", [&] { resize(701, 503); }}};
    Pair before = size_of(s.window);
    for (const auto& step : steps) {
        events = 0;
        step.run();
        const Pair now = size_of(s.window), native{s.window->GetSize()[0], s.window->GetSize()[1]};
        std::printf("%-10s %4d x %-4d events %d\n", step.name, now[0], now[1], events);
        std::fflush(stdout);
        check(now == native && now == s.Client(), "size of the drawing area");
        check(now == Pair({s.i->GetSize()[0], s.i->GetSize()[1]}), "size of the interactor");
        check(now == before || events > 0, "no size event");
        check(events == 0 || in_event == now, "size in the event");
        if (std::string(step.name) == "SetSize") check(now == Pair({500, 350}), "requested size");
        if (std::string(step.name) == "minimized") check(IsIconic(s.hwnd) && now == Pair({0, 0}), "minimized window");
        before = now;
        if (now[0] < 8 || now[1] < 8) continue;

        // The image has this size, and the position of a click is the pixel there.
        s.window->Render();
        vtkNew<vtkWindowToImageFilter> image;
        image->SetInput(s.window);
        image->ReadFrontBufferOff();
        image->Update();
        const int* d = image->GetOutput()->GetDimensions();
        check(d[0] == now[0] && d[1] == now[1], "size of the image");
        for (int x : {0, now[0] / 2 - 2, now[0] / 2 + 2, now[0] - 1})
            for (int y : {0, now[1] / 3, now[1] - 1}) {
                s.Send(WM_LBUTTONDOWN, x, y, MK_LBUTTON);
                s.Send(WM_LBUTTONUP, x, y);
                check(clicked == Pair({x, now[1] - 1 - y}), "position of a click");
                const auto* p = static_cast<unsigned char*>(image->GetOutput()->GetScalarPointer(clicked[0], clicked[1], 0));
                check(x < now[0] / 2 ? p[0] > 200 && p[1] < 50 : p[0] < 50 && p[1] > 200, "color at the click");
            }
    }

    vtkNew<vtkRenderWindow> hidden;
    hidden->SetOffScreenRendering(1);
    hidden->SetSize(123, 45);
    check(size_of(hidden) == Pair({123, 45}), "size without a window");
}

using View = std::array<double, 10>;
View view_of(Scene& s) {
    auto* c = s.left->GetActiveCamera();
    View v;
    c->GetPosition(&v[0]);
    c->GetFocalPoint(&v[3]);
    c->GetViewUp(&v[6]);
    v[9] = c->GetViewAngle();
    return v;
}
void reset(Scene& s) {
    auto* c = s.left->GetActiveCamera();
    c->SetPosition(0, 0, 5);
    c->SetFocalPoint(0, 0, 0);
    c->SetViewUp(0, 1, 0);
    c->SetViewAngle(30);
}

struct Seen {
    int event;
    Pair at;
    int keys;
    bool operator==(const Seen& o) const { return event == o.event && at == o.at && keys == o.keys; }
};

void check_mouse() {
    Scene s;
    struct Gesture { const char* name; UINT down, move_keys, up; WPARAM keys; int first, last; };
    const Gesture gestures[] = {
        {"rotate", WM_LBUTTONDOWN, MK_LBUTTON, WM_LBUTTONUP, 0, 5, 6},
        {"pan", WM_LBUTTONDOWN, MK_LBUTTON, WM_LBUTTONUP, MK_SHIFT, 5, 6},
        {"spin", WM_LBUTTONDOWN, MK_LBUTTON, WM_LBUTTONUP, MK_CONTROL, 5, 6},
        {"dolly", WM_LBUTTONDOWN, MK_LBUTTON, WM_LBUTTONUP, MK_CONTROL | MK_SHIFT, 5, 6},
        {"pan (m)", WM_MBUTTONDOWN, MK_MBUTTON, WM_MBUTTONUP, 0, 7, 8},
        {"dolly (r)", WM_RBUTTONDOWN, MK_RBUTTON, WM_RBUTTONUP, 0, 9, 10},
        {"wheel", 0, 0, 0, 0, 11, 12}};
    const int h = s.Client()[1];
    const Pair path[] = {{60, 80}, {75, 90}, {90, 120}, {140, 150}, {-10, 160}}; // the last one is outside
    const auto run = [&](const Gesture& g) {
        reset(s);
        if (!g.down) {
            for (int k = 0; k < 3; ++k) s.SendWheel(60, 80, 120);
            s.SendWheel(60, 80, -120);
        } else {
            s.Send(g.down, path[0][0], path[0][1], g.keys | g.move_keys);
            for (int k = 1; k < 5; ++k) s.Send(WM_MOUSEMOVE, path[k][0], path[k][1], g.keys | g.move_keys);
            s.Send(g.up, path[4][0], path[4][1], g.keys);
        }
        return view_of(s);
    };
    reset(s);
    const View start = view_of(s);
    for (const auto& g : gestures) {
        const View plain = run(g);
        check(plain != start, "the camera moves");
        std::vector<Seen> want;
        const int keys = (g.keys & MK_SHIFT ? 1 : 0) | (g.keys & MK_CONTROL ? 2 : 0);
        if (!g.down) want = {{11, {60, h - 81}, 0}, {11, {60, h - 81}, 0}, {11, {60, h - 81}, 0}, {12, {60, h - 81}, 0}};
        else {
            want.push_back({g.first, {path[0][0], h - 1 - path[0][1]}, keys});
            for (int k = 1; k < 5; ++k) want.push_back({Move, {path[k][0], h - 1 - path[k][1]}, keys});
            want.push_back({g.last, {path[4][0], h - 1 - path[4][1]}, keys});
        }
        // 0: passive, 1: normal, 2: priority 1, 3: takes everything, 4: takes the first event only
        for (int kind = 0; kind < 5; ++kind) {
            std::vector<Seen> seen;
            Observer observer;
            observer.action = [&](vtkRenderWindowInteractor* c, int event) {
                seen.push_back({event, position(c), fv_interactor_get_shift_key(c) | fv_interactor_get_control_key(c) << 1});
                if (kind == 3 || (kind == 4 && event == g.first)) fv_interactor_abort_event();
            };
            std::vector<std::int64_t> tags;
            for (int n = Move; n <= kCount; ++n) tags.push_back(observe(s.i, n, observer, kind < 2 ? 0.f : 1.f, kind == 0));
            const View view = run(g);
            for (auto tag : tags) fv_interactor_remove_observer(s.i, tag);
            check(observer.released == static_cast<int>(tags.size()), "release");
            if (kind < 3) check(view == plain, "an observer changed the camera");
            if (kind == 3) check(view == start, "the camera moved with a consumed event");
            if (kind == 4 && g.down) check(view == start, "the camera moved after a consumed press");
            if (kind == 0 || kind > 2) check(seen == want, "events of the observer");
            // VTK gives the moves and the release only to the camera while it moves.
            else if (g.down) check(seen == std::vector<Seen>({want[0]}), "events in a camera drag");
        }
        check(run(g) == plain, "after the observers");
        std::printf("%-10s %zu events\n", g.name, want.size());
    }

    // Second press of a double click, and a move without a button
    int repeats = 0, presses = 0, moves = 0;
    Observer click, move;
    click.action = [&](vtkRenderWindowInteractor* c, int) { ++presses; repeats += fv_interactor_get_repeat_count(c); };
    move.action = [&](vtkRenderWindowInteractor*, int) { ++moves; };
    observe(s.i, LeftPress, click, 1);
    observe(s.i, Move, move);
    s.Send(WM_LBUTTONDOWN, 50, 50, MK_LBUTTON);
    s.Send(WM_LBUTTONUP, 50, 50);
    check(presses == 1 && repeats == 0, "first click");
    s.Send(WM_LBUTTONDBLCLK, 50, 50, MK_LBUTTON);
    s.Send(WM_LBUTTONUP, 50, 50);
    check(presses == 2 && repeats == 1, "double click");
    s.Send(WM_MOUSEMOVE, 55, 55);
    check(moves == 1, "move without a button");
    reset(s);

    // The same through the message queue and Start
    int drags = 0;
    Observer passive, release;
    passive.action = [&](vtkRenderWindowInteractor*, int) { ++drags; };
    release.action = [&](vtkRenderWindowInteractor* c, int) { c->TerminateApp(); };
    observe(s.i, Move, passive, 0, true);
    observe(s.i, LeftRelease, release, 0, true);
    // Different positions: Windows can join moves.
    PostMessage(s.hwnd, WM_LBUTTONDOWN, MK_LBUTTON, MAKELPARAM(60, 80));
    PostMessage(s.hwnd, WM_MOUSEMOVE, MK_LBUTTON, MAKELPARAM(90, 95));
    PostMessage(s.hwnd, WM_MOUSEMOVE, MK_LBUTTON, MAKELPARAM(120, 130));
    PostMessage(s.hwnd, WM_LBUTTONUP, 0, MAKELPARAM(120, 130));
    s.i->Start();
    check(drags >= 2 && view_of(s) != start, "drag in the event loop");

    // Delete the interactor and the window in a passive callback.
    vtkWeakPointer<vtkRenderWindowInteractor> weak = s.i;
    Observer last;
    last.action = [&](vtkRenderWindowInteractor*, int) {
        s.window->SetInteractor(nullptr);
        s.i = nullptr;
        check(weak != nullptr, "interactor deleted in its event");
    };
    observe(s.i, Wheel, last, 0, true);
    s.SendWheel(60, 80, 120);
    check(!weak && last.released == 1 && passive.released == 1, "deleted after the event");
}

void set_dpi(const std::string& mode) {
    const auto context = mode == "monitor" ? DPI_AWARENESS_CONTEXT_PER_MONITOR_AWARE_V2
                         : mode == "system" ? DPI_AWARENESS_CONTEXT_SYSTEM_AWARE : DPI_AWARENESS_CONTEXT_UNAWARE;
    check(SetProcessDpiAwarenessContext(context) != 0, "DPI mode of the process");
    Scene s;
    std::printf("dpi %s: window %u, system %u, VTK %d, GetSize %d x %d, screen %d x %d\n", mode.c_str(), GetDpiForWindow(s.hwnd),
                GetDpiForSystem(), s.window->GetDPI(), size_of(s.window)[0], size_of(s.window)[1],
                GetSystemMetrics(SM_CXSCREEN), GetSystemMetrics(SM_CYSCREEN));
    check(size_of(s.window) == Pair({400, 300}), "SetSize and GetSize");
}
}

int main(int argc, char** argv) {
    const std::string mode = argc > 1 ? argv[1] : "";
    if (mode == "window") {
        check_size();
        check_mouse();
    } else if (mode == "dpi" && argc > 2) {
        set_dpi(argv[2]);
        check_size();
    } else {
        check_events();
        check_order();
        check_callbacks();
    }
    std::puts("MOUSE_NATIVE_PASS");
}
