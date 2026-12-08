# Garlic Menu Settings — GarlicOS Enhanced PowerVR

Отдельный вариант Garlic Menu Settings 1.0.2 для оригинальной RG35XX и GarlicOS Enhanced с glibc. Оригинальный проект Garlic-Menu-Settings не изменён. Это исходники и рабочая сборка, без подготовки или публикации релиза.

## Изменения

- Русский и английский интерфейсы встроены в один ARM-файл, UTF-8.
- При запуске язык определяется по `/mnt/mmc/CFW/language.flag`, затем по `config.ini` рядом с исполняемым файлом, затем используется английский.
- Установка и удаление патча полностью исключены. Приложение не заменяет `CFW/main`, не требует старых резервных копий или отметки установки и не обрабатывает журнал прежнего установщика.
- Сохраняются только параметры `CFW/skin/settings.json`. Запись через временный файл в том же каталоге, fsync и атомарное переименование; чужие JSON-параметры сохраняются, изменение файла после открытия обнаруживается.
- Вместо uClibc-библиотеки `j2k.so` встроена обработка evdev-кнопок RG35XX. Раскладка, повтор направлений и управление предпросмотром сохранены.
- Оформление, размеры шрифтов, превью и остальные настройки сохранены.

## Система и зависимости

Исполняемый файл — ARMv7-A/Cortex-A9, hard-float, динамический glibc ELF.
Сборка SDK Buildroot GCC 11.4.0 / glibc 2.37, загрузчик `/lib/ld-linux-armhf.so.3`.
Используются уже имеющиеся в GarlicOS Enhanced SDL 1.2 API, SDL_image, SDL_ttf и их системные зависимости.
libc и другие системные библиотеки в комплект приложения не включаются.
Сборка не предназначена для прошивки только с uClibc. Отдельный языковой модуль совместим с обеими libc.

## Сборка в WSL

```sh
./build.sh "$HOME/RG35XX/RG35XX-SDK/arm-buildroot-linux-gnueabihf_sdk-buildroot"
```

Результаты:
- `build/garlic-menu-settings` — готовое приложение с обоими языками.
- `build/libapp-language.a` — отдельная статическая библиотека языкового модуля для ARM/glibc.
- `src/language.c` и `src/language.h` — переносимый исходный модуль, не зависящий от SDL и приложения.

SDK и распакованная прошивка используются только для чтения. Сборка выполняется в каталоге проекта.

## Установка готовых файлов

Скопировать содержимое каталога `Roms` готового комплекта на карту с приложениями.
Структура:

```text
Roms/APPS/Garlic Menu Settings.sh
Roms/APPS/Imgs/Garlic Menu Settings.png
Roms/APPS/GarlicMenuSettings/garlic-menu-settings
Roms/APPS/GarlicMenuSettings/assets/
Roms/APPS/GarlicMenuSettings/licenses/
```

Скрипт запуска убирает унаследованные `LD_PRELOAD` и `LD_LIBRARY_PATH`, чтобы не загрузить старые uClibc-библиотеки оболочки в glibc-процесс. Для определения языка скрипт и переменные окружения не используются.

Файл `config.ini` намеренно не поставляется. Если настройки оболочки доступны, приложение его не создаёт и не изменяет.
Если оболочки нет, приложение создаёт рядом с ELF:

```ini
[General]
language=en
```

Для русского языка вручную заменить значение на `ru`.
Существующий INI никогда автоматически не перезаписывается, включая некорректные значения.
Ошибка создания INI не мешает запуску на английском.
Без каталога настроек GarlicOS само окно приложения запускается с локализованным сообщением; редактирование настроек меню GarlicOS требует существующего CFW/skin/settings.json.

## Управление

- ↑/↓ — выбор строки.
- ←/→ — изменение значения.
- L1/R1 — изменение отступа или ширины на 10 пикселей.
- A — сохранить и выйти.
- B — выйти без сохранения; из полноэкранного превью вернуться в редактор.
- X — сбросить редактируемые параметры к прежним значениям по умолчанию.
- Y — полноэкранное превью / возврат.

Обложка и её положение остаются параметрами предпросмотра, как в оригинале.

## Проверки

```sh
GMS_TEST_BUILD=1 ./build.sh
python3 tests/language.py
python3 tests/ui.py "$HOME/RG35XX/RG35XX-FirmWare/GarlicOS-Enhanced/rootfs"
python3 tests/storage.py "$HOME/RG35XX/RG35XX-FirmWare/GarlicOS-Enhanced/rootfs"
python3 tests/smoke.py "$HOME/RG35XX/RG35XX-FirmWare/GarlicOS-Enhanced/rootfs" \
 "$HOME/RG35XX/RG35XX-SDK/arm-buildroot-linux-gnueabihf_sdk-buildroot"
```

Нужны Python 3, host C compiler, qemu-arm; тесты не устанавливают зависимости.
Полный воспроизводимый прогон: `python3 tests/run.py` (пути можно передать параметрами).
Для снимков QEMU используется уже присутствующая в прошивке нативная SDL 1.2 с виртуальным экраном вместо SDL1-совместимого слоя над аппаратным SDL2.
Тестовый адаптер в готовое приложение не входит. При проверке конечного ELF он перенаправляет только обращения к /mnt/mmc/CFW в временную тестовую папку и подаёт нажатие выхода.
Результаты и ограничения: [VALIDATION.md](VALIDATION.md).
Переиспользование языкового модуля: [docs/language-module.md](docs/language-module.md).

## Display compatibility / Совместимость дисплея

### English

The launcher explicitly uses native SDL 1.2 with the fbcon
video driver and software rendering. This resolves display
corruption after exiting RetroArch and Jazz2 PowerVR.

The SDL12-compat layer, SDL2 and PowerVR are not required
for this application.

### Русский

Скрипт запуска принудительно использует нативную SDL 1.2
с видеодрайвером fbcon и программной отрисовкой.
Это устраняет искажения изображения после выхода
из RetroArch и Jazz2 PowerVR.

Слой SDL12-compat, SDL2 и PowerVR для работы данного
приложения не требуются.
