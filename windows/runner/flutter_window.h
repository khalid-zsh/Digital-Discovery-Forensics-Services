#ifndef RUNNER_FLUTTER_WINDOW_H_
#define RUNNER_FLUTTER_WINDOW_H_

#include <flutter/dart_project.h>
#include <flutter/flutter_view_controller.h>
#include <windows.h>
#include <windowsx.h>

#include <memory>

#include "win32_window.h"

class FlutterWindow : public Win32Window {
public:
    explicit FlutterWindow(const flutter::DartProject& project);
    virtual ~FlutterWindow();

    // Fullscreen control
    void EnterImmersionMode();
    void ExitImmersionMode();
    void ToggleImmersionMode();

protected:
    bool OnCreate() override;
    void OnDestroy() override;
    LRESULT MessageHandler(HWND window, UINT message,
                           WPARAM wparam, LPARAM lparam) noexcept override;

private:
    // Immersion mode state
    struct WindowState {
        RECT rect;
        LONG style;
        LONG ex_style;
        HMENU menu;
        BOOL maximized;
    };
    WindowState saved_state_;
    bool is_immersive_ = false;
    bool allow_close_ = false;

    // Hardware state
    bool is_tablet_mode_ = false;
    int initial_orientation_ = 0;

    // Core components
    flutter::DartProject project_;
    std::unique_ptr<flutter::FlutterViewController> flutter_controller_;

    // Helper methods
    void ConfigureForRuggedDisplay();
    void LockWindowInteraction();
    void HandleDisplayChange();
    void DisableSystemMenu();
    void UpdateOrientation();
};

#endif  // RUNNER_FLUTTER_WINDOW_H_