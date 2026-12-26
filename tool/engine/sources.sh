# The sources of the engine, each pinned to one commit. Sourced by android.sh and mac.sh.
FILTERS=equalizer,bass,treble,lowshelf,highshelf,lowpass,highpass,volume,pan,acompressor,dynaudnorm,crossfeed,aresample,aformat,anull,scale,format,null
get() { # folder, address, commit
  [ -d "$1" ] && return
  git init -q "$1"
  git -C "$1" fetch -q --depth 1 "$2" "$3"
  git -C "$1" checkout -q FETCH_HEAD
  [ "$(git -C "$1" rev-parse HEAD)" = "$3" ]
}
G=https://github.com
ffmpeg() { get FFmpeg $G/FFmpeg/FFmpeg 64f08760e20e4b48b5278f1cc1f8829f3c198f5c; } # 6.1.7
dav1d() { get dav1d $G/videolan/dav1d 32cf02af50f32af108a3b281c452788dccdac648; } # 1.5.0
freetype() { get freetype $G/freetype/freetype 42608f77f20749dd6ddc9e0536788eaad70ea4b5; } # 2.13.3
fribidi() { get fribidi $G/fribidi/fribidi 68162babff4f39c4e2dc164a5e825af93bda9983; } # 1.0.16
harfbuzz() { get harfbuzz $G/harfbuzz/harfbuzz 9ef44a2d67ac870c1f7f671f6dc98d08a2579865; } # 10.1.0
libass() { get libass $G/libass/libass e46aedea0a0d17da4c4ef49d84b94a7994664ab5; } # 0.17.3
mpv() { get mpv $G/mpv-player/mpv 78d43740f52db817d98bcf24fb30a76ab6fa13ff; } # after 0.36.0, as media_kit uses it
helper() { get helper $G/media-kit/media-kit-android-helper 588a8374af0288da6a46d455bec6608812a674b1; }
mbedtls() { # 3.6.8; the archive holds files that the repository does not
  [ -d mbedtls ] && return
  curl -sSfLo mbedtls.tar.bz2 $G/Mbed-TLS/mbedtls/releases/download/mbedtls-3.6.8/mbedtls-3.6.8.tar.bz2
  echo 'bc54b818e87f49c0b3281dd85d24adaede0e63b4e822e3fbd49c005a38b9595b  mbedtls.tar.bz2' | shasum -a 256 -c
  tar xjf mbedtls.tar.bz2; mv mbedtls-3.6.8 mbedtls
}
