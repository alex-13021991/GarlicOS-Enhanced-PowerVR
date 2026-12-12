#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
sdk=${SDK:-$HOME/RG35XX/RG35XX-SDK/arm-buildroot-linux-gnueabihf_sdk-buildroot}
stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT
ports="$stage/Roms/PORTS"
app="$ports/PlantsVsZombies GPU"
mkdir -p "$app/lib" "$ports/Imgs" BuildApp
cp package/*.sh "$ports/"
cp package/*.png "$ports/Imgs/"
cp -r LICENSE LICENSES VERSION config.ini launch.sh "$app/"
cp .work/build/PvZ "$app/"
cp -L .work/mpt/lib/libopenmpt.so.0 "$app/lib/"
"$sdk/bin/arm-buildroot-linux-gnueabihf-strip" "$app/PvZ" "$app/lib/libopenmpt.so.0"
out="$PWD/BuildApp/PvZ-GPU-Game-2.1.26.zip"
(cd "$stage"; zip -qr "$stage/port.zip" Roms)
mv "$stage/port.zip" "$out"
if [ "$#" -eq 2 ]; then
 python3 - "$1" "$app" <<'PY'
from pathlib import Path
from zipfile import ZipFile
import shutil,sys
root=Path(sys.argv[2])
with ZipFile(sys.argv[1]) as z:
    prefix='Roms/PORTS/PlantsVsZombies/'
    for item in z.infolist():
        name=item.filename.removeprefix(prefix)
        if name==item.filename or item.is_dir(): continue
        if name=='main_mmp.pak' or name.startswith('properties/'):
            path=(root/name).resolve()
            if root not in path.parents: raise ValueError(name)
            path.parent.mkdir(parents=True,exist_ok=True)
            with z.open(item) as src,path.open('wb') as dst: shutil.copyfileobj(src,dst)
assert (root/'main_mmp.pak').is_file() and (root/'properties/resources.xml').is_file()
PY
 mkdir -p "$(dirname "$2")"
 (cd "$stage"; zip -qr "$stage/personal.zip" Roms)
 cp "$stage/personal.zip" "$2"
fi
