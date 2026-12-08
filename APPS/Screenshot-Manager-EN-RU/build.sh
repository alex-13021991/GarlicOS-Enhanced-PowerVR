#!/bin/sh
set -eu
cd "$(dirname "$0")"
sdk=${SDK:-$HOME/RG35XX/RG35XX-SDK/arm-buildroot-linux-gnueabihf_sdk-buildroot}
cc="$sdk/bin/arm-buildroot-linux-gnueabihf-gcc"
root=$("$cc" -print-sysroot)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cp -r upstream/. "$work/"
for f in patches/*.patch; do patch -s -d "$work" -p1 < "$f"; done
cp -r payload "$work/pkg"
apps="$work/pkg/Roms/APPS"
"$cc" -Os -s -Wall -Wextra -std=gnu99 -D_GNU_SOURCE -mcpu=cortex-a9 -mfpu=neon -mfloat-abi=hard -I"$root/usr/include/SDL" "$work"/src/*.c -o "$apps/ScreenshotManager/manager" -lSDL_ttf -lSDL
install -m755 "$work/src/Screenshot Manager.sh" "$apps/Screenshot Manager.sh"
chmod +x "$apps/ScreenshotManager/screenshot"
mkdir -p BuildApp
(cd "$work/pkg" && zip -qr "$work/app.zip" Roms)
mv "$work/app.zip" BuildApp/Screenshot-Manager-EN-RU.zip
