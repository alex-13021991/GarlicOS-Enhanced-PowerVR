# BusyBox-RG35XX

Custom BusyBox 1.36.1 build for the original
Anbernic RG35XX and GarlicOS Enhanced PowerVR.

## Build specifications

- ARMv7 Cortex-A9
- NEON
- Hard-float ABI
- Static glibc linking
- Linux 3.10.0 compatibility
- 406 applets
- GPT partition support
- Extended Unicode character range (U+FFFF)

Additional applets: ar, unlzop, lzopcat and nuke.

The original BusyBox source code is unmodified.
All customizations are applied through the build configuration.

## Build

    ./build-rg35xx.sh

The newly compiled binary is saved to build/busybox.
The original binary remains unchanged.

The SDK location can be overridden using the SDK
environment variable.

## License

GNU General Public License version 2.
See LICENSE.

[Русская документация](README_RU.md)
