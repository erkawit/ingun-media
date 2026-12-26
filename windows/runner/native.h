#ifndef RUNNER_NATIVE_H_
#define RUNNER_NATIVE_H_

#include <flutter/flutter_engine.h>
#include <windows.h>

#include <string>

// The Windows half of lib/native.dart: files dropped on the window, the
// system's file windows, full screen, media keys and the title bar colour.
// `window` is the frame, `view` the Flutter surface.
void RegisterNative(flutter::FlutterEngine* engine, HWND window, HWND view);
void UnregisterNative(HWND view);

// Gives the app files to play, in UTF-8, one per line.
void OpenPaths(const std::string& paths);

// True once the window has become the installer's, which has no frame.
bool FramelessWindow();

#endif  // RUNNER_NATIVE_H_
