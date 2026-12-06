#include "flutter_window.h"

#include <optional>
#include <string>
#include <shellapi.h>
#include "resource.h"

namespace {
constexpr UINT kTray = WM_APP + 91;
constexpr UINT kOpen = 1;
constexpr UINT kExit = 2;

void RestoreWasla(HWND window) {
  ShowWindow(window, IsIconic(window) ? SW_RESTORE : SW_SHOW);
  SetForegroundWindow(window);
}
NOTIFYICONDATAW Tray(HWND window) {
  NOTIFYICONDATAW n{};
  n.cbSize = sizeof(n);
  n.hWnd = window;
  n.uID = 1;
  return n;
}

std::wstring ReadText(const flutter::EncodableMap& args, const char* key) {
  const auto item = args.find(flutter::EncodableValue(key));
  if (item == args.end()) return {};
  const auto* text = std::get_if<std::string>(&item->second);
  if (!text || text->empty()) return {};
  const int size = static_cast<int>(text->size());
  const int length = MultiByteToWideChar(CP_UTF8, 0, text->data(), size, nullptr, 0);
  std::wstring wide(length, L' ');
  if (length) MultiByteToWideChar(CP_UTF8, 0, text->data(), size, wide.data(), length);
  return wide;
}
}  // namespace

#include "flutter/generated_plugin_registrant.h"

FlutterWindow::FlutterWindow(const flutter::DartProject& project)
    : project_(project) {}

FlutterWindow::~FlutterWindow() {}

void FlutterWindow::QueueShare(const std::string& path) {
  if (!path.empty() && share_queue_.size() < 128) share_queue_.push_back(path);
}

static bool OpenLocalFolder(HWND window, const std::wstring& folder) {
  if (folder.empty()) return false;
  DWORD attrs = GetFileAttributesW(folder.c_str());
  if (attrs == INVALID_FILE_ATTRIBUTES || !(attrs & FILE_ATTRIBUTE_DIRECTORY)) return false;
  return reinterpret_cast<INT_PTR>(ShellExecuteW(window,L"open",folder.c_str(),nullptr,nullptr,SW_SHOWNORMAL)) > 32;
}

bool FlutterWindow::OnCreate() {
  if (!Win32Window::OnCreate()) {
    return false;
  }

  RECT frame = GetClientArea();

  // The size here must match the window dimensions to avoid unnecessary surface
  // creation / destruction in the startup path.
  flutter_controller_ = std::make_unique<flutter::FlutterViewController>(
      frame.right - frame.left, frame.bottom - frame.top, project_);
  // Ensure that basic setup of the controller was successful.
  if (!flutter_controller_->engine() || !flutter_controller_->view()) {
    return false;
  }
  RegisterPlugins(flutter_controller_->engine());
  notices_ = std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
      flutter_controller_->engine()->messenger(), "app.wasla/notifications",
      &flutter::StandardMethodCodec::GetInstance());
  notices_->SetMethodCallHandler([this](const auto& call, auto result) {
    const auto* args = call.arguments() ? std::get_if<flutter::EncodableMap>(call.arguments()) : nullptr;
    if (!args) { result->Error("arguments"); return; }
    if (call.method_name() == "peekShare") {
      result->Success(flutter::EncodableValue(share_queue_.empty() ? std::string() : share_queue_.front()));
      return;
    }
    if (call.method_name() == "consumeShare") {
      auto it = args->find(flutter::EncodableValue("path"));
      const auto* path = it == args->end() ? nullptr : std::get_if<std::string>(&it->second);
      if (path && !share_queue_.empty() && *path == share_queue_.front()) share_queue_.pop_front();
      result->Success(); return;
    }
    if (call.method_name() == "openFolder") {
      if (OpenLocalFolder(GetHandle(),ReadText(*args,"folder"))) result->Success();
      else result->Error("folder");
      return;
    }
    if (call.method_name() == "setLabels") {
      const auto verb = ReadText(*args,"share");
      for (const auto* path : {L"Software\\Classes\\*\\shell\\WaslaConnect.Send",
                               L"Software\\Classes\\Directory\\shell\\WaslaConnect.Send"}) {
        HKEY key;
        if (!verb.empty() && RegOpenKeyExW(HKEY_CURRENT_USER,path,0,KEY_SET_VALUE,&key)==ERROR_SUCCESS) {
          RegSetValueExW(key,nullptr,0,REG_SZ,reinterpret_cast<const BYTE*>(verb.c_str()),
                         static_cast<DWORD>((verb.size()+1)*sizeof(wchar_t)));
          RegCloseKey(key);
        }
      }
      tray_open_ = ReadText(*args, "open");
      tray_exit_ = ReadText(*args, "exit");
      tray_title_ = ReadText(*args, "title");
      tray_hint_ = ReadText(*args, "hint");
      result->Success();
      return;
    }
    if (call.method_name() != "complete") { result->NotImplemented(); return; }
    auto n = Tray(GetHandle());
    EnsureTrayIcon(GetHandle());
    notification_folder_ = ReadText(*args,"folder");
    n.uFlags = NIF_INFO;
    n.dwInfoFlags = NIIF_INFO | NIIF_RESPECT_QUIET_TIME;
    wcsncpy_s(n.szInfoTitle, ReadText(*args, "title").c_str(), _TRUNCATE);
    wcsncpy_s(n.szInfo, ReadText(*args, "name").c_str(), _TRUNCATE);
    if (!icon_added_ || !Shell_NotifyIconW(NIM_MODIFY, &n)) {
      result->Error("notification");
      return;
    }
    result->Success();
  });
  SetChildContent(flutter_controller_->view()->GetNativeWindow());

  flutter_controller_->engine()->SetNextFrameCallback([&]() {
    this->Show();
    EnsureTrayIcon(GetHandle());
  });

  // Flutter can complete the first frame before the "show window" callback is
  // registered. The following call ensures a frame is pending to ensure the
  // window is shown. It is a no-op if the first frame hasn't completed yet.
  flutter_controller_->ForceRedraw();

  return true;
}

