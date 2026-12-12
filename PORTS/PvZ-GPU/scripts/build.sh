#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
id=${1:-015}
dir=$(./scripts/restore-version.sh "$id" "${2:-.work/$id}")
cd "$dir"
if [ "$id" = 001 ]; then
 cp "${CPU_SYSROOT_ARCHIVE:?Set CPU_SYSROOT_ARCHIVE to the absolute path of garlicos-1.4.9-sysroot.tar.gz}" vendor/
 exec bash scripts/build.sh
fi
exec bash build-gpu.sh
