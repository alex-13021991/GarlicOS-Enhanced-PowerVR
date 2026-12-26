# SDL2 PowerVR 0.2.0 — Test02

[Русский](README-RU.md)

## Purpose

Switch the physical D-Pad of the original Anbernic RG35XX
(2022) between digital D-Pad input and emulated left analog
stick input directly within SDL2.

No Linux kernel modifications, virtual input devices
or additional background processes are required.

## Controls

- L1 + R1 + Up — analog stick mode.
- L1 + R1 + Down — digital D-Pad mode.
- Digital D-Pad mode is the default.

All eight directions, including diagonals, are supported.

Analog axis values range from -32768 to 32767.
Proportional movement is not available because the
physical D-Pad is digital.

L1 and R1 events remain available to applications.
Switching does not use MENU, SELECT or L2 + R2.

## Environment variables

| Variable | Default | Description |
|---|---|---|
| SDL_RG35XX_DPAD_ANALOG | 0 | Initial analog mode |
| SDL_RG35XX_DPAD_ANALOG_SWITCH | 0 | Enable runtime mode switching |

To enable runtime switching:

    export SDL_RG35XX_DPAD_ANALOG_SWITCH=1

The feature applies only to the compatible internal
RG35XX gamepad. Standard SDL2 behavior is preserved
when both options are disabled.

## Implementation

- SDL2 2.28.4.
- PowerVR SGX544MP1.
- Linux EVDEV.
- SDL Joystick and SDL GameController support.
- Direction processing grouped by SYN_REPORT.
- Switching direction suppressed until D-Pad release.
- Input state recovery after SYN_DROPPED.
- Existing rumble implementation preserved.

## Build

From the SYSTEM/SDL2 project directory:

    export SDK="$HOME/RG35XX/SDK/arm-buildroot-linux-gnueabihf_sdk-buildroot"
    bash scripts/prepare-sources.sh
    python3 tests/dpad-switch/check.py sources/SDL2-2.28.4
    bash scripts/build-sdl2.sh
    bash tests/padview/build.sh "$PWD/dist"

Source preparation requires a clean source directory.

## Test results

Date: 2026-12-27.

Device: original Anbernic RG35XX.
Firmware: GarlicOS Enhanced PowerVR.

- Automated tests passed.
- Runtime mode switching verified on real hardware.
- All eight analog directions verified.
- Axis centering works correctly.
- Independent L2 and R2 input preserved.
- Screenshot service works.
- Standard SDL2 build successfully tested using PadView.
- Experimental and standard source trees are identical.
- Bit-for-bit binary reproducibility has not been established.

Flycast, Mupen64Plus and PPSSPP compatibility
will be tested separately.

## SHA256 checksums

Patch 0004:

    623b7415fd868974e8bc4948921f6782b534ae141505ad15540dde041432b196

Experimental library:

    3a7ce3d63ca4af335117b25b68491357ffc01e46ed55590afb67fa6802935628

Standard library:

    4d2f5a01b9034804c9138107fa06de184bf53ceca9c526d2e043a2777ca674df

Both libraries are 2439376 bytes.

## Screenshots and test log

[Experimental hardware test log](padview.log)

### Digital D-Pad

![D-Pad](screenshots/PadView%20Test02_007.png)

### Analog stick

![Analog right](screenshots/PadView%20Test02_002.png)

![Analog diagonal](screenshots/PadView%20Test02_003.png)

[All screenshots](screenshots/)
