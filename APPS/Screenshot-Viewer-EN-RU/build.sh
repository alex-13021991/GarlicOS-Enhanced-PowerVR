#!/bin/sh
set -eu
cd "$(dirname "$0")"
w=$(mktemp -d)
trap 'rm -rf "$w"' EXIT
cp -r upstream/src/. "$w/"
for patchfile in patches/*.patch; do patch -s -p1 -d "$w" < "$patchfile"; done
sdk=${SDK:-$HOME/RG35XX/RG35XX-SDK/arm-buildroot-linux-gnueabihf_sdk-buildroot}
cc="$sdk/bin/arm-buildroot-linux-gnueabihf-gcc"
root=$("$cc" -print-sysroot)
apps="$w/Roms/APPS"
app="$apps/ScreenshotViewer"
mkdir -p "$app/res" "$apps/Imgs" BuildApp
"$cc" -std=gnu99 -D_GNU_SOURCE -Os -s -mcpu=cortex-a9 -mfpu=neon -mfloat-abi=hard -I"$root/usr/include/SDL" "$w"/*.c -o "$app/screenshot-viewer" -lSDL_image -lSDL_ttf -lSDL -lpthread -lm
install -m755 "$w/Screenshot Viewer.sh" "$apps/"
cp "$w/screenshots.cfg" "$app/"
cp FreeSans.ttf "$app/res/"
cp -r licenses "$app/"
cp 'upstream/resources/Imgs/Screenshot Viewer.png' "$apps/Imgs/"
(cd "$w" && zip -qr app.zip Roms)
mv "$w/app.zip" BuildApp/Screenshot-Viewer-EN-RU.zip
