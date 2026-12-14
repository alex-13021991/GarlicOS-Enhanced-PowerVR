# PvZ-GPU

Original RG35XX • GarlicOS Enhanced PowerVR. [Русский](README-RU.md)

**Current build** [PlantsVsZombies GPU 2.1.26](BuildApp/PvZ-GPU-Game-2.1.26.zip). Extract Roms to your card. Add your own main_mmp.pak and properties/ next to launch.sh in Roms/PORTS/PlantsVsZombies GPU. Close the game before copying save/. The CPU base targets GarlicOS 1.4.9.

Version 2.1.26 was tested on the original RG35XX with logging disabled. [Test saves for 2-1 and 3-7](save/PvZ_save.zip) are separate. Close the game, back up your progress and copy the selected level’s `save` folder into `Roms/PORTS/PlantsVsZombies GPU/`.

## Upstream Projects and Acknowledgments

This port is based on the following projects:

- [Fnava1/pvz-portable-miyoo-](https://github.com/Fnava1/pvz-portable-miyoo-) — a Plants vs. Zombies port for the Miyoo Mini and Miyoo Mini Plus, whose source code served as the direct foundation for our adaptation to the original RG35XX.
- [wszqkzqk/PvZ-Portable](https://github.com/wszqkzqk/PvZ-Portable) — the underlying cross-platform C++ reimplementation of Plants vs. Zombies: Game of the Year Edition.

The GarlicOS Enhanced PowerVR project introduces support for the original RG35XX, PowerVR hardware acceleration through OpenGL ES 2.0, graphics and audio subsystem optimizations, reduced memory consumption, and improved performance.

Special thanks to the authors and contributors of the upstream projects.

[Build / Сборка](docs/BUILD.md) · [Benchmarks](docs/BENCHMARKS.md) · [History](CHANGELOG.md) · [Licenses](LICENSE)

| Stage | Parent | Status | Decision |
|---|---|---|---|
| [001-CPU-1.0.2](001-CPU-1.0.2/README.md) | — | CPU base | GarlicOS 1.4.9, uClibc, 640×480, NEON. Preserves the 1.0.2 almanac fixes and Miyoo source archive. |
| [002-GPU-Initial](002-GPU-Initial/README.md) | 001 | Historical | First working GLES2 port. Heavy scenes ran with 64 MiB ZRAM. Seed icons could be corrupted. |
| [003-GPU-Diagnostic](003-GPU-Diagnostic/README.md) | 001 | Rejected | 32-bit atlases, full updates, LOW_MEMORY disabled. Early diagnostics could hang the console. Return to 002. |
| [004-GPU-Test01](004-GPU-Test01/README.md) | 002 | Diagnostic | Restored the first GPU path and added frame, texture, purge and recovery counters. |
| [005-GPU-Test02](005-GPU-Test02/README.md) | 004 | Control | Retaining ARGB4444 CPU buffers fixed seed and almanac icons. Higher memory cost motivated 008. |
| [006-GPU-Test03](006-GPU-Test03/README.md) | 005 | Rejected | Updating attachments every tick did not restore missing heads in the old save. Excluded from 008. |
| [007-GPU-Test04](007-GPU-Test04/README.md) | 005 | Rejected | Only zombies entered the matrix prepass. Replanting and resaving also worked on Test02. Cause unresolved. |
| [008-GPU-Test05](008-GPU-Test05/README.md) | 005 | Accepted | Released CPU atlas pixels after upload and restored in strips as ARGB4444. Card rendering held up in hardware tests. |
| [009-GPU-Test06](009-GPU-Test06/README.md) | 008 | Diagnostic | Tracked texture formats and memory. ADB and MTP dropped on a second level entry. Cause unknown. |
| [010-GPU-Test07](010-GPU-Test07/README.md) | 009 | Diagnostic | Separated resource groups, PCM and kernel samples. Test run retained ADB. |
| [011-GPU-Test08](011-GPU-Test08/README.md) | 010 | Accepted | Load the second music player only for Moongrains. Use 2-1 for testing, since 4-1 uses the fog theme. |
| [012-GPU-Test09](012-GPU-Test09/README.md) | 011 | Accepted | Two players share 198 samples in patched libopenmpt. The second allocation measured about 4.62 MiB on 2-1. |
| [013-GPU-Test10](013-GPU-Test10/README.md) | 012 | Accepted | 12 MiB soft LRU target for decoded effects. Keep referenced buffers. Removed the 65 MiB log warning. |
| [014-GPU-Test11](014-GPU-Test11/README.md) | 013 | Diagnostic | Frame timing isolated draw cost and synchronous decoding spikes. One 430 ms frame spent 379 ms decoding. |
| [015-GPU-Test12](015-GPU-Test12/README.md) | 014 | Profiling | Client arrays by default. The use-vbo marker restores the original path. Matched 3-7 samples reached 29.71 vs 19.58 FPS. |
| [016-GPU-Game-2.1.16](016-GPU-Game-2.1.16/README.md) | 015 | Game | First gameplay build based on Test12. Client arrays, no profiling or logs. |
| [017-GPU-Test13](017-GPU-Test13/README.md) | 015 | Experimental | GLES2 state cache versus Test12. Fewer calls, similar FPS on RG35XX. |
| [018-GPU-Test14](018-GPU-Test14/README.md) | 017 | Experimental | Adjacent GLES2 draws and batch sizes. |
| [019-GPU-Test15](019-GPU-Test15/README.md) | 018 | Experimental | Adjacent GLES2 batching. |
| [020-GPU-Test16](020-GPU-Test16/README.md) | 019 | Experimental | SDL swap intervals 0 and 1, frame timing histograms. |
| [021-GPU-Test17](021-GPU-Test17/README.md) | 020 | Experimental | On-demand PCM versus OGG for four wave cues. |
| [022-GPU-Test18](022-GPU-Test18/README.md) | 021 | Experimental | One sounds.pcm with all 169 sounds. |
| [023-GPU-Test19](023-GPU-Test19/README.md) | 022 | Experimental | 168 sounds without the duplicate credits song. |
| [024-GPU-Test20](024-GPU-Test20/README.md) | 023 | Experimental | First-run sounds.pcm generation. |
| [025-GPU-Test21](025-GPU-Test21/README.md) | 024 | Experimental | VSync and internal resolution settings. |
| [026-GPU-Game-2.1.26](026-GPU-Game-2.1.26/README.md) | 025 | Game | Test21 without logging, packaged with 800×600 and VSync. |

This product includes portions of the PopCap Games Framework, © 2005-2009 PopCap Games, Inc. All rights reserved. (http://popcapframework.sourceforge.net/).

[Architecture](docs/ARCHITECTURE.md) · [GLES2](docs/GPU-RENDERER.md) · [Memory](docs/MEMORY-OPTIMIZATION.md) · [Audio](docs/AUDIO-OPTIMIZATION.md)
