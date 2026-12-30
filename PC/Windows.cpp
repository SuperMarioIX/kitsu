#include "Renderer.h"
#include "Drawing.h"

struct Audio {
    ComPtr<IXAudio2> engine;
    IXAudio2MasteringVoice *master = nullptr;
    IXAudio2SourceVoice *music = nullptr;
    IXAudio2SourceVoice *voices[20]{};
    static constexpr int effectCount = 14;
    vector<char> samples[effectCount + 1];
    bool playing = false;

    void play(IXAudio2SourceVoice *&voice, int index, float volume, bool loop) {
        auto &wav = samples[index];
        if (wav.size() < 44)
            return;
        if (!voice) {
            WAVEFORMATEX fmt{};
            memcpy(&fmt, wav.data() + 20, 16);
            if (FAILED(engine->CreateSourceVoice(&voice, &fmt)))
                return;
        }
        XAUDIO2_BUFFER b{};
        b.Flags = XAUDIO2_END_OF_STREAM;
        b.pAudioData = reinterpret_cast<BYTE *>(wav.data() + 44);
        b.AudioBytes = UINT32(wav.size() - 44);
        b.LoopCount = loop ? XAUDIO2_LOOP_INFINITE : 0;
        voice->SetVolume(volume);
        voice->SubmitSourceBuffer(&b);
        voice->Start();
    }
    void init() {
        if (FAILED(XAudio2Create(&engine, 0, XAUDIO2_DEFAULT_PROCESSOR)) ||
            FAILED(engine->CreateMasteringVoice(&master)))
            return;
        for (int i = 0; i < effectCount; i++)
            samples[i] = readFile("fx" + to_string(i) + ".wav");
        samples[effectCount] = readFile("Kitsu.wav");
    }
    void update(int n, float volume) {
        if (!master)
            return;
        if (n < 0) {
            if (!music && volume > 0)
                play(music, effectCount, volume, true);
            if (!music)
                return;
            if (volume > 0) {
                music->SetVolume(volume);
                if (!playing)
                    music->Start();
            } else if (playing)
                music->Stop();
            playing = volume > 0;
        } else if (n < effectCount) {
            for (auto &voice : voices) {
                XAUDIO2_VOICE_STATE state{};
                if (voice)
                    voice->GetState(&state, XAUDIO2_VOICE_NOSAMPLESPLAYED);
                if (state.BuffersQueued == 0) {
                    play(voice, n, volume, false);
                    break;
                }
            }
        }
    }
    void close() {
        for (auto *voice : voices)
            if (voice)
                voice->DestroyVoice();
        if (music)
            music->DestroyVoice();
        if (master)
            master->DestroyVoice();
        engine.Reset();
    }
} sound;

