# GarlicOS Enhanced PowerVR SDL2

Experimental SDL2 video backend for the original
Anbernic RG35XX (2022) running GarlicOS Enhanced.

## Development 0.2.0 — Test03

Three-mode D-Pad / left analog stick emulation
for the original RG35XX.

### Controls

| Combination | Mode |
|---|---|
| L1 + R1 + Up | Analog stick |
| L1 + R1 + Down | Digital D-Pad |
| L1 + R1 + Right | Combined (Both) |

- Simultaneous digital and analog input in combined mode.
- All eight directions supported.
- Optional activation through environment variables.
- SDL Joystick and SDL GameController support.
- No kernel modifications or additional background services.
- Standard SDL2 behavior preserved when disabled.
- External controllers unaffected.

### Environment variables

| Variable | Default | Description |
|---|---|---|
| SDL_RG35XX_DPAD_ANALOG | 0 | 0 = D-Pad, 1 = Analog, 2 = Both |
| SDL_RG35XX_DPAD_ANALOG_SWITCH | 0 | Enable runtime switching |

Recommended emulator launcher settings:

    export SDL_RG35XX_DPAD_ANALOG=2
    export SDL_RG35XX_DPAD_ANALOG_SWITCH=1

### Validation

- All 27 direction states passed automated tests.
- All 9 mode transitions passed automated tests.
- Clean ARM build completed successfully.
- All three modes verified on real RG35XX hardware.
- PadView Test03 hardware checklist passed.

### Documentation and test results

- [English](docs/Test03/README.md)
- [Русский](docs/Test03/README-RU.md)
- [Hardware test log](docs/Test03/padview.log)
- [PadView test application](tests/padview/README-RU.md)

### Previous development stage

- [Test02 — English](docs/Test02/README.md)
- [Test02 — Русский](docs/Test02/README-RU.md)
- [Test02 hardware log](docs/Test02/padview.log)
- [Test02 screenshots](docs/Test02/screenshots/)

### Next stage

Integration with Flycast, Mupen64Plus and PPSSPP
using a local SDL2 library for each emulator.

Emulator compatibility, volume control and rumble
require separate testing.

The original system SDL2 and RetroArch remain unchanged.

---

## Technical specifications

- Project version: 0.2.0-dev
- Upstream SDL2: 2.28.4
- CPU: ARM Cortex-A9 / ARMv7-A / NEON
- ABI: glibc ARM hard-float
- GPU: PowerVR SGX544MP1
- PowerVR DDK: 1.14@3625561
- Graphics API: OpenGL ES 2.0
- Display: 640x480
- Window system: FLIPWSEGL
- Hardware synchronization: OWL framebuffer VSync
- Target video driver name: powervr

## Project goals

- Direct EGL window surface rendering.
- No mandatory framebuffer readback or CPU frame copying.
- Native hardware VSync.
- Linux EVDEV and joystick support.
- RG35XX vibration motor support.
- Compatibility with native SDL2 game ports.
- Reproducible builds using the Buildroot ARM SDK.

## Current status

Experimental development.

Direct EGL rendering and hardware VSync have been
verified on real RG35XX hardware.

The SDL2 backend itself is under development.

The first target application is Jazz2 Resurrection.

The original system SDL2 and RetroArch remain unchanged.

## Download precompiled tests

- [PowerVR Direct Test 0.1.0](releases/PowerVR-Direct-Test-0.1.0.zip?raw=true)
- [SDL2 PowerVR Test 0.1.0-dev](releases/SDL2-PowerVR-Test-0.1.0-dev.zip?raw=true)
- [Installation instructions (EN/RU)](releases/README.md)
- [SHA256 checksums](releases/SHA256SUMS)

### Updated test package r2

- [Download Motion and Sprite Tests](releases/SDL2-PowerVR-Test-0.1.0-dev-r2.zip?raw=true)
- [Sprite Test results](docs/test-results/0.1.0-dev-sprite.md)

Hardware accelerated rendering:
1024 alpha-blended sprites at 60.46 FPS.

### Updated test package r3

- [Download Motion, Sprite and FBO Tests](releases/SDL2-PowerVR-Test-0.1.0-dev-r3.zip?raw=true)
- [FBO Test results](docs/test-results/0.1.0-dev-fbo.md)

Hardware multipass rendering:
four intermediate passes at 60.46 FPS,
eight intermediate passes at 44.50 FPS.

---

## Release 0.1.0 — 2026-12-05

First hardware-tested release of SDL2 with a native
PowerVR backend for the original RG35XX.

Based on SDL2 2.28.4.

### Downloads

- [Runtime 0.1.0](releases/SDL2-PowerVR-Runtime-0.1.0.zip?raw=true)
- [Developer SDK 0.1.0](releases/SDL2-PowerVR-SDK-0.1.0.zip?raw=true)
- [Complete Test Package 0.1.0](releases/SDL2-PowerVR-Test-0.1.0.zip?raw=true)
- [SHA256 checksums](releases/SHA256SUMS)
- [Hardware test results](docs/test-results/0.1.0.md)

### Features

- Direct PowerVR EGL and GLES2 rendering.
- Hardware OWL VSync.
- No gl4es, glReadPixels or CPU framebuffer copying
  in the direct rendering path.
- Hardware render targets and multipass rendering.
- SDL Joystick and GameController.
- ALSA audio.
- Native rumble support.
- Hardware volume control.
- Optional MENU Escape and SDL_QUIT events.

### Build from source

Requires a compatible ARM hard-float Buildroot SDK.

    ./scripts/prepare-sources.sh
    ./scripts/build-sdl2.sh

### Environment variables

| Variable | Default |
|---|---|
| SDL_VIDEODRIVER | Set to powervr |
| SDL_AUDIODRIVER | Set to alsa |
| SDL_RG35XX_VOLUME_KEYS | 1 |
| SDL_RG35XX_MENU_ESCAPE | 0 |
| SDL_RG35XX_MENU_QUIT | 0 |

The original system SDL2 and RetroArch are not replaced.
