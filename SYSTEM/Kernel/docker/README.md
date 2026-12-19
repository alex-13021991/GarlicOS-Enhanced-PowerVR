# Docker Installation and Configuration

[Русский](README-RU.md)

Docker is the recommended build environment for
the GarlicOS Enhanced PowerVR Linux 3.10.37 kernel
for the original Anbernic RG35XX (2022).

## Requirements

- Ubuntu on an x86_64 host.
- Docker Engine support.
- Running systemd.
- Internet access.
- sudo privileges.
- On Windows, WSL2 with Ubuntu installed.

Installation and operation were validated on
Ubuntu 24.04.5 LTS under WSL2 using Docker
Engine 29.1.3.

Docker Desktop for Windows is not required.

## 1. Enable systemd in WSL2

Check the init system:

    ps -p 1 -o comm=

If the command returns systemd, proceed to
the next section.

Otherwise, open:

    sudo nano /etc/wsl.conf

Add or update the following section while
preserving other existing settings:

    [boot]
    systemd=true

Then run the following command in Windows PowerShell:

    wsl --shutdown

Warning: this command stops all running
WSL distributions.

Start Ubuntu again.

## 2. Automatic Docker Installation

From the SYSTEM/Kernel directory, run:

    ./docker/install-docker.sh

The script installs Docker Engine from the
standard Ubuntu repository, starts the Docker
service, configures user permissions and
validates container execution.

Confirm docker group membership when prompted.

Warning: membership in the docker group grants
effectively root-level privileges.

Activate the group in your terminal:

    newgrp docker

## 3. Manual Docker Installation

Alternatively, install Docker manually:

    sudo apt-get update
    sudo apt-get install -y docker.io
    sudo systemctl enable --now docker
    sudo usermod -aG docker "$USER"
    newgrp docker

## 4. Verify Docker

    docker version
    docker info
    docker run --rm hello-world
    docker run --rm ubuntu:22.04 cat /etc/os-release

All commands should work without sudo.

## 5. Build the Kernel

From the SYSTEM/Kernel directory:

    ./build.sh

The script automatically creates an Ubuntu 22.04
container environment, downloads and verifies
sources, applies patches and compiles the kernel.

To limit the number of build threads:

    JOBS=4 ./build.sh

Build artifacts are saved in the output/ directory.

## 6. Docker Service Management

Check service status:

    sudo systemctl status docker --no-pager

Stop Docker:

    sudo systemctl stop docker docker.socket

Start Docker:

    sudo systemctl start docker

Disable automatic startup:

    sudo systemctl disable --now docker docker.socket

Check Docker disk usage:

    docker system df

## 7. Validation Results

Validation date: December 19, 2026.

- Host: Ubuntu 24.04.5 LTS / WSL2.
- Docker Engine: 29.1.3.
- Containerd: 2.2.1.
- Storage driver: overlayfs.
- Cgroups: v1.
- Container: Ubuntu 22.04.5 LTS.
- Compiler: Linaro GCC 4.9.4.
- Kernel: Linux 3.10.37.
- Kernel symbols: 43,289.
- External modules: 53.
- uImage size: 3,271,512 bytes.
- Build time: 1 minute 57 seconds, 12 threads.

The kernel configuration, symbol names and types,
and built-in module list match the reference
Test03 build.

The external module list matches the native
Ubuntu 24.04 build.

uImage header, CRC32 and SHA256 integrity
checks passed successfully.

Bit-for-bit binary reproducibility is not claimed.
On December 19, 2026, the Docker-built kernel
was successfully tested on the original Anbernic RG35XX.
The kernel operates normally on physical hardware.

## 8. Additional Information

The Dockerfile uses Ubuntu 22.04.
Package versions inside the image may change
as Ubuntu repositories are updated.

Native compilation without Docker is also supported:

    ./install-dependencies.sh
    ./build-wsl.sh
