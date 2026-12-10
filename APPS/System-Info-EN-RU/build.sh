#!/bin/sh
set -eu
cd "$(dirname "$0")"
w=$(mktemp -d)
trap 'rm -rf "$w"' EXIT
cp -r upstream/src/. "$w/"
for f in patches/*.patch; do patch -s -d "$w" -p1 < "$f"; done
sdk=${SDK:-$HOME/RG35XX/RG35XX-SDK/arm-buildroot-linux-gnueabihf_sdk-buildroot}
cc=$sdk/bin/arm-buildroot-linux-gnueabihf-gcc
root=$("$cc" -print-sysroot)
apps="$w/Roms/APPS"
app="$apps/SystemInfo"
mkdir -p "$app/res" "$apps/Imgs" BuildApp
"$cc" -Os -s -std=gnu99 -D_GNU_SOURCE -D_REENTRANT -D_FILE_OFFSET_BITS=64 -mcpu=cortex-a9 -mfpu=neon -mfloat-abi=hard -I"$root/usr/include/SDL" "$w"/*.c -o "$app/system-info" -lSDL_ttf -lSDL -lpthread -lm
install -m755 'System Info.sh' "$apps/"
cp 'upstream/resources/System Info RU.png' "$apps/Imgs/System Info.png"
cp upstream/resources/FreeSans.ttf "$app/res/"
cp -r upstream/licenses "$app/"
(cd "$w" && zip -qr app.zip Roms)
mv "$w/app.zip" BuildApp/System-Info-EN-RU.zip
