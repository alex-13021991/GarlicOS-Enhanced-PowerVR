#!/bin/sh

# GarlicOS Enhanced PowerVR - RG35XX (2022)
# Set DEBUG=1 to enable log.txt.
DEBUG=0

GAMEDIR="$(cd "$(dirname "$0")/malditacastilla" && pwd)" || exit 1
cd "$GAMEDIR" || exit 1

if [ "$DEBUG" = 1 ]; then
    exec > "$GAMEDIR/log.txt" 2>&1
else
    exec > /dev/null 2>&1
fi

unset LD_PRELOAD LD_LIBRARY_PATH DISPLAY
export HOME="$GAMEDIR"
export GAMEDIR
export GMLOADER_DEPTH_DISABLE=1
export GMLOADER_SAVEDIR="$GAMEDIR/gamedata/"
export SDL_GAMECONTROLLERCONFIG='19000000010000000100000000010000,RG35XX Gamepad,a:b1,b:b0,back:b7,dpdown:h0.4,dpleft:h0.8,dpright:h0.2,dpup:h0.1,leftshoulder:b5,lefttrigger:+a2,rightshoulder:b6,righttrigger:+a5,guide:b9,start:b8,x:b3,y:b2,platform:Linux,'

SDL2DIR="/mnt/mmc/CFW/SDL2-PowerVR-0.1.0/lib"

fail()
{
    echo "Maldita Castilla: $*" >&2
    exit 1
}

[ -f "$SDL2DIR/libSDL2-2.0.so.0" ] || fail "SDL2 PowerVR not found"
[ -x /usr/sbin/powervr-run ] || fail "powervr-run not found"
[ -f ./gmloader ] || fail "gmloader not found"
chmod +x ./gmloader || fail "Cannot make gmloader executable"

# Preserve the original EX Steam data conversion.
if [ -f gamedata/data.win ] && [ ! -f gamedata/game.droid ]; then
    echo "Performing first time EX setup..."
    SHA1SUM=$(sha1sum gamedata/data.win) || fail "Cannot calculate SHA-1"
    SHA1SUM=${SHA1SUM%% *}
    case "$SHA1SUM" in
        194692ad55916d9bef7bb910f824c6b5e76e85a1)
            PATCH=mcex_steam.xdelta
            ;;
        *)
            fail "Unknown Maldita Castilla EX version: $SHA1SUM"
            ;;
    esac
    [ -f "$PATCH" ] || fail "EX patch not found"
    [ -f ./xdelta3 ] || fail "xdelta3 not found"
    chmod +x ./xdelta3 || fail "Cannot make xdelta3 executable"
    TMPDATA="gamedata/game.droid.tmp"
    rm -f "$TMPDATA" || fail "Cannot remove temporary file"
    if ./xdelta3 -d -s gamedata/data.win "$PATCH" "$TMPDATA" && [ -s "$TMPDATA" ]; then
        mv -f "$TMPDATA" gamedata/game.droid || fail "Cannot install patched data"
    else
        rm -f "$TMPDATA"
        fail "First time EX setup failed"
    fi
fi

if [ -f gamedata/game.droid ]; then
    export GMLOADER_PLATFORM=os_windows
    APK=MalditaEXWrapper.apk
    echo "Launching Maldita Castilla EX (Retail)"
else
    unset GMLOADER_PLATFORM
    APK=gamedata/Maldita_Castilla_ouya.apk
    echo "Launching Maldita Castilla (Ouya)"
fi

[ -f "$APK" ] || fail "APK not found: $APK"

exec /usr/sbin/powervr-run env \
    LD_LIBRARY_PATH="$SDL2DIR" \
    SDL_VIDEODRIVER=powervr \
    SDL_AUDIODRIVER=alsa \
    SDL_RENDER_DRIVER=opengles2 \
    SDL_RG35XX_VOLUME_KEYS=1 \
    SDL_RG35XX_MENU_ESCAPE=0 \
    SDL_RG35XX_MENU_QUIT=1 \
    ALSOFT_DRIVERS=alsa \
    ./gmloader "$APK"
