#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"

VERSION="1.36.1"

SDK="${SDK:-$HOME/RG35XX/RG35XX-SDK/arm-buildroot-linux-gnueabihf_sdk-buildroot}"

CROSS="$SDK/bin/arm-buildroot-linux-gnueabihf-"

export PATH="/usr/local/bin:/usr/bin:/bin"
export LC_ALL=C

if [[ ! -x "${CROSS}gcc" ]]; then
    echo "ERROR: SDK compiler not found:"
    echo "${CROSS}gcc"
    exit 1
fi

mkdir -p "$ROOT/build"

WORK="$(mktemp -d "$ROOT/build/work.XXXXXX")"
trap 'rm -rf "$WORK"' EXIT

echo "=== BusyBox $VERSION for RG35XX ==="
"${CROSS}gcc" --version

tar -xjf "$ROOT/busybox-$VERSION.tar.bz2" -C "$WORK"

cd "$WORK/busybox-$VERSION"

cp "$ROOT/.config" .config

make CROSS_COMPILE="$CROSS" oldconfig </dev/null

make -j"$(nproc)" \
    CROSS_COMPILE="$CROSS" busybox \
    2>&1 | tee "$ROOT/build/build.log"

install -m 755 busybox "$ROOT/build/busybox"

cd "$ROOT/build"

sha256sum busybox > SHA256SUMS

echo
echo "=== Build complete ==="
file busybox
ls -lh busybox
cat SHA256SUMS
