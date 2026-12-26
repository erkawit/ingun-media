# The player engine

libmpv with FFmpeg, built from the sources below, unchanged but for the two small edits that `android.sh` makes. It is
licensed under the LGPL (2.1 or later on Windows and the Mac, 3 on Android because of mbedTLS); no GPL part is built in.

- **Windows**: `third_party/media_kit_libs_windows_video/windows/libmpv.7z`, made with MinGW-w64 by `build.sh` (the small
  libraries), `ff.sh` (FFmpeg) and `mpv.sh`, with the sources in `src/` beside the scripts.
- **Android**: `android.sh` fetches the sources and builds everything.
- **Mac**: `mac.sh` builds FFmpeg only, which takes the place of the older one in the ready engine of
  [media-kit](https://github.com/media-kit/libmpv-darwin-build) (v0.6.0, checked by its SHA-256 sum).

GitHub runs `android.sh` and `mac.sh` when they change and keeps the results. To build the app elsewhere, put the
`engine-*.jar` files into `third_party/media_kit_libs_android_video/android/engine/` and the files of `ffmpeg-macos/` into
`third_party/media_kit_libs_macos_video/macos/engine/`. Without them media_kit's ready engine is used, which plays the
same files but has only the bands of the equalizer.

| Source | Version | Commit |
|---|---|---|
| [mpv](https://github.com/mpv-player/mpv) (Windows) | 0.36.0 | f4210f84906c3b00a65fba198c8127b6757b9350 |
| mpv (Android) | after 0.36.0 | 78d43740f52db817d98bcf24fb30a76ab6fa13ff |
| [FFmpeg](https://github.com/FFmpeg/FFmpeg) | 6.1.7 | 64f08760e20e4b48b5278f1cc1f8829f3c198f5c |
| [libass](https://github.com/libass/libass) | 0.17.3 | e46aedea0a0d17da4c4ef49d84b94a7994664ab5 |
| [dav1d](https://code.videolan.org/videolan/dav1d) | 1.5.0 | 32cf02af50f32af108a3b281c452788dccdac648 |
| [HarfBuzz](https://github.com/harfbuzz/harfbuzz) | 10.1.0 | 9ef44a2d67ac870c1f7f671f6dc98d08a2579865 |
| [FreeType](https://github.com/freetype/freetype) | 2.13.3 | 42608f77f20749dd6ddc9e0536788eaad70ea4b5 |
| [FriBidi](https://github.com/fribidi/fribidi) | 1.0.16 | 68162babff4f39c4e2dc164a5e825af93bda9983 |
| [zlib](https://github.com/madler/zlib) (Windows) | 1.3.1 | 51b7f2abdade71cd9bb0e7a373ef2610ec6f9daf |
| [mbedTLS](https://github.com/Mbed-TLS/mbedtls) (Android) | 3.6.8 | the release's archive |

After a new version of FFmpeg 6.1, change the commit in `sources.sh`, and build Windows again.
