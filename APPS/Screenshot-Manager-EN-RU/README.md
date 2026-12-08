# Screenshot Manager EN/RU

## Русский

Менеджер службы скриншотов для оригинальной RG35XX с GarlicOS Enhanced PowerVR. Распакуйте BuildApp/Screenshot-Manager-EN-RU.zip в корень карты с приложениями. Откройте Screenshot Manager, нажмите A для переключения службы и B для выхода. Для снимка нажмите L2 и R2 вместе. Снимки сохраняются в Screenshots на TF1. После перезагрузки включите службу снова.

Оболочка использует glibc и SDL 1.2 с fbcon. Язык определяется при запуске по /mnt/mmc/CFW/language.flag. Если язык оболочки определить невозможно, задайте language=ru или language=en в секции [General] файла config.ini рядом с manager. При отсутствии обеих настроек создаётся английская конфигурация.

Для сборки запустите ./build.sh в Ubuntu с установленными patch, zip и Buildroot SDK для RG35XX. Путь к SDK можно передать через переменную SDK. Каталог upstream содержит русские исходники оболочки. Патч 01 добавляет перевод и модуль выбора языка, патч 02 адаптирует запуск и управление для Enhanced. В payload находятся готовый демон из установочного архива, шрифт, иконка и лицензии. Демон screenshot запускается отдельным процессом с библиотеками uClibc из /opt/garlic.

## English

Screenshot service manager for the original RG35XX running GarlicOS Enhanced PowerVR. Extract BuildApp/Screenshot-Manager-EN-RU.zip to the root of the applications card. Open Screenshot Manager and press A to toggle the service or B to exit. Press L2 and R2 together to capture the screen. Screenshots are saved to Screenshots on TF1. Enable the service again after rebooting.

The menu uses glibc and SDL 1.2 with fbcon. It reads /mnt/mmc/CFW/language.flag on startup. If the shell language cannot be determined, set language=en or language=ru under [General] in config.ini beside manager. When both settings are missing, the application creates an English configuration.

Run ./build.sh on Ubuntu with patch, zip and the RG35XX Buildroot SDK installed. Set SDK to override the toolchain path. The upstream directory contains the original Russian menu sources. Patch 01 adds English text and language detection. Patch 02 adapts the launcher and controls for Enhanced. The payload directory contains the supplied screenshot daemon binary, font, menu artwork and licenses. The daemon runs as a separate process with the firmware's uClibc libraries in /opt/garlic.
