# Shovel Knight — GarlicOS Enhanced PowerVR

[Русская версия](README-RU.md)

**Release:** 1.0.0  
**Device:** Original Anbernic RG35XX (2022)  
**Tested game version:** Shovel Knight: Treasure Trove 4.1 (GOG Linux)

## Overview

This project provides a tested adaptation of the original
Shovel Knight port for RG35XX/Koriki to GarlicOS Enhanced PowerVR.

The original 32-bit Linux x86 game executable runs through
Box86 with dynamic recompilation, gl4es and hardware-accelerated
PowerVR graphics.

No modifications to the firmware itself are required when
the required runtime components are already installed.

## Features

- Box86 x86-to-ARM dynamic recompilation.
- PowerVR SGX544MP1 hardware acceleration.
- OpenGL compatibility through gl4es.
- SDL2 PowerVR Runtime 0.1.0.
- Original FMOD audio through ALSA.
- Hardware volume button support.
- Exit using the MENU button.
- Local game saves.
- Russian localization included in the tested GOG game version.
- Optional diagnostic logging.

## Requirements

- Original Anbernic RG35XX with ATM7039-series hardware.
- GarlicOS Enhanced PowerVR firmware.
- SDL2 PowerVR Runtime 0.1.0.
- Original ShovelKnightPkg_v3.zip package.
- Legitimately obtained Linux game files.

Recommended settings:

| Setting | Value |
|---|---|
| SWAP | Enabled, 512 MiB |
| ZRAM | Enabled, 16 MiB |
| CPU | Tested at 1008 MHz |

Enable SWAP and ZRAM through System Settings before launching.

The minimum required swap size has not yet been established.

## Download sources

- [Download adapted launcher — ShovelKnight.sh](https://raw.githubusercontent.com/alex-13021991/GarlicOS-Enhanced-PowerVR/main/PORTS/ShovelKnight-GPU/launcher/ShovelKnight.sh)
- [Download package builder — build-package.sh](https://raw.githubusercontent.com/alex-13021991/GarlicOS-Enhanced-PowerVR/main/PORTS/ShovelKnight-GPU/scripts/build-package.sh)
- [Original game — GOG](https://www.gog.com/game/shovel_knight)
- [Original game — Steam](https://store.steampowered.com/app/250760/)
- [Original RG35XX/Koriki port](https://github.com/JohnnyonFlame/BoxofPatches/releases/tag/sk_rg35xx_v3)
- [ShovelKnightPkg_v3.zip](https://github.com/JohnnyonFlame/BoxofPatches/releases/download/sk_rg35xx_v3/ShovelKnightPkg_v3.zip)
- [SDL2 PowerVR Runtime](../../SYSTEM/SDL2)
- [Box86](https://github.com/ptitSeb/box86)
- [gl4es](https://github.com/ptitSeb/gl4es)

If the original port and game files are already installed, you can download the adapted launcher separately and replace `Roms/PORTS/ShovelKnight.sh` on the memory card. The required runtime components must be installed.

The GOG Linux release 4.1 was tested successfully.
Other game versions, including Steam builds, have not been
verified by this project.

## Building the game package

Manual and automated package preparation tested using Ubuntu 24.04 under WSL.

Install the required tools:

    sudo apt update
    sudo apt install -y git unzip coreutils

Clone the repository:

    git clone https://github.com/alex-13021991/GarlicOS-Enhanced-PowerVR.git
    cd GarlicOS-Enhanced-PowerVR/PORTS/ShovelKnight-GPU

Prepare the following files:

- ShovelKnightPkg_v3.zip
- shovel_knight_treasure_trove_4_1_36252.sh

Run:

    bash scripts/build-package.sh \
        /path/to/ShovelKnightPkg_v3.zip \
        /path/to/shovel_knight_treasure_trove_4_1_36252.sh \
        "$HOME/ShovelKnight-GPU-1.0.0"

The script extracts both packages, installs the adapted launcher
and removes the unused 64-bit game executable and libraries.

The generated package contains a Roms directory ready to be
copied to the memory card.

## Installation

Copy the generated Roms directory to the memory card,
merging it with the existing Roms directory.

Expected layout:

    Roms/
    └── PORTS/
        ├── ShovelKnight.sh
        └── shovelknight/
            ├── box86/
            ├── gamedata/
            │   ├── 32/
            │   └── data/
            ├── savedata/
            └── libShovelKnight.so

The game can then be launched from the PORTS section.

Game saves are stored in:

    Roms/PORTS/shovelknight/savedata/

## Performance and testing

Initial gameplay testing was completed successfully on
the original RG35XX.

ADB measurements:

| Parameter | Observed value |
|---|---:|
| Linux-accessible physical RAM | 232.1 MiB |
| Process resident memory | 130–159 MiB |
| Peak resident memory | Approximately 170 MiB |
| Process swap usage | 97–154 MiB |
| Observed RSS + swap | 246–284 MiB |
| CPU frequency | 1008 MHz |
| Process CPU usage in BusyBox top | Approximately 11–13% |
| Process threads | 6 |

The CPU percentages are reported as displayed by BusyBox top.
The measurements represent short gameplay sessions rather
than a complete game benchmark.

The following runtime components were confirmed through
process memory mappings:

- SDL2 PowerVR 0.1.0.
- gl4es.
- Native PowerVR EGL and GLESv2 libraries.
- PowerVR PVR2D libraries.
- Original FMOD libraries.

The game is memory-intensive. Brief slowdowns may occur
when loading game resources.

Swap activity was substantially lower in the second
short monitoring session.

Exact FPS, GPU utilization and long-term stability have
not yet been measured.

## Diagnostic logging

Logging is disabled by default.

To enable it, edit ShovelKnight.sh and uncomment:

    LOG="$GAMEDIR/log.txt"
    exec > "$LOG" 2>&1

Then comment out:

    exec > /dev/null 2>&1

Additional memory and swap diagnostics are preserved
as commented commands in the launcher.

## Credits

- [Yacht Club Games](https://www.yachtclubgames.com/) —
  original game developers.
- [JohnnyonFlame](https://github.com/JohnnyonFlame) —
  original Shovel Knight adaptation for RG35XX/Koriki.
- [Insaight (4PDA)](https://4pda.to/forum/index.php?showuser=11568136) —
  initial launcher adaptation for GarlicOS Enhanced PowerVR.
- Box86 and gl4es developers and contributors.

## Redistribution

This repository does not include commercial game files.

The original port package and game installer must be
obtained separately.

Third-party components remain subject to their respective
licenses and distribution terms.

## Build verification

- Manual package preparation: passed.
- Automated package preparation: passed.
- File content comparison using diff -qr: no differences.
- Generated package size: approximately 454 MiB.
- Launcher syntax validation: passed.
- Build script syntax validation: passed.

Upstream archive checksum and component origins are documented
in [upstream/README.md](upstream/README.md).
