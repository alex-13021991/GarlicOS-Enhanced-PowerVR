#!/bin/sh
GAMEDIR="$(cd "$(dirname "$0")" && pwd)" || exit 1
cd "$GAMEDIR" || exit 1
mkdir -p Logs Saves || exit 1
if [ -f Logs/run.log ]; then mv -f Logs/run.log Logs/run.prev.log; fi
exec >Logs/run.log 2>&1
unset LD_PRELOAD LD_LIBRARY_PATH DISPLAY
export HOME="$GAMEDIR/Saves"
SDL2DIR="/mnt/mmc/CFW/SDL2-PowerVR-0.1.0/lib"
if [ ! -r "$SDL2DIR/libSDL2-2.0.so.0" ]; then
    echo "Missing PowerVR SDL2 runtime: $SDL2DIR/libSDL2-2.0.so.0"
    exit 1
fi
exec /usr/sbin/powervr-run env \
    LD_LIBRARY_PATH="$SDL2DIR" \
    LD_PRELOAD=/usr/lib/libSDL-1.2.so.0.11.4 \
    SDL_VIDEODRIVER=powervr SDL_AUDIODRIVER=alsa SDL_NOMOUSE=1 \
    SDL_RG35XX_VOLUME_KEYS=1 ./supertux "$@"
