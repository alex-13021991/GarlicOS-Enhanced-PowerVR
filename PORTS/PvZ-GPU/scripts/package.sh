#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
id=${1:-015}
case "$id" in 008|011|012|013|015) ;; *) echo "No public package for $id" >&2; exit 1;; esac
dir=${2:-.work/$id}
bash "$dir/package-gpu.sh"
cp "$dir"/BuildApp/PvZ-GPU-Test??.zip BuildApp/
(cd BuildApp && sha256sum *.zip > SHA256SUMS)
