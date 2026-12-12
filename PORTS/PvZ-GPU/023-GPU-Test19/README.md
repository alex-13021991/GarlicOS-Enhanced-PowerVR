# 023 • GPU Test19

Based on 022. The PVZPCM19 bank contains 168 sounds and occupies 47,680,348 bytes. Credits still use ZombiesOnYourLawn.ogg from the original PAK through the music interface. The 12 MiB eviction target and interval 0 are unchanged.

Use the matching Test19 executable and bank. Missing or incompatible banks fall back to the original resources. No on-device generation yet. Check Wave19 source=pcm in run.log on 3-7 and verify credits music if unlocked. An empty use-test16 beside launch.sh selects PAK.

Restore using `./scripts/restore-version.sh 023 .work/023`. Run ./build-gpu.sh then ./package-gpu.sh /path/to/cpu-1.0.2.zip /path/to/personal.zip in the restored directory. QEMU ARM and the matching PAK are required. Only the personal ZIP includes game data.
