# Screenshot Viewer EN/RU

Просмотр PNG-скриншотов на TF1 и TF2 для оригинальной RG35XX с GarlicOS Enhanced PowerVR. Распакуйте BuildApp/Screenshot-Viewer-EN-RU.zip в корень карты и откройте Screenshot Viewer в меню APPS. A открывает изображение, Y переключает масштаб при просмотре или обновляет галерею, X предлагает удалить выбранный снимок, B возвращает назад. Дополнительные папки на картах можно указать в screenshots.cfg.

При запуске язык определяется по /mnt/mmc/CFW/language.flag. Если язык оболочки недоступен, приложение читает config.ini рядом с исполняемым файлом. В секции [General] задайте language=ru или language=en. При отсутствии обоих файлов создаётся английская конфигурация.

Для сборки выполните ./build.sh с установленными patch, zip и Buildroot SDK для RG35XX. Переменная SDK задаёт альтернативный путь к SDK. В upstream находятся русские исходники Screenshot Viewer 0.1.5 и общие файлы интерфейса из RG35XX-Utilities. Патчи добавляют переводы, выбор языка, обработку кнопок без эксклюзивного захвата и запуск с системной SDL 1.2 через fbcon.

## English

Browse PNG screenshots on TF1 and TF2 on the original RG35XX running GarlicOS Enhanced PowerVR. Extract BuildApp/Screenshot-Viewer-EN-RU.zip to the card root and select Screenshot Viewer in APPS. Press A to open an image, Y to toggle zoom or refresh the gallery, X to request deletion and B to go back. Additional folders on either card can be listed in screenshots.cfg.

The viewer reads /mnt/mmc/CFW/language.flag on startup. If the shell language is unavailable, set language=en or language=ru in the [General] section of config.ini beside the executable. When both files are missing, the viewer creates an English configuration.

Run ./build.sh with patch, zip and the RG35XX Buildroot SDK installed. Set SDK to override the toolchain path. The upstream directory contains the Russian Screenshot Viewer 0.1.5 sources and shared UI files from RG35XX-Utilities. The patches add translations, language detection, shared gamepad input and an fbcon launcher using the firmware's SDL 1.2 library.
