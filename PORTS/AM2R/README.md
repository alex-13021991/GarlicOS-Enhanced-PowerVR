# AM2R (Another Metroid 2 Remake) — GarlicOS Enhanced PowerVR

[Русский](#русский) | [English](#english)

## Русский

Фанатский приключенческий экшен-платформер в стиле Metroid.

Адаптированный скрипт запуска оригинального порта JohnnyonFlame для Anbernic RG35XX (2022). Использует SDL2 PowerVR 0.1.0, `powervr-run`, OpenGL ES 2.0, ALSA и настройки кнопок RG35XX, включая параметры аппаратной регулировки громкости и выхода через MENU. Предназначен для GarlicOS Enhanced PowerVR; совместимость конкретной сборки игры необходимо проверить на устройстве.

### Скачать

- [Исправленный скрипт AM2R.sh](AM2R.sh?raw=true)
- [Оригинальный порт — архив в разделе Assets](https://github.com/JohnnyonFlame/droidports/releases/tag/am2r_rg35xx_v0.4)
- [Исходный код DroidPorts для данного релиза](https://github.com/JohnnyonFlame/droidports/tree/am2r_rg35xx_v0.4)
- [Репозиторий JohnnyonFlame](https://github.com/JohnnyonFlame/droidports)

### Установка

1. Скачайте оригинальный архив порта из раздела Assets указанного релиза.
2. Распакуйте его в `Roms/PORTS`.
3. Скачайте исправленный скрипт, сохранив имя `AM2R.sh`.
4. Замените оригинальный скрипт в `Roms/PORTS`, рядом с каталогом игры.
5. Подготовьте игровые данные, если это необходимо, и запустите игру из PORTS.

Требуются GarlicOS Enhanced PowerVR, `/usr/sbin/powervr-run` и SDL2 PowerVR 0.1.0 в `/mnt/mmc/CFW/SDL2-PowerVR-0.1.0/lib`.

Перед первым запуском поместите свой оригинальный архив AM2R 1.1 в `Roms/PORTS/am2r/gamedata/`. Поддерживаемые имена: `AM2R_11.zip`, `am2r_11.zip`, `am2r-another-metroid-2-remake-1-1.zip`. MD5: `26256122e750d5a9a13f47d28e754f59`.

Скрипт автоматически подготавливает игровые данные при первом запуске. Требуются `unzip`, `zip`, `md5sum`, `mktemp` и комплектные файлы оригинального порта. Системные параметры lowmemorykiller не изменяются. Журнал установки `am2r/install_log.txt` сохраняется, игровой `log.txt` отключён (`DEBUG=0`).

## English

A fan-made Metroid-style action platformer.

An adapted launcher for JohnnyonFlame's original RG35XX (2022) port. Uses SDL2 PowerVR 0.1.0, `powervr-run`, OpenGL ES 2.0, ALSA and RG35XX controller settings, including hardware volume and MENU quit options. Intended for GarlicOS Enhanced PowerVR; verify compatibility with your game build on the device.

### Downloads

- [Modified launcher AM2R.sh](AM2R.sh?raw=true)
- [Original port — download package from Assets](https://github.com/JohnnyonFlame/droidports/releases/tag/am2r_rg35xx_v0.4)
- [DroidPorts source code for this release](https://github.com/JohnnyonFlame/droidports/tree/am2r_rg35xx_v0.4)
- [JohnnyonFlame's repository](https://github.com/JohnnyonFlame/droidports)

### Installation

1. Download the original port package from the release's Assets section.
2. Extract it into `Roms/PORTS`.
3. Download the modified launcher, keeping the name `AM2R.sh`.
4. Replace the original launcher in `Roms/PORTS`, next to the game directory.
5. Prepare your game data if required and launch the game from PORTS.

Requires GarlicOS Enhanced PowerVR, `/usr/sbin/powervr-run` and SDL2 PowerVR 0.1.0 at `/mnt/mmc/CFW/SDL2-PowerVR-0.1.0/lib`.

Before the first launch, place your own original AM2R 1.1 ZIP in `Roms/PORTS/am2r/gamedata/`. Accepted filenames: `AM2R_11.zip`, `am2r_11.zip`, `am2r-another-metroid-2-remake-1-1.zip`. MD5: `26256122e750d5a9a13f47d28e754f59`.

The launcher prepares game data on first launch. It requires `unzip`, `zip`, `md5sum`, `mktemp`, and the original port's bundled files. System lowmemorykiller settings are not modified. The setup log `am2r/install_log.txt` is retained; gameplay `log.txt` is disabled (`DEBUG=0`).

---

## Credits / Благодарности

- [JohnnyonFlame](https://github.com/JohnnyonFlame/droidports) — original RG35XX port and DroidPorts.
- Miepee — upstream AM2R port contributions.
- Original game developers — game and assets.
- GarlicOS Enhanced PowerVR — launcher compatibility changes.

This folder contains only an adapted launcher, not game data or executable binaries. DroidPorts is licensed under [GPL-3.0](https://github.com/JohnnyonFlame/droidports); see the accompanying [GPL-3.0 text](GPL-3.0.txt). Game assets and other components retain their respective licenses.

В этой папке размещён только адаптированный скрипт запуска, без игровых ресурсов и бинарников. Проект DroidPorts распространяется по GPL-3.0; текст лицензии приложен. Лицензии игр и остальных компонентов самостоятельны.
