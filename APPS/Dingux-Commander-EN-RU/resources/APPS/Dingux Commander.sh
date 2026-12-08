#!/bin/sh
cd "$(dirname "$0")/DinguxCommander" || exit 1
unset LD_LIBRARY_PATH
HOME=$(readlink -f ../../..) || exit 1
export HOME
export SDL_VIDEODRIVER=fbcon SDL_NOMOUSE=1 LD_PRELOAD=/usr/lib/libSDL-1.2.so.0.11.4
exec ./DinguxCommander --config ./commander.cfg
