# The engine of the Windows app

`third_party/media_kit_libs_windows_video/windows/libmpv.7z` holds `libmpv-2.dll`, built with the scripts here from
these sources, unchanged, with MinGW-w64. It is licensed under the LGPL 2.1 or later; no GPL part is built in.

| Source | Version | Commit |
|---|---|---|
| [mpv](https://github.com/mpv-player/mpv) | 0.36.0 | f4210f84906c3b00a65fba198c8127b6757b9350 |
| [FFmpeg](https://github.com/FFmpeg/FFmpeg) | 6.0.1 | c41ff724ede7da657762d61097e26fac296c53bf |
| [libass](https://github.com/libass/libass) | 0.17.3 | e46aedea0a0d17da4c4ef49d84b94a7994664ab5 |
| [dav1d](https://code.videolan.org/videolan/dav1d) | 1.5.0 | 32cf02af50f32af108a3b281c452788dccdac648 |
| [HarfBuzz](https://github.com/harfbuzz/harfbuzz) | 10.1.0 | 9ef44a2d67ac870c1f7f671f6dc98d08a2579865 |
| [FreeType](https://github.com/freetype/freetype) | 2.13.3 | 42608f77f20749dd6ddc9e0536788eaad70ea4b5 |
| [FriBidi](https://github.com/fribidi/fribidi) | 1.0.16 | 68162babff4f39c4e2dc164a5e825af93bda9983 |
| [zlib](https://github.com/madler/zlib) | 1.3.1 | 51b7f2abdade71cd9bb0e7a373ef2610ec6f9daf |

Put them in `src/` beside the scripts, then run `build.sh` (the small libraries), `ff.sh` (FFmpeg) and `mpv.sh`.

Android and the Mac use the ready builds of [media-kit](https://github.com/media-kit), whose addresses and SHA-256 sums
are in `third_party/media_kit_libs_{android,macos}_video`.
