Test12 builds directly from sources/pvz. The original CPU port patches and series are historical, not a recipe for rebuilding the GPU tree. build-gpu.sh applies shared-bank.patch to vendor/libopenmpt-0.5.34.tar.gz on a clean build. Use a fresh checkout when changing the library patch.

Test12 собирается из sources/pvz. Патчи CPU-порта оставлены для истории. При чистой сборке build-gpu.sh применяет shared-bank.patch к локальной libopenmpt. После изменения патча собирайте в новом каталоге без .work.
