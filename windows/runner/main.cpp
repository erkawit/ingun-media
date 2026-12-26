#include <flutter/dart_project.h>
#include <flutter/flutter_view_controller.h>
#include <windows.h>
#include <ole2.h>
#include <shellapi.h>
#include <shobjidl.h>

#include <algorithm>

#include "default.h"
#include "flutter_window.h"
#include "utils.h"

// The window that takes the file may have been started in another folder.
static std::string FullPath(const std::string& path) {
  if (path.find("://") != std::string::npos) return path;
  wchar_t in[4096], out[32768];
  if (!::MultiByteToWideChar(CP_UTF8, 0, path.c_str(), -1, in, 4096)) return path;
  const DWORD n = ::GetFullPathNameW(in, 32768, out, nullptr);
  return n > 0 && n < 32768 ? Utf8FromUtf16(out) : path;
}

int APIENTRY wWinMain(_In_ HINSTANCE instance, _In_opt_ HINSTANCE prev,
                      _In_ wchar_t *command_line, _In_ int show_command) {
  std::vector<std::string> command_line_arguments = GetCommandLineArguments();
  std::string files;
  bool setup = false;
  for (const std::string& a : command_line_arguments) {
    // The installer and the uninstaller ask for these.
    if (a == "--register" || a == "--register-all") return RegisterFileTypes(a == "--register-all") ? EXIT_SUCCESS : EXIT_FAILURE;
    if (a == "--unregister" || a == "--unregister-all") {
      UnregisterFileTypes(a == "--unregister-all");
      return EXIT_SUCCESS;
    }
    if (a.rfind("--", 0) == 0) {
      setup = setup || a == "--setup";
    } else {
      files += (files.empty() ? "" : "\n") + FullPath(a);
    }
  }
  // One window plays everything. Windows starts the program once for every file
  // picked, all at the same moment, so the later ones wait for the first window.
  HANDLE first = setup ? nullptr : ::CreateMutexW(nullptr, FALSE, L"Local\\IngUnMediaOpen");
  if (first && ::GetLastError() == ERROR_ALREADY_EXISTS) {
    for (int i = 0; i < 100; i++) {
      // Nothing was started yet, so there is nothing to put away. The engine's
      // library can wait for itself for long when it leaves unused.
      if (HandToOpenWindow(files)) ::TerminateProcess(::GetCurrentProcess(), EXIT_SUCCESS);
      ::Sleep(100);
    }
  }
  if (!setup) ::SetCurrentProcessExplicitAppUserModelID(L"IngUn.Media");

  // Attach to console when present (e.g., 'flutter run') or create a
  // new console when running with a debugger.
  if (!::AttachConsole(ATTACH_PARENT_PROCESS) && ::IsDebuggerPresent()) {
    CreateAndAttachConsole();
  }

  // Initialize COM, so that it is available for use in the library and/or
  // plugins. OleInitialize adds drag and drop on top of COM.
  ::OleInitialize(nullptr);

  flutter::DartProject project(L"data");

  project.set_dart_entrypoint_arguments(std::move(command_line_arguments));

  FlutterWindow window(project);
  Win32Window::Point origin(60, 40);
  Win32Window::Size size(1280, 800);
  // Small laptop screens: fit between the edges of the desktop. Create()
  // scales these sizes, so measure in the same unscaled units.
  RECT work;
  if (SystemParametersInfo(SPI_GETWORKAREA, 0, &work, 0)) {
    const double scale = GetDpiForSystem() / 96.0;
    const auto w = static_cast<unsigned int>((work.right - work.left) / scale);
    const auto h = static_cast<unsigned int>((work.bottom - work.top) / scale);
    if (w < size.width + origin.x || h < size.height + origin.y) {
      origin = Win32Window::Point(10, 10);
      size.width = std::min(size.width, w - 20);
      size.height = std::min(size.height, h - 20);
    }
  }
  if (!window.Create(L"IngUn Media", origin, size)) {
    return EXIT_FAILURE;
  }
  window.SetQuitOnClose(true);

  ::MSG msg;
  while (::GetMessage(&msg, nullptr, 0, 0)) {
    ::TranslateMessage(&msg);
    ::DispatchMessage(&msg);
  }

  ::OleUninitialize();
  return EXIT_SUCCESS;
}
