#!/bin/sh
set -eu
cd "$(dirname "$0")"
sdk=$(realpath "${1:-$HOME/RG35XX/RG35XX-SDK/arm-buildroot-linux-gnueabihf_sdk-buildroot}")
cc="$sdk/bin/arm-buildroot-linux-gnueabihf-gcc"
root=$("$cc" -print-sysroot)
mkdir -p build
"$cc" -std=gnu99 -O2 -Wall -Wextra -Werror -D_GNU_SOURCE -marm -mcpu=cortex-a9 \
 -mfpu=neon -mfloat-abi=hard -Isrc -c src/language.c -o build/app-language.o
"$sdk/bin/arm-buildroot-linux-gnueabihf-ar" rcs build/libapp-language.a build/app-language.o
set -- -std=gnu99 -O2 -Wall -Wextra -Werror -D_GNU_SOURCE -D_REENTRANT \
 -ffunction-sections -fdata-sections -Wl,--gc-sections -marm -mcpu=cortex-a9 \
 -mfpu=neon -mfloat-abi=hard -Isrc -Ivendor/yyjson -Ivendor/sha256 \
 -I"$root/usr/include/SDL" -DYYJSON_DISABLE_NON_STANDARD=1 \
 src/config.c src/files.c src/transaction.c src/language.c src/i18n.c \
 vendor/sha256/sha256.c vendor/yyjson/yyjson.c
"$cc" "$@" src/main.c src/preview.c src/input.c -o build/garlic-menu-settings \
 -lSDL_image -lSDL_ttf -lSDL -lpthread -lm
if [ "${GMS_TEST_BUILD:-0}" = 1 ]; then
 "$cc" "$@" -Itests -DGMS_UI_TEST src/main.c src/preview.c src/input.c \
 -o build/ui-test-arm -lSDL_image -lSDL_ttf -lSDL -lpthread -lm
 "$cc" "$@" tests/core.c -o build/core-test-arm -lm
fi
"$sdk/bin/arm-buildroot-linux-gnueabihf-strip" build/garlic-menu-settings
