# 026 • PlantsVsZombies GPU 2.1.26

Edit config.ini beside PvZ and restart. The included INI has bilingual comments. A missing file is recreated with [Video] and the two default settings only. Invalid values fall back to defaults.

| Setting | Value | Result |
|---|---:|---|
| VSync | 1 | On by default, reduces tearing |
| VSync | 0 | Off, potentially higher FPS with tearing |
| RenderWidth | 320 | 320×240 |
| RenderWidth | 400 | 400×300 |
| RenderWidth | 480 | 480×360 |
| RenderWidth | 640 | 640×480, default direct Test20 path without intermediate FBO |
| RenderWidth | 800 | 800×600 |

Other widths use linear scaling to the physical 640×480 display. FBO setup failure falls back to direct output.

This gameplay build uses Test21 with profiling and log files disabled. The included config.ini selects 800×600 with VSync enabled. Delete it to restore 640×480 with VSync enabled.

Extract Roms on your card. The public ZIP requires your own main_mmp.pak and properties/ in Roms/PORTS/PlantsVsZombies GPU/. Back up save/ before updating. The first launch builds sounds.pcm for 168 effects. Keep at least 48 MB free for this file.

Build from the restored source with ./build-gpu.sh then ./package-gpu.sh. The player confirmed successful startup and gameplay comparable to Test21 on the original RG35XX.
