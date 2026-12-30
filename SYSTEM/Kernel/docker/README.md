# Docker installation and configuration

[Русский](README-RU.md) | [Kernel README](../README.md)

Docker provides an Ubuntu 22.04 build environment for
the RG35XX Linux 3.10.37 kernel.

## Requirements

- x86-64 Linux host or Ubuntu under WSL2.
- Docker Engine.
- Internet access.
- Sufficient free disk space for sources and build files.

The Docker daemon must have access to the repository directory.

Docker Desktop for Windows is not required.

If Docker is already installed and working, skip the installation
steps and proceed directly to the kernel build.

## 1. Enable systemd in WSL2

This step is only needed when installing Docker Engine inside WSL2.

Check the init system:

    ps -p 1 -o comm=

If systemd is not running, edit:

    sudo nano /etc/wsl.conf

Add or update the following section, preserving other settings:

    [boot]
    systemd=true

Then run in Windows PowerShell:

    wsl --shutdown

This command stops all running WSL distributions.
Start Ubuntu again.

## 2. Install Docker

The provided installer requires Ubuntu, systemd and sudo privileges.

From the SYSTEM/Kernel directory:

    bash ./docker/install-docker.sh

The script installs Docker Engine from the Ubuntu repository,
starts the service, configures user access and checks Docker operation.

Confirm docker group membership when prompted.

Warning: membership in the docker group grants effectively
root-level privileges.

Activate the group if necessary:

    newgrp docker

## 3. Verify Docker

    docker version
    docker info
    docker run --rm hello-world

Docker must be accessible without sudo.

## 4. Build the kernel

From the SYSTEM/Kernel directory:

    bash ./build.sh

The script builds or reuses the Docker image
`garlicos-enhanced-kernel:ubuntu22.04` using the
[Dockerfile](Dockerfile).

It downloads and verifies the pinned source archives,
applies all 33 patches and builds the kernel.

To limit parallel build jobs:

    JOBS=4 bash ./build.sh

Generated files are saved in `output/`.

See the [kernel README](../README.md) for installation instructions.

## 5. Docker service management

On systemd-based hosts:

    sudo systemctl status docker --no-pager
    sudo systemctl start docker
    sudo systemctl stop docker docker.socket

Check Docker disk usage:

    docker system df

On hosts without systemd, use the existing Docker service
management mechanism instead of the provided installer.