deque<KEvent> events;
bool locked = false;
int keyCode(WPARAM key) {
    // The shared Arena action table uses the original physical key identifiers.
    static const int letters[] = {0,  11, 8,  2,  14, 3, 5,  4,  34, 38, 40, 37, 46,
                                  45, 31, 35, 12, 15, 1, 17, 32, 9,  13, 7,  16, 6};
    static const int numbers[] = {29, 18, 19, 20, 21, 23, 22, 26, 28, 25};
    if (key >= 'A' && key <= 'Z')
        return letters[key - 'A'];
    if (key >= '0' && key <= '9')
        return numbers[key - '0'];
    if (key >= VK_NUMPAD0 && key <= VK_NUMPAD9)
        return numbers[key - VK_NUMPAD0];
    switch (key) {
    case VK_CONTROL:
        return 59;
    case VK_OEM_3:
        return 50;
    case VK_SHIFT:
        return 56;
    case VK_SPACE:
        return 49;
    case VK_ESCAPE:
        return 53;
    case VK_TAB:
        return 48;
    case VK_OEM_PLUS:
    case VK_ADD:
        return 24;
    case VK_OEM_MINUS:
    case VK_SUBTRACT:
        return 27;
    case VK_OEM_4:
        return 33;
    case VK_OEM_6:
        return 30;
    case VK_OEM_COMMA:
        return 43;
    case VK_OEM_PERIOD:
        return 47;
    case VK_BACK:
        return 51;
    case VK_RETURN:
        return 36;
    case VK_F1:
        return 122;
    case VK_F2:
        return 120;
    case VK_F8:
        return 1000;
    case VK_LEFT:
        return 123;
    case VK_RIGHT:
        return 124;
    case VK_DOWN:
        return 125;
    case VK_UP:
        return 126;
    default:
        return -1;
    }
}
void kMouse(int32_t capture) {
    if (bool(capture) == locked)
        return;
    locked = capture != 0;
    if (locked) {
        RECT r{};
        GetWindowRect(windowHandle, &r);
        ClipCursor(&r);
        SetCursor(nullptr);
    } else {
        ClipCursor(nullptr);
        SetCursor(LoadCursorW(nullptr, MAKEINTRESOURCEW(32512)));
    }
}
LRESULT CALLBACK onWindow(HWND hwnd, UINT message, WPARAM w, LPARAM l) {
    switch (message) {
    case WM_CLOSE:
        events.push_back({9, 0, 0, 0});
        return 0;
    case WM_ACTIVATEAPP:
        display.active = w != 0;
        if (!w) {
            kMouse(0);
            events.push_back({8, 0, 0, 0});
        }
        return 0;
    case WM_SETCURSOR:
        if (locked) {
            SetCursor(nullptr);
            return TRUE;
        }
        break;
    case WM_KEYDOWN:
    case WM_KEYUP: {
        int key = keyCode(w);
        bool down = message == WM_KEYDOWN;
        if (key >= 0 && (!down || !(l & (1LL << 30)) || w == VK_BACK))
            events.push_back({down ? 1 : 2, key, (GetKeyState(VK_SHIFT) & 0x8000) ? 1 : 0, 0});
        return 0;
    }
    case WM_CHAR:
        if (w >= 32 && w != 127)
            events.push_back({7, int(w), 0, 0});
        return 0;
    case WM_LBUTTONDOWN:
    case WM_LBUTTONUP:
        events.push_back({message == WM_LBUTTONDOWN ? 3 : 4, 0, GET_X_LPARAM(l), GET_Y_LPARAM(l)});
        return 0;
    case WM_MOUSEMOVE:
        if (!locked)
            events.push_back({6, 0, GET_X_LPARAM(l), GET_Y_LPARAM(l)});
        return 0;
    case WM_INPUT: {
        RAWINPUT r{};
        UINT size = sizeof r;
        if (GetRawInputData(reinterpret_cast<HRAWINPUT>(l), RID_INPUT, &r, &size,
                            sizeof(RAWINPUTHEADER)) == sizeof r &&
            r.header.dwType == RIM_TYPEMOUSE && !(r.data.mouse.usFlags & MOUSE_MOVE_ABSOLUTE)) {
            bool drag = (GetKeyState(VK_RBUTTON) & 0x8000) != 0;
            if (locked || drag)
                events.push_back({5, drag, int(r.data.mouse.lLastX), int(r.data.mouse.lLastY)});
        }
        break;
    }
    }
    return DefWindowProcW(hwnd, message, w, l);
}
bool comReady = false;
int kOpen(const char *folder, int quality, int rt) {
    try {
        dataPath = wide(folder);
        comReady = SUCCEEDED(CoInitializeEx(nullptr, COINIT_MULTITHREADED));
        SetProcessDPIAware();
        display.width = GetSystemMetrics(SM_CXSCREEN);
        display.height = GetSystemMetrics(SM_CYSCREEN);
        WNDCLASSW wc{};
        wc.hInstance = GetModuleHandleW(nullptr);
        wc.lpfnWndProc = onWindow;
        wc.lpszClassName = L"KitsuDX12";
        wc.hCursor = LoadCursorW(nullptr, MAKEINTRESOURCEW(32512));
        if (!RegisterClassW(&wc))
            throw runtime_error("Could not register game window");
        windowHandle =
            CreateWindowExW(0, wc.lpszClassName, L"Kitsu | Ember Wings - PC", WS_POPUP, 0, 0,
                            display.width, display.height, nullptr, nullptr, wc.hInstance, nullptr);
        if (!windowHandle)
            throw runtime_error("Could not open game window");
        RAWINPUTDEVICE mouse{1, 2, 0, windowHandle};
        if (!RegisterRawInputDevices(&mouse, 1, sizeof mouse))
            throw runtime_error("Raw mouse input unavailable");
        initDevice();
        initRenderer(quality, rt);
        initDrawing();
        sound.init();
        printf("GPU: %s, DLSS available: %d, DXR available: %d\n", adapterName.c_str(), display.canDLSS,
               display.canRT);
        ShowWindow(windowHandle, SW_SHOW);
        SetForegroundWindow(windowHandle);
        display.active = GetForegroundWindow() == windowHandle;
        return 1;
    } catch (const exception &e) {
        lastError = e.what();
        return 0;
    }
}
int kNext(KEvent *e) {
    MSG msg;
    while (events.empty() && PeekMessageW(&msg, nullptr, 0, 0, PM_REMOVE)) {
        if (msg.message == WM_QUIT)
            events.push_back({9, 0, 0, 0});
        TranslateMessage(&msg);
        DispatchMessageW(&msg);
    }
    if (events.empty())
        return 0;
    *e = events.front();
    events.pop_front();
    return 1;
}
const char *kAdapter() { return adapterName.c_str(); }
const char *kError() { return lastError.c_str(); }
KDisplay kDisplay() { return display; }
void kSettings(int quality, int rt) {
    try {
        configure(quality, rt);
    } catch (const exception &e) {
        lastError = e.what();
    }
}
void kAudio(int soundID, float volume) { sound.update(soundID, volume); }
int kWorld(const void *vertices, int count) {
    try {
        setWorld(vertices, count);
        return 1;
    } catch (const exception &e) {
        lastError = e.what();
        return 0;
    }
}
int kRender(const void *scene, const void *vertices, const void *previous, int count, int cut) {
    if (!lastError.empty())
        return 0;
    try {
        renderWorld(scene, vertices, previous, count, cut != 0);
        beginDrawing();
        return 1;
    } catch (const exception &e) {
        lastError = e.what();
        return 0;
    }
}
int kPresent(int fps) {
    try {
        finishDrawing();
        HR(swapchain->Present(1, 0));
        HR(queue12->Signal(fence.Get(), ++submitted));
        ringBuffer[current].done = submitted;
        static auto last = Clock::now();
        double remaining = 1. / max(1, fps) - chrono::duration<double>(Clock::now() - last).count();
        if (remaining > .001)
            Sleep(DWORD(1000 * remaining));
        last = Clock::now();
        return 1;
    } catch (const exception &e) {
        lastError = e.what();
        return 0;
    }
}
int kValidate(int quality, int ray) {
    try {
        idle();
        HR(device->GetDeviceRemovedReason());
        printf("Requested mode %d, DXR %d. Render %dx%d -> display %dx%d. Frames %u, DLSS %u, DXR %u.\n",
               quality, ray, display.rw, display.rh, display.width, display.height, sceneFrames,
               dlssFrames, tracedFrames);
        return !fallbackNextFrame && sceneFrames > 0 && quality == display.dlss && ray == display.rt &&
               dlssFrames == (quality ? sceneFrames : 0) && tracedFrames == (ray ? sceneFrames : 0);
    } catch (const exception &e) {
        lastError = e.what();
        return 0;
    }
}
void kClose() {
    kMouse(0);
    if (completed) {
        try {
            idle();
        } catch (...) {
        }
        CloseHandle(completed);
    }
    dlss.close();
    sound.close();
    if (windowHandle)
        DestroyWindow(windowHandle);
    if (comReady)
        CoUninitialize();
}
