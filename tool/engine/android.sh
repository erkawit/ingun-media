#!/bin/bash
# Builds libmpv.so and media_kit's helper for Android: android.sh <folder to work in>.
# Needs the NDK (ANDROID_NDK_LATEST_HOME), meson, ninja and nasm. The result is <folder>/engine-<abi>.jar.
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd)
mkdir -p "$1"; cd "$1"; R=$PWD
. "$HERE/sources.sh"
ffmpeg; dav1d; freetype; fribidi; harfbuzz; libass; mpv; helper; mbedtls
git -C mpv diff --quiet && git -C mpv apply "$HERE/mpv_java_vm.patch"
# Phones without EGL_KHR_create_context refuse even a zero there, and films stay black.
sed -i 's/es ? EGL_CONTEXT_FLAGS_KHR : EGL_NONE/es \&\& ctx_flags ? EGL_CONTEXT_FLAGS_KHR : EGL_NONE/' mpv/video/out/opengl/egl_helpers.c
grep -q 'es && ctx_flags' mpv/video/out/opengl/egl_helpers.c
# A phone's list of authorities may hold one that mbedTLS cannot read; the others count all the same.
sed -i 's/\(mbedtls_x509_crt_parse_file(&tls_ctx->ca_cert, shr->ca_file)) \)!= 0/\1< 0/' FFmpeg/libavformat/tls_mbedtls.c
grep -q 'ca_file)) < 0' FFmpeg/libavformat/tls_mbedtls.c
# TLS runs on several threads at once.
(cd mbedtls && ./scripts/config.py set MBEDTLS_THREADING_C && ./scripts/config.py set MBEDTLS_THREADING_PTHREAD)

export PATH="$ANDROID_NDK_LATEST_HOME/toolchains/llvm/prebuilt/linux-x86_64/bin:$PATH"
cat "$ANDROID_NDK_LATEST_HOME/source.properties"
API=24
for abi in arm64-v8a armeabi-v7a x86_64; do
  extra=() assasm=enabled
  case $abi in
    arm64-v8a) triple=aarch64-linux-android; family=aarch64; cpu=armv8-a ;;
    armeabi-v7a) triple=armv7a-linux-androideabi; family=arm; cpu=armv7-a; extra=(--enable-neon) ;;
    x86_64) triple=x86_64-linux-android; family=x86_64; cpu=x86-64; extra=(--x86asmexe=nasm) assasm=disabled ;; # libass knows no assembler for it
  esac
  P=$R/out/$abi; B=$R/build/$abi; mkdir -p "$P" "$B"
  export PKG_CONFIG_LIBDIR=$P/lib/pkgconfig
  cat > "$B/cross.txt" <<X
[binaries]
c = '$triple$API-clang'
cpp = '$triple$API-clang++'
ar = 'llvm-ar'
strip = 'llvm-strip'
nasm = 'nasm'
pkg-config = 'pkg-config'
[host_machine]
system = 'android'
cpu_family = '$family'
cpu = '$cpu'
endian = 'little'
X
  M() { meson setup "$B/$1" "$R/$1" --cross-file "$B/cross.txt" --prefix "$P" --libdir lib --buildtype release --default-library static -Dc_args=-ffunction-sections -Dcpp_args=-ffunction-sections "${@:2}"; ninja -C "$B/$1" install > "$B/$1.log" || { tail -40 "$B/$1.log"; exit 1; }; }
  M freetype -Dharfbuzz=disabled -Dpng=disabled -Dbzip2=disabled -Dbrotli=disabled -Dzlib=internal
  M fribidi -Ddocs=false -Dbin=false -Dtests=false
  M harfbuzz -Dtests=disabled -Ddocs=disabled -Dglib=disabled -Dgobject=disabled -Dcairo=disabled -Dicu=disabled -Dutilities=disabled -Dfreetype=enabled
  M libass -Dfontconfig=disabled -Drequire-system-font-provider=false -Dlibunibreak=disabled -Dasm=$assasm
  M dav1d -Denable_tools=false -Denable_tests=false
  rm -rf "$B/mbedtls"; cp -r mbedtls "$B/mbedtls"
  make -C "$B/mbedtls" -j"$(nproc)" lib CC=$triple$API-clang AR=llvm-ar CFLAGS='-O2 -fPIC -ffunction-sections' > "$B/mbedtls.log"
  cp -r "$B/mbedtls/include/." "$P/include/"; cp "$B"/mbedtls/library/*.a "$P/lib/"

  mkdir -p "$B/FFmpeg"
  (cd "$B/FFmpeg" && "$R/FFmpeg/configure" --prefix="$P" --target-os=android --enable-cross-compile --arch=$family --cpu=$cpu "${extra[@]}" \
    --cc=$triple$API-clang --cxx=$triple$API-clang++ --ar=llvm-ar --nm=llvm-nm --ranlib=llvm-ranlib --strip=llvm-strip --pkg-config=pkg-config --pkg-config-flags=--static \
    --disable-gpl --disable-nonfree --enable-version3 --enable-static --disable-shared --enable-pic --disable-programs --disable-doc --disable-debug --disable-avdevice --disable-postproc \
    --disable-autodetect --enable-zlib --enable-jni --enable-mediacodec --enable-mbedtls --enable-libdav1d \
    --disable-encoders --enable-encoder=png,mjpeg --disable-muxers --disable-filters --enable-filter=$FILTERS \
    --extra-cflags="-I$P/include -ffunction-sections -fdata-sections" --extra-ldflags="-L$P/lib" || { tail -40 ffbuild/config.log; exit 1; }
    make -j"$(nproc)" install > ../FFmpeg.log 2>&1 || { tail -40 ../FFmpeg.log; exit 1; })

  meson setup "$B/mpv" mpv --cross-file "$B/cross.txt" --prefix "$P" --libdir lib --buildtype release --default-library shared --prefer-static \
    -Dlibmpv=true -Dcplayer=false -Dgpl=false -Dlua=disabled -Diconv=disabled -Dvulkan=disabled -Dlibplacebo=disabled -Dmanpage-build=disabled \
    "-Dc_args=-I$P/include -ffunction-sections -Wno-error=int-conversion -Wno-error=incompatible-function-pointer-types -Wno-error=implicit-function-declaration" \
    "-Dc_link_args=-L$P/lib -static-libstdc++ -lc++_static -lc++abi -Wl,--gc-sections -Wl,-Bsymbolic -Wl,--exclude-libs,ALL -Wl,-z,max-page-size=16384"
  ninja -C "$B/mpv"
  J=$R/jar/$abi/lib/$abi; mkdir -p "$J"
  cp "$B/mpv/libmpv.so" "$J/"
  $triple$API-clang++ -shared -fPIC -O2 -std=c++17 -static-libstdc++ -Wl,-z,max-page-size=16384 helper/app/src/main/cpp/native-lib.cpp -llog -landroid -o "$J/libmediakitandroidhelper.so"
  llvm-strip --strip-unneeded "$J"/*.so
  for f in "$J"/*.so; do ls -l "$f"; llvm-readelf -d "$f" | grep NEEDED; llvm-readelf -lW "$f" | grep LOAD; done
  llvm-nm -D --defined-only "$J/libmpv.so" | grep -c mpv_lavc_set_java_vm
  find "$R/jar/$abi" -exec touch -d @1700000000 {} +
  (cd "$R/jar/$abi" && rm -f "$R/engine-$abi.jar" && find lib -type f | sort | zip -9qX "$R/engine-$abi.jar" -@)
done
sha256sum "$R"/engine-*.jar
