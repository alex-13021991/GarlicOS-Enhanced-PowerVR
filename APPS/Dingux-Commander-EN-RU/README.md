# Dingux Commander EN/RU — GarlicOS Enhanced PowerVR

## Русский

Двухпанельный файловый менеджер для оригинальной RG35XX с прошивкой GarlicOS Enhanced PowerVR (ARM hard-float, glibc). Распакуйте папку APPS из архива BuildApp/Dingux-Commander-EN-RU.zip в Roms на карте и выберите Dingux Commander в меню приложений. Иконка находится в APPS/Imgs.

При запуске язык берётся из /mnt/mmc/CFW/language.flag. Если настройки языка оболочки недоступны, используется config.ini рядом с исполняемым файлом. В секции [General] задайте language=ru или language=en. Если файла нет, создаётся английская конфигурация. Штатный скрипт запуска выбирает fbcon и /usr/lib/libSDL-1.2.so.0.11.4.

Для сборки выполните ./build.sh в WSL с Buildroot SDK для RG35XX, make, patch и zip. Путь к SDK можно задать переменной SDK. Скрипт применяет патчи к временной копии upstream и создаёт готовый ZIP в BuildApp. Первый патч добавляет перевод и выбор языка, второй адаптирует сборку и кнопки для Enhanced.

## English

A dual-pane file manager for the original RG35XX running GarlicOS Enhanced PowerVR (ARM hard-float, glibc). Extract the APPS folder from BuildApp/Dingux-Commander-EN-RU.zip into Roms on your card, then select Dingux Commander from the applications menu. The menu artwork is included in APPS/Imgs.

The application reads /mnt/mmc/CFW/language.flag on startup. If the shell language is unavailable, set language=en or language=ru in the [General] section of config.ini beside the executable. A missing local configuration is created with English defaults when needed. The launcher selects fbcon and /usr/lib/libSDL-1.2.so.0.11.4.

Run ./build.sh with the RG35XX Buildroot SDK, make, patch and zip installed. Set SDK to override the toolchain path. The script applies the language and platform patches to a temporary copy of the English upstream sources and writes the installable ZIP to BuildApp.
