#!/usr/bin/env bash
# Reassemble an editable RG35XX workspace without changing partition geometry.
set -Eeuo pipefail
export LC_ALL=C
umask 022
usage() { echo "Usage: sudo bash $0 work-directory output.img"; }
[[ $# == 2 ]] || { usage; exit 2; }
[[ $EUID == 0 ]] || { echo 'Run with sudo.' >&2; exit 1; }
for c in realpath losetup blkid mount umount mountpoint rsync cpio python3 sha256sum sfdisk e2fsck fsck.fat; do command -v "$c" >/dev/null || { echo "Missing: $c" >&2; exit 1; }; done
work=$(realpath -e -- "$1")
out=$(realpath -m -- "$2")
[[ -d $work && -f $work/READY && $(cat "$work/READY") == RG35XX-WORKSPACE-1 ]] || { echo 'Invalid or incomplete workspace.' >&2; exit 1; }
[[ ! -e $out && -d $(dirname "$out") ]] || { echo 'Output exists or its parent is missing.' >&2; exit 1; }
[[ $out != "$work/"* ]] || { echo 'Choose an output outside the workspace.' >&2; exit 1; }
uid=${SUDO_UID:-0}; gid=${SUDO_GID:-0}
(cd "$work"; sha256sum -c template.sha256)
tmp=$(mktemp -d)
image=$(mktemp -- "$(dirname "$out")/.rg35xx-build.XXXXXXXX")
dev=; nested=; mnt="$tmp/mount"; mkdir "$mnt"
cleanup() {
    local rc=$?
    trap - EXIT
    if mountpoint -q "$mnt"; then umount "$mnt" || { echo "Busy mount: $mnt. Partial image: $image" >&2; exit 1; }; fi
    [[ -z $nested ]] || losetup -d "$nested" || exit 1
    [[ -z $dev ]] || losetup -d "$dev" || exit 1
    rm -rf -- "$tmp"
    [[ -z $image ]] || rm -f -- "$image"
    ((rc==0)) || echo 'Build failed; original template remains unchanged.' >&2
    exit "$rc"
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
# Rebuild nested objects separately: editable directories are authoritative.
declare -A rebuilt
while IFS=$'\t' read -r kind rel; do
    [[ -n $kind ]] || continue
    [[ $rel =~ ^partitions/p[0-9]+/((CFW/)?(rootfs|ramdisk)\.img|boot/batocera)$ && -f $work/$rel ]] || { echo "Invalid nested path: $rel" >&2; exit 1; }
    case "$kind" in
        rootfs)
            [[ ( $rel == */rootfs.img || $rel == */boot/batocera ) && -d $work/rootfs ]] || exit 1
            f="$tmp/rootfs.img"
            echo 'Rebuilding rootfs.img (same size and filesystem features)'
            cp --sparse=always -- "$work/$rel" "$f"
            chmod u+w "$f"
            e2fsck -fn "$f"
            fs=$(blkid -p -s TYPE -o value "$f")
            case "$fs" in ext2|ext3|ext4) ;; *) exit 1;; esac
            nested=$(losetup --find --show "$f")
            mount -t "$fs" -o rw "$nested" "$mnt"
            rsync -aHAXS --numeric-ids --checksum --delete -- "$work/rootfs/" "$mnt/"
            sync
            umount "$mnt"; losetup -d "$nested"; nested=
            e2fsck -fn "$f"
            ;;
        ramdisk)
            [[ $rel == */ramdisk.img && -d $work/ramdisk ]] || exit 1
            f="$tmp/ramdisk.img"
            echo 'Rebuilding legacy U-Boot ramdisk.img'
            (cd "$work/ramdisk"; find . -print0 | sort -z | cpio --null -o --format=newc --quiet) > "$tmp/ramdisk.cpio"
            python3 - "$work/$rel" "$tmp/ramdisk.cpio" "$f" <<'PY'
