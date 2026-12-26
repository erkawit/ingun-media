set -e
R=/home/user/win; P=$R/out; export PKG_CONFIG_LIBDIR=$P/lib/pkgconfig; unset PKG_CONFIG_PATH
M="meson setup --cross-file $R/cross.txt --prefix $P --libdir lib --buildtype release --default-library static -Dc_args=-ffunction-sections -Dcpp_args=-ffunction-sections"
cd $R/src
(cd zlib && make -f win32/Makefile.gcc PREFIX=x86_64-w64-mingw32- libz.a -j4 && make -f win32/Makefile.gcc PREFIX=x86_64-w64-mingw32- install BINARY_PATH=$P/bin INCLUDE_PATH=$P/include LIBRARY_PATH=$P/lib)
(cd freetype && $M b -Dharfbuzz=disabled -Dpng=disabled -Dbzip2=disabled -Dbrotli=disabled -Dzlib=enabled && ninja -C b install)
(cd fribidi && $M b -Ddocs=false -Dbin=false -Dtests=false && ninja -C b install)
(cd harfbuzz && $M b -Dtests=disabled -Ddocs=disabled -Dglib=disabled -Dgobject=disabled -Dcairo=disabled -Dicu=disabled -Dutilities=disabled -Dfreetype=enabled && ninja -C b install)
(cd libass && ls; [ -f meson.build ] && $M b -Dfontconfig=disabled -Ddirectwrite=enabled -Drequire-system-font-provider=true -Dlibunibreak=disabled && ninja -C b install)
(cd dav1d && $M b -Denable_tools=false -Denable_tests=false && ninja -C b install)
echo DEPS DONE
