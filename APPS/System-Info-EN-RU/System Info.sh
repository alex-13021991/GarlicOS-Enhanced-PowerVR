#!/bin/sh
cd "$(dirname "$0")/SystemInfo" || exit 1
unset LD_LIBRARY_PATH
export SDL_NOMOUSE=1 SDL_VIDEODRIVER=fbcon LD_PRELOAD=/usr/lib/libSDL-1.2.so.0.11.4
exec ./system-info
