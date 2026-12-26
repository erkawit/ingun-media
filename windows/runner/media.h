#ifndef RUNNER_MEDIA_H_
#define RUNNER_MEDIA_H_

#include <windows.h>

#include <functional>
#include <string>

struct NowPlaying {
  std::wstring title, artist, album;
  bool playing = false, video = false;
  double position = 0, duration = 0, speed = 1;
};

// Windows' own media controls: the keys on the keyboard, the volume window and
// the lock screen. Presses come on another thread, as "play", "next" and so
// on; "seek" brings the seconds.
void MediaStart(HWND window, std::function<void(const char* name, double at)> press);
void MediaShow(const NowPlaying& now);
void MediaClear();
void MediaStop();

#endif  // RUNNER_MEDIA_H_
