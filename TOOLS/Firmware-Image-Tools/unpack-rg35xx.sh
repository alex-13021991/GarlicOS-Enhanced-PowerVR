#!/usr/bin/env bash
# Extract a trusted RG35XX disk image into an editable, self-contained workspace.
set -Eeuo pipefail
export LC_ALL=C
umask 022
usage() { echo "Usage: sudo bash $0 firmware.img work-directory"; }
[[ $# == 2 ]] || { usage; exit 2; }
[[ $EUID == 0 ]] || { echo 'Run with sudo.' >&2; exit 1; }
for c in realpath losetup lsblk blkid mount umount mountpoint rsync cpio python3 sha256sum sfdisk fdisk; do command -v "$c" >/dev/null || { echo "Missing: $c" >&2; exit 1; }; done
src=$(realpath -e -- "$1")
work=$(realpath -m -- "$2")
[[ -f $src && ! -e $work ]] || { echo 'Input must be a file; workspace must not exist.' >&2; exit 1; }
uid=${SUDO_UID:-0}; gid=${SUDO_GID:-0}
mkdir -- "$work"
chown "$uid:$gid" "$work"
mkdir -- "$work/partitions"
chown "$uid:$gid" "$work/partitions"
tmp=$(mktemp -d)
dev=; nested=; mnt="$tmp/mount"
mkdir "$mnt"
cleanup() {
    local rc=$?
    trap - EXIT
    if mountpoint -q "$mnt"; then umount "$mnt" || { echo "Busy mount: $mnt" >&2; exit 1; }; fi
    [[ -z $nested ]] || losetup -d "$nested" || exit 1
    [[ -z $dev ]] || losetup -d "$dev" || exit 1
    rmdir "$mnt" "$tmp" || true
    if ((rc)); then echo "Extraction incomplete: $work (no READY marker)." >&2; fi
    exit "$rc"
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
printf 'Copying original IMG (sparse)...\n'
cp --reflink=auto --sparse=always -- "$src" "$work/template.img"
chown "$uid:$gid" "$work/template.img"
chmod 444 "$work/template.img"
(cd "$work"; sha256sum template.img > template.sha256)
sfdisk --dump "$work/template.img" > "$work/layout.sfdisk"
fdisk -l "$work/template.img" > "$work/layout.txt"
dev=$(losetup --find --show --read-only --partscan "$work/template.img")
: > "$work/partitions.tsv"
count=0
while read -r node kind; do
    [[ $kind == part && $node == "$dev"p* ]] || continue
    n=${node#"${dev}p"}
    [[ $n =~ ^[0-9]+$ && -b $node ]] || { echo "Invalid partition: $node" >&2; exit 1; }
    fs=$(blkid -p -s TYPE -o value "$node" || true)
    mode=raw
    case "$fs" in
        vfat) mode=fat; opts=ro,utf8=1 ;;
        ext2) mode=ext; opts=ro ;;
        ext3|ext4) mode=ext; opts=ro,noload ;;
    esac
    printf '%s\t%s\t%s\n' "$n" "${fs:-unknown}" "$mode" >> "$work/partitions.tsv"
    count=$((count+1))
    echo "Partition $n: ${fs:-unknown} ($mode)"
    [[ $mode != raw ]] || continue
    dst="$work/partitions/p$n"
    mkdir "$dst"
    mount -t "$fs" -o "$opts" "$node" "$mnt"
    if [[ $mode == fat ]]; then
        rsync -rt -- "$mnt/" "$dst/"
        chown -R "$uid:$gid" "$dst"
    else
        rsync -aHAXS --numeric-ids -- "$mnt/" "$dst/"
    fi
    umount "$mnt"
done < <(lsblk -nrpo NAME,TYPE "$dev")
((count > 0)) || { echo 'No partitions found.' >&2; exit 1; }
losetup -d "$dev"; dev=
: > "$work/nested.tsv"
# Supported root filesystem image locations:
# Native: BOOT/rootfs.img
# GarlicOS: ROMS/CFW/rootfs.img
# Koriki/Batocera: BOOT/boot/batocera
shopt -s nullglob
roots=(
    "$work"/partitions/p*/rootfs.img
    "$work"/partitions/p*/CFW/rootfs.img
    "$work"/partitions/p*/boot/batocera
)
rams=("$work"/partitions/p*/ramdisk.img)
(( ${#roots[@]} <= 1 && ${#rams[@]} <= 1 )) || { echo 'Multiple nested images found; unsupported layout.' >&2; exit 1; }
if ((${#roots[@]})); then
    f=${roots[0]}; fs=$(blkid -p -s TYPE -o value "$f")
    case "$fs" in ext2) opts=ro;; ext3|ext4) opts=ro,noload;; *) echo "Unsupported rootfs: $fs" >&2; exit 1;; esac
    echo "Extracting ${f#"$work/"}"
    mkdir "$work/rootfs"
    nested=$(losetup --find --show --read-only "$f")
    mount -t "$fs" -o "$opts" "$nested" "$mnt"
    rsync -aHAXS --numeric-ids -- "$mnt/" "$work/rootfs/"
    umount "$mnt"; losetup -d "$nested"; nested=
    printf 'rootfs\t%s\n' "${f#"$work/"}" >> "$work/nested.tsv"
fi
if ((${#rams[@]})); then
    f=${rams[0]}
    echo "Extracting ${f#"$work/"}"
    mkdir "$work/ramdisk"
    python3 - "$f" "$tmp/ramdisk.cpio" <<'PY'
import sys, struct, zlib, gzip
from pathlib import Path
src, out = map(Path, sys.argv[1:])
b=src.read_bytes(); h=bytearray(b[:64]); p=b[64:]
assert len(h)==64 and struct.unpack_from('>I',h)[0]==0x27051956, 'Not a legacy U-Boot image'
assert h[30]==3 and h[31] in (0,1), 'Unsupported ramdisk image type/compression'
assert len(p)==struct.unpack_from('>I',h,12)[0], 'Invalid payload size'
assert zlib.crc32(p)==struct.unpack_from('>I',h,24)[0], 'Invalid data CRC'
crc=struct.unpack_from('>I',h,4)[0]; struct.pack_into('>I',h,4,0)
assert zlib.crc32(h)==crc, 'Invalid header CRC'
if p.startswith(b'\x1f\x8b'): p=gzip.decompress(p)
assert p.startswith((b'070701',b'070702')), 'Not a newc/crc CPIO archive'
out.write_bytes(p)
PY
    (cd "$work/ramdisk"; cpio -idm --no-absolute-filenames --quiet < "$tmp/ramdisk.cpio")
    rm "$tmp/ramdisk.cpio"
    printf 'ramdisk\t%s\n' "${f#"$work/"}" >> "$work/nested.tsv"
fi
chown "$uid:$gid" "$work/"{template.sha256,layout.sfdisk,layout.txt,partitions.tsv,nested.tsv}
printf 'RG35XX-WORKSPACE-1\n' > "$work/READY"
chown "$uid:$gid" "$work/READY"
echo "DONE: $work"
echo 'Edit partitions/pN, rootfs and ramdisk. Preserve Linux permissions and symlinks.'
