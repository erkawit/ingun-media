set -e
R=/home/user/win; P=$R/out; export PKG_CONFIG_LIBDIR=$P/lib/pkgconfig
cd $R/src/mpv; rm -rf b
# ANGLE's headers let video frames stay on the graphics card.
if [ ! -f $P/include/EGL/eglext_angle.h ]; then
  git clone -q --depth 1 --filter=blob:none --sparse https://github.com/google/angle $R/src/angle; (cd $R/src/angle && git sparse-checkout set include >/dev/null)
  cp -r $R/src/angle/include/{EGL,GLES2,GLES3,KHR} $P/include/
fi
meson setup b --cross-file $R/cross.txt --prefix $P --libdir lib --buildtype release --default-library shared --prefer-static -Dlibmpv=true -Dcplayer=false -Dgpl=false \
 -Dgl=enabled -Dplain-gl=enabled -Degl-angle=enabled -Dgl-dxinterop=disabled -Dgl-win32=enabled -Dd3d-hwaccel=enabled -Dd3d11=disabled -Ddirect3d=disabled -Dwasapi=enabled -Dlua=disabled -Djavascript=disabled -Dlibplacebo=disabled -Dvulkan=disabled -Dspirv-cross=disabled -Dshaderc=disabled -Dzimg=disabled -Drubberband=disabled -Duchardet=disabled -Dlcms2=disabled -Djpeg=disabled -Dlibarchive=disabled -Dlibbluray=disabled -Dcdda=disabled -Ddvdnav=disabled -Diconv=disabled \
 "-Dc_args=-I$P/include -ffunction-sections -DGLAPI= -DEGL_PLATFORM_ANGLE_TYPE_D3D9_ANGLE=0x3207 -Wno-error" "-Dc_link_args=-L$P/lib -static -static-libgcc -Wl,--gc-sections -lstdc++ -lole32 -ldwrite -lz"
ninja -C b
x86_64-w64-mingw32-strip b/libmpv-2.dll
echo MPV DONE
