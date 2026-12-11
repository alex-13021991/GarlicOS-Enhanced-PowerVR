# SuperTux EN/RU — GarlicOS Enhanced PowerVR

## Download / Скачать

**[Скачать готовую игру / Download ready-to-play game](BuildApp/SuperTux-EN-RU.zip?raw=true)**

- File / Файл: `SuperTux-EN-RU.zip`
- Size / Размер: 14.44 MiB

## Русский

Порт SuperTux для оригинального RG35XX. Один исполняемый файл для glibc выбирает английские или русские ресурсы при запуске. Распакуйте BuildApp/SuperTux-EN-RU.zip в корень карты с каталогом Roms и запустите SuperTux из PORTS.

Язык оболочки имеет приоритет. Если он не определён, игра читает config.ini рядом с исполняемым файлом. В секции [General] задайте language=ru или language=en. При отсутствии файла игра создаёт его с английским языком.

Для сборки нужны Bash, Python 3, make, zip и ARM hard-float SDK проекта. Выполните ./build.sh. При другом расположении SDK укажите его каталог через переменную SDK. Исходная версия порта и её патчи находятся в upstream, изменения для двуязычной сборки — в tools.

## English

This SuperTux port targets the original RG35XX running GarlicOS Enhanced PowerVR. One glibc executable selects English or Russian resources at startup. Extract BuildApp/SuperTux-EN-RU.zip to the root of the card containing Roms, then launch SuperTux from PORTS.

The shell language takes priority. If unavailable, the game reads config.ini next to the executable. Set language=en or language=ru in the [General] section. A missing configuration file is created with English selected.

Build with ./build.sh using Bash, Python 3, make, zip and the project's ARM hard-float SDK. Set SDK to override its default location. The original port and patches are in upstream. The bilingual build changes are in tools.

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

