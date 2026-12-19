# Linux 3.10.37 Kernel for GarlicOS Enhanced PowerVR

[Русский](README-RU.md)

## Overview

This directory provides a standalone build toolkit
for the modified Linux 3.10.37 kernel targeting the
original Anbernic RG35XX (2022), based on the
Actions Semiconductor ATM7039S platform.

The kernel targets GarlicOS Enhanced PowerVR,
based on GarlicOS 1.4.9.

It is not intended for RG35XX Plus, RG35XX H,
RG35XX 2024, RG35XX SP or RG35XX Pro.

The goal is to provide a reproducible source
preparation and compilation workflow without
requiring access to private developer repositories.

Full Linux sources, third-party patches and the
cross-compiler are not duplicated in this repository.
They are downloaded automatically.

## Upstream Projects

- Linux s500 kernel:
  https://github.com/rg35xx-cfw/s500_kernel

- MiaUI GPU RG35XX:
  https://github.com/miaui-cfw/MiaUI-GPU-RG35XX

- GarlicOS Enhanced PowerVR:
  https://github.com/alex-13021991/GarlicOS-Enhanced-PowerVR

Pinned s500 kernel revision:

    81cc77b59250341b9abe90ed4188cde7b7aa1eeb

Pinned MiaUI repository revision:

    97135d63c67c231ed6acd49af1a7f09d49a77fe7

Cross-compiler:

    Linaro GCC 4.9.4 (2017.01)
    arm-linux-gnueabihf

Source revisions and download locations are defined
in sources.conf.

## Development History

| Stage | Description |
|---|---|
| Test00 | Reproduction of the original MiaUI 3.0 kernel |
| Test01 | Restoration of GarlicOS 1.4.9 input compatibility |
| Test02 | Restoration and validation of SWAP and ZRAM |
| Test03 | Kernel integration into GarlicOS Enhanced PowerVR |
| 2026-12-19 | Standalone WSL2 and Docker build validation |

The stable Test03 kernel was integrated into
GarlicOS Enhanced PowerVR 0.16.

## Kernel Modifications

Two additional patches are applied after the
26 original MiaUI patches.

### 0027 — Restore Legacy Input Compatibility

[Patch 0027](patches/0027-input-restore-garlicos-legacy-gamepad-axes.patch)

Restores compatibility with the original
GarlicOS 1.4.9 input interface.

Changes include:

- Restoration of legacy D-pad axis representation.
- Restoration of L2/R2 axis compatibility.
- Restoration of required evdev capabilities.
- Preservation of the original hardware button wiring.

No hardware GPIO wiring changes are required.

### 0028 — Fix SWAP Operation

[Patch 0028](patches/0028-mm-fix-swap-cache-radix-tree-preload.patch)

Fixes radix tree preallocation in the swap cache
subsystem.

The affected radix_tree_preload calls are replaced
with radix_tree_maybe_preload.

The fix is based on the upstream Linux commit:

    5e4c0d974139a98741b829b27cf38dc8f9284490

https://git.kernel.org/pub/scm/linux/kernel/git/torvalds/linux.git/commit/?id=5e4c0d974139a98741b829b27cf38dc8f9284490

## Kernel Configuration

The build uses a validated custom configuration:

[garlicos-enhanced.config](config/garlicos-enhanced.config)

Main changes relative to the original MiaUI
configuration used during Test00:

| Option | Test00 | GarlicOS Enhanced |
|---|---|---|
| CONFIG_SWAP | n | y |
| CONFIG_INPUT_JOYDEV | m | y |
| CONFIG_ZSMALLOC | n | y |
| CONFIG_ZRAM | n | y |
| CONFIG_ANDROID_LOW_MEMORY_KILLER | y | n |
| CONFIG_ANDROID_LOW_MEMORY_KILLER_AUTODETECT_OOM_ADJ_VALUES | y | n |

USB Mass Storage, SCSI and SCSI Disk support
are also preserved.

Historical configuration differences:

[garlicos-enhanced.config.diff](config/garlicos-enhanced.config.diff)

This diff represents changes relative to the
Test00 configuration, not the newer configuration
in the pinned MiaUI repository.

The build uses the complete
garlicos-enhanced.config file.

## Requirements

- x86_64 host.
- Linux or Windows with WSL2.
- Internet access.
- Git for cloning the repository.
- At least 5 GiB of free disk space recommended.

Docker is the recommended build environment.

Native compilation without Docker is also supported.

## Obtain the Build Toolkit

    git clone https://github.com/alex-13021991/GarlicOS-Enhanced-PowerVR.git
    cd GarlicOS-Enhanced-PowerVR/SYSTEM/Kernel

## Method 1. Docker Build (Recommended)

Detailed instructions:

[Docker Installation and Configuration](docker/README.md)

For Ubuntu with systemd running:

    ./docker/install-docker.sh

Activate docker group membership if required:

    newgrp docker

Verify Docker access:

    docker info

