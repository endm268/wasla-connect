#include <flutter/dart_project.h>
#include <flutter/flutter_view_controller.h>
#include <windows.h>

#include "flutter_window.h"
#include "utils.h"

int APIENTRY wWinMain(_In_ HINSTANCE instance, _In_opt_ HINSTANCE prev,
                      _In_ wchar_t *command_line, _In_ int show_command) {
  auto arguments = GetCommandLineArguments();
  const std::string share = arguments.size() == 2 && arguments[0] == "--share" ? arguments[1] : "";
  HANDLE instance_lock = CreateMutexW(nullptr, FALSE, L"Local\\\\WaslaConnect.Desktop");
  if (instance_lock && GetLastError() == ERROR_ALREADY_EXISTS) {
    HWND existing = FindWindowW(L"FLUTTER_RUNNER_WIN32_WINDOW", L"Wasla Connect");
    for (int attempt = 0; !existing && !share.empty() && attempt < 40; ++attempt) {
      Sleep(50);
      existing = FindWindowW(L"FLUTTER_RUNNER_WIN32_WINDOW", L"Wasla Connect");
    }
    if (existing) {
      if (!share.empty()) {
        COPYDATASTRUCT data{0x57534C41, static_cast<DWORD>(share.size()), const_cast<char*>(share.data())};
        DWORD_PTR acknowledged = 0;
        SendMessageTimeoutW(existing,WM_COPYDATA,0,reinterpret_cast<LPARAM>(&data),SMTO_ABORTIFHUNG,4000,&acknowledged);
      }
      ShowWindow(existing, IsIconic(existing) ? SW_RESTORE : SW_SHOW);
      SetForegroundWindow(existing);
    }
    CloseHandle(instance_lock);
    return EXIT_SUCCESS;
  }

  // Attach to console when present (e.g., 'flutter run') or create a
  // new console when running with a debugger.
  if (!::AttachConsole(ATTACH_PARENT_PROCESS) && ::IsDebuggerPresent()) {
    CreateAndAttachConsole();
  }

  // Initialize COM, so that it is available for use in the library and/or
  // plugins.
  ::CoInitializeEx(nullptr, COINIT_APARTMENTTHREADED);

  flutter::DartProject project(L"data");

  std::vector<std::string> command_line_arguments =
      GetCommandLineArguments();

  project.set_dart_entrypoint_arguments(std::move(command_line_arguments));

  FlutterWindow window(project);
  Win32Window::Point origin(10, 10);
  Win32Window::Size size(1280, 720);
  if (!window.Create(L"Wasla Connect", origin, size)) {
    return EXIT_FAILURE;
  }
  if (!share.empty()) window.QueueShare(share);
  window.SetQuitOnClose(true);

  ::MSG msg;
  while (::GetMessage(&msg, nullptr, 0, 0)) {
    ::TranslateMessage(&msg);
    ::DispatchMessage(&msg);
  }

  ::CoUninitialize();
  if (instance_lock) CloseHandle(instance_lock);
  return EXIT_SUCCESS;
}
