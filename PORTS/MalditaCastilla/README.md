# Maldita Castilla / EX — GarlicOS Enhanced PowerVR

[Русский](#русский) | [English](#english)

## Русский

Аркадный экшен-платформер в средневековом антураже.

Адаптированный скрипт запуска оригинального порта JohnnyonFlame для Anbernic RG35XX (2022). Использует SDL2 PowerVR 0.1.0, `powervr-run`, OpenGL ES 2.0, ALSA и настройки кнопок RG35XX, включая параметры аппаратной регулировки громкости и выхода через MENU. Предназначен для GarlicOS Enhanced PowerVR; совместимость конкретной сборки игры необходимо проверить на устройстве.

### Скачать

- [Исправленный скрипт MalditaCastilla.sh](MalditaCastilla.sh?raw=true)
- [Оригинальный порт — архив в разделе Assets](https://github.com/JohnnyonFlame/droidports/releases/tag/maldita_castilla_v0.1)
- [Исходный код DroidPorts для данного релиза](https://github.com/JohnnyonFlame/droidports/tree/maldita_castilla_v0.1)
- [Репозиторий JohnnyonFlame](https://github.com/JohnnyonFlame/droidports)

### Установка

1. Скачайте оригинальный архив порта из раздела Assets указанного релиза.
2. Распакуйте его в `Roms/PORTS`.
3. Скачайте исправленный скрипт, сохранив имя `MalditaCastilla.sh`.
4. Замените оригинальный скрипт в `Roms/PORTS`, рядом с каталогом игры.
5. Подготовьте игровые данные, если это необходимо, и запустите игру из PORTS.

Требуются GarlicOS Enhanced PowerVR, `/usr/sbin/powervr-run` и SDL2 PowerVR 0.1.0 в `/mnt/mmc/CFW/SDL2-PowerVR-0.1.0/lib`.

Поддерживаются два варианта оригинального порта: обычный Maldita Castilla (OUYA) и Maldita Castilla EX (Steam). Для обычной версии используется `malditacastilla/gamedata/Maldita_Castilla_ouya.apk` из оригинального пакета.

Для EX необходимы собственные легально полученные файлы игры, в том числе `data.win` в `malditacastilla/gamedata/`. Скрипт поддерживает SHA-1 `194692ad55916d9bef7bb910f824c6b5e76e85a1` и использует комплектные `mcex_steam.xdelta`, `xdelta3` и `MalditaEXWrapper.apk`. Другие версии данных могут не поддерживаться. Дополнительный журнал отключён (`DEBUG=0`).

[Сайт автора Locomalito](https://locomalito.com/) · [Maldita Castilla EX в Steam](https://store.steampowered.com/app/534290/).

## English

A medieval-themed arcade action platformer.

An adapted launcher for JohnnyonFlame's original RG35XX (2022) port. Uses SDL2 PowerVR 0.1.0, `powervr-run`, OpenGL ES 2.0, ALSA and RG35XX controller settings, including hardware volume and MENU quit options. Intended for GarlicOS Enhanced PowerVR; verify compatibility with your game build on the device.

### Downloads

- [Modified launcher MalditaCastilla.sh](MalditaCastilla.sh?raw=true)
- [Original port — download package from Assets](https://github.com/JohnnyonFlame/droidports/releases/tag/maldita_castilla_v0.1)
- [DroidPorts source code for this release](https://github.com/JohnnyonFlame/droidports/tree/maldita_castilla_v0.1)
- [JohnnyonFlame's repository](https://github.com/JohnnyonFlame/droidports)

### Installation

1. Download the original port package from the release's Assets section.
2. Extract it into `Roms/PORTS`.
3. Download the modified launcher, keeping the name `MalditaCastilla.sh`.
4. Replace the original launcher in `Roms/PORTS`, next to the game directory.
5. Prepare your game data if required and launch the game from PORTS.

Requires GarlicOS Enhanced PowerVR, `/usr/sbin/powervr-run` and SDL2 PowerVR 0.1.0 at `/mnt/mmc/CFW/SDL2-PowerVR-0.1.0/lib`.

Supports both original port variants: Maldita Castilla (OUYA) and Maldita Castilla EX (Steam). The standard version uses `malditacastilla/gamedata/Maldita_Castilla_ouya.apk` from the original package.

EX requires your own lawfully obtained game files, including `data.win` in `malditacastilla/gamedata/`. The script accepts SHA-1 `194692ad55916d9bef7bb910f824c6b5e76e85a1` and uses the bundled `mcex_steam.xdelta`, `xdelta3` and `MalditaEXWrapper.apk`. Other data versions may not be supported. Additional logging is disabled (`DEBUG=0`).

[Locomalito's website](https://locomalito.com/) · [Maldita Castilla EX on Steam](https://store.steampowered.com/app/534290/).

---

## Credits / Благодарности

- [JohnnyonFlame](https://github.com/JohnnyonFlame/droidports) — original RG35XX port and DroidPorts.
- Original game developers — game and assets.
- GarlicOS Enhanced PowerVR — launcher compatibility changes.

This folder contains only an adapted launcher, not game data or executable binaries. DroidPorts is licensed under [GPL-3.0](https://github.com/JohnnyonFlame/droidports); see the accompanying [GPL-3.0 text](GPL-3.0.txt). Game assets and other components retain their respective licenses.

В этой папке размещён только адаптированный скрипт запуска, без игровых ресурсов и бинарников. Проект DroidPorts распространяется по GPL-3.0; текст лицензии приложен. Лицензии игр и остальных компонентов самостоятельны.
