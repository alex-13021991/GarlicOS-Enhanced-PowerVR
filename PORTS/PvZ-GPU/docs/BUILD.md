# Восстановление и сборка / Restore and build

Linux / WSL, Git, Python 3.9+, CMake, Ninja, make, bash, tar, zip. RG35XX SDK available from the [development project](https://github.com/alex-13021991/RG35XX-Development). Set SDK to the absolute arm-buildroot-linux-gnueabihf_sdk-buildroot directory. GPU builds require the enhanced glibc environment, SDL2 PowerVR 0.1.0 and powervr-run on device. The launcher leaves framebuffer management to the OS.

Запускать из корня PvZ-GPU на файловой системе Linux. Номер этапа состоит из трёх цифр. Нужен новый пустой путь, который ещё не существует. Проверка не трогает индекс рабочего репозитория.

```bash
./scripts/verify-patches.sh --all
./scripts/restore-version.sh 005 /tmp/pvz-test02
./scripts/build.sh 016
./scripts/package.sh 016
python3 scripts/analyze-log.py client.log vbo.log
```

The build command restores a fresh source tree under .work/016 and refuses to overwrite it. For another build choose a new directory as argument two of both build.sh and package.sh. To edit the main version directly, enter 016-GPU-Game-2.1.16 and run ./build-gpu.sh and ./package-gpu.sh. Regenerate the patch and manifest after intentional source edits. BuildApp in the project root contains only accepted GPU packages.

Проверка идёт от 001 по parent в manifest.json. git apply поддерживает двоичные патчи. После каждого шага сравнивается идентификатор дерева Git, включая исполняемые биты. Контроль 016 также сверяет полную рабочую копию. ORIGINAL.md возвращается к имени README.md. Исходники уже содержат правки порта. Старые патчи CPU повторно применять не нужно. 003 описан относительно CPU для восстановления, это отдельный эксперимент.

The CPU snapshot omits device validation dumps, generated checksums and the proprietary system image. For 001 set RG_TOOLCHAIN to Miyoo GCC 7.3.0 and CPU_SYSROOT_ARCHIVE to an absolute path to your own garlicos-1.4.9-sysroot.tar.gz matching vendor/CPU-SHA256SUMS. The GPU chain needs neither. External SDKs and personal game data are not distributed here.

### Git checkout / Получение исходников

Use git clone for patch restoration. The source checksums include CRLF in 17 SDL-Mixer-X text files as specified by its .gitattributes. An exported source ZIP or tar may contain LF instead and fail verification at 001.

Для восстановления по патчам используйте git clone. Контрольные суммы учитывают CRLF в 17 текстовых файлах SDL-Mixer-X по правилам .gitattributes. В архиве исходников вместо CRLF может быть LF, из-за чего проверка остановится на этапе 001.
