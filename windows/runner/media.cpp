#include "media.h"

#include <systemmediatransportcontrolsinterop.h>
#include <winrt/Windows.Foundation.h>
#include <winrt/Windows.Media.h>

#include <chrono>

namespace wm = winrt::Windows::Media;
using winrt::Windows::Foundation::TimeSpan;

namespace {

wm::SystemMediaTransportControls g_controls{nullptr};
winrt::event_token g_button, g_seek;

TimeSpan Seconds(double s) { return std::chrono::duration_cast<TimeSpan>(std::chrono::duration<double>(s)); }

}  // namespace

// Without these controls the program still plays, so every trouble is only skipped.

void MediaStart(HWND window, std::function<void(const char* name, double at)> press) {
  try {
    auto interop = winrt::get_activation_factory<wm::SystemMediaTransportControls, ISystemMediaTransportControlsInterop>();
    winrt::check_hresult(interop->GetForWindow(window, winrt::guid_of<wm::ISystemMediaTransportControls>(), winrt::put_abi(g_controls)));
    g_controls.IsEnabled(false);
    g_button = g_controls.ButtonPressed([press](const auto&, const wm::SystemMediaTransportControlsButtonPressedEventArgs& e) {
      switch (e.Button()) {
        case wm::SystemMediaTransportControlsButton::Play: return press("play", 0);
        case wm::SystemMediaTransportControlsButton::Pause: return press("pause", 0);
        case wm::SystemMediaTransportControlsButton::Stop: return press("stop", 0);
        case wm::SystemMediaTransportControlsButton::Next: return press("next", 0);
        case wm::SystemMediaTransportControlsButton::Previous: return press("previous", 0);
        default: return;
      }
    });
    g_seek = g_controls.PlaybackPositionChangeRequested([press](const auto&, const wm::PlaybackPositionChangeRequestedEventArgs& e) {
      press("seek", std::chrono::duration<double>(e.RequestedPlaybackPosition()).count());
    });
  } catch (...) {
    g_controls = nullptr;
  }
}

void MediaShow(const NowPlaying& now) {
  if (!g_controls) return;
  try {
    g_controls.IsEnabled(true);
    g_controls.IsPlayEnabled(true);
    g_controls.IsPauseEnabled(true);
    g_controls.IsStopEnabled(true);
    g_controls.IsNextEnabled(true);
    g_controls.IsPreviousEnabled(true);
    g_controls.PlaybackStatus(now.playing ? wm::MediaPlaybackStatus::Playing : wm::MediaPlaybackStatus::Paused);
    auto show = g_controls.DisplayUpdater();
    if (now.video) {
      show.Type(wm::MediaPlaybackType::Video);
      show.VideoProperties().Title(now.title);
      show.VideoProperties().Subtitle(now.artist);
    } else {
      show.Type(wm::MediaPlaybackType::Music);
      show.MusicProperties().Title(now.title);
      show.MusicProperties().Artist(now.artist);
      show.MusicProperties().AlbumTitle(now.album);
    }
    show.Update();
    if (now.duration > 0) {
      wm::SystemMediaTransportControlsTimelineProperties line;
      line.StartTime(Seconds(0));
      line.MinSeekTime(Seconds(0));
      line.EndTime(Seconds(now.duration));
      line.MaxSeekTime(Seconds(now.duration));
      line.Position(Seconds(now.position));
      g_controls.UpdateTimelineProperties(line);
    }
    g_controls.PlaybackRate(now.speed);
  } catch (...) {
  }
}

void MediaClear() {
  if (!g_controls) return;
  try {
    g_controls.PlaybackStatus(wm::MediaPlaybackStatus::Closed);
    g_controls.DisplayUpdater().ClearAll();
    g_controls.IsEnabled(false);
  } catch (...) {
  }
}

void MediaStop() {
  if (!g_controls) return;
  try {
    g_controls.ButtonPressed(g_button);
    g_controls.PlaybackPositionChangeRequested(g_seek);
    g_controls.IsEnabled(false);
  } catch (...) {
  }
  g_controls = nullptr;
}
