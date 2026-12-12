#!/bin/sh
base=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd) || exit 1
cd "$base" || exit 1
unset LD_LIBRARY_PATH LD_PRELOAD DISPLAY
export HOME="$base/save"
export XDG_CONFIG_HOME="$HOME/config" XDG_DATA_HOME="$HOME/data"
mkdir -p "$XDG_CONFIG_HOME" "$XDG_DATA_HOME" || exit 1
SDL2DIR=/mnt/mmc/CFW/SDL2-PowerVR-0.1.0/lib
[ -r "$SDL2DIR/libSDL2-2.0.so.0" ] || { echo "Missing SDL2 PowerVR runtime"; exit 1; }
exec /usr/sbin/powervr-run env PVZ_BATCH_MODE=adjacent PVZ_STATE_MODE=cached PVZ_WAVE=pcm PVZ_VERTEX_MODE=client LD_LIBRARY_PATH="$base/lib:$SDL2DIR" \
    SDL_VIDEODRIVER=powervr SDL_AUDIODRIVER=alsa SDL_RG35XX_VOLUME_KEYS=0 ./PvZ "$@" >/dev/null 2>&1
