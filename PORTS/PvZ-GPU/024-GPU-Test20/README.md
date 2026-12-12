# 024 • GPU Test20

Both archives omit sounds.pcm. The loading thread builds the 168-effect Test19 bank from the original CPU 1.0.2 PAK after checking the sprite cache. Credits music remains in the PAK. The 12 MiB PCM eviction target is unchanged.

Leave at least 50 MiB free for the bank. Start without a bank or marker. Keep run.log as first.log and look for Bank20 created count=168. The bank should occupy 47,680,348 bytes. Restart, play 3-7 and keep second.log. Look for Bank20 reused count=168 and Wave20 source=pcm. The use-test16 marker disables bank creation and playback. Invalid header, index or size triggers a rebuild via sounds.pcm.tmp. Same-size payload damage requires manually moving the bank aside while the game is closed. Write failures fall back to PAK.

Restore with `./scripts/restore-version.sh 024 .work/024`. Run ./build-gpu.sh then ./package-gpu.sh /path/to/cpu-1.0.2.zip /path/to/personal.zip there. Test with python3 check-bank.py /path/to/cpu-1.0.2.zip /path/to/test19.zip under QEMU ARM.
