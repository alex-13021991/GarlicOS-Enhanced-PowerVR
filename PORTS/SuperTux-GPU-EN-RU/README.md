# SuperTux GPU EN/RU • GarlicOS Enhanced PowerVR

## Download / Скачать

**[Скачать готовую игру / Download ready-to-play game](BuildApp/SuperTux-GPU-EN-RU.zip?raw=true)**

- File / Файл: `SuperTux-GPU-EN-RU.zip`
- Size / Размер: 14.44 MiB

## Русский

Тестовая сборка для оригинального RG35XX. Распакуйте ZIP из BuildApp в корень карты с играми. Для запуска нужны системный powervr-run и SDL2 PowerVR Runtime 0.1.0 с библиотекой в /mnt/mmc/CFW/SDL2-PowerVR-0.1.0/lib. Откройте «SuperTux GPU» в PORTS. Журнал и сохранения находятся в Roms/PORTS/SuperTuxGPU/Logs и Saves. Язык выбирается по флагу оболочки, затем по config.ini рядом с игрой (секция [General], language=en или language=ru).

Спрайты, текст и тайлы рисует SDL2 через opengles2. Кадр собирается в текстуре GPU и выводится через PowerVR с VSync. SDL 1.2 используется для декодирования ресурсов и звука. Режим framebuffer выбирает системный загрузчик.

## English

Hardware-test build for the original RG35XX. Extract the BuildApp ZIP to the games card root and choose SuperTux GPU in PORTS. Requires powervr-run and SDL2 PowerVR Runtime 0.1.0 installed at /mnt/mmc/CFW/SDL2-PowerVR-0.1.0/lib. Logs and saves are under Roms/PORTS/SuperTuxGPU. Shell language takes priority over the local config.ini ([General], language=en or ru).

The SDL2 PowerVR renderer draws sprites, text and tiles through GLES2. The game renders to a GPU texture and presents with VSync. SDL 1.2 handles assets and audio. The system launcher manages framebuffer modes.

## Сборка / Build

Выполните `./build.sh` в WSL. Переменная `SDK` задаёт путь к ARM hard-float SDK для RG35XX, а `PVR_SDL2` — путь к локальному проекту GarlicOS-Enhanced-PowerVR-SDL2. Исходный пример Sprite Test находится в `gpu/sdl2-sprite.c`.

Run ./build.sh in WSL. SDK selects the RG35XX ARM hard-float SDK. PVR_SDL2 selects the local GarlicOS-Enhanced-PowerVR-SDL2 project containing its dist headers and PowerVR configuration. The original Sprite Test used as reference is in gpu/sdl2-sprite.c.

---

## Original projects / Оригинальные проекты

- [SuperTux](https://github.com/SuperTux/supertux)
  — original game / оригинальная игра.
- [dmitrysmagin/supertux](https://github.com/dmitrysmagin/supertux)
  — low-resolution port / порт для низкого разрешения.
- [andrigamerita/supertux](https://github.com/andrigamerita/supertux)
  — Miyoo port / порт для Miyoo.
- [SuperTux RG35XX](https://github.com/alex-13021991/Anbernic-RG35XX/releases/tag/supertux-rg35xx-v0.2.3)
  — previous RG35XX port / предыдущий порт для RG35XX.

## License and credits / Лицензии и авторство

### Русский

Данный проект является неофициальной модификацией SuperTux
для оригинального Anbernic RG35XX и GarlicOS Enhanced PowerVR.

Исходная версия игрового движка распространяется под
лицензией GNU GPL-2.0-or-later. Модификации движка
распространяются на условиях GPL.

Авторские права на оригинальный код, графику, музыку,
звуки и другие ресурсы принадлежат соответствующим авторам.
Для сторонних компонентов и игровых ресурсов действуют
их оригинальные лицензии.

### English

This project is an unofficial modification of SuperTux
for the original Anbernic RG35XX and GarlicOS Enhanced PowerVR.

The original game engine is licensed under
GNU GPL-2.0-or-later. Engine modifications are distributed
under the terms of the GPL.

Copyright in the original code, graphics, music, sounds
and other assets belongs to their respective authors.
Third-party components and game assets remain subject
to their original licenses.

### Sources and licenses / Исходники и лицензии

- [Original authors / Оригинальные авторы](upstream/sources/upstream/AUTHORS)
- [Original COPYING](upstream/sources/upstream/COPYING)
- [GNU GPL — COPYING](upstream/COPYING)
- [DejaVu font license](upstream/patches/russian/fonts/LICENSE-DejaVu.txt)
- [Upstream source code / Исходный код](upstream/sources/)
- [Patches / Патчи](upstream/patches/)
- [Bilingual build tools / Инструменты двуязычной сборки](tools/)
- [Build script / Скрипт сборки](build.sh)
- [Source documentation / Документация исходной базы](upstream/docs/SOURCES-RU.md)
- [Previous port documentation / Документация предыдущего порта](upstream/README.md)

- [GPU implementation / Реализация GPU](gpu/)
