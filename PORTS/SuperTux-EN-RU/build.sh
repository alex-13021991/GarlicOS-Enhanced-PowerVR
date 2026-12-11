#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
for v in en ru; do python3 upstream/scripts/prepare-source.py "$v" --work "$work"; done
src="$work/ru/source"
python3 tools/prepare.py "$src"
sdk=${SDK:-$HOME/RG35XX/RG35XX-SDK/arm-buildroot-linux-gnueabihf_sdk-buildroot}
cross="$sdk/bin/arm-buildroot-linux-gnueabihf"
root=$("$cross-gcc" -print-sysroot)
"$cross-gcc" -O2 -D_GNU_SOURCE -c "$src/platform/language.c" -o "$work/language.o"
make -C "$src" -f Makefile.rg35xx -j8 SDK="$sdk" SYSROOT="$root" CXX="$cross-g++" CPU='-marm -mcpu=cortex-a9 -mfpu=neon -mfloat-abi=hard' LDLIBS="$work/language.o -lSDL_mixer -lSDL_image -lSDL_gfx -lSDL -lz -lm -lpthread"
cp -r upstream/package "$work/install"
app="$work/install/Roms/PORTS/SuperTux"
install -m755 "$src/supertux" "$app/supertux"
"$cross-strip" "$app/supertux"
for v in en ru; do python3 "$src/tools/pack.py" "$work/$v/source/data" "$app/data.$v.pak"; done
cp "$src"/{COPYING,AUTHORS} "$app/"
mkdir "$app/LICENSES"
cp "$src/data/fonts/LICENSE-DejaVu.txt" "$app/LICENSES/"
sed -i '/unset LD_LIBRARY_PATH/a export LD_PRELOAD=/usr/lib/libSDL-1.2.so.0.11.4' "$app/launch.sh"
mkdir -p BuildApp
(cd "$work/install" && zip -qr "$work/game.zip" Roms)
mv "$work/game.zip" BuildApp/SuperTux-EN-RU.zip
