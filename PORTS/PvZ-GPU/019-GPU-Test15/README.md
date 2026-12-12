# 019 • GPU Test15

Restore with `./scripts/restore-version.sh 019 .work/019` and run ./build-gpu.sh and ./package-gpu.sh inside the restored directory. Based on 018. Consecutive compatible draws share the existing staging buffer. Strips and fans become ordered triangle lists. State changes, texture uploads, capacity limits, lines and presentation break the batch. Conversion adds CPU work.

Compare the same 3-7 save at 1x, fixed CPU speed and 64 MiB ZRAM. Keep run.log before restarting. Default Merge15 mode=adjacent. Create an empty use-test14 file beside launch.sh for immediate mode. Both use cached states and client arrays. Compare requests_pf (original draws), merged_pf (saved calls), batches_pf (actual submissions), draw and swap times, FPS and slow frames at similar triangle and animation counts. Mesa results are synthetic only.

## RG35XX results

Accepted as the experimental baseline. Gameplay remains 2.1.16. In run.log (adjacent), samples 7–22 merged 33.32 of 253.42 requests per frame (13.15%). In run2.log (immediate), samples 6–22 merged none. Sample indices start at one. Heavy scenes reached 29.86 vs 29.79 FPS. Scenes differed and no clear speedup was established. No visible artifacts reported. Both runs retained 20×15 and 10×10 RecoverBits errors and exited with code 0. The [summary](benchmarks/rg35xx.csv) includes all playing samples, including transitions.