import sys, struct, zlib, gzip
from pathlib import Path
src, cpio, out=map(Path,sys.argv[1:])
b=src.read_bytes(); h=bytearray(b[:64]); old=b[64:]
assert len(h)==64 and struct.unpack_from('>I',h)[0]==0x27051956
assert h[30]==3 and h[31] in (0,1)
assert len(old)==struct.unpack_from('>I',h,12)[0]
assert zlib.crc32(old)==struct.unpack_from('>I',h,24)[0]
crc=struct.unpack_from('>I',h,4)[0]; struct.pack_into('>I',h,4,0)
assert zlib.crc32(h)==crc
p=cpio.read_bytes()
if old.startswith(b'\x1f\x8b'): p=gzip.compress(p,compresslevel=6,mtime=0)
struct.pack_into('>I',h,12,len(p)); struct.pack_into('>I',h,24,zlib.crc32(p))
struct.pack_into('>I',h,4,zlib.crc32(h))
out.write_bytes(h+p)
print(f'Ramdisk payload: {len(p)} bytes; original load/entry/type/compression fields retained')
PY
            ;;
        *) echo "Unsupported nested type: $kind" >&2; exit 1;;
    esac
    rebuilt["$rel"]=$f
done < "$work/nested.tsv"
echo 'Cloning original disk image...'
cp --reflink=auto --sparse=always -- "$work/template.img" "$image"
chmod 600 "$image"
dev=$(losetup --find --show --partscan "$image")
while IFS=$'\t' read -r n fs mode; do
    [[ $n =~ ^[0-9]+$ ]] || exit 1
    node="${dev}p$n"
    [[ -b $node ]] || exit 1
    [[ $mode != raw ]] || { echo "Partition $n: retained byte-for-byte"; continue; }
    src="$work/partitions/p$n"
    [[ -d $src ]] || exit 1
    [[ $(blkid -p -s TYPE -o value "$node") == "$fs" ]] || exit 1
    echo "Updating partition $n ($fs)"
    case "$mode:$fs" in
        fat:vfat)
            fsck.fat -n "$node"
            mount -t vfat -o rw,utf8=1 "$node" "$mnt"
            rsync -rt --checksum --delete --inplace --omit-dir-times -- "$src/" "$mnt/"
            ;;
        ext:ext2|ext:ext3|ext:ext4)
            e2fsck -fn "$node"
            mount -t "$fs" -o rw "$node" "$mnt"
            rsync -aHAXS --numeric-ids --checksum --delete -- "$src/" "$mnt/"
            ;;
        *) echo "Unsupported mode: $mode:$fs" >&2; exit 1;;
    esac
    for rel in "${!rebuilt[@]}"; do
        if [[ $rel == "partitions/p$n/"* ]]; then
            dest="$mnt/${rel#"partitions/p$n/"}"
            [[ -f $dest && ! -L $dest ]] || exit 1
            cp -- "${rebuilt[$rel]}" "$dest"
            cmp -- "${rebuilt[$rel]}" "$dest"
        fi
    done
    df -h "$mnt"
    sync
    umount "$mnt"
    case "$mode" in fat) fsck.fat -n "$node";; ext) e2fsck -fn "$node";; esac
done < "$work/partitions.tsv"
losetup -d "$dev"; dev=
# sfdisk uses the filename as a device identifier; compare normalized dumps.
sfdisk --dump "$work/template.img" | sed -E 's@^device:.*@device: IMAGE@; s@^.* : start=@PART : start=@' > "$tmp/orig-layout"
sfdisk --dump "$image" | sed -E 's@^device:.*@device: IMAGE@; s@^.* : start=@PART : start=@' > "$tmp/new-layout"
diff -u "$tmp/orig-layout" "$tmp/new-layout"
[[ $(stat -c %s "$image") == $(stat -c %s "$work/template.img") ]] || exit 1
chown "$uid:$gid" "$image"; chmod 644 "$image"
mv -T -n -- "$image" "$out"
[[ ! -e $image ]] || { echo 'Output already exists.' >&2; exit 1; }
image=
sha256sum "$out"
echo "DONE: $out"
