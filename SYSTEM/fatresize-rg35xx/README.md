# fatresize-rg35xx

A patched version of fatresize 1.1.0 for Anbernic RG35XX
and embedded Linux systems.

Based on the original project by Anton D. Kachalov:
https://github.com/ya-mouse/fatresize

## Version

1.1.0-native.1

## Problem

The original fatresize can round the requested partition
geometry and resize a FAT32 filesystem beyond the actual
GPT partition boundary.

This issue was reproduced on a 16 GB SD card and independently
on a virtual disk image using ARM binaries under QEMU.

## Fixes

- Exact sector-based geometry calculation.
- Correct inclusive end-sector calculation.
- Disabled automatic geometry rounding.
- Disabled automatic boundary snapping.
- Verification of the actual partition geometry before
  resizing the filesystem.
- Additional geometry diagnostics.

## Test results

| Parameter | Original | Patched |
| --- | ---: | ---: |
| Partition sectors | 28014559 | 28010496 |
| FAT32 sectors | 28014592 | 28010496 |
| Size mismatch | +16896 bytes | 0 bytes |
| GPT verification | PASS | PASS |

The patched filesystem was checked using fsck.fat 4.2.
The last filesystem sector was accessible.
A volume-label inconsistency was reported.

Data preservation on populated filesystems and additional
SD card capacities still require testing.

## Build environment

- Koriki-Batocera SDK 20240208
- GCC 11.4.0
- ARM Cortex-A9
- ARM EABI5 hard-float
- glibc
- NEON
- libparted 3.5
- Linux 3.10 target ABI

## License

GPL-3.0-or-later.

Original copyright and authorship are preserved.
See COPYING and AUTHORS.
