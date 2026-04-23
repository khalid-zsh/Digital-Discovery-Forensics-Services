#include "flutter_window.h"
#include <optional>
#include "flutter/generated_plugin_registrant.h"
#include "flutter/dart_project.h"
#include "flutter/flutter_view_controller.h"
#include "flutter/method_channel.h"
#include "flutter/standard_method_codec.h"
#include <windows.h>
#include "usb_detection.h"
#include "teamviewer_plugin.h"

#ifndef SM_ORIENTATION
#define SM_ORIENTATION 94
#endif

#ifndef SPI_SETTABLETPCNOTIFICATION
#define SPI_SETTABLETPCNOTIFICATION 0x0000200A
#endif

bool IsRemoteSession() {
    return GetSystemMetrics(SM_REMOTESESSION) != 0;
}

void RegisterMethodChannels(flutter::FlutterEngine* engine) {
    auto usbChannel = std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
            engine->messenger(), "com.ddfs/usb", &flutter::StandardMethodCodec::GetInstance());

    usbChannel->SetMethodCallHandler([](const flutter::MethodCall<flutter::EncodableValue>& call,
                                        std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result) {
        if (call.method_name().compare("getUSBDevices") == 0) {
            std::vector<std::pair<std::string, std::string>> usbDevices = GetConnectedUSBDevices();
            std::vector<flutter::EncodableValue> resultList;

            for (const auto& device : usbDevices) {
                flutter::EncodableMap deviceMap;
                deviceMap[flutter::EncodableValue("name")] = flutter::EncodableValue(device.first);
                deviceMap[flutter::EncodableValue("type")] = flutter::EncodableValue(device.second);
                resultList.push_back(flutter::EncodableValue(deviceMap));
            }

            result->Success(flutter::EncodableValue(resultList));
        } else {
            result->NotImplemented();
        }
    });

    auto teamViewerChannel = std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
            engine->messenger(), "com.ddfs/teamviewer", &flutter::StandardMethodCodec::GetInstance());

    teamViewerChannel->SetMethodCallHandler([](const flutter::MethodCall<flutter::EncodableValue>& call,
                                               std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result) {
        if (call.method_name().compare("launchTeamViewer") == 0) {
            LaunchTeamViewer();
            result->Success();
        } else {
            result->NotImplemented();
        }
    });
}

FlutterWindow::FlutterWindow(const flutter::DartProject& project)
        : project_(project), is_immersive_(false), allow_close_(true) {  // Changed to allow_close_ = true
    is_tablet_mode_ = GetSystemMetrics(SM_CONVERTIBLESLATEMODE) == 0;
    initial_orientation_ = GetSystemMetrics(SM_ORIENTATION);
}

FlutterWindow::~FlutterWindow() = default;

bool FlutterWindow::OnCreate() {
    if (!Win32Window::OnCreate()) {
        return false;
    }

    RECT frame = {0};
    AdjustWindowRectEx(&frame, WS_OVERLAPPEDWINDOW, FALSE, 0);

    flutter_controller_ = std::make_unique<flutter::FlutterViewController>(
            GetSystemMetrics(SM_CXSCREEN) - frame.right,
            GetSystemMetrics(SM_CYSCREEN) - frame.bottom,
            project_);

    if (!flutter_controller_->engine() || !flutter_controller_->view()) {
        return false;
    }

    RegisterPlugins(flutter_controller_->engine());
    RegisterMethodChannels(flutter_controller_->engine());

    HWND flutter_view = flutter_controller_->view()->GetNativeWindow();
    SetChildContent(flutter_view);

    // Ensure window is visible in remote sessions
    SetWindowDisplayAffinity(flutter_view, WDA_NONE);

    ConfigureForRuggedDisplay();
    EnterImmersionMode();

    return true;
}

