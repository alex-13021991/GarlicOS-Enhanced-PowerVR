#!/usr/bin/env bash

set -euo pipefail
export LC_ALL=C

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

IMAGE="garlicos-enhanced-kernel:ubuntu22.04"
JOBS="${JOBS:-$(nproc)}"

if ! command -v docker >/dev/null 2>&1; then
    echo "Docker is not installed." >&2
    echo "For native Ubuntu/WSL builds use ./build-wsl.sh" >&2
    exit 1
fi

echo "=== Build Docker environment ==="

docker build \
    -t "$IMAGE" \
    -f "$HERE/docker/Dockerfile" \
    "$HERE/docker"

echo "=== Build RG35XX kernel inside Docker ==="

docker run --rm \
    --user "$(id -u):$(id -g)" \
    -e HOME=/tmp \
    -e JOBS="$JOBS" \
    -v "$HERE:/workspace" \
    -w /workspace \
    "$IMAGE" \
    bash /workspace/build-wsl.sh "$@"

echo "=== Docker build completed ==="
