# Spelunky Classic HD — GarlicOS Enhanced PowerVR

[Русский](#русский) | [English](#english)

## Русский

Платформер с процедурно генерируемыми пещерами, ловушками и сокровищами.

Адаптированный скрипт запуска оригинального порта JohnnyonFlame для Anbernic RG35XX (2022). Использует SDL2 PowerVR 0.1.0, `powervr-run`, OpenGL ES 2.0, ALSA и настройки кнопок RG35XX, включая параметры аппаратной регулировки громкости и выхода через MENU. Предназначен для GarlicOS Enhanced PowerVR; совместимость конкретной сборки игры необходимо проверить на устройстве.

### Скачать

- [Исправленный скрипт SpelunkyClassicHD.sh](SpelunkyClassicHD.sh?raw=true)
- [Оригинальный порт — архив в разделе Assets](https://github.com/JohnnyonFlame/droidports/releases/tag/spelunky_rg35xx)
- [Исходный код DroidPorts для данного релиза](https://github.com/JohnnyonFlame/droidports/tree/spelunky_rg35xx)
- [Репозиторий JohnnyonFlame](https://github.com/JohnnyonFlame/droidports)

### Установка

1. Скачайте оригинальный архив порта из раздела Assets указанного релиза.
2. Распакуйте его в `Roms/PORTS`.
3. Скачайте исправленный скрипт, сохранив имя `SpelunkyClassicHD.sh`.
4. Замените оригинальный скрипт в `Roms/PORTS`, рядом с каталогом игры.
5. Подготовьте игровые данные, если это необходимо, и запустите игру из PORTS.

Требуются GarlicOS Enhanced PowerVR, `/usr/sbin/powervr-run` и SDL2 PowerVR 0.1.0 в `/mnt/mmc/CFW/SDL2-PowerVR-0.1.0/lib`.

Используется `spelunkyclassichd/gamedata/spelunky_classic_hd-android-armv7.apk` из оригинального комплекта. Дополнительный консольный вывод перенаправляется в `/dev/null`.

## English

A platformer with procedurally generated caves, traps and treasure.

An adapted launcher for JohnnyonFlame's original RG35XX (2022) port. Uses SDL2 PowerVR 0.1.0, `powervr-run`, OpenGL ES 2.0, ALSA and RG35XX controller settings, including hardware volume and MENU quit options. Intended for GarlicOS Enhanced PowerVR; verify compatibility with your game build on the device.

### Downloads

- [Modified launcher SpelunkyClassicHD.sh](SpelunkyClassicHD.sh?raw=true)
- [Original port — download package from Assets](https://github.com/JohnnyonFlame/droidports/releases/tag/spelunky_rg35xx)
- [DroidPorts source code for this release](https://github.com/JohnnyonFlame/droidports/tree/spelunky_rg35xx)
- [JohnnyonFlame's repository](https://github.com/JohnnyonFlame/droidports)

### Installation

1. Download the original port package from the release's Assets section.
2. Extract it into `Roms/PORTS`.
3. Download the modified launcher, keeping the name `SpelunkyClassicHD.sh`.
4. Replace the original launcher in `Roms/PORTS`, next to the game directory.
5. Prepare your game data if required and launch the game from PORTS.

Requires GarlicOS Enhanced PowerVR, `/usr/sbin/powervr-run` and SDL2 PowerVR 0.1.0 at `/mnt/mmc/CFW/SDL2-PowerVR-0.1.0/lib`.

Uses `spelunkyclassichd/gamedata/spelunky_classic_hd-android-armv7.apk` from the original package. Additional console output is redirected to `/dev/null`.

---

## Credits / Благодарности

- [JohnnyonFlame](https://github.com/JohnnyonFlame/droidports) — original RG35XX port and DroidPorts.
- Original game developers — game and assets.
- GarlicOS Enhanced PowerVR — launcher compatibility changes.

This folder contains only an adapted launcher, not game data or executable binaries. DroidPorts is licensed under [GPL-3.0](https://github.com/JohnnyonFlame/droidports); see the accompanying [GPL-3.0 text](GPL-3.0.txt). Game assets and other components retain their respective licenses.

В этой папке размещён только адаптированный скрипт запуска, без игровых ресурсов и бинарников. Проект DroidPorts распространяется по GPL-3.0; текст лицензии приложен. Лицензии игр и остальных компонентов самостоятельны.
