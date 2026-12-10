# System Info

Двуязычная утилита для оригинальной RG35XX с GarlicOS Enhanced PowerVR. Распакуйте BuildApp/System-Info-EN-RU.zip в корень карты и выберите System Info в меню APPS. L1/R1 переключают вкладки «Система» и «Хранилище». На вкладке хранилища стрелки влево и вправо выбирают карту, X переключает сводку и платформы, Y меняет сортировку, A запускает полный подсчёт с размерами файлов.

При запуске приложение читает /mnt/mmc/CFW/language.flag. Если язык оболочки определить невозможно, используется config.ini рядом с system-info. В секции [General] задайте language=ru или language=en. При отсутствии обоих файлов создаётся английская конфигурация.

Для сборки выполните ./build.sh в Ubuntu с patch, zip и Buildroot SDK для RG35XX. Переменная SDK задаёт путь к SDK. В upstream сохранён исходный System Info RU 1.1.1. Патчи добавляют выбор языка, перевод и чтение кнопок без эксклюзивного захвата. Скрипт запуска явно выбирает системную SDL 1.2 и fbcon.

## English

A bilingual system and collection information utility for the original RG35XX running GarlicOS Enhanced PowerVR. Extract BuildApp/System-Info-EN-RU.zip to the card root and select System Info in APPS. L1/R1 switch between System and Storage. In Storage, use Left/Right to select a card, X to switch between summary and platforms, Y to change the sort order and A to scan including file sizes.

The application reads /mnt/mmc/CFW/language.flag on startup. If the shell language cannot be determined, set language=en or language=ru under [General] in config.ini beside system-info. When both files are missing, the application creates an English configuration.

Run ./build.sh on Ubuntu with patch, zip and the RG35XX Buildroot SDK installed. Set SDK to override the toolchain path. The upstream directory contains the original System Info RU 1.1.1 project. The patches add language selection, translations and shared gamepad input. The launcher selects the native SDL 1.2 library and fbcon.
