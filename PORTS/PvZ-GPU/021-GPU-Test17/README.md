# 021 • GPU Test17

Based on 020 with interval 0. Four wave cues use on-demand stereo S16LE PCM at 44100 Hz. The 12 MiB cache, eviction policy, music and graphics are unchanged. Missing or wrong-sized files fall back to the original PAK. Same-size corruption is not detected at runtime.

Restore the same 3-7 save before each run at 1x, fixed CPU speed and 64 MiB ZRAM. Save run.log as pcm.log. Create an empty use-test16 beside launch.sh, restart and keep ogg.log. Check the first wave of a new level for awooga. Wave17 logs cache loads. Compare source, read_ms, mixer_ms and total_ms for matching effects. PCM read time includes chunk creation. OGG mixer time includes decoding and any conversion. Lock wait is excluded.

Restore with `./scripts/restore-version.sh 021 .work/021`. Run ./build-gpu.sh then ./package-gpu.sh /path/to/cpu-1.0.2.zip /path/to/personal.zip in the restored directory. The private package generator uses QEMU ARM and the build's mixer, checks the PAK digest, compares all four decoded buffers and tests fallback. No resources are included in the public archive.
