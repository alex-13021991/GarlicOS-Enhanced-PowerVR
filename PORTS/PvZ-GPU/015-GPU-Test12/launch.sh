#!/bin/sh
base=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd) || exit 1
cd "$base" || exit 1
unset LD_LIBRARY_PATH LD_PRELOAD DISPLAY
export HOME="$base/save"
export XDG_CONFIG_HOME="$HOME/config" XDG_DATA_HOME="$HOME/data"
mkdir -p "$XDG_CONFIG_HOME" "$XDG_DATA_HOME" || exit 1
exec >run.log 2>&1
SDL2DIR=/mnt/mmc/CFW/SDL2-PowerVR-0.1.0/lib
[ -r "$SDL2DIR/libSDL2-2.0.so.0" ] || { echo "Missing SDL2 PowerVR runtime"; exit 1; }
kernel_snapshot() {
    echo "Kernel12 $1 uptime=$(cat /proc/uptime)"
    if ! command -v dmesg >/dev/null 2>&1; then
        echo "Kernel12 dmesg unavailable"
        return
    fi
    { dmesg || echo "Kernel12 dmesg failed"; } |
        grep -Ei 'Kernel12|out of memory|oom[-_ ]|killed process|kill process|lowmemorykiller|page allocation failure|adbd|mtp|android_usb|usb.*(disconnect|reset|gadget)|gadget.*usb|pvr.*(error|fail|timeout)' |
        tail -n 60
}
kernel_snapshot before
vertex_mode=client
[ ! -f "$base/use-vbo" ] || vertex_mode=vbo
/usr/sbin/powervr-run env PVZ_VERTEX_MODE="$vertex_mode" LD_LIBRARY_PATH="$base/lib:$SDL2DIR" \
    SDL_VIDEODRIVER=powervr SDL_AUDIODRIVER=alsa SDL_RG35XX_VOLUME_KEYS=0 ./PvZ "$@"
game_status=$?
kernel_snapshot after
exit "$game_status"
