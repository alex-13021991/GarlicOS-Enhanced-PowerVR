#!/usr/bin/env bash

set -euo pipefail

echo "=== Update package lists ==="

sudo apt-get update

echo "=== Install kernel build dependencies ==="

sudo apt-get install -y \
    build-essential \
    git \
    bc \
    bison \
    flex \
    libncurses-dev \
    libssl-dev \
    libelf-dev \
    python3 \
    perl \
    rsync \
    cpio \
    kmod \
    file \
    wget \
    curl \
    xz-utils \
    unzip \
    u-boot-tools \
    ca-certificates

echo "=== Dependencies installed successfully ==="
