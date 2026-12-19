#!/usr/bin/env bash

set -euo pipefail
export LC_ALL=C

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

source "$HERE/sources.conf"

DOWNLOADS="$HERE/downloads"
WORK="$HERE/work"

mkdir -p "$DOWNLOADS" "$WORK"

download()
{
    local url="$1"
    local file="$2"

    if [[ -s "$file" ]]; then
        echo "Already downloaded: $(basename "$file")"
        return
    fi

    curl -fL --retry 3 \
        -o "$file.part" "$url"

    mv "$file.part" "$file"
}

echo "=== Verify local patches and configuration ==="

(
    cd "$HERE"
    sha256sum -c checksums/local.sha256
)

echo "=== Download Linux kernel ==="

download \
    "$KERNEL_REPO/archive/$KERNEL_COMMIT.tar.gz" \
    "$DOWNLOADS/s500_kernel-$KERNEL_COMMIT.tar.gz"

echo "=== Download MiaUI ==="

download \
    "$MIAUI_REPO/archive/$MIAUI_COMMIT.tar.gz" \
    "$DOWNLOADS/MiaUI-$MIAUI_COMMIT.tar.gz"

echo "=== Download Linaro toolchain ==="

download \
    "$TOOLCHAIN_URL/$TOOLCHAIN.tar.xz" \
    "$DOWNLOADS/$TOOLCHAIN.tar.xz"

echo "=== Verify toolchain checksum ==="

(
    cd "$DOWNLOADS"

    printf '%s  %s\n' \
        "$TOOLCHAIN_SHA256" \
        "$TOOLCHAIN.tar.xz" | sha256sum -c -
)

echo "=== Verify downloaded archives ==="

(
    cd "$DOWNLOADS"
    sha256sum -c "$HERE/checksums/downloads.sha256"
)

echo "=== Extract MiaUI ==="

tar -xzf \
    "$DOWNLOADS/MiaUI-$MIAUI_COMMIT.tar.gz" \
    -C "$WORK"

MIAUI="$WORK/MiaUI-GPU-RG35XX-$MIAUI_COMMIT/src/kernel-rg35xx"

echo "=== Verify MiaUI patches and tools ==="

(
    cd "$MIAUI"
    sha256sum -c "$HERE/checksums/miaui.sha256"
)

echo "=== Check kernel archive ==="

tar -tzf \
    "$DOWNLOADS/s500_kernel-$KERNEL_COMMIT.tar.gz" \
    > /dev/null

echo "=== Check toolchain archive ==="

tar -tJf \
    "$DOWNLOADS/$TOOLCHAIN.tar.xz" \
    > /dev/null

echo "=== Downloads completed successfully ==="

du -sh "$DOWNLOADS"
