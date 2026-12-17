// Restore just Win+V under WinRust. No clipboard access, keystroke storage or polling.
#define _WIN32_WINNT 0x0a00
#define WIN32_LEAN_AND_MEAN
#define COBJMACROS
#include <windows.h>
#include <roapi.h>
#include <inspectable.h>
#include <winstring.h>

// Windows.UI.ViewManagement.Core WinRT ABI, as in the Windows SDK.
static const IID staticsId = {0x7d9b97cd, 0xedbe, 0x49cf, {0xa5, 0x4f, 0x33, 0x7d, 0xe0, 0x52, 0x90, 0x7f}};
static const IID view3Id = {0xbc941653, 0x3ab9, 0x4849, {0x8f, 0x58, 0x46, 0xe7, 0xf0, 0x35, 0x3c, 0xfc}};
typedef struct {
    IInspectableVtbl base;
    HRESULT(STDMETHODCALLTYPE *GetForCurrentView)(IInspectable *, IInspectable **);
} InputStatics;
typedef struct {
    IInspectableVtbl base;
    HRESULT(STDMETHODCALLTYPE *TryShow)(IInspectable *, BYTE *);
    HRESULT(STDMETHODCALLTYPE *TryShowWithKind)(IInspectable *, INT32, BYTE *);
    HRESULT(STDMETHODCALLTYPE *TryHide)(IInspectable *, BYTE *);
} InputView3;
static BOOL showHistory(void) {
    static const WCHAR type[] = L"Windows.UI.ViewManagement.Core.CoreInputView";
    HSTRING name = NULL;
    IInspectable *factory = NULL, *view = NULL, *v3 = NULL;
    BYTE shown = 0;
    HRESULT hr = WindowsCreateString(type, ARRAYSIZE(type) - 1, &name);
    if (SUCCEEDED(hr))
        hr = RoGetActivationFactory(name, &staticsId, (void **)&factory);
    if (SUCCEEDED(hr))
        hr = ((const InputStatics *)factory->lpVtbl)->GetForCurrentView(factory, &view);
    if (SUCCEEDED(hr) && view)
        hr = IInspectable_QueryInterface(view, &view3Id, (void **)&v3);
    if (SUCCEEDED(hr) && v3)
        hr = ((const InputView3 *)v3->lpVtbl)->TryShowWithKind(v3, 5, &shown); // Clipboard
    if (v3)
        IInspectable_Release(v3);
    if (view)
        IInspectable_Release(view);
    if (factory)
        IInspectable_Release(factory);
    if (name)
        WindowsDeleteString(name);
    return SUCCEEDED(hr) && shown;
}

