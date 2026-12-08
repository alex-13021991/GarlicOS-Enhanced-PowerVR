#!/bin/sh
set -eu
cd "$(dirname "$0")"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cp -r upstream/. "$work/"
for patchfile in patches/*.patch; do patch -s -d "$work" -p1 < "$patchfile"; done
make -s -C "$work" -j4
cp -r resources/. "$work/pkg"
cp "$work/output/DinguxCommander" "$work/pkg/APPS/DinguxCommander/"
cp upstream/LICENSE.txt "$work/pkg/"
mkdir -p BuildApp
out=$(pwd)/BuildApp/Dingux-Commander-EN-RU.zip
(cd "$work/pkg" && zip -qr "$work/app.zip" .)
mv "$work/app.zip" "$out"
