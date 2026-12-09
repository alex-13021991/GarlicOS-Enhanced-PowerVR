#!/usr/bin/env bash

set -euo pipefail

cd "$(dirname "$0")"

SDK="${SDK:-$HOME/RG35XX/RG35XX-SDK/arm-buildroot-linux-gnueabihf_sdk-buildroot}"

export PATH="$SDK/bin:$PATH"

CROSS_COMPILE=arm-buildroot-linux-gnueabihf-

SYSROOT=$("${CROSS_COMPILE}gcc" -print-sysroot)

export PKG_CONFIG=/usr/bin/pkg-config
export PKG_CONFIG_SYSROOT_DIR="$SYSROOT"
export PKG_CONFIG_LIBDIR="$SYSROOT/usr/lib/pkgconfig:$SYSROOT/usr/share/pkgconfig"

unset PKG_CONFIG_PATH

autoreconf -fi

./configure \
    --host=arm-buildroot-linux-gnueabihf \
    --build="$(gcc -dumpmachine)" \
    CC="${CROSS_COMPILE}gcc" \
    CFLAGS="-O2 -mcpu=cortex-a9 -mfpu=neon -mfloat-abi=hard"

make -j"$(nproc)" fatresize

mkdir -p dist

cp fatresize dist/fatresize

"${CROSS_COMPILE}strip" dist/fatresize

file dist/fatresize
sha256sum dist/fatresize

echo "Build completed: dist/fatresize"
