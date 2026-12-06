#ifndef RUNNER_FLUTTER_WINDOW_H_
#define RUNNER_FLUTTER_WINDOW_H_

#include <flutter/dart_project.h>
#include <flutter/flutter_view_controller.h>

#include <memory>
#include <deque>
#include <string>
#include <flutter/method_channel.h>
#include <flutter/standard_method_codec.h>

#include "win32_window.h"

// A window that does nothing but host a Flutter view.
class FlutterWindow : public Win32Window {
 public:
  // Creates a new FlutterWindow hosting a Flutter view running |project|.
  explicit FlutterWindow(const flutter::DartProject& project);
  virtual ~FlutterWindow();
  void QueueShare(const std::string& path);

 protected:
  // Win32Window:
  bool OnCreate() override;
  void OnDestroy() override;
  LRESULT MessageHandler(HWND window, UINT const message, WPARAM const wparam,
                         LPARAM const lparam) noexcept override;

 private:
  std::unique_ptr<flutter::MethodChannel<flutter::EncodableValue>> notices_;
  std::wstring tray_open_ = L"Open Wasla", tray_exit_ = L"Quit Wasla";
  std::wstring tray_title_ = L"Wasla Connect", tray_hint_ = L"Open Wasla from the taskbar tray.";
  std::deque<std::string> share_queue_;
  std::wstring notification_folder_;
  bool icon_added_ = false;
  bool announced_background_ = false;
  bool EnsureTrayIcon(HWND window);

  // The project to run.
  flutter::DartProject project_;

  // The Flutter instance hosted by this window.
  std::unique_ptr<flutter::FlutterViewController> flutter_controller_;
};

#endif  // RUNNER_FLUTTER_WINDOW_H_