bool FlutterWindow::EnsureTrayIcon(HWND window) {
  if (icon_added_) return true;
  auto n = Tray(window);
  n.uFlags = NIF_TIP | NIF_ICON | NIF_MESSAGE;
  n.uCallbackMessage = kTray;
  n.hIcon = LoadIcon(GetModuleHandle(nullptr), MAKEINTRESOURCE(IDI_APP_ICON));
  wcscpy_s(n.szTip, L"Wasla Connect");
  icon_added_ = Shell_NotifyIconW(NIM_ADD, &n) != FALSE;
  return icon_added_;
}

void FlutterWindow::OnDestroy() {
  if (icon_added_) {
    auto n = Tray(GetHandle());
    Shell_NotifyIconW(NIM_DELETE, &n);
    icon_added_ = false;
  }
  notices_.reset();
  if (flutter_controller_) {
    flutter_controller_ = nullptr;
  }

  Win32Window::OnDestroy();
}

LRESULT
FlutterWindow::MessageHandler(HWND hwnd, UINT const message,
                              WPARAM const wparam,
                              LPARAM const lparam) noexcept {
  if (message == WM_COPYDATA) {
    const auto* data = reinterpret_cast<const COPYDATASTRUCT*>(lparam);
    if (data && data->dwData == 0x57534C41 && data->cbData > 0 && data->cbData <= 131072 && data->lpData) {
      const std::string path(static_cast<const char*>(data->lpData), data->cbData);
      if (path.find('\0') == std::string::npos) { QueueShare(path); return TRUE; }
    }
    return FALSE;
  }
  static const UINT taskbar_created = RegisterWindowMessageW(L"TaskbarCreated");
  if (message == taskbar_created) {
    icon_added_ = false;
    if (!EnsureTrayIcon(hwnd) && !IsWindowVisible(hwnd)) RestoreWasla(hwnd);
    return 0;
  }
  if (message == WM_CLOSE && EnsureTrayIcon(hwnd)) {
    ShowWindow(hwnd, SW_HIDE);
    if (!announced_background_) {
      notification_folder_.clear();
      auto n = Tray(hwnd);
      n.uFlags = NIF_INFO;
      n.dwInfoFlags = NIIF_INFO | NIIF_RESPECT_QUIET_TIME;
      wcsncpy_s(n.szInfoTitle, tray_title_.c_str(), _TRUNCATE);
      wcsncpy_s(n.szInfo, tray_hint_.c_str(), _TRUNCATE);
      announced_background_ = Shell_NotifyIconW(NIM_MODIFY, &n) != FALSE;
    }
    return 0;
  }
  // Give Flutter, including plugins, an opportunity to handle window messages.
  if (flutter_controller_) {
    std::optional<LRESULT> result =
        flutter_controller_->HandleTopLevelWindowProc(hwnd, message, wparam,
                                                      lparam);
    if (result) {
      return *result;
    }
  }

  switch (message) {
    case kTray:
      if (lparam == NIN_BALLOONUSERCLICK && OpenLocalFolder(hwnd,notification_folder_)) return 0;
      if (lparam == NIN_BALLOONUSERCLICK || lparam == WM_LBUTTONUP) {
        RestoreWasla(hwnd);
      } else if (lparam == WM_RBUTTONUP) {
        POINT pt{};
        GetCursorPos(&pt);
        HMENU menu = CreatePopupMenu();
        if (!menu) return 0;
        AppendMenuW(menu, MF_STRING, kOpen, tray_open_.c_str());
        AppendMenuW(menu, MF_STRING, kExit, tray_exit_.c_str());
        SetForegroundWindow(hwnd);
        const int command = TrackPopupMenu(menu, TPM_RETURNCMD | TPM_RIGHTBUTTON,
                                            pt.x, pt.y, 0, hwnd, nullptr);
        DestroyMenu(menu);
        PostMessage(hwnd, WM_NULL, 0, 0);
        if (command == kOpen) RestoreWasla(hwnd);
        if (command == kExit) DestroyWindow(hwnd);
      }
      return 0;
    case WM_FONTCHANGE:
      flutter_controller_->engine()->ReloadSystemFonts();
      break;
  }

  return Win32Window::MessageHandler(hwnd, message, wparam, lparam);
}
