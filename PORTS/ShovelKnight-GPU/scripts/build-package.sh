#!/usr/bin/env bash
set -euo pipefail

if [ "$#" -ne 3 ]; then
    echo "Usage: $0 <Koriki ZIP> <GOG installer> <output directory>"
    exit 1
fi

UPSTREAM="$(realpath "$1")"
GOG="$(realpath "$2")"
OUTPUT="$(realpath -m "$3")"

ROOT="$(cd "$(dirname "$0")/.." && pwd)"

for cmd in unzip realpath mktemp; do
    command -v "$cmd" >/dev/null || {
        echo "Missing dependency: $cmd"
        exit 1
    }
done

[ -f "$UPSTREAM" ] || exit 1
[ -f "$GOG" ] || exit 1

if [ -e "$OUTPUT" ]; then
    echo "ERROR: Output directory already exists: $OUTPUT"
    exit 1
fi

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

mkdir -p "$WORK/port"
mkdir -p "$WORK/gog"
mkdir -p "$WORK/package/Roms/PORTS"

echo "Extracting upstream Koriki package..."
unzip -q "$UPSTREAM" -d "$WORK/port"

echo "Extracting GOG installer..."

# GOG installers contain extra bytes before the ZIP archive.
# unzip may return status 1 because of this warning.
STATUS=0
unzip -q "$GOG" -d "$WORK/gog" || STATUS=$?

if [ "$STATUS" -gt 1 ]; then
    echo "ERROR: GOG extraction failed"
    exit 1
fi

GAME="$WORK/gog/data/noarch/game"
DEST="$WORK/package/Roms/PORTS"

[ -f "$GAME/32/ShovelKnight" ] || {
    echo "ERROR: 32-bit game executable not found"
    exit 1
}

[ -d "$GAME/32/lib" ] || exit 1
[ -d "$GAME/data" ] || exit 1

[ -f "$WORK/port/shovelknight/box86/box86" ] || exit 1
[ -f "$WORK/port/shovelknight/libShovelKnight.so" ] || exit 1

echo "Building game package..."

cp -a "$WORK/port/." "$DEST/"

mkdir -p "$DEST/shovelknight/gamedata"
cp -a "$GAME/." "$DEST/shovelknight/gamedata/"

# Remove the unused x86-64 game version.
rm -rf "$DEST/shovelknight/gamedata/64"

# Install the GarlicOS Enhanced PowerVR launcher.
cp "$ROOT/launcher/ShovelKnight.sh" "$DEST/ShovelKnight.sh"

chmod +x "$DEST/ShovelKnight.sh"
chmod +x "$DEST/shovelknight/box86/box86"
chmod +x "$DEST/shovelknight/gamedata/32/ShovelKnight"

mkdir -p "$DEST/shovelknight/savedata"

mkdir -p "$(dirname "$OUTPUT")"
mv "$WORK/package" "$OUTPUT"

echo
echo "Build completed successfully."
echo "Output: $OUTPUT"
du -sh "$OUTPUT"
