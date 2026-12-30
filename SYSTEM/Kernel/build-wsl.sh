#!/usr/bin/env bash

set -euo pipefail
export LC_ALL=C

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

source "$HERE/sources.conf"

BUILD="$HERE/build"
OUTPUT="$HERE/output"

SRC="$BUILD/s500_kernel-$KERNEL_COMMIT"
TC="$BUILD/$TOOLCHAIN"
OUT="$BUILD/out"

MIAUI="$HERE/work/MiaUI-GPU-RG35XX-$MIAUI_COMMIT/src/kernel-rg35xx"

JOBS="${JOBS:-$(nproc)}"

START_TIME="$(date +%s)"

case "${1:-}" in
    "")
        "$HERE/prepare-sources.sh"
        ;;
    --prepared)
        echo "=== Using prepared kernel sources ==="
        ;;
    *)
        echo "Usage: $0 [--prepared]" >&2
        exit 1
        ;;
esac

echo "=== Verify build environment ==="

test -d "$SRC/.git"
test -f "$OUT/.config"
test -x "$TC/bin/arm-linux-gnueabihf-gcc"
test -f "$MIAUI/tools/mkuimage.py"

test "$(git -C "$SRC" rev-list --count HEAD)" -eq 34
test -z "$(git -C "$SRC" status --porcelain)"

(
    cd "$HERE"
    sha256sum -c checksums/local.sha256
)

(
    cd "$MIAUI"
    sha256sum -c "$HERE/checksums/miaui.sha256"
)

mkdir -p "$OUTPUT"

export KBUILD_BUILD_USER
export KBUILD_BUILD_HOST
export KBUILD_BUILD_VERSION

X=(
    ARCH=arm
    "CROSS_COMPILE=$TC/bin/arm-linux-gnueabihf-"
    "O=$OUT"
    HOSTCFLAGS=-fcommon
)

echo "=== Compiler ==="

"$TC/bin/arm-linux-gnueabihf-gcc" --version

echo "=== Build configuration ==="

echo "Kernel: $KERNEL_VERSION"
echo "Jobs:   $JOBS"
echo "Source: $SRC"
echo "Output: $OUT"

cp "$HERE/config/garlicos-enhanced.config" \
    "$OUT/.config"

echo "=== Configure kernel ==="

make -C "$SRC" "${X[@]}" olddefconfig \
    2>&1 | tee "$OUTPUT/configure.log"

echo "=== Verify required kernel options ==="

for option in \
    CONFIG_SWAP=y \
    CONFIG_INPUT_JOYDEV=y \
    CONFIG_INPUT_EVDEV=y \
    CONFIG_KEYBOARD_GPIO_POLLED=y \
    CONFIG_EXFAT_FS=y \
    CONFIG_ZSMALLOC=y \
    CONFIG_ZRAM=y \
    CONFIG_USB_STORAGE=y \
    CONFIG_SCSI=y \
    CONFIG_BLK_DEV_SD=y
do
    grep -Fx "$option" "$OUT/.config"
done

grep -Fx \
    '# CONFIG_ANDROID_LOW_MEMORY_KILLER is not set' \
    "$OUT/.config"

echo "=== Compile kernel and modules ==="

make -C "$SRC" "${X[@]}" \
    -j"$JOBS" zImage modules \
    2>&1 | tee "$OUTPUT/build.log"

echo "=== Verify kernel version ==="

ACTUAL_VERSION="$(make -s -C "$SRC" "${X[@]}" kernelrelease)"

echo "$ACTUAL_VERSION"

test "$ACTUAL_VERSION" = "$KERNEL_VERSION"

echo "=== Create uImage ==="

python3 "$MIAUI/tools/mkuimage.py" \
    "$OUT/arch/arm/boot/zImage" \
    "$OUTPUT/uImage-rg35xx"

cp "$OUT/arch/arm/boot/zImage" \
    "$OUTPUT/zImage"

cp "$OUT/.config" \
    "$OUTPUT/kernel.config"

cp "$OUT/System.map" \
    "$OUTPUT/System.map"

echo "=== Verify uImage header ==="

mkimage -l "$OUTPUT/uImage-rg35xx"

echo "=== Verify uImage CRC and payload ==="

python3 - "$OUTPUT/uImage-rg35xx" "$OUTPUT/zImage" <<'PY'
import sys
import struct
import zlib
from pathlib import Path

image = Path(sys.argv[1]).read_bytes()
zimage = Path(sys.argv[2]).read_bytes()

assert len(image) >= 64, "Invalid uImage size"

header = bytearray(image[:64])
payload = image[64:]

magic, hcrc, timestamp, size, load, entry, dcrc = \
    struct.unpack(">7I", header[:28])

assert magic == 0x27051956, "Invalid magic"
assert size == len(payload), "Invalid payload size"
assert load == 0x8000, "Invalid load address"
assert entry == 0x8000, "Invalid entry point"
assert payload == zimage, "Payload differs from zImage"

header[4:8] = b"\0" * 4

assert zlib.crc32(header) & 0xffffffff == hcrc, \
    "Header CRC mismatch"

assert zlib.crc32(payload) & 0xffffffff == dcrc, \
    "Data CRC mismatch"

print("uImage magic:      OK")
print("Header CRC32:      OK")
print("Payload CRC32:     OK")
print("Load address:      OK")
print("Entry point:       OK")
print("Payload integrity: OK")
PY

echo "=== Generate output checksums ==="

(
    cd "$OUTPUT"

    sha256sum \
        uImage-rg35xx \
        zImage \
        kernel.config \
        System.map \
        > SHA256SUMS

    sha256sum -c SHA256SUMS
)

echo "=== Kernel files ==="

file "$OUTPUT/uImage-rg35xx"
file "$OUTPUT/zImage"
file "$OUT/vmlinux"

echo "=== Kernel modules ==="

find "$OUT" -type f -name '*.ko' | wc -l

echo "=== Output files ==="

ls -lh "$OUTPUT"

END_TIME="$(date +%s)"
ELAPSED="$((END_TIME - START_TIME))"

echo "=== BUILD COMPLETED SUCCESSFULLY ==="

echo "Build time: $((ELAPSED / 60)) min $((ELAPSED % 60)) sec"
echo "Kernel: $OUTPUT/uImage-rg35xx"
