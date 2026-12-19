#!/usr/bin/env bash
# Extract a trusted RG35XX disk image into an editable, self-contained workspace.
set -Eeuo pipefail
export LC_ALL=C
umask 022
unset PYTHONOPTIMIZE
usage() { echo "Usage: sudo bash $0 firmware.img work-directory"; }
[[ $# == 2 ]] || { usage; exit 2; }
[[ $EUID == 0 ]] || { echo 'Run with sudo.' >&2; exit 1; }
for c in realpath losetup lsblk blkid mount umount mountpoint rsync cpio python3 sha256sum sfdisk sgdisk dd cmp; do command -v "$c" >/dev/null || { echo "Missing: $c" >&2; exit 1; }; done
src=$(realpath -e -- "$1")
work=$(realpath -m -- "$2")
[[ -f $src && ! -e $work ]] || { echo 'Input must be a file; workspace must not exist.' >&2; exit 1; }
uid=${SUDO_UID:-0}; gid=${SUDO_GID:-0}
[[ ! -L $2 ]] || exit 1
sgdisk -v "$src" | grep 'No problems found' || { echo 'Invalid GPT'; exit 1; }
sfdisk --json "$src" | python3 -c '
import json,sys
t=json.load(sys.stdin)["partitiontable"]
expected=[(16384,524288,"BOOT"),(540672,2621440,"SYSTEM"),(3162112,1048576,"SWAP"),(4210688,2097152,"DATA")]
if t["label"]!="gpt" or t["sectorsize"]!=512 or [(p["start"],p["size"],p.get("name")) for p in t["partitions"]]!=expected:
    sys.exit("Expected an unexpanded Enhanced distribution image")
'
[[ $(stat -c %s "$src") == 3230662656 ]] || { echo 'Unexpected IMG size'; exit 1; }
mkdir -- "$work"
mkdir "$work/.enhanced" "$work/partitions"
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
dd if="$src" of="$work/.enhanced/prefix.bin" bs=1M count=8 status=none
(cd "$work/.enhanced"; sha256sum prefix.bin > prefix.sha256)
dev=$(losetup --find --show --read-only --partscan "$src")
for n in 1 2 3 4; do
    node="${dev}p$n"
    for ((i=0;i<30;i++)); do [[ -b $node ]] && break; sleep 0.2; done
    [[ -b $node ]] || { echo "Missing $node"; exit 1; }
    fs=$(blkid -p -s TYPE -o value "$node")
    case "$n:$fs" in
        1:vfat|4:vfat) dst="$work/partitions/p$n"; opts=ro,utf8=1 ;;
        2:ext4) dst="$work/rootfs"; opts=ro,noload ;;
        3:swap) continue ;;
        *) echo "Unexpected $n: $fs"; exit 1 ;;
    esac
    mkdir "$dst"
    echo "Extracting $node to $dst"
    mount -t "$fs" -o "$opts" "$node" "$mnt"
    if [[ $fs == vfat ]]; then
        rsync -rt -- "$mnt/" "$dst/"
        chown -R "$uid:$gid" "$dst"
    else
        rsync -aHAXS --numeric-ids -- "$mnt/" "$dst/"
    fi
    umount "$mnt"
done
losetup -d "$dev"; dev=
f="$work/partitions/p1/ramdisk.img"
    echo "Extracting ${f#"$work/"}"
    mkdir "$work/ramdisk"
    python3 - "$f" "$tmp/ramdisk.cpio" <<'PY'
import sys, struct, zlib, gzip
from pathlib import Path
src, out = map(Path, sys.argv[1:])
b=src.read_bytes(); h=bytearray(b[:64]); p=b[64:]
assert len(h)==64 and struct.unpack_from('>I',h)[0]==0x27051956, 'Not a legacy U-Boot image'
assert h[28:32]==bytes((5,2,3,0)), 'Unsupported ramdisk image type/compression'
assert len(p)==struct.unpack_from('>I',h,12)[0], 'Invalid payload size'
assert zlib.crc32(p)==struct.unpack_from('>I',h,24)[0], 'Invalid data CRC'
crc=struct.unpack_from('>I',h,4)[0]; struct.pack_into('>I',h,4,0)
assert zlib.crc32(h)==crc, 'Invalid header CRC'
p=gzip.decompress(p)
assert p.startswith((b'070701',b'070702')), 'Not a newc/crc CPIO archive'
out.write_bytes(p)
PY
    (cd "$work/ramdisk"; cpio -idm --no-absolute-filenames --quiet < "$tmp/ramdisk.cpio")
    rm "$tmp/ramdisk.cpio"
test -f "$work/ramdisk/resize-layout.conf"
test -f "$work/partitions/p4/CFW/main"
printf 'ENHANCED-1\n' > "$work/.enhanced/READY"
echo "DONE: $work"
