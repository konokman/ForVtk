// Compares the trackball camera and SetInteractorStyle of ForVtk with VTK.
// Without an argument no window is needed. "window" uses a real window.
#include <vtkCallbackCommand.h>
#include <vtkCamera.h>
#include <vtkCommand.h>
#include <vtkInteractorStyleSwitch.h>
#include <vtkInteractorStyleTrackballCamera.h>
#include <vtkNew.h>
#include <vtkOutputWindow.h>
#include <vtkRenderWindow.h>
#include <vtkRenderWindowInteractor.h>
#include <vtkRenderer.h>
#include <vtkSmartPointer.h>
#include <vtkWeakPointer.h>

#include <windows.h>

#include <array>
#include <cstdio>
#include <cstdlib>
#include <string>

#define API extern "C" __declspec(dllimport)
API void* vtkInteractorStyleTrackballCamera_New();
API void vtkInteractorStyleTrackballCamera_SetMotionFactor(void*, double);
API double vtkInteractorStyleTrackballCamera_GetMotionFactor(void*);
API void fv_interactor_set_interactor_style(void*, void*);

namespace {
void check(bool ok, const char* what) {
    if (ok) return;
    std::printf("FAILED: %s\n", what);
    std::fflush(stdout);
    std::exit(1);
}

// Counts the messages of VTK. Without it Windows shows them in a window.
class Messages : public vtkOutputWindow {
public:
    static Messages* New() { return new Messages; }
    int count = 0;
    void DisplayText(const char* text) override {
        ++count;
        std::printf("%s", text);
    }
};

using Style = vtkSmartPointer<vtkInteractorStyleTrackballCamera>;
Style bridge_style() { return Style::Take(static_cast<vtkInteractorStyleTrackballCamera*>(vtkInteractorStyleTrackballCamera_New())); }
void native_set(vtkRenderWindowInteractor* i, vtkInteractorStyle* s) { i->SetInteractorStyle(s); }
void bridge_set(vtkRenderWindowInteractor* i, vtkInteractorStyle* s) { fv_interactor_set_interactor_style(i, s); }
using Set = void (*)(vtkRenderWindowInteractor*, vtkInteractorStyle*);

void check_objects() {
    Style made = bridge_style();
    vtkNew<vtkInteractorStyleTrackballCamera> plain;
    check(std::string(made->GetClassName()) == "vtkInteractorStyleTrackballCamera", "class");
    check(vtkInteractorStyleTrackballCamera_GetMotionFactor(made) == plain->GetMotionFactor(), "default factor");
    for (double value : {0.0, -3.5, 1e300}) {
        vtkInteractorStyleTrackballCamera_SetMotionFactor(made, value);
        plain->SetMotionFactor(value);
        check(made->GetMotionFactor() == plain->GetMotionFactor(), "factor");
        check(vtkInteractorStyleTrackballCamera_GetMotionFactor(made) == value, "factor of the bridge");
    }
    vtkInteractorStyleTrackballCamera_SetMotionFactor(nullptr, 1);
    check(vtkInteractorStyleTrackballCamera_GetMotionFactor(nullptr) == 0, "factor without an object");

    vtkNew<vtkRenderWindowInteractor> i;
    auto* first = i->GetInteractorStyle();
    fv_interactor_set_interactor_style(i, nullptr);
    fv_interactor_set_interactor_style(nullptr, made);
    check(i->GetInteractorStyle() == first && !made->GetInteractor(), "calls without an object");
    bridge_set(i, made);
    check(i->GetInteractorStyle() == made && made->GetInteractor() == i, "style");

    // A second interactor. VTK leaves the style registered in the first one, which
    // then takes it away from the second one. ForVtk removes it there.
    for (Set set : {native_set, bridge_set}) {
        vtkNew<vtkRenderWindowInteractor> a, b;
        vtkNew<vtkInteractorStyleTrackballCamera> shared, next;
        set(a, shared);
        set(b, shared);
        check(shared->GetInteractor() == b, "second interactor");
        check((a->GetInteractorStyle() == shared) == (set == native_set), "first interactor");
        set(a, next);
        check((shared->GetInteractor() == b) == (set == bridge_set), "style of the second interactor");
        check(b->GetInteractorStyle() == shared && next->GetInteractor() == a, "styles");
    }

    // Both orders of deletion
    vtkWeakPointer<vtkInteractorStyle> weak;
    {
        vtkNew<vtkRenderWindowInteractor> owner;
        Style style = bridge_style();
        weak = style;
        bridge_set(owner, style);
        style = nullptr;
        check(weak != nullptr, "the interactor keeps the style");
        bridge_set(owner, made);
        check(!weak, "the old style is deleted");
        check(made->GetInteractor() == owner && !i->GetInteractorStyle(), "moved style");
        style = bridge_style();
        weak = style;
        bridge_set(owner, style);
    }
    check(!weak && !made->GetInteractor(), "deleted with the interactor");
}

using View = std::array<double, 10>;
struct Scene {
    vtkNew<vtkRenderWindow> window;
    vtkNew<vtkRenderer> renderer;
    vtkSmartPointer<vtkRenderWindowInteractor> i = vtkSmartPointer<vtkRenderWindowInteractor>::New();
    HWND hwnd = nullptr;
    Scene() {
        window->AddRenderer(renderer);
        window->SetPosition(60, 40);
        window->SetSize(400, 300);
        i->SetRenderWindow(window);
        i->Initialize();
        window->Render();
        hwnd = static_cast<HWND>(window->GetGenericWindowId());
        check(IsWindow(hwnd) != 0, "window");
        Reset();
    }
    void Send(UINT message, int x, int y, WPARAM keys = 0) { SendMessage(hwnd, message, keys, MAKELPARAM(x, y)); }
    void Reset() {
        auto* c = renderer->GetActiveCamera();
        c->SetPosition(0, 0, 5);
        c->SetFocalPoint(0, 0, 0);
        c->SetViewUp(0, 1, 0);
    }
    View Now() {
        auto* c = renderer->GetActiveCamera();
        View v;
        c->GetPosition(&v[0]);
        c->GetFocalPoint(&v[3]);
        c->GetViewUp(&v[6]);
        v[9] = c->GetDistance();
        return v;
    }
    View Drag(UINT down, WPARAM keys) {
        Reset();
        const UINT up = down == WM_LBUTTONDOWN ? WM_LBUTTONUP : down == WM_MBUTTONDOWN ? WM_MBUTTONUP : WM_RBUTTONUP;
        Send(down, 150, 120, keys);
        for (int k = 1; k < 5; ++k) Send(WM_MOUSEMOVE, 150 + 11 * k, 120 + 7 * k, keys);
        Send(up, 194, 148, keys);
        return Now();
    }
    View Wheel(int delta) {
        Reset();
        POINT p{150, 120};
        ClientToScreen(hwnd, &p);
        SendMessage(hwnd, WM_MOUSEWHEEL, MAKEWPARAM(0, delta), MAKELPARAM(p.x, p.y));
        return Now();
    }
};

void check_camera() {
    Scene s;
    const View start = s.Now();
    struct Drag { const char* name; UINT down; WPARAM keys; };
    const Drag drags[] = {{"rotate", WM_LBUTTONDOWN, 0}, {"pan", WM_LBUTTONDOWN, MK_SHIFT}, {"spin", WM_LBUTTONDOWN, MK_CONTROL},
        {"dolly", WM_LBUTTONDOWN, MK_SHIFT | MK_CONTROL}, {"pan (m)", WM_MBUTTONDOWN, 0}, {"dolly (r)", WM_RBUTTONDOWN, 0}};
    for (double factor : {10.0, 4.0}) {
        vtkNew<vtkInteractorStyleTrackballCamera> plain;
        plain->SetMotionFactor(factor);
        Style made = bridge_style();
        vtkInteractorStyleTrackballCamera_SetMotionFactor(made, factor);
        for (const auto& d : drags) {
            native_set(s.i, plain);
            const View want = s.Drag(d.down, d.keys);
            check(want != start, "the camera moves");
            bridge_set(s.i, made);
            check(s.Drag(d.down, d.keys) == want, d.name);
        }
        for (int delta : {120, -120}) {
            native_set(s.i, plain);
            const View want = s.Wheel(delta);
            check(want != start, "the wheel moves the camera");
            bridge_set(s.i, made);
            check(s.Wheel(delta) == want, "wheel");
        }
    }
}

// A new style in the middle of a drag of the old one.
void check_change(Set set, bool ends) {
    const UINT downs[] = {WM_LBUTTONDOWN, WM_MBUTTONDOWN, WM_RBUTTONDOWN};
    for (UINT down : downs) {
        Scene s;
        Style old = Style::New(), next = Style::New();
        s.i->SetInteractorStyle(old);
        s.Send(down, 150, 120);
        check(old->GetState() != VTKIS_NONE, "drag");
        set(s.i, next);
        check((old->GetState() == VTKIS_NONE) == ends, "state of the old style");
        check((s.window->GetDesiredUpdateRate() < s.i->GetDesiredUpdateRate()) == ends, "update rate");
        const View before = s.Now();
        s.Send(WM_MOUSEMOVE, 190, 150);
        check(s.Now() == before, "the new style has no drag");
        // The old style comes back while no button is down.
        set(s.i, old);
        s.Send(WM_MOUSEMOVE, 220, 170);
        check((s.Now() == before) == ends, "the old style goes on");
    }

    // The default style turns the camera with a timer.
    Scene s;
    auto* styles = vtkInteractorStyleSwitch::SafeDownCast(s.i->GetInteractorStyle());
    check(styles != nullptr, "default style");
    int created = 0;
    vtkNew<vtkCallbackCommand> command;
    command->SetClientData(&created);
    command->SetCallback([](vtkObject*, unsigned long, void* data, void*) { ++*static_cast<int*>(data); });
    s.i->AddObserver(vtkCommand::TimerEvent, command);
    const int own = s.i->CreateRepeatingTimer(100000);
    s.Send(WM_LBUTTONDOWN, 150, 120);
    const int drag = own + 1; // VTK counts the timers
    check(s.i->GetTimerDuration(drag) > 0, "timer of the drag");
    Style next = Style::New();
    set(s.i, next);
    check((s.i->GetTimerDuration(drag) == 0) == ends, "timer of the old style");
    check(s.i->GetTimerDuration(own) == 100000, "timer of the program");
    s.i->DestroyTimer(drag);
    s.i->DestroyTimer(own);
}
}

int main(int argc, char** argv) {
    vtkNew<Messages> messages;
    vtkOutputWindow::SetInstance(messages);
    if (argc > 1 && std::string(argv[1]) == "window") {
        check_camera();
        check_change(native_set, false); // shows the reason for the code in the bridge
        check_change(bridge_set, true);
    } else {
        check_objects();
    }
    vtkOutputWindow::SetInstance(nullptr);
    check(messages->count == 0, "messages of VTK");
    std::printf("STYLE_NATIVE_PASS\n");
}
