#!/bin/bash
set -eu
cd "$(dirname "$0")"
export RG_TOOLCHAIN=${SDK:-$HOME/RG35XX/RG35XX-SDK/arm-buildroot-linux-gnueabihf_sdk-buildroot}
cross="$RG_TOOLCHAIN/bin/arm-buildroot-linux-gnueabihf"
export RG_SYSROOT=$("$cross-gcc" -print-sysroot)
export MPT="$PWD/.work/mpt"
mkdir -p .work
if [ ! -f "$MPT/include/libopenmpt/libopenmpt.h" ]; then
 tar xf vendor/libopenmpt-0.5.34.tar.gz -C .work
 (cd .work/libopenmpt-0.5.34+release.autotools
 patch -p1 < ../../patches/shared-bank.patch
 export CC="$cross-gcc" CXX="$cross-g++" AR="$cross-ar" RANLIB="$cross-ranlib"
 export PKG_CONFIG_SYSROOT_DIR="$RG_SYSROOT" PKG_CONFIG_LIBDIR="$RG_SYSROOT/usr/lib/pkgconfig"
 export MPG123_LIBS=-Wl,-lmpg123 OGG_LIBS=-Wl,-logg VORBIS_LIBS=-Wl,-lvorbis VORBISFILE_LIBS=-Wl,-lvorbisfile ZLIB_LIBS=-Wl,-lz
 ./configure --host=arm-buildroot-linux-gnueabihf --prefix="$MPT" --disable-openmpt123 --disable-examples --disable-tests --disable-doxygen-doc --without-portaudio --without-portaudiocpp --without-pulseaudio --without-sndfile --disable-static
 make -j8 -W libopenmpt/la-libopenmpt_c.lo
 mkdir -p "$MPT/lib" "$MPT/include/libopenmpt"
 cp -L .libs/libopenmpt.so.0 "$MPT/lib/libopenmpt.so.0.2.2"
 ln -sfn libopenmpt.so.0.2.2 "$MPT/lib/libopenmpt.so.0"
 ln -sfn libopenmpt.so.0 "$MPT/lib/libopenmpt.so"
 cp libopenmpt/*.h libopenmpt/*.hpp "$MPT/include/libopenmpt/")
fi
cmake -S sources/pvz -B .work/build -G Ninja -DCMAKE_TOOLCHAIN_FILE="$PWD/gpu.cmake" -DCMAKE_BUILD_TYPE=Release -DCMAKE_SKIP_RPATH=ON -DDOWNLOAD_AUDIO_CODECS_DEPENDENCY=OFF -DFETCHCONTENT_FULLY_DISCONNECTED=ON
cmake --build .work/build --target PvZ --parallel 8
