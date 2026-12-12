# 020 • GPU Test16

Restore using `./scripts/restore-version.sh 020 .work/020` and run ./build-gpu.sh and ./package-gpu.sh in the restored directory. Both modes retain Test15 adjacent batching, client arrays and state caching. No changes to SDL, firmware or framebuffer handling.

Restore the same 3-7 save before each run at 1x, fixed CPU speed and 64 MiB ZRAM. Compare the large wave and award transition. Check tearing, motion, game speed and audio. Save run.log before restarting. Default requests interval 0. An empty use-test15 file beside launch.sh requests 1. Require Interval16 status=0 and matching requested and reported values. A failed zero request triggers a fallback attempt to 1. SDL reports its stored interval, not actual panel timing. This comparison changes OWL wait and EGL interval together.

Sync16 reports five-second windows. pre_ms measures frame time excluding timed SDL swap. pre_peak, swap_peak and draw_peak are independent maxima in ms. le12 through le100 are mutually exclusive upper-inclusive frame bins, gt100 counts longer frames. u0 through u4 and u5plus group frames by update count. Each histogram sums to frames. Compare similar rigs_pf and tris_pf. check-interval.py uses a stub driver and check-perf.py uses a synthetic ARM clock.

## RG35XX observations and follow-up

Interval 0 felt smoother in gameplay and menus. Audio was normal. Minor tearing was reported only during the opening pan from the lawn to the zombies on the road. Recheck this pan before the next gameplay build. No fix planned yet.

Comparable 20-second wave samples reached 47.08 FPS at interval 0 and 29.09 at 1. benchmarks/rg35xx.csv includes playing transitions. Startup was not comparable. Resource loading took 11232 ms with SpriteCache generation (3097 ms) versus 9140 ms with a verified cache. Measure time to the first interactive menu frame with matching cache state.
