#!/bin/sh

GAMEDIR="$(cd "$(dirname "$0")/am2r" && pwd)" || exit 1
cd "$GAMEDIR" || exit 1

unset LD_PRELOAD LD_LIBRARY_PATH DISPLAY
export HOME="$GAMEDIR"
export GAMEDIR
export GMLOADER_DEPTH_DISABLE=1
export GMLOADER_SAVEDIR="$GAMEDIR/gamedata/"
export SDL_GAMECONTROLLERCONFIG='19000000010000000100000000010000,RG35XX Gamepad,a:b1,b:b0,back:b7,dpdown:h0.4,dpleft:h0.8,dpright:h0.2,dpup:h0.1,leftshoulder:b5,lefttrigger:+a2,rightshoulder:b6,righttrigger:+a5,guide:b9,start:b8,x:b3,y:b2,platform:Linux,'

SDL2DIR="/mnt/mmc/CFW/SDL2-PowerVR-0.1.0/lib"
DATA="$GAMEDIR/gamedata"
INSTALL_LOG="$GAMEDIR/install_log.txt"
LOG="$GAMEDIR/log.txt"

# Enable diagnostics for the first test. Set to 0 to disable game logging.
DEBUG=0

first_setup()
(
    set -e
    echo '=== AM2R first time setup ==='
    date
    for CMD in unzip zip md5sum mktemp; do
        command -v "$CMD" >/dev/null 2>&1 || {
            echo "ERROR: Missing command: $CMD"
            exit 1
        }
    done

    AM2R_ZIP=''
    for NAME in am2r-another-metroid-2-remake-1-1.zip AM2R_11.zip am2r_11.zip; do
        if [ -f "$DATA/$NAME" ]; then
            AM2R_ZIP="$DATA/$NAME"
        fi
    done
    [ -n "$AM2R_ZIP" ] || {
        echo 'ERROR: No AM2R 1.1 ZIP present in gamedata/'
        exit 1
    }
    MD5SUM=$(md5sum "$AM2R_ZIP")
    MD5SUM=${MD5SUM%% *}
    [ "$MD5SUM" = '26256122e750d5a9a13f47d28e754f59' ] || {
        echo "ERROR: Unexpected AM2R 1.1 checksum: $MD5SUM"
        exit 1
    }
    [ -f "$GAMEDIR/AM2RWrapper.apk" ] || {
        echo 'ERROR: AM2RWrapper.apk missing'
        exit 1
    }
    chmod +x "$GAMEDIR/xdelta3"
    WORK=$(mktemp -d "$GAMEDIR/.am2r-setup.XXXXXX")
    trap 'rm -rf "$WORK"' EXIT
    trap 'exit 130' INT
    trap 'exit 143' TERM
    mkdir "$WORK/assets"
    cd "$WORK/assets"
    unzip -o "$AM2R_ZIP"
    [ -f data.win ] || {
        echo 'ERROR: data.win missing at root of original ZIP'
        exit 1
    }
    for PATCH in "$GAMEDIR/patches/"*.pvr.xdelta; do
        [ -f "$PATCH" ] || { echo 'ERROR: PVR texture patches missing'; exit 1; }
        NAME=${PATCH##*/}
        "$GAMEDIR/xdelta3" -d -s data.win "$PATCH" "${NAME%.xdelta}"
    done
    "$GAMEDIR/xdelta3" -d -s data.win "$GAMEDIR/patches/game.droid.xdelta" game.droid
    cd "$WORK"
    cp "$GAMEDIR/AM2RWrapper.apk" AM2R_Patched.zip
    rm -f assets/AM2R.exe assets/data.win assets/D3DX9_43.dll
    mv assets/game.droid game.droid
    # Match original package: compress ordinary assets, store OGG without compression.
    zip -r -9 AM2R_Patched.zip assets -x '*.ogg'
    if find assets -type f -iname '*.ogg' | grep -q .; then
        zip -r -0 AM2R_Patched.zip assets -i '*.ogg' '*.OGG'
    fi
    unzip -l AM2R_Patched.zip >/dev/null
    [ -s game.droid ]
    mv -f AM2R_Patched.zip "$DATA/AM2R_Patched.zip"
    mv -f game.droid "$DATA/game.droid"
    echo 'First time setup succeeded.'
)

if [ ! -s "$DATA/game.droid" ] || [ ! -s "$DATA/AM2R_Patched.zip" ]; then
    mkdir -p "$DATA" || exit 1
    first_setup > "$INSTALL_LOG" 2>&1
    SETUP_RC=$?
    if [ "$SETUP_RC" -ne 0 ]; then
        echo 'AM2R setup failed; see install_log.txt' >&2
        exit 1
    fi
fi

# Do not change the system lowmemorykiller settings.
# No evmapy or /dev/tty0 operations are needed on GarlicOS Enhanced.
chmod +x "$GAMEDIR/gmloader" || exit 1

if [ "$DEBUG" = 1 ]; then
    exec > "$LOG" 2>&1
else
    exec > /dev/null 2>&1
fi

[ -r "$SDL2DIR/libSDL2-2.0.so.0" ] || {
    echo "ERROR: SDL2 PowerVR missing: $SDL2DIR"
    exit 1
}

exec /usr/sbin/powervr-run env \
    LD_LIBRARY_PATH="$SDL2DIR" \
    SDL_VIDEODRIVER=powervr \
    SDL_AUDIODRIVER=alsa \
    SDL_RENDER_DRIVER=opengles2 \
    SDL_RG35XX_VOLUME_KEYS=1 \
    SDL_RG35XX_MENU_ESCAPE=0 \
    SDL_RG35XX_MENU_QUIT=1 \
    ALSOFT_DRIVERS=alsa \
    ./gmloader gamedata/AM2R_Patched.zip
