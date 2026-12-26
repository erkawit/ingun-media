# IngUn Media

เครื่องเล่นเพลงและวิดีโอสำหรับ Windows, Mac และ Android เล่นได้แทบทุกนามสกุลโดยไม่ต้องลงตัวถอดรหัสเพิ่ม
มี Equalizer 10 แถบ 31 แถบ และแบบกำหนดเอง 20 จุด ใช้ได้ 12 ภาษา ทั้งโหมดมืดและสว่าง

A light music and video player for Windows, Mac and Android. It plays nearly every format by itself, with a graphic
equalizer of 10 or 31 bands, a parametric one of up to 20, playlists, subtitles, 12 languages, and light and dark looks.
It sends nothing about the person anywhere; to look for new versions it asks GitHub, which can be switched off.

## Where things are

| Path | What |
|---|---|
| `lib/engine.dart` | The queue and the engine ([mpv](https://mpv.io) through [media_kit](https://github.com/media-kit/media-kit)) |
| `lib/dsp.dart` | Equalizer and effects: the maths and the filters given to the engine |
| `lib/state.dart`, `lib/lists.dart`, `lib/tags.dart` | Settings, library, playlists, names inside music files |
| `lib/ui/`, `lib/texts.dart` | Screens, and their texts in 12 languages |
| `lib/update.dart`, `lib/updates.dart` | New versions: found, downloaded, checked and installed from inside the app, with the story from `CHANGELOG*.md` |
| `lib/setup/` | The installer that shows the program around while it installs |
| `lib/native.dart` | What only the system can do. Its other halves: `windows/runner`, `macos/Runner`, `android/app/src/main/kotlin` |
| `installer/` | Setup program for Windows, disk image and package for the Mac |
| `third_party/` | The engine's ready builds, checked by SHA-256 while building |
| `tool/ci/` | Uses each finished app the way a person does, on a real system |
| `website/` | The product's page |

## Building

Flutter 3.50.4, then `flutter build windows`, `flutter build macos` or `flutter build apk`.
Pushing a commit to `ci/windows`, `ci/android` or `ci/macos` builds and tries out that system on GitHub.
Publishing a release attaches the installers to it; the Android one needs the secret `INGUN_SIGNING_KEY`
(PKCS#8 key, base64) and its certificate in `android/signing/cert.pem`.

## Licences

The app uses mpv and FFmpeg under the LGPL as separate libraries; see `assets/ENGINE.LICENSE` and `tool/engine`.
