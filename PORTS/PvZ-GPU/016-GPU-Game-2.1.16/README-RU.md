# 016-GPU-Game-2.1.16

Первая игровая сборка на базе Test12. Client Arrays, без профилирования и журналов.

[PlantsVsZombies GPU 2.1.16](../BuildApp/PvZ-GPU-Game-2.1.16.zip) · [015](../015-GPU-Test12/README-RU.md) · [Patch](patches/015-to-016.patch) · [Manifest](manifest.json) · [Index](../README-RU.md)

# PlantsVsZombies GPU • 2.1.16

**RG35XX (2022) • GarlicOS Enhanced PowerVR • GLES 2.0**

Extract Roms to the card. The public ZIP requires your own main_mmp.pak and properties/ beside launch.sh in Roms/PORTS/PlantsVsZombies GPU. If migrating from Test12, close the game first and copy the save directory from PlantsVsZombiesGPU-Test12. Back up existing saves before replacing any files.

The launcher uses powervr-run and SDL2-PowerVR-0.1.0. It selects client arrays without a marker. Test12 profiling, kernel snapshots, crash dumps and log files are disabled. The game retains ARGB4444 recovery, the shared music bank and the 12 MiB PCM cache. The local game directory contains VERSION.

Build with ./build-gpu.sh and package with ./package-gpu.sh. The optional two arguments to package-gpu.sh are an original CPU ready-to-play ZIP and an absolute private output ZIP path outside this repository. Run python3 check-cache.py and python3 check-vertices.py for the ARM audio and Mesa vertex tests.

Распакуйте Roms в корень карты. Для публичной сборки добавьте свои main_mmp.pak и properties/ в Roms/PORTS/PlantsVsZombies GPU рядом с launch.sh. Для переноса прогресса закройте игру и скопируйте папку save из PlantsVsZombiesGPU-Test12. Перед заменой сохраните резервную копию. Диагностика Test12 отключена. Для замеров используйте отдельную Test12.

This product includes portions of the PopCap Games Framework, © 2005-2009 PopCap Games, Inc. All rights reserved. (http://popcapframework.sourceforge.net/).
