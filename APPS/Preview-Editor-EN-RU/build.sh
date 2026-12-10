#!/bin/sh
set -eu
cd "$(dirname "$0")"
w=$(mktemp -d)
trap 'rm -rf "$w"' EXIT
cp -r upstream/src "$w/src"
for p in patches/*.patch; do patch -s -d "$w" -p1 < "$p"; done
sdk=${SDK:-$HOME/RG35XX/RG35XX-SDK/arm-buildroot-linux-gnueabihf_sdk-buildroot}
cc=$sdk/bin/arm-buildroot-linux-gnueabihf-gcc
root=$("$cc" -print-sysroot)
apps="$w/Roms/APPS"
app="$apps/PreviewEditor"
mkdir -p "$app/assets" "$apps/Imgs" BuildApp
"$cc" -Os -s -std=gnu99 -D_GNU_SOURCE -D_REENTRANT -mcpu=cortex-a9 -mfpu=neon -mfloat-abi=hard -I"$root/usr/include/SDL" -Iupstream/vendor/yyjson -Iupstream/vendor/sha256 "$w"/src/*.c upstream/vendor/yyjson/yyjson.c upstream/vendor/sha256/sha256.c -o "$app/preview-editor" -lSDL_ttf -lSDL -lpng16 -lm -lpthread
cp upstream/assets/font.ttf "$app/assets/"
cp -r upstream/licenses "$app/"
cp upstream/assets/preview.png "$apps/Imgs/Preview Editor.png"
install -m755 'Preview Editor.sh' "$apps/Preview Editor.sh"
(cd "$w" && zip -qr app.zip Roms)
mv "$w/app.zip" BuildApp/Preview-Editor-EN-RU.zip
