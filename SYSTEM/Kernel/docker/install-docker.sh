#!/usr/bin/env bash

set -euo pipefail
export LC_ALL=C

echo "========================================"
echo " Docker installation and configuration"
echo " GarlicOS Enhanced PowerVR"
echo "========================================"

if [[ "$EUID" -eq 0 ]]; then
    echo "Run this script as a regular user, not root." >&2
    exit 1
fi

TARGET_USER="$(id -un)"

echo "=== Check operating system ==="

source /etc/os-release

echo "Distribution: $PRETTY_NAME"
echo "Architecture: $(uname -m)"
echo "User:         $TARGET_USER"

if [[ "$ID" != "ubuntu" ]]; then
    echo "This installer supports Ubuntu only." >&2
    exit 1
fi

if [[ "$(uname -m)" != "x86_64" ]]; then
    echo "The kernel build requires an x86_64 host." >&2
    exit 1
fi

echo "=== Check systemd ==="

if [[ "$(ps -p 1 -o comm=)" != "systemd" ]]; then
    echo "systemd is not running." >&2
    echo "For WSL, enable systemd in /etc/wsl.conf:" >&2
    echo "[boot]" >&2
    echo "systemd=true" >&2
    echo "Then restart WSL using wsl --shutdown." >&2
    exit 1
fi

echo "=== Check Docker installation ==="

if command -v docker >/dev/null 2>&1; then

    echo "Docker is already installed."

else

    echo "=== Update package lists ==="

    sudo apt-get update

    echo "=== Install Docker Engine ==="

    sudo apt-get install -y docker.io

fi

echo "=== Enable and start Docker ==="

sudo systemctl enable --now docker

sudo systemctl is-active --quiet docker

echo "=== Configure Docker user permissions ==="

if ! getent group docker >/dev/null; then
    sudo groupadd docker
fi

echo
echo "WARNING:"
echo "Membership in the docker group grants"
echo "effectively root-level privileges."
echo

if id -nG "$TARGET_USER" | tr ' ' '\n' \
    | grep -Fxq docker
then
    echo "User is already a member of the docker group."
else
    read -r -p "Add $TARGET_USER to docker group? [y/N] " ANSWER

    case "$ANSWER" in
        y|Y|yes|YES)
            sudo usermod -aG docker "$TARGET_USER"
            ;;
        *)
            echo "Docker group configuration skipped."
            echo "The project build.sh requires Docker access."
            exit 1
            ;;
    esac
fi

echo "=== Verify Docker Engine ==="

sudo docker version

sudo docker info --format \
    'Driver={{.Driver}} CgroupDriver={{.CgroupDriver}} CgroupVersion={{.CgroupVersion}}'

echo "=== Test hello-world container ==="

sudo docker run --rm hello-world

echo "=== Test Ubuntu 22.04 container ==="

sudo docker run --rm ubuntu:22.04 bash -c '
    cat /etc/os-release
    echo "Architecture: $(uname -m)"
    echo "CPU threads: $(nproc)"
'

echo "=== Docker disk usage ==="

sudo docker system df

echo "========================================"
echo " DOCKER INSTALLATION TESTS PASSED"
echo "========================================"

if docker info >/dev/null 2>&1; then

    echo "Docker is accessible without sudo."
    echo "You can now run ./build.sh"

else

    echo "Activate the docker group in your terminal:"
    echo
    echo "    newgrp docker"
    echo
    echo "Then verify:"
    echo
    echo "    docker info"
    echo
    echo "And run the kernel build:"
    echo
    echo "    ./build.sh"

fi
