#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
for v in en ru; do python3 upstream/scripts/prepare-source.py "$v" --work "$work"; done
src="$work/ru/source"
python3 tools/prepare.py "$src"
python3 gpu/prepare.py "$src"
pvr=${PVR_SDL2:-$HOME/RG35XX/RG35XX-Development/GarlicOS-Enhanced-PowerVR-SDL2}
sdk=${SDK:-$HOME/RG35XX/RG35XX-SDK/arm-buildroot-linux-gnueabihf_sdk-buildroot}
cross="$sdk/bin/arm-buildroot-linux-gnueabihf"
root=$("$cross-gcc" -print-sysroot)
"$cross-gcc" -O2 -D_GNU_SOURCE -c "$src/platform/language.c" -o "$work/language.o"
"$cross-gcc" -std=gnu11 -O2 -D_GNU_SOURCE -I"$pvr/dist/include/SDL2" -c gpu/gpu.c -o "$work/gpu.o"
make -C "$src" -f Makefile.rg35xx -j8 SDK="$sdk" SYSROOT="$root" CXX="$cross-g++" CPU='-marm -mcpu=cortex-a9 -mfpu=neon -mfloat-abi=hard' LDLIBS="$work/gpu.o -ldl $work/language.o -lSDL_mixer -lSDL_image -lSDL_gfx -lSDL -lz -lm -lpthread"
cp -r upstream/package "$work/install"
ports="$work/install/Roms/PORTS"
app="$ports/SuperTuxGPU"
mv "$ports/SuperTux" "$app"
sed 's|/SuperTux"|/SuperTuxGPU"|' "$ports/SuperTux.sh" > "$ports/SuperTux GPU.sh"
chmod +x "$ports/SuperTux GPU.sh"
rm "$ports/SuperTux.sh"
mv "$ports/Imgs/SuperTux.png" "$ports/Imgs/SuperTux GPU.png"
cp "$pvr/dist/SDL2-PowerVR-Test/powervr.ini" "$app/"
install -m755 "$src/supertux" "$app/supertux"
"$cross-strip" "$app/supertux"
for v in en ru; do python3 "$src/tools/pack.py" "$work/$v/source/data" "$app/data.$v.pak"; done
cp "$src"/{COPYING,AUTHORS} "$app/"
mkdir "$app/LICENSES"
cp "$src/data/fonts/LICENSE-DejaVu.txt" "$app/LICENSES/"
install -m755 gpu/launch.sh "$app/launch.sh"
mkdir -p BuildApp
(cd "$work/install" && zip -qr "$work/game.zip" Roms)
mv "$work/game.zip" BuildApp/SuperTux-GPU-EN-RU.zip
