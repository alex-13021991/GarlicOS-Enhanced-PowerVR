#!/bin/sh

GAMEDIR="$(cd "$(dirname "$0")/shovelknight" && pwd)" || exit 1
cd "$GAMEDIR" || exit 1

# Diagnostic logging
# LOG="$GAMEDIR/log.txt"
# exec > "$LOG" 2>&1

# Silent mode (comment out to enable diagnostic logging)
exec > /dev/null 2>&1

# echo "=== Shovel Knight ==="
# echo "GarlicOS Enhanced PowerVR"
# date

unset LD_PRELOAD LD_LIBRARY_PATH DISPLAY

export HOME="/userdata/system"
export GAMEDIR
export SDL_ASSERT=always_ignore

# Support both game directory layouts
if [ -d "$GAMEDIR/gamedata/shovelknight/32" ]; then
    cd "$GAMEDIR/gamedata/shovelknight/32" || exit 1
else
    cd "$GAMEDIR/gamedata/32" || exit 1
fi

# Graphics libraries
export SDL_VIDEO_GL_DRIVER="$GAMEDIR/box86/native/libGL.so.1"
export SDL_VIDEO_EGL_DRIVER="$GAMEDIR/box86/native/libEGL.so.1"

export LD_LIBRARY_PATH="$GAMEDIR/box86/lib:$GAMEDIR/box86/native"

# gl4es configuration
export LIBGL_NOBANNER=0
export LIBGL_ES=2
export LIBGL_GL=21
export LIBGL_FB=1

# Box86 configuration
export BOX86_LOG=0
export BOX86_LD_LIBRARY_PATH="$GAMEDIR/box86/lib:$(pwd)/:$(pwd)/lib/"
export BOX86_DYNAREC=1
export BOX86_FORCE_ES=20
export BOX86_ALLOWMISSINGLIBS=1
export BOX86_DLSYM_ERROR=1

# Optional controller database
if [ -r "$HOME/.config/gamecontrollerdb.txt" ]; then
    export SDL_GAMECONTROLLERCONFIG="$(grep "RG35XX" "$HOME/.config/gamecontrollerdb.txt")"
else
    export SDL_GAMECONTROLLERCONFIG=""
fi

# Shovel Knight compatibility patches
export BOX86_LD_PRELOAD="$GAMEDIR/libShovelKnight.so"

# GarlicOS Enhanced PowerVR SDL2 Runtime
SDL2DIR="/mnt/mmc/CFW/SDL2-PowerVR-0.1.0/lib"

# Ensure binaries are executable
chmod +x "$GAMEDIR/box86/box86" || exit 1
chmod +x ./ShovelKnight || exit 1

# Save directory
export SHOVELKNIGHT_SAVE_PATH="$GAMEDIR/savedata"
mkdir -p "$SHOVELKNIGHT_SAVE_PATH" || exit 1

# Check SDL2 Runtime
[ -r "$SDL2DIR/libSDL2-2.0.so.0" ] || {
    echo "ERROR: SDL2 PowerVR missing: $SDL2DIR"
    exit 1
}

# Diagnostic information
# echo "Working directory: $(pwd)"
# echo "SDL2 directory: $SDL2DIR"

# echo "=== MEMORY ==="
# free

# echo "=== SWAP ==="
# cat /proc/swaps

# echo "=== STARTING GAME ==="

# Launch game
exec /usr/sbin/powervr-run env \
    LD_LIBRARY_PATH="$SDL2DIR:$GAMEDIR/box86/lib:$GAMEDIR/box86/native" \
    SDL_VIDEODRIVER=powervr \
    SDL_AUDIODRIVER=alsa \
    SDL_RENDER_DRIVER=opengles2 \
    SDL_RG35XX_VOLUME_KEYS=1 \
    SDL_RG35XX_MENU_ESCAPE=0 \
    SDL_RG35XX_MENU_QUIT=1 \
    "$GAMEDIR/box86/box86" ./ShovelKnight