Start the build:

    ./build.sh

The script automatically creates an Ubuntu 22.04
environment, prepares sources and compiles the kernel.

To limit build parallelism:

    JOBS=4 ./build.sh

Docker Desktop for Windows is not required.

## Method 2. Native Ubuntu / WSL2 Build

Validated on Ubuntu 24.04.5 LTS under WSL2.

Install build dependencies:

    ./install-dependencies.sh

Start the build:

    ./build-wsl.sh

To limit build parallelism:

    JOBS=4 ./build-wsl.sh

Both methods use identical sources, patches,
configuration and cross-compiler.

## Manual Source Preparation

Download and verify archives:

    ./download-sources.sh

Extract sources and apply patches:

    ./prepare-sources.sh

Build prepared sources natively:

    ./build-wsl.sh --prepared

Source preparation recreates the working kernel
source tree and intermediate build output.

Do not store custom changes inside build/
without backing them up first.

When switching between Docker and native builds,
a full build without --prepared is recommended.

## Integrity Verification

SHA256 manifests are stored in checksums/.

- downloads.sha256 — downloaded archives.
- miaui.sha256 — upstream MiaUI patches and tools.
- local.sha256 — additional patches and configuration.

Integrity checks are performed automatically.

After source preparation, the temporary kernel
Git repository must contain 29 commits:

- 1 original Linux source commit.
- 26 original MiaUI patches.
- 2 additional GarlicOS Enhanced patches.

## Build Artifacts

Main build artifacts are stored in output/.

| File | Description |
|---|---|
| uImage-rg35xx | U-Boot kernel image |
| zImage | Compressed ARM kernel image |
| kernel.config | Final kernel configuration |
| System.map | Kernel symbol table |
| SHA256SUMS | Output file checksums |
| configure.log | Configuration log |
| build.log | Compilation log |

External kernel modules (.ko) are located
in the build/out/ working directory.

Verify the build artifacts:

    cd output
    sha256sum -c SHA256SUMS

The generated uImage uses:

- Architecture: ARM.
- Linux version: 3.10.37.
- Load address: 0x8000.
- Entry point: 0x8000.
- U-Boot header: 64 bytes.

Header and payload CRC32 integrity checks
are performed automatically.

## Comparative Build Validation

Validation date: December 19, 2026.

| Parameter | Test03 | WSL2 | Docker |
|---|---:|---:|---:|
| Ubuntu | 22.04 | 24.04 | 22.04 |
| Linux | 3.10.37 | 3.10.37 | 3.10.37 |
| Linaro GCC | 4.9.4 | 4.9.4 | 4.9.4 |
| Kernel symbols | 43289 | 43289 | 43289 |
| External modules | 53 | 53 | 53 |
| uImage size, bytes | 3271528 | 3272224 | 3271512 |
| Build time | — | 84 s | 117 s |

Validation confirmed:

- Byte-identical final kernel configurations.
- Identical built-in module lists.
- Identical kernel symbol names and types.
- Identical external module lists for WSL2 and Docker.
- Successful uImage header and CRC32 checks.
- Successful SHA256 integrity checks.

Final configuration SHA256 for all three builds:

    75bd25333a3792190d1ec2460aaf3bd3dc0e7320077fcee6cec13e02d7b7cde3

Build tests used 12 CPU threads.

Bit-for-bit binary reproducibility is not claimed.
Build timestamps, source paths and host tool versions
may affect the resulting binary.

Docker is recommended to reduce dependencies
on the host build environment.

## Kernel Deployment

This toolkit builds the kernel and its modules.
It does not create a complete firmware image.

A compatible kernel.dtb must be obtained from
the corresponding GarlicOS Enhanced PowerVR release.

DTB compilation is outside the scope of this toolkit.

Do not use arbitrary DTBs from other RG35XX models.

Initial testing should be performed on a separate
test microSD card with a backup of the working firmware.

On December 19, 2026, both standalone kernel builds
produced using Ubuntu 24.04 WSL2 and Docker Ubuntu 22.04
were successfully tested on the original Anbernic RG35XX.

Both kernels operate normally on physical hardware.

## Project Scope

This directory contains kernel modifications,
configuration and build tooling.

The following are separate firmware integration
components rather than kernel modifications:

- Unified hardware volume controller.
- ALSA state restoration.
- Shutdown procedure fixes.
- GarlicOS binary menu patches.
- Battery profiles and associated DTBs.

## Working Directories

The following directories are excluded from Git:

- downloads/ — downloaded archives.
- work/ — extracted MiaUI materials.
- build/ — sources, compiler and intermediate files.
- output/ — build artifacts.

## Licensing and Acknowledgements

Linux kernel source code is distributed under GPLv2,
subject to individual component licensing.

Third-party patches and tools retain their respective
licenses and original authorship.

Thanks to the Linux, s500 kernel, MiaUI, Koriki
and GarlicOS developers for their source code,
patches and support for the original Anbernic RG35XX.
