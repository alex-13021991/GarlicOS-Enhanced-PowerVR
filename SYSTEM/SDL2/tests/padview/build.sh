#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
base="$HOME/RG35XX"
project="$(cd ../.. && pwd)"
sdk="${SDK:-$base/SDK/arm-buildroot-linux-gnueabihf_sdk-buildroot}"
cc="$sdk/bin/arm-buildroot-linux-gnueabihf-gcc"
dist="$(realpath "${1:?Usage: build.sh /path/to/SDL2/dist}")"
lib="$dist/lib/libSDL2-2.0.so.0"

test -x "$cc"
test -f "$lib"
test -f "$dist/include/SDL2/SDL.h"
test -f "$dist/share/licenses/SDL2/LICENSE.txt"

sha256sum "$lib"
mkdir -p "$base/999_Out"

out=$(mktemp -d "$base/999_Out/PadView-Test03.XXXXXX")
echo "Output directory $out"
d="$out/DATA/CFW/PadView-Test03"
mkdir -p "$d/lib" "$out/DATA/Roms/APPS"
cp "$lib" "$d/lib/"
cp "$dist/share/licenses/SDL2/LICENSE.txt" "$d/LICENSE-SDL2.txt"
install -m 755 launch.sh "$out/DATA/Roms/APPS/PadView Test03.sh"
if [[ -s "$project/tests/direct-egl/powervr.ini" ]]; then
    cp "$project/tests/direct-egl/powervr.ini" "$d/"
else
    unzip -p "$project/releases/SDL2-PowerVR-Runtime-0.1.0.zip" powervr.ini > "$d/powervr.ini"
fi
"$cc" -std=gnu11 -O2 -Wall -Wextra -mcpu=cortex-a9 -mfpu=neon -mfloat-abi=hard \
    -I"$dist/include/SDL2" pad.c -L"$dist/lib" -Wl,--disable-new-dtags,-rpath,'$ORIGIN/lib' \
    -Wl,-rpath-link,"$sdk/arm-buildroot-linux-gnueabihf/sysroot/usr/lib" \
    -lSDL2 -ldl -o "$d/padview"
file "$d/padview"
LC_ALL=C readelf -d "$d/padview" | grep -E 'NEEDED|RPATH'
python3 - "$out" <<'PY'
from pathlib import Path
from zipfile import ZipFile,ZIP_DEFLATED
import sys
o=Path(sys.argv[1])
root=o/'DATA'
p=o/'PadView-Test03-DATA.zip'
with ZipFile(p,'x',ZIP_DEFLATED) as z:
    for f in sorted(root.rglob('*')):
        if f.is_file(): z.write(f,f.relative_to(root))
with ZipFile(p) as z:
    assert z.testzip() is None
    assert len(z.namelist())==5
print("READY",p)
PY