void FlutterWindow::EnterImmersionMode() {
    HWND hwnd = GetHandle();
    if (!hwnd || is_immersive_) return;

    saved_state_.style = GetWindowLongPtr(hwnd, GWL_STYLE);
    saved_state_.ex_style = GetWindowLongPtr(hwnd, GWL_EXSTYLE);
    GetWindowRect(hwnd, &saved_state_.rect);
    saved_state_.menu = GetMenu(hwnd);
    saved_state_.maximized = IsZoomed(hwnd);

    HMONITOR monitor = MonitorFromWindow(hwnd, MONITOR_DEFAULTTONEAREST);
    MONITORINFO info = {sizeof(info)};
    GetMonitorInfo(monitor, &info);

    // Modified style for remote compatibility
    SetWindowLongPtr(hwnd, GWL_STYLE, WS_POPUP | WS_VISIBLE);
    SetWindowLongPtr(hwnd, GWL_EXSTYLE, WS_EX_TOPMOST);
    SetMenu(hwnd, NULL);

    SetWindowPos(
            hwnd,
            HWND_TOP,
            info.rcMonitor.left,
            info.rcMonitor.top,
            info.rcMonitor.right - info.rcMonitor.left,
            info.rcMonitor.bottom - info.rcMonitor.top,
            SWP_FRAMECHANGED | SWP_NOOWNERZORDER);

    // Ensure visibility in remote sessions
    SetWindowDisplayAffinity(hwnd, WDA_NONE);

    is_immersive_ = true;
}

void FlutterWindow::ExitImmersionMode() {
    HWND hwnd = GetHandle();
    if (!hwnd || !is_immersive_) return;

    SetWindowLongPtr(hwnd, GWL_STYLE, saved_state_.style);
    SetWindowLongPtr(hwnd, GWL_EXSTYLE, saved_state_.ex_style);
    SetMenu(hwnd, saved_state_.menu);

    SetWindowPos(
            hwnd,
            NULL,
            saved_state_.rect.left,
            saved_state_.rect.top,
            saved_state_.rect.right - saved_state_.rect.left,
            saved_state_.rect.bottom - saved_state_.rect.top,
            SWP_FRAMECHANGED | SWP_NOZORDER);

    if (saved_state_.maximized) {
        ShowWindow(hwnd, SW_MAXIMIZE);
    }

    is_immersive_ = false;
}

void FlutterWindow::ToggleImmersionMode() {
    if (is_immersive_) {
        ExitImmersionMode();
    } else {
        EnterImmersionMode();
    }
}

void FlutterWindow::ConfigureForRuggedDisplay() {
    HWND hwnd = GetHandle();
    BOOL disable = TRUE;
    SystemParametersInfo(SPI_SETCLIENTAREAANIMATION, 0, &disable, 0);

    SetWindowPos(hwnd, NULL, 0, 0, 0, 0,
                 SWP_NOZORDER | SWP_NOMOVE | SWP_NOSIZE |
                 SWP_NOACTIVATE | SWP_FRAMECHANGED);
}

void FlutterWindow::LockWindowInteraction() {
    // Empty implementation - no restrictions needed
}

void FlutterWindow::OnDestroy() {
    if (flutter_controller_) {
        flutter_controller_ = nullptr;
    }
    Win32Window::OnDestroy();
}

LRESULT FlutterWindow::MessageHandler(HWND hwnd, UINT message, WPARAM wparam, LPARAM lparam) noexcept {
if (flutter_controller_) {
std::optional<LRESULT> result = flutter_controller_->HandleTopLevelWindowProc(hwnd, message, wparam, lparam);
if (result) {
return *result;
}
}

// Handle display changes
if (message == WM_DISPLAYCHANGE || message == WM_DPICHANGED) {
if (is_immersive_) {
EnterImmersionMode();
}
return 0;
}

// Handle remote session changes
if (message == WM_WTSSESSION_CHANGE) {
if (wparam == WTS_REMOTE_CONNECT || wparam == WTS_CONSOLE_CONNECT) {
SetWindowDisplayAffinity(hwnd, WDA_NONE);
RedrawWindow(hwnd, NULL, NULL, RDW_INVALIDATE | RDW_FRAME | RDW_ALLCHILDREN);
}
return 0;
}

// Allow closing the window
if (message == WM_CLOSE || (message == WM_SYSCOMMAND && (wparam & 0xFFF0) == SC_CLOSE)) {
Win32Window::OnDestroy();
PostQuitMessage(0);
return 0;
}

// F11 to toggle fullscreen
if (message == WM_KEYDOWN && wparam == VK_F11) {
ToggleImmersionMode();
return 0;
}

// Handle tablet mode changes
if (message == WM_SETTINGCHANGE && wparam == SPI_SETTABLETPCNOTIFICATION) {
is_tablet_mode_ = GetSystemMetrics(SM_CONVERTIBLESLATEMODE) == 0;
return 0;
}

switch (message) {
case WM_FONTCHANGE:
flutter_controller_->engine()->ReloadSystemFonts();
break;
default:
break;
}

return Win32Window::MessageHandler(hwnd, message, wparam, lparam);
}