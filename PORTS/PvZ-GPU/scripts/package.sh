#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
id=${1:-016}
case "$id" in 008|011|012|013|015|016) ;; *) echo "No public package for $id" >&2; exit 1;; esac
dir=${2:-.work/$id}
bash "$dir/package-gpu.sh"
if [ "$id" = 016 ]; then
 cp "$dir/BuildApp/PvZ-GPU-Game-2.1.16.zip" BuildApp/
else
 cp "$dir"/BuildApp/PvZ-GPU-Test??.zip BuildApp/
fi
(cd BuildApp && sha256sum *.zip > SHA256SUMS)
