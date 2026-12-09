#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"

SDK="${SDK:-$HOME/RG35XX/RG35XX-SDK/arm-buildroot-linux-gnueabihf_sdk-buildroot}"

CROSS="$SDK/bin/arm-buildroot-linux-gnueabihf-"
TOOLCHAIN="$SDK/share/buildroot/toolchainfile.cmake"

BUILD="$ROOT/build"
OUT="$BUILD/out"

FLAGS="-mcpu=cortex-a9 -mfpu=neon -mfloat-abi=hard"

export PATH="/usr/local/bin:/usr/bin:/bin:$SDK/bin"
export LC_ALL=C

if [[ ! -x "${CROSS}g++" ]]; then
    echo "ERROR: Compiler not found"
    exit 1
fi

if [[ ! -f "$TOOLCHAIN" ]]; then
    echo "ERROR: CMake toolchain not found"
    exit 1
fi

SYSROOT="$("${CROSS}g++" -print-sysroot)"

mkdir -p "$BUILD" "$OUT"

echo "=== MTP Server for RG35XX ==="
"${CROSS}g++" --version

cmake \
    -S "$ROOT" \
    -B "$BUILD" \
    -DCMAKE_TOOLCHAIN_FILE="$TOOLCHAIN" \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_C_FLAGS="$FLAGS" \
    -DCMAKE_CXX_FLAGS="$FLAGS" \
    -DBoost_USE_STATIC_LIBS=OFF \
    -DBoost_NO_BOOST_CMAKE=ON \
    -DBOOST_ROOT="$SYSROOT/usr" \
    -DBoost_NO_SYSTEM_PATHS=ON \
    2>&1 | tee "$BUILD/configure.log"

cmake --build "$BUILD" \
    --parallel "$(nproc)" \
    2>&1 | tee "$BUILD/build.log"

install -m 755 "$BUILD/server/mtp-server" "$OUT/mtp-server"

"${CROSS}strip" "$OUT/mtp-server"

cd "$OUT"

sha256sum mtp-server > SHA256SUMS

echo
echo "=== Build complete ==="
file mtp-server
ls -lh mtp-server
cat SHA256SUMS

echo
echo "=== Dynamic dependencies ==="
"${CROSS}readelf" -d mtp-server | grep NEEDED
