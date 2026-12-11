#!/bin/sh

GAMEDIR="$(cd "$(dirname "$0")/curseofissyos" && pwd)" || exit 1

cd "$GAMEDIR" || exit 1

unset LD_PRELOAD LD_LIBRARY_PATH

export HOME="$GAMEDIR"
export GAMEDIR

export GMLOADER_DEPTH_DISABLE=1
export GMLOADER_SAVEDIR="$GAMEDIR/gamedata/"

export SDL_GAMECONTROLLERCONFIG='19000000010000000100000000010000,RG35XX Gamepad,a:b1,b:b0,back:b7,dpdown:h0.4,dpleft:h0.8,dpright:h0.2,dpup:h0.1,leftshoulder:b5,lefttrigger:+a2,rightshoulder:b6,righttrigger:+a5,guide:b9,start:b8,x:b3,y:b2,platform:Linux,'

SDL2DIR="/mnt/mmc/CFW/SDL2-PowerVR-0.1.0/lib"

# Enable logging for the first test. Set DEBUG=0 to disable it.
DEBUG=0
if [ "$DEBUG" = 1 ]; then
    exec > "$GAMEDIR/log.txt" 2>&1
else
    exec > /dev/null 2>&1
fi

[ -r "$SDL2DIR/libSDL2-2.0.so.0" ] || {
    echo "ERROR: SDL2 PowerVR missing: $SDL2DIR"
    exit 1
}
[ -f IssyosWrapper.apk ] || {
    echo "ERROR: IssyosWrapper.apk not found"
    exit 1
}
mkdir -p "$GMLOADER_SAVEDIR" || exit 1
chmod +x "$GAMEDIR/gmloader" || exit 1

exec /usr/sbin/powervr-run env \
    LD_LIBRARY_PATH="$SDL2DIR" \
    SDL_VIDEODRIVER=powervr \
    SDL_AUDIODRIVER=alsa \
    SDL_RENDER_DRIVER=opengles2 \
    SDL_RG35XX_VOLUME_KEYS=1 \
    SDL_RG35XX_MENU_ESCAPE=0 \
    SDL_RG35XX_MENU_QUIT=1 \
    ALSOFT_DRIVERS=alsa \
    ./gmloader IssyosWrapper.apk
