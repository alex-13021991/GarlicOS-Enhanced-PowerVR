# RG35XX Kernel v0.21

[Русский](README-RU.md) | [Kernel patches](PATCHES.md)

Linux kernel for GarlicOS Enhanced PowerVR on the original
Anbernic RG35XX (2022), based on the Actions S500 platform.

RG35XX Plus, H, Pro and 2024 models are not supported.

## Kernel specifications

| Parameter | Value |
|---|---|
| Linux kernel | 3.10.37 |
| Project kernel version | v0.21 |
| Architecture | ARMv7-A |
| Compiler | Linaro GCC 4.9.4 (2017.01) |
| Build number | 13 |
| Build identity | root@rg35xx |
| Patch series | 33 patches |

## Sources and credits

The kernel is based on:

- [rg35xx-cfw/s500_kernel](https://github.com/rg35xx-cfw/s500_kernel)
  — base kernel sources.
- [MiaUI-GPU-RG35XX](https://github.com/miaui-cfw/MiaUI-GPU-RG35XX)
  — original patches 0001–0026 and the uImage packing tool.

Most of the kernel adaptation and driver development is the work
of the MiaUI developers. Many thanks for their research and work.

GarlicOS Enhanced PowerVR adds patches 0027–0033, including
changes reconstructed from later MiaUI kernels in patches 0029–0030.

See the [patch guide](PATCHES.md) for details.

Source revisions and compiler parameters are pinned in
[sources.conf](sources.conf).

The build scripts automatically download the required archives,
verify SHA-256 checksums, apply 26 original MiaUI patches followed
by seven additional patches and build the kernel.

## Build using WSL / Ubuntu 24.04

Use an x86-64 Ubuntu 24.04 environment.
Under WSL, keep the repository in the Linux filesystem.

Clone the repository:

    git clone https://github.com/alex-13021991/GarlicOS-Enhanced-PowerVR.git
    cd GarlicOS-Enhanced-PowerVR/SYSTEM/Kernel

Install all required dependencies before the first build:

    bash ./install-dependencies.sh

The script installs build-essential, git, bc, bison, flex,
libncurses-dev, libssl-dev, libelf-dev, python3, perl, rsync,
cpio, kmod, file, wget, curl, xz-utils, unzip, u-boot-tools
and ca-certificates.

Build the kernel:

    bash ./build-wsl.sh

## Build using Docker

Docker must be installed and running.
See the [Docker setup guide](docker/README.md).

The build uses Ubuntu 22.04 inside the container.
All build dependencies are installed by the Dockerfile.

    bash ./build.sh

## Build options

For either build method, the parallel job count can be limited:

    JOBS=4 bash ./build-wsl.sh

or:

    JOBS=4 bash ./build.sh

The default build process prepares clean kernel sources.
Downloaded archives are cached and reused.

To prepare the sources separately:

    bash ./prepare-sources.sh

To build using the same prepared sources:

    bash ./build-wsl.sh --prepared

Use a fresh preparation after changing patches or configuration.

## Build output

Generated files are placed in `output/`:

- `uImage-rg35xx` — bootable kernel.
- `zImage` — compressed Linux kernel.
- `kernel.config` — final kernel configuration.
- `System.map` — kernel symbol map.
- `SHA256SUMS` — output checksums.

Verify the generated files:

    (cd output && sha256sum -c SHA256SUMS)

Downloaded archives and generated build files are kept locally
and are not included in the Git repository.

## Installation

Back up the existing kernel and use a compatible firmware
installation on the original RG35XX.

Copy `output/uImage-rg35xx` to the first FAT boot partition
of TF1 as `uImage`.

Keep the existing DTB and ramdisk unchanged when upgrading
from a compatible kernel installation.

After booting, verify the kernel version:

    cat /proc/version

The expected version is Linux 3.10.37, build #13, root@rg35xx.
