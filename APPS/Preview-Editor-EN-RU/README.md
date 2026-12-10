# Preview Editor EN/RU

Редактор PNG-превью для оригинальной RG35XX с GarlicOS Enhanced PowerVR. Распакуйте BuildApp/Preview-Editor-EN-RU.zip в корень карты приложений. Откройте Preview Editor, выберите карту и PNG. Крестовина перемещает изображение, L/R меняют масштаб, A открывает инструменты. Перед первой заменой PNG редактор сохраняет оригинал.

Язык задаёт /mnt/mmc/CFW/language.flag. Если язык оболочки недоступен, приложение читает config.ini рядом с preview-editor. В секции [General] допустимы language=ru и language=en. Если обоих файлов нет, создаётся английская конфигурация.

Для сборки запустите ./build.sh в Ubuntu с ARM Buildroot SDK, patch и zip. Переменная SDK позволяет указать путь к SDK. В upstream лежит исходный русский проект. Первый патч добавляет переводы и модуль языка, второй — обработку геймпада без эксклюзивного захвата. Скрипт запуска выбирает fbcon и системную SDL 1.2 для glibc.

## English

PNG preview editor for the original RG35XX running GarlicOS Enhanced PowerVR. Extract BuildApp/Preview-Editor-EN-RU.zip to the root of the applications card. Open Preview Editor, choose the card and select a PNG. Move the image with the D-pad, zoom with L/R and open tools with A. The editor backs up the original before replacing a PNG for the first time.

The editor reads /mnt/mmc/CFW/language.flag on startup. If the shell language is unavailable, it reads config.ini beside the executable. Set language=en or language=ru in the [General] section. When both files are missing, it creates an English configuration.

Run ./build.sh on Ubuntu with the ARM Buildroot SDK, patch and zip installed. Use SDK to override the toolchain path. The upstream directory contains the original Russian project. The first patch adds translations and language detection. The second adds shared gamepad input. The launcher selects fbcon and the firmware's glibc SDL 1.2 library.
