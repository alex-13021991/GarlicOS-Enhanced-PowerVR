# Upstream / Оригинальные компоненты

| Component / Компонент | Source / Источник |
|---|---|
| Original port author / Автор порта | [JohnnyonFlame](https://github.com/JohnnyonFlame) |
| Repository / Репозиторий | [BoxofPatches](https://github.com/JohnnyonFlame/BoxofPatches) |
| Release / Релиз | [sk_rg35xx_v3](https://github.com/JohnnyonFlame/BoxofPatches/releases/tag/sk_rg35xx_v3) |
| Archive / Архив | [ShovelKnightPkg_v3.zip](https://github.com/JohnnyonFlame/BoxofPatches/releases/download/sk_rg35xx_v3/ShovelKnightPkg_v3.zip) |
| Box86 | [Source repository](https://github.com/ptitSeb/box86) |
| gl4es | [Source repository](https://github.com/ptitSeb/gl4es) |
| Original game / Оригинальная игра | [GOG](https://www.gog.com/game/shovel_knight) |
| Launcher adaptation / Адаптация запуска | [Insaight (4PDA)](https://4pda.to/forum/index.php?showuser=11568136) |
| SDL2 PowerVR | [GarlicOS Enhanced PowerVR](../../../SYSTEM/SDL2) |

## Upstream archive integrity / Контрольная сумма архива

Filename:

    ShovelKnightPkg_v3.zip

SHA256:

    3ce5e4fe06b640a75489d02e42052de1cfbefc868e8266b64d8438b92b6ba4ee

Recorded / Зафиксировано: 2026-12-14

## Tested game version / Проверенная версия игры

    shovel_knight_treasure_trove_4_1_36252.sh

GOG Linux, version 4.1.

## English

The original upstream package is used without rebuilding
Box86, gl4es or libShovelKnight.so.

Only the original launcher is replaced during package preparation.

Original license and documentation files included
in the upstream package are preserved.

The original archive must be downloaded separately.

Manual and automated package preparation were successfully
tested using Ubuntu 24.04 under WSL.

File contents of both generated packages were compared
using diff -qr. No differences were reported.

## Русский

Оригинальный пакет используется без пересборки
Box86, gl4es и libShovelKnight.so.

При подготовке игрового пакета заменяется только
оригинальный скрипт запуска.

Оригинальные лицензии и документация,
входящие в состав пакета, сохраняются.

Оригинальный архив необходимо скачать отдельно.

Ручная и автоматическая сборки успешно проверены
в Ubuntu 24.04 под WSL.

Содержимое файлов обеих сборок проверено
командой diff -qr. Различий не обнаружено.
