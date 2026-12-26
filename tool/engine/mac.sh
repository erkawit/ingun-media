#!/bin/bash
# Builds FFmpeg for the Mac, to take the place of the older one in media_kit's engine: mac.sh <folder to work in>.
# Needs Xcode, meson, ninja and nasm. The result is <folder>/ffmpeg-macos.tar.xz.
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd)
mkdir -p "$1"; cd "$1"; R=$PWD
. "$HERE/sources.sh"
ffmpeg; dav1d
LIBS="avcodec avfilter avformat avutil swresample swscale"
for arch in arm64 x86_64; do
  P=$R/out/$arch; B=$R/build/$arch; mkdir -p "$P" "$B/FFmpeg"
  export PKG_CONFIG_LIBDIR=$P/lib/pkgconfig
  family=$arch; [ $arch = arm64 ] && family=aarch64
  flags="-arch $arch -mmacosx-version-min=12.0"
  cat > "$B/cross.txt" <<X
[binaries]
c = ['clang', '-arch', '$arch', '-mmacosx-version-min=12.0']
objc = ['clang', '-arch', '$arch', '-mmacosx-version-min=12.0']
ar = 'ar'
strip = 'strip'
nasm = 'nasm'
[host_machine]
system = 'darwin'
cpu_family = '$family'
cpu = '$family'
endian = 'little'
X
  meson setup "$B/dav1d" dav1d --cross-file "$B/cross.txt" --prefix "$P" --libdir lib --buildtype release --default-library static -Denable_tools=false -Denable_tests=false
  ninja -C "$B/dav1d" install > "$B/dav1d.log"
  (cd "$B/FFmpeg" && "$R/FFmpeg/configure" --prefix="$P" --install-name-dir=@rpath --enable-cross-compile --target-os=darwin --arch=$family \
    --cc=clang --extra-cflags="$flags" --extra-ldflags="$flags -Wl,-headerpad_max_install_names" --pkg-config-flags=--static \
    --disable-gpl --disable-nonfree --enable-shared --disable-static --disable-programs --disable-doc --disable-debug --disable-avdevice --disable-postproc \
    --disable-autodetect --enable-zlib --enable-audiotoolbox --enable-videotoolbox --enable-securetransport --enable-libdav1d \
    --disable-encoders --enable-encoder=png,mjpeg --disable-muxers --disable-filters --enable-filter=$FILTERS || { tail -40 ffbuild/config.log; exit 1; }
    make -j"$(sysctl -n hw.ncpu)" install > ../FFmpeg.log 2>&1 || { tail -40 ../FFmpeg.log; exit 1; })
done
rm -rf ffmpeg-macos; mkdir ffmpeg-macos
name() { echo "$(echo "${1:0:1}" | tr a-z A-Z)${1:1}"; }
for l in $LIBS; do
  N=$(name $l); O=ffmpeg-macos/$N
  lipo -create out/arm64/lib/lib$l.dylib out/x86_64/lib/lib$l.dylib -output "$O"
  install_name_tool -id "@rpath/$N.framework/Versions/A/$N" "$O" 2>/dev/null
  for d in $LIBS; do
    D=$(name $d)
    for old in $(otool -L "$O" | awk '{print $1}' | grep "^@rpath/lib$d\." | sort -u); do
      install_name_tool -change "$old" "@rpath/$D.framework/Versions/A/$D" "$O" 2>/dev/null
    done
  done
  strip -x "$O" 2>/dev/null
  codesign --force -s - "$O"
  otool -L "$O"; lipo -archs "$O"
  if otool -L "$O" | grep '@rpath/lib'; then exit 1; fi
done
ls -l ffmpeg-macos
tar cJf ffmpeg-macos.tar.xz ffmpeg-macos
shasum -a 256 ffmpeg-macos.tar.xz
