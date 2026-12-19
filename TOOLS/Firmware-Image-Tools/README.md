# RG35XX Firmware Image Tools

[Русская версия](README-RU.md)

Tools for unpacking and rebuilding GarlicOS Enhanced PowerVR installation images for the original Anbernic RG35XX (2022).

## Requirements

Ubuntu or WSL2 with support for loop devices and mounting FAT32 and ext4 filesystems.

Install the required packages:

```bash
sudo apt update
sudo apt install gdisk fdisk util-linux rsync cpio python3 gzip u-boot-tools dosfstools e2fsprogs coreutils findutils
```

Work in a Linux filesystem, for example `~/RG35XX/RG35XX-FirmWare`. Do not unpack the firmware into `/mnt/c` or other Windows-mounted directories, as Linux ownership, permissions, symbolic links and special files must be preserved.

Both scripts require root privileges. Use only trusted firmware images.

## Unpack a firmware image

Run the following commands from the directory containing the scripts and the example IMG:

```bash
sudo bash unpack-enhanced.sh GarlicOS-Enhanced-1.4.9-0.18.img GarlicOS-Enhanced-PowerVR
```

The second argument is the output workspace directory, which must not already exist. The original IMG is mounted read-only. Wait for the `DONE` message before editing the workspace.

## Workspace structure

| Path | Contents |
| --- | --- |
| `partitions/p1/` | BOOT partition: kernel, DTB, boot configuration and battery profiles |
| `ramdisk/` | Extracted initial RAM disk, including startup and shutdown scripts |
| `rootfs/` | SYSTEM partition (ext4) |
| `partitions/p4/` | DATA partition, including the GarlicOS menu and CFW files |
| `.enhanced/` | Required boot area and extraction metadata |

Edit the files in the appropriate directory. Preserve Linux file permissions, ownership and links in `rootfs/` and `ramdisk/`. Keep `.enhanced/` and the original `partitions/p1/ramdisk.img` in the workspace. Make RAM disk changes in `ramdisk/`, not in the compressed image.

## Build a firmware image

```bash
sudo bash pack-enhanced.sh GarlicOS-Enhanced-PowerVR GarlicOS-Enhanced-1.4.9-custom.img
```

The output IMG must be outside the workspace and must not already exist. Do not modify workspace files while the build is running.

The script creates a new GPT, rebuilds the RAM disk, creates and populates the filesystems, prepares SWAP and sets the first-boot auto-resize marker. It verifies the partition layout, boot area and copied files and checks filesystem consistency.

A successful build prints the SHA-256 checksum and `PACK OK`. The resulting IMG can be flashed to a microSD card for testing. Flashing overwrites the destination card.

## Supported image layout

The scripts target unexpanded installation images with 512-byte sectors and a total size of 3,230,662,656 bytes (6,309,888 sectors).

| Partition | Filesystem | Size |
| --- | --- | ---: |
| BOOT | FAT32 | 256 MiB |
| SYSTEM | ext4 | 1280 MiB |
| SWAP | Linux swap | 512 MiB |
| DATA | FAT32 | 1024 MiB |

Images from cards that have already expanded their DATA partition are not supported by the unpacking script. Workspace and output filenames can be chosen freely. Rebuilding does not automatically update firmware version strings. New filesystem identifiers and creation times mean the rebuilt IMG is not expected to have the same SHA-256 checksum as the original.
