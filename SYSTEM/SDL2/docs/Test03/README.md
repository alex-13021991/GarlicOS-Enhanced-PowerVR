# SDL2 PowerVR 0.2.0 — Test03

[Русский](README-RU.md) | [Previous Test02](../Test02/README.md)

## Purpose

Three-mode D-Pad and left analog stick emulation for the
original Anbernic RG35XX (2022), implemented directly in SDL2.

No Linux kernel modifications, virtual input devices
or additional background processes are required.

## Controls

| Combination | Mode | Value |
|---|---|---|
| L1 + R1 + Up | Analog stick | 1 |
| L1 + R1 + Down | Digital D-Pad | 0 |
| L1 + R1 + Right | Combined (Both) | 2 |

Combined mode provides digital D-Pad and analog stick
input simultaneously.

All eight directions, including diagonals, are supported.
Analog axis values range from -32768 to 32767.
Proportional movement is not available because the
physical D-Pad is digital.

L1 and R1 events remain available to applications.
MENU, SELECT and L2 + R2 are not used for mode switching.

## Environment variables

| Variable | Default | Description |
|---|---|---|
| SDL_RG35XX_DPAD_ANALOG | 0 | Initial mode: 0, 1 or 2 |
| SDL_RG35XX_DPAD_ANALOG_SWITCH | 0 | Enable runtime mode switching |

Recommended emulator launcher settings:

    export SDL_RG35XX_DPAD_ANALOG=2
    export SDL_RG35XX_DPAD_ANALOG_SWITCH=1

Standard SDL2 behavior is preserved when both options
are disabled. External controllers are unaffected.

## Implementation

- SDL2 2.28.4.
- PowerVR SGX544MP1.
- Linux EVDEV.
- SDL Joystick and SDL GameController support.
- Direction processing grouped by SYN_REPORT.
- Switching direction suppressed until D-Pad release.
- Input state recovery after SYN_DROPPED.
- Existing rumble implementation preserved.
- No changes to the kernel or system SDL2 library required.

## Build

From the SYSTEM/SDL2 project directory:

    export SDK="$HOME/RG35XX/SDK/arm-buildroot-linux-gnueabihf_sdk-buildroot"
    bash scripts/prepare-sources.sh
    python3 tests/dpad-switch/check.py sources/SDL2-2.28.4
    bash scripts/build-sdl2.sh
    bash tests/padview/build.sh "$PWD/dist"

Source preparation requires a clean source directory.

## Automated test results

- All 27 direction states passed.
- All 9 mode transitions passed.
- Combined mode without runtime switching passed.
- Direction suppression and centering passed.
- Invalid mode handling passed.
- SYN_DROPPED recovery passed.
- SELECT, MENU, L1, R1, L2 and R2 passthrough passed.

## Hardware test results

Date: 2026-12-27.

Device: original Anbernic RG35XX.
Firmware: GarlicOS Enhanced PowerVR.
Application: PadView Test03.

- Local SDL2 library verified.
- PowerVR OWL VSync enabled.
- Combined mode enabled at startup.
- All eight combined-mode directions verified.
- Runtime switching sequence 2 -> 1 -> 0 -> 2 verified.
- Correct HAT and analog axis centering.
- SDL Joystick and GameController axis values match.
- Independent and simultaneous L2/R2 input verified.
- Normal application exit and framebuffer restoration.

All hardware checklist items passed.

Emulator compatibility, volume control and rumble
require separate testing.

## Build information

- Compiler: Buildroot GCC 11.4.0.
- Architecture: ARM 32-bit, EABI5.
- Library size: 2439376 bytes.
- Clean build time: 24.017 seconds.

## SHA256 checksums

Patch 0004:

    7d102b12fa742250ac6b1bad7ba2392d1e83be5cdcc064ade6cdd6d74dfc2815

Test03 library:

    c9f71595d5f2ceb785b60d620aeeb864c57d7f16daadfcf83363985711a3b7d0

Hardware test log:

    79cd957d3134cf7563387dfaadb4769f24ff6714942b7f45965b2831ea448a44

## Hardware test log

[PadView Test03 log](padview.log)

## Emulator integration

Flycast, Mupen64Plus and PPSSPP will use their own
local SDL2 library with combined mode enabled by default.

Individual modes remain available for games that require
separate digital and analog input.
