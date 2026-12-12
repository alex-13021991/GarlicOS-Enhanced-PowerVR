# 022 • GPU Test18

Based on 021. One sounds.pcm holds all 169 PAK audio entries (167 OGG and two AU), converted to 44100 Hz stereo S16LE with the ARM mixer. A 16-byte header and 169 fixed 64-byte records precede the samples. Effects load on demand with the same 12 MiB eviction target. Credits music is in the bank but playback still uses the original music path.

Run 3-7 without markers and keep run.log before restarting. Wave18 source=pcm means a bank load. Missing or invalid bank layout triggers fallback to PAK. Individual samples have no runtime checksums. For comparison use the same save and an empty use-test16 beside launch.sh to select PAK. Both use swap interval 0.

Restore with `./scripts/restore-version.sh 022 .work/022`. Run ./build-gpu.sh then ./package-gpu.sh /path/to/cpu-1.0.2.zip /path/to/personal.zip in the restored directory. QEMU ARM and the matching PAK are required. Only the personal ZIP contains sounds.pcm.
