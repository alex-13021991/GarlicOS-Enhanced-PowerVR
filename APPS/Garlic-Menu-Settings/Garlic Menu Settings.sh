#!/bin/sh
app_dir=$(CDPATH= cd "$(dirname "$0")/GarlicMenuSettings" && pwd) || exit 1
# GarlicOS may launch APPS with its legacy uClibc preload and library paths.
# This application uses the Enhanced firmware's native glibc libraries.
unset LD_PRELOAD LD_LIBRARY_PATH
export SDL_NOMOUSE=1
exec "$app_dir/garlic-menu-settings"
