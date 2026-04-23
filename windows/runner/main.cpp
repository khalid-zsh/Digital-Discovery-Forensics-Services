#include <flutter/dart_project.h>
#include <flutter/flutter_view_controller.h>
#include <windows.h>
#include <winuser.h>
#include "flutter_window.h"
#include "utils.h"


HHOOK g_keyboardHook = nullptr; // ((wParam == WM_KEYDOWN || wParam == WM_SYSKEYDOWN) &&(pKeyInfo->vkCode == VK_LWIN || pKeyInfo->vkCode == VK_RWIN))


LRESULT CALLBACK LowLevelKeyboardProc(int nCode, WPARAM wParam, LPARAM lParam) {
    if (nCode == HC_ACTION) {
        KBDLLHOOKSTRUCT* pKeyInfo = (KBDLLHOOKSTRUCT*)lParam;


        if (pKeyInfo->vkCode == VK_LWIN || pKeyInfo->vkCode == VK_RWIN) {
            return 1;
        }
    }
    return CallNextHookEx(g_keyboardHook, nCode, wParam, lParam);
}


void InitializeKeyboardHook() {
    if (!g_keyboardHook) {
        g_keyboardHook = SetWindowsHookEx(WH_KEYBOARD_LL, LowLevelKeyboardProc, GetModuleHandle(nullptr), 0);
        if (!g_keyboardHook) {
            OutputDebugString(L"Failed to set keyboard hook\n");
        }
    }
}


void ReleaseKeyboardHook() {
    if (g_keyboardHook) {
        UnhookWindowsHookEx(g_keyboardHook);
        g_keyboardHook = nullptr;
    }
}

int APIENTRY wWinMain(_In_ HINSTANCE instance, _In_opt_ HINSTANCE prev,
        _In_ wchar_t *command_line, _In_ int show_command) {
// Attach to console when present (e.g., 'flutter run') or create a
// new console when running with a debugger.
if (!::AttachConsole(ATTACH_PARENT_PROCESS) && ::IsDebuggerPresent()) {
CreateAndAttachConsole();
}

// Set DPI awareness before creating the window
SetProcessDpiAwarenessContext(DPI_AWARENESS_CONTEXT_PER_MONITOR_AWARE_V2);

// Mark unused parameters
UNREFERENCED_PARAMETER(instance);
UNREFERENCED_PARAMETER(prev);
UNREFERENCED_PARAMETER(command_line);
UNREFERENCED_PARAMETER(show_command);

// Initialize COM, so that it is available for use in the library and/or
// plugins.
::CoInitializeEx(nullptr, COINIT_APARTMENTTHREADED);

// Initialize keyboard hook to disable Windows key
InitializeKeyboardHook();

flutter::DartProject project(L"data");

std::vector<std::string> command_line_arguments =
        GetCommandLineArguments();

project.set_dart_entrypoint_arguments(std::move(command_line_arguments));

FlutterWindow window(project);
Win32Window::Point origin(10, 10);
Win32Window::Size size(1280, 683); // Viewport size
if (!window.Create(L"ddf", origin, size)) {
ReleaseKeyboardHook();
return EXIT_FAILURE;
}
window.SetQuitOnClose(true);

::MSG msg;
while (::GetMessage(&msg, nullptr, 0, 0)) {
::TranslateMessage(&msg);
::DispatchMessage(&msg);
}

// Release keyboard hook before exiting
ReleaseKeyboardHook();
::CoUninitialize();
return EXIT_SUCCESS;
}