# PvZ GPU Test13 • 017

Test13 branches from 015 (Test12). Both modes use GLES2 client arrays. The default skips redundant per-texture filter writes, texture binds and updates to u_useTexture, u_clampUvEnabled and u_uvBounds. No sorting, changes to blending or audio changes. The 1024-slot filter table checks the full texture name and invalidates the slot when a texture name is generated. Collisions cost extra writes only.

Compare the same original 3-7 save twice, at 1x and the same CPU speed with 64 MiB ZRAM. Keep run.log before relaunching. The default reports State13 mode=cached. An empty use-test12 file beside launch.sh selects State13 mode=baseline (old state handling). Both report Vertex13 mode=client. The Test12 use-vbo marker is not used.

Perf13 reports per-frame averages over the sampling interval. binds_pf includes uploads. filters_pf counts min/mag writes during drawing. uniforms_pf counts the three selected uniforms only. Verify draw, swap, over50 and FPS with similar batches_pf and rigs_pf. Check water, projectiles, card edges, text, effects and the almanac.

## Проверка на RG35XX

При закрытой игре скопируйте 3-7/save из архива тестовых сохранений в Roms/PORTS/PlantsVsZombiesGPU-Test13/. Перед заменой сохраните копию своего прогресса. По умолчанию включён кеш. Сохраните run.log как cached.log. Верните исходное сохранение, создайте пустой файл use-test12 рядом с launch.sh и повторите тест. Сохраните журнал как baseline.log. Чтобы вернуть кеш, удалите маркер. Не меняйте частоту, скорость игры и ZRAM между запусками.

Build with ./build-gpu.sh and ./package-gpu.sh. Run python3 check-vertices.py, python3 check-cache.py and python3 check-perf.py. The standalone Mesa test alone reads pixels for comparison. No new GPU readback or fence is added to the game.
