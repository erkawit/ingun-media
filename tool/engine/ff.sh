set -e
R=/home/user/win; P=$R/out; export PKG_CONFIG_LIBDIR=$P/lib/pkgconfig
cd $R/src/FFmpeg
F=equalizer,anequalizer,firequalizer,bass,treble,lowshelf,highshelf,lowpass,highpass,volume,pan,acompressor,alimiter,dynaudnorm,loudnorm,crossfeed,extrastereo,stereowiden,stereotools,aresample,aformat,anull,abuffer,abuffersink,atrim,buffer,buffersink,overlay,scale,format,null,yadif,bwdif,hflip,vflip,transpose,rotate,crop,eq,hue,unsharp,anullsrc,acopy,afade,channelmap
./configure --prefix=$P --cross-prefix=x86_64-w64-mingw32- --cc=x86_64-w64-mingw32-gcc-posix --cxx=x86_64-w64-mingw32-g++-posix --arch=x86_64 --target-os=mingw32 --enable-cross-compile --pkg-config=pkg-config --pkg-config-flags=--static \
 --disable-gpl --disable-nonfree --enable-version3 --enable-static --disable-shared --disable-programs --disable-doc --disable-debug --disable-avdevice --disable-postproc --disable-encoders --disable-muxers --disable-iconv --disable-bzlib --disable-lzma --enable-zlib --enable-schannel --enable-libdav1d --enable-d3d11va --enable-dxva2 --enable-encoder=png,mjpeg --disable-filters --enable-filter=$F --disable-mediafoundation --extra-cflags="-I$P/include -ffunction-sections -fdata-sections" --extra-ldflags="-L$P/lib"
make -j4 install
echo FF DONE