static const WCHAR eventName[] = L"Local\\WinRust.NativeWinV.Stop.1";
static DWORD uiThread;
static HHOOK binding;
static BOOL consumed;
#define SHOW_HISTORY (WM_APP + 1)
#define ARM_CHORD (WM_APP + 2)
static BOOL held(int key) {
    return (GetAsyncKeyState(key) & 0x8000) != 0;
}
static LRESULT CALLBACK shortcut(int code, WPARAM msg, LPARAM data) {
    if (code == HC_ACTION) {
        const KBDLLHOOKSTRUCT *key = (const KBDLLHOOKSTRUCT *)data;
        DWORD vk = key->vkCode;
        if ((vk == VK_LWIN || vk == VK_RWIN) && !(key->flags & (LLKHF_UP | LLKHF_INJECTED)) && !held(vk)) {
            // Topbar refreshes its shortcut handler every 30 s. Re-arm on a new
            // Windows-key chord, not on a repeating timer. Win itself passes through.
            PostThreadMessageW(GetCurrentThreadId(), ARM_CHORD, 0, 0);
        }
        if (vk == 'V' && !(key->flags & LLKHF_INJECTED)) {
            if (key->flags & LLKHF_UP) {
                if (consumed) {
                    consumed = FALSE;
                    return 1;
                }
            } else if (consumed)
                return 1; // no auto-repeat
            else if ((held(VK_LWIN) || held(VK_RWIN)) && !held(VK_CONTROL) && !held(VK_MENU) &&
                     !held(VK_SHIFT) && FindWindowW(L"topbar", NULL)) {
                // 0xE8 is WinRust's own inert 'Win was used' marker. Without it
                // releasing Win after the shortcut would also open the Start menu.
                INPUT marker[2] = {0};
                marker[0].type = marker[1].type = INPUT_KEYBOARD;
                marker[0].ki.wVk = marker[1].ki.wVk = 0xe8;
                marker[1].ki.dwFlags = KEYEVENTF_KEYUP;
                if (SendInput(2, marker, sizeof(INPUT)) == 2 &&
                    PostThreadMessageW(uiThread, SHOW_HISTORY, 0, 0)) {
                    consumed = TRUE;
                    return 1;
                }
            }
        }
    }
    return CallNextHookEx(NULL, code, msg, data);
}
static BOOL arm(void) {
    HHOOK next = SetWindowsHookExW(WH_KEYBOARD_LL, shortcut, GetModuleHandleW(NULL), 0);
    if (!next)
        return FALSE;
    if (binding)
        UnhookWindowsHookEx(binding);
    binding = next;
    return TRUE;
}
static DWORD WINAPI handleKeys(void *unused) {
    (void)unused;
    MSG m;
    if (!arm())
        return 1;
    while (GetMessageW(&m, NULL, 0, 0) > 0) {
        if (m.message == ARM_CHORD)
            arm();
        else
            DispatchMessageW(&m);
    }
    UnhookWindowsHookEx(binding);
    return 0;
}
int WINAPI wWinMain(HINSTANCE inst, HINSTANCE prev, PWSTR args, int show) {
    (void)inst;
    (void)prev;
    (void)show;
    if (!_wcsicmp(args, L"--stop")) {
        HANDLE e = OpenEventW(EVENT_MODIFY_STATE, FALSE, eventName);
        if (!e)
            return 1;
        BOOL ok = SetEvent(e);
        CloseHandle(e);
        return ok ? 0 : 2;
    }
    if (FAILED(RoInitialize(RO_INIT_SINGLETHREADED)))
        return 3;
    if (!_wcsicmp(args, L"--show")) {
        BOOL ok = showHistory();
        RoUninitialize();
        return ok ? 0 : 4;
    }
    HANDLE stop = CreateEventW(NULL, FALSE, FALSE, eventName);
    if (!stop || GetLastError() == ERROR_ALREADY_EXISTS)
        return 0;
    MSG msg;
    PeekMessageW(&msg, NULL, 0, 0, PM_NOREMOVE);
    uiThread = GetCurrentThreadId();
    DWORD keyThread = 0;
    HANDLE keys = CreateThread(NULL, 0, handleKeys, NULL, 0, &keyThread);
    if (!keys)
        return 5;
    HANDLE handles[] = {stop, keys};
    int result = 0;
    for (;;) {
        DWORD r = MsgWaitForMultipleObjectsEx(2, handles, INFINITE, QS_ALLINPUT, MWMO_INPUTAVAILABLE);
        if (r == WAIT_OBJECT_0)
            break;
        if (r != WAIT_OBJECT_0 + 2) {
            result = 6;
            break;
        }
        if (PeekMessageW(&msg, NULL, 0, 0, PM_REMOVE)) {
            if (msg.message == WM_QUIT)
                break;
            if (msg.message == SHOW_HISTORY)
                showHistory();
            else {
                TranslateMessage(&msg);
                DispatchMessageW(&msg);
            }
        }
    }
    PostThreadMessageW(keyThread, WM_QUIT, 0, 0);
    WaitForSingleObject(keys, 1000);
    CloseHandle(keys);
    CloseHandle(stop);
    RoUninitialize();
    return result;
}
