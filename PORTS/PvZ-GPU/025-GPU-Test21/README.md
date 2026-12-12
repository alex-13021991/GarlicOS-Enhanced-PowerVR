# 025 • GPU Test21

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

Other widths use linear scaling to the physical 640×480 display. FBO setup failure falls back to direct output. Check Interval21 and Video21 in run.log. Compare the same 3-7 save with fixed VSync and check camera pans, edges, cursor and almanac. For Test20 behavior set VSync=0 and RenderWidth=640. First-run sound bank generation remains enabled.

Restore with `./scripts/restore-version.sh 025 .work/025`. Run ./build-gpu.sh then ./package-gpu.sh /path/to/cpu-1.0.2.zip /path/to/personal.zip. Run python3 check-interval.py and python3 check-target.py.

Creating PCM cache (item/168) appears on the loader button while the game builds sounds.pcm. A valid bank skips this step. Allow 50 MiB free for the bank.
