#!/bin/sh

unset LD_PRELOAD LD_LIBRARY_PATH

app_dir=$(CDPATH= cd "$(dirname "$0")/GarlicMenuSettings" && pwd) || exit 1

export SDL_NOMOUSE=1
export SDL_VIDEODRIVER=fbcon
export LD_PRELOAD=/usr/lib/libSDL-1.2.so.0.11.4

exec "$app_dir/garlic-menu-settings"
