#!/bin/sh
set -eu
cd "$(dirname "$0")"
w=$(mktemp -d)
trap 'rm -rf "$w"' EXIT
sdk=${SDK:-$HOME/RG35XX/RG35XX-SDK/arm-buildroot-linux-gnueabihf_sdk-buildroot}
cc=$sdk/bin/arm-buildroot-linux-gnueabihf-gcc
root=$("$cc" -print-sysroot)
apps="$w/Roms/APPS"
app="$apps/SystemSetting"
mkdir -p "$app/res" "$apps/Imgs" BuildApp
"$cc" -Os -s -std=gnu99 -D_GNU_SOURCE -mcpu=cortex-a9 -mfpu=neon -mfloat-abi=hard -I"$root/usr/include/SDL" src/*.c -o "$app/system-setting" -lSDL_ttf -lSDL -lm
install -m755 'System Setting.sh' "$apps/"
cp 'upstream/resources/Imgs/USB Manager.png' "$apps/Imgs/System Setting.png"
cp FreeSans.ttf "$app/res/"
cp -r licenses "$app/"
(cd "$w" && zip -qr app.zip Roms)
mv "$w/app.zip" BuildApp/System-Setting-EN-RU.zip
