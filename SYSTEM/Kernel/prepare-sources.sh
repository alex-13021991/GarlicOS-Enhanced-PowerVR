#!/usr/bin/env bash

set -euo pipefail
export LC_ALL=C

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

source "$HERE/sources.conf"

DOWNLOADS="$HERE/downloads"
WORK="$HERE/work"
BUILD="$HERE/build"

SRC="$BUILD/s500_kernel-$KERNEL_COMMIT"
TC="$BUILD/$TOOLCHAIN"

MIAUI="$WORK/MiaUI-GPU-RG35XX-$MIAUI_COMMIT/src/kernel-rg35xx"

echo "=== Download and verify sources ==="

"$HERE/download-sources.sh"

mkdir -p "$BUILD"

echo "=== Prepare clean kernel sources ==="

# Remove only generated kernel sources and build output.
rm -rf -- "$SRC" "$BUILD/out"

tar -xzf \
    "$DOWNLOADS/s500_kernel-$KERNEL_COMMIT.tar.gz" \
    -C "$BUILD"

echo "=== Extract compiler ==="

if [[ ! -x "$TC/bin/arm-linux-gnueabihf-gcc" ]]; then
    tar -xJf \
        "$DOWNLOADS/$TOOLCHAIN.tar.xz" \
        -C "$BUILD"
fi

test -x "$TC/bin/arm-linux-gnueabihf-gcc"

echo "=== Initialize temporary kernel Git repository ==="

cd "$SRC"

git init -q

git config core.autocrlf false
git config user.name "Kernel Build"
git config user.email "kernel-build@localhost"
git config commit.gpgsign false

git add -A
git commit -q -m "Original s500 kernel $KERNEL_COMMIT"

echo "=== Apply 26 MiaUI patches ==="

MIAUI_PATCHES=("$MIAUI"/patches/00{01..26}-*.patch)

test "${#MIAUI_PATCHES[@]}" -eq 26

git am --keep-cr "${MIAUI_PATCHES[@]}"

echo "=== Apply GarlicOS Enhanced patches ==="

LOCAL_PATCHES=("$HERE"/patches/00{27..33}-*.patch)

test "${#LOCAL_PATCHES[@]}" -eq 7

git am --keep-cr "${LOCAL_PATCHES[@]}"

echo "=== Verify patch history ==="

test "$(git rev-list --count HEAD)" -eq 34
test -z "$(git status --porcelain)"
test ! -d .git/rebase-apply

echo "=== Install kernel configuration ==="

mkdir -p "$BUILD/out"

cp "$HERE/config/garlicos-enhanced.config" \
    "$BUILD/out/.config"

echo "=== Kernel configuration checksum ==="

sha256sum "$BUILD/out/.config"

echo "=== Last kernel commits ==="

git log -5 --oneline

echo "=== Total commits ==="

git rev-list --count HEAD

echo "=== Sources prepared successfully ==="

echo "Kernel:    $SRC"
echo "Toolchain: $TC"
echo "Output:    $BUILD/out"
