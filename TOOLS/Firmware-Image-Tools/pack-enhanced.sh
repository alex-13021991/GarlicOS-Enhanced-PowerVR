#!/usr/bin/env bash
# Build a fresh GPT image for the original RG35XX.
set -Eeuo pipefail
export LC_ALL=C
umask 022

[[ $EUID -eq 0 ]] || { echo 'Run with sudo' >&2; exit 1; }
[[ $# == 2 ]] || { echo "Usage: sudo bash $0 WORK OUTPUT.img"; exit 2; }
unset PYTHONOPTIMIZE
W=$(realpath -e -- "$1")
OUT=$(realpath -m -- "$2")
[[ -d $W && $OUT != "$W/"* && ! -L $2 ]] || { echo 'Choose an output outside WORK'; exit 1; }
BASE=$(dirname -- "$W")
R="$W/ramdisk"
K="$W/rootfs"
B="$W/partitions/p1"
D="$W/partitions/p4"
NATIVE="$BASE/Native-v0.3-RC2.img"
KORIKI="$BASE/batocera-rg35xx-rg35xx--20240105.img"
fail() { echo "PACK ERROR: $*" >&2; exit 1; }
for cmd in realpath mktemp rsync cpio python3 gzip dumpimage sha256sum dd truncate sgdisk sfdisk losetup lsblk mount umount mountpoint mkfs.fat mkfs.ext4 mkswap blkid fsck.fat e2fsck tune2fs sync cmp find sort ln; do
    command -v "$cmd" >/dev/null || fail "Missing command: $cmd"
done
[[ ! -e "$OUT" && ! -L "$OUT" ]] || fail "Output already exists: $OUT"
[[ -d $(dirname "$OUT") ]] || fail 'Output parent missing'
if [[ -e "$W/.enhanced" ]]; then
    [[ $(cat "$W/.enhanced/READY") == ENHANCED-1 ]] || fail 'Incomplete extraction'
    (cd "$W/.enhanced"; sha256sum -c prefix.sha256)
    NATIVE="$W/.enhanced/prefix.bin"
    KORIKI=-
else
    echo 'Legacy work tree: using Native and Koriki donors next to WORK'
    [[ -f "$NATIVE" && -f "$KORIKI" ]] || fail 'Missing donor images or .enhanced metadata'
fi
for f in "$B/uImage" "$B/kernel.dtb" "$B/uEnv.txt" "$B/ramdisk.img" "$B/native-autoresize-tools.tar.gz" "$R/init" "$R/bin/busybox" "$R/cfw.sh" "$R/shutdown.sh" "$R/autoresize.sh" "$R/resize-layout.conf" "$K/usr/sbin/garlicos-session" "$D/CFW/main" "$D/CFW/start" "$D/CFW/retroarch/retroarch.bin"; do
    [[ -f "$f" ]] || fail "Missing file: $f"
done
[[ -d "$K" && -d "$K/etc" && -d "$K/usr" ]] || fail 'Missing rootfs'
[[ ! -e "$B/boot/batocera" && ! -e "$B/boot/autoresize" && ! -e "$B/autoresize.in-progress" ]] || fail 'Old BOOT contents or pending resize found'
for src in "$B" "$D"; do
    bad=$(find "$src" ! -type d ! -type f -print -quit)
    [[ -z "$bad" ]] || fail "FAT cannot store this file type: $bad"
done

# Fixed image geometry, in 512-byte sectors.
SECTOR_SIZE=512
P1_START=16384; P1_SIZE=524288
P2_START=$((P1_START+P1_SIZE)); P2_SIZE=2621440
P3_START=$((P2_START+P2_SIZE)); P3_SIZE=1048576
P4_START=$((P3_START+P3_SIZE)); P4_SIZE=2097152
TOTAL=$((P4_START+P4_SIZE+2048))
TMP=$(mktemp -d -- "$(dirname "$OUT")/.enhanced-build.XXXXXX")
IMG="$TMP/image.img"
MNT="$TMP/mnt"
LOOP=''
mkdir "$MNT"
chmod 700 "$TMP"
cleanup() {
    local rc=$?
    trap - EXIT
    if mountpoint -q "$MNT"; then
        if ! umount "$MNT"; then
            echo "Cleanup failed: mounted at $MNT; preserving $TMP and $LOOP" >&2
            exit 1
        fi
    fi
    if [[ -n $LOOP ]]; then
        if ! losetup -d "$LOOP"; then
            echo "Cleanup failed: loop $LOOP; preserving $TMP" >&2
            exit 1
        fi
    fi
    rm -rf -- "$TMP"
    exit "$rc"
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

printf '\n=== 1. Generate resize geometry and ramdisk ===\n'
cat > "$TMP/resize-layout.conf" <<EOF
SECTOR_SIZE=$SECTOR_SIZE

P1_START=$P1_START
P1_SIZE=$P1_SIZE

P2_START=$P2_START
P2_SIZE=$P2_SIZE

P3_START=$P3_START
P3_SIZE=$P3_SIZE

P4_START=$P4_START
P4_SIZE=$P4_SIZE
EOF
# Check working configuration too, ignoring blank lines and comments.
python3 - "$R/resize-layout.conf" "$TMP/resize-layout.conf" <<'PY'
import sys
from pathlib import Path
def cfg(p):
    return [s.strip() for s in Path(p).read_text().splitlines() if s.strip() and not s.lstrip().startswith('#')]
if cfg(sys.argv[1]) != cfg(sys.argv[2]):
    raise SystemExit('Working resize-layout.conf differs from generated layout')
PY
mkdir "$TMP/ramdisk"
rsync -aHAXS --numeric-ids -- "$R/" "$TMP/ramdisk/"
# Preserve the validated user configuration, including comments.
(cd "$TMP/ramdisk"; find . -print0 | sort -z | cpio --null -o --format=newc --quiet) > "$TMP/ramdisk.cpio"
python3 - "$B/ramdisk.img" "$TMP/ramdisk.cpio" "$TMP/ramdisk.img" <<'PY'
import sys,struct,zlib,gzip
from pathlib import Path
src,cpio,out=map(Path,sys.argv[1:])
b=src.read_bytes(); h=bytearray(b[:64]); old=b[64:]
assert len(h)==64 and struct.unpack_from('>I',h)[0]==0x27051956
assert h[28:32]==bytes((5,2,3,0)), 'Unexpected ramdisk header'
assert len(old)==struct.unpack_from('>I',h,12)[0]
assert zlib.crc32(old)==struct.unpack_from('>I',h,24)[0]
crc=struct.unpack_from('>I',h,4)[0]; struct.pack_into('>I',h,4,0)
assert zlib.crc32(h)==crc
assert old.startswith(b'\x1f\x8b')
raw=cpio.read_bytes(); assert raw.startswith(b'070701')
p=gzip.compress(raw,compresslevel=6,mtime=0)
assert gzip.decompress(p)==raw
struct.pack_into('>I',h,12,len(p)); struct.pack_into('>I',h,24,zlib.crc32(p))
struct.pack_into('>I',h,4,zlib.crc32(h))
out.write_bytes(h+p)
print(f'New ramdisk: {len(h)+len(p)} bytes')
PY
dumpimage -l "$TMP/ramdisk.img"

printf '\n=== 2. Generate fresh GPT ===\n'
truncate -s "$((TOTAL*SECTOR_SIZE))" "$IMG"
sgdisk --clear --set-alignment=2048 \
    --new="1:$P1_START:$((P1_START+P1_SIZE-1))" --typecode=1:0700 --change-name=1:BOOT \
    --new="2:$P2_START:$((P2_START+P2_SIZE-1))" --typecode=2:8300 --change-name=2:SYSTEM \
    --new="3:$P3_START:$((P3_START+P3_SIZE-1))" --typecode=3:8200 --change-name=3:SWAP \
    --new="4:$P4_START:$((P4_START+P4_SIZE-1))" --typecode=4:0700 --change-name=4:DATA "$IMG"
# Copy only the verified non-GPT portions of the Native boot area.
python3 - "$NATIVE" "$KORIKI" "$IMG" <<'PY'
import sys,hashlib
from pathlib import Path
native,koriki,img=map(Path,sys.argv[1:])
def prefix(p):
    with p.open('rb') as f: return f.read(8*1024*1024)
a=prefix(native)
assert len(a)==8388608
if str(koriki)!="-":
    b=prefix(koriki)
    assert len(a)==len(b)==8388608
    assert hashlib.sha256(a).hexdigest()=='d53246512091e81a526c5476cd508fe43581dbb732dbe5d1fd0cfb0505f65c44', 'Native prefix differs from audited donor'
    assert hashlib.sha256(b).hexdigest()=='a32750c77865fd79d0631ba053c39cd6094c9142c207efe44e5dcbb8418a0eae', 'Koriki prefix differs from audited donor'
with img.open('r+b') as f:
    f.write(a[:440])
    f.seek(34*512); f.write(a[34*512:])
c=prefix(img)
assert c[:440]==a[:440] and c[34*512:]==a[34*512:]
print('Source boot code and LBA 34–16383 preserved; new GPT retained')
PY
verify_gpt() {
    local report
    report=$(sgdisk -v "$IMG")
    printf '%s\n' "$report"
    grep -q 'No problems found' <<< "$report" || fail 'GPT verification failed'
    sfdisk --json "$IMG" > "$TMP/gpt.json"
    python3 - "$TMP/gpt.json" "$P1_START" "$P1_SIZE" "$P2_START" "$P2_SIZE" "$P3_START" "$P3_SIZE" "$P4_START" "$P4_SIZE" <<'PY'
import sys,json
from pathlib import Path
t=json.loads(Path(sys.argv[1]).read_text())['partitiontable']
assert t['label']=='gpt' and t['sectorsize']==512
n=list(map(int,sys.argv[2:]))
assert [(p['start'],p['size']) for p in t['partitions']]==list(zip(n[::2],n[1::2]))
assert [p['name'] for p in t['partitions']]==['BOOT','SYSTEM','SWAP','DATA']
assert [p['type'].lower() for p in t['partitions']]==['ebd0a0a2-b9e5-4433-87c0-68b6b72699c7','0fc63daf-8483-4772-8e79-3d69d8477de4','0657fd6d-a4ab-43c4-84e5-0933c84b4f4f','ebd0a0a2-b9e5-4433-87c0-68b6b72699c7']
print('GPT geometry, types and names: PASS')
PY
}
verify_gpt

printf '\n=== 3. Create filesystems ===\n'
LOOP=$(losetup --find --show --partscan "$IMG")
[[ $LOOP =~ ^/dev/loop[0-9]+$ ]] || fail "Unexpected loop name: $LOOP"
for p in 1 2 3 4; do
    for ((i=0;i<10;i++)); do [[ -b ${LOOP}p$p ]] && break; sleep 1; done
    [[ -b ${LOOP}p$p ]] || fail "Missing loop partition: ${LOOP}p$p"
done
lsblk "$LOOP"
mkfs.fat -F 32 -S 512 -g 64/32 -h "$P1_START" -n BOOT "${LOOP}p1"
# Use explicit old-kernel-compatible EXT4 features (no 64bit, metadata_csum, orphan_file).
mkfs.ext4 -F -L SYSTEM -b 4096 -I 256 -m 0 \
    -O none,has_journal,ext_attr,resize_inode,dir_index,filetype,extent,sparse_super,large_file \
    -E lazy_itable_init=0,lazy_journal_init=0 "${LOOP}p2"
mkswap -L SWAP "${LOOP}p3"
mkfs.fat -F 32 -S 512 -g 64/32 -h "$P4_START" -n DATA "${LOOP}p4"

printf '\n=== 4. Populate BOOT ===\n'
mount -t vfat -o rw,utf8=1 "${LOOP}p1" "$MNT"
rsync -rt --omit-dir-times --exclude='/ramdisk.img' -- "$B/" "$MNT/"
cp -- "$TMP/ramdisk.img" "$MNT/ramdisk.img"
cmp -- "$TMP/ramdisk.img" "$MNT/ramdisk.img"
# Only the newly built image gets the first-boot marker.
touch "$MNT/autoresize"
[[ -f "$MNT/autoresize" ]] || fail "Missing autoresize marker"
changes=$(rsync -rnci --exclude='/ramdisk.img' -- "$B/" "$MNT/")
[[ -z "$changes" ]] || fail "BOOT copy mismatch: $changes"
df -h "$MNT"
sync
umount "$MNT"
fsck.fat -n "${LOOP}p1"

printf '\n=== 5. Populate SYSTEM ===\n'
mount -t ext4 -o rw "${LOOP}p2" "$MNT"
rsync -aHAXS --numeric-ids -- "$K/" "$MNT/"
changes=$(rsync -aHAXnci --numeric-ids -- "$K/" "$MNT/")
[[ -z "$changes" ]] || fail "SYSTEM copy mismatch: $changes"
df -h "$MNT"
sync
umount "$MNT"
e2fsck -fn "${LOOP}p2"
tune2fs -l "${LOOP}p2" | grep -E '^Filesystem features:|^Filesystem state:'

printf '\n=== 6. Populate DATA ===\n'
mount -t vfat -o rw,utf8=1 "${LOOP}p4" "$MNT"
rsync -rt --omit-dir-times -- "$D/" "$MNT/"
mkdir -p "$MNT/Roms" "$MNT/BIOS" "$MNT/Screenshots" \
    "$MNT/Saves/CurrentProfile/lists" "$MNT/Saves/CurrentProfile/saves" "$MNT/Saves/CurrentProfile/states"
changes=$(rsync -rnci -- "$D/" "$MNT/")
[[ -z "$changes" ]] || fail "DATA copy mismatch: $changes"
df -h "$MNT"
sync
umount "$MNT"
fsck.fat -n "${LOOP}p4"

printf '\n=== 7. Final verification ===\n'
python3 - "${LOOP}p1" "$P1_SIZE" "${LOOP}p4" "$P4_SIZE" <<'PY'
import sys,struct
for dev,n in zip(sys.argv[1::2],sys.argv[2::2]):
    with open(dev,'rb') as f: b=f.read(512)
    assert len(b)==512 and b[510:]==b'\x55\xaa'
    assert struct.unpack_from('<H',b,11)[0]==512
    assert struct.unpack_from('<H',b,19)[0]==0
    actual = struct.unpack_from('<I',b,32)[0]
    print(f'{dev}: GPT={n}, BPB={actual}, difference={int(n)-actual} sectors', flush=True)
    assert actual == int(n), f'{dev}: FAT32 BPB sector count mismatch'
    print(dev, 'FAT32 BPB: PASS')
PY
blkid "${LOOP}p1" "${LOOP}p2" "${LOOP}p3" "${LOOP}p4"
[[ $(blkid -p -s TYPE -o value "${LOOP}p3") == swap ]] || fail 'Invalid SWAP signature'
sync
losetup -d "$LOOP"
LOOP=''
verify_gpt
# Check boot prefix again after writing filesystems.
python3 - "$NATIVE" "$IMG" "$TOTAL" <<'PY'
import sys
from pathlib import Path
n,i=map(Path,sys.argv[1:3]); assert i.stat().st_size==int(sys.argv[3])*512
with n.open('rb') as f: a=f.read(8388608)
with i.open('rb') as f: b=f.read(8388608)
assert a[:440]==b[:440] and a[34*512:]==b[34*512:], 'Boot prefix changed'
print('Final boot area and image size: PASS')
PY
sgdisk -p "$IMG"
chmod 644 "$IMG"
if [[ -n ${SUDO_UID:-} && -n ${SUDO_GID:-} ]]; then chown "$SUDO_UID:$SUDO_GID" "$IMG"; fi
# Publish only a complete image, never overwrite an existing output.
ln -- "$IMG" "$OUT"
sha256sum -- "$OUT"
printf '\nPACK OK: %s\n' "$OUT"
