#!/bin/sh
cd /mnt/mmc/CFW/PadView-Test03 || exit 1
exec > ./padview.log 2>&1
echo "PadView Test03"
sha256sum lib/libSDL2-2.0.so.0
/usr/sbin/powervr-run env SDL_VIDEODRIVER=powervr SDL_AUDIODRIVER=alsa \
  SDL_RG35XX_VOLUME_KEYS=0 SDL_RG35XX_MENU_ESCAPE=0 SDL_RG35XX_MENU_QUIT=0 \
  SDL_RG35XX_DPAD_ANALOG=2 SDL_RG35XX_DPAD_ANALOG_SWITCH=1 ./padview
rc=$?
echo "exit=$rc"
exit "$rc"
