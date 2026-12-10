# System Setting

Менеджер маркеров BOOT для оригинальной RG35XX с GarlicOS Enhanced PowerVR. Распакуйте ZIP из BuildApp в корень карты приложений. L/R переключают вкладки, ↑/↓ выбирают строку, A меняет галочку или нажимает «Применить», B выходит. Галочки хранятся в памяти до применения текущей вкладки. При выходе оставшиеся правки отбрасываются.

USB Host исключает ADB и MTP. ADB и MTP совместимы. Для ZRAM выбирается не более одного размера, Swap переключается отдельно. Расширенные и экспериментальные функции могут привести к неработоспособности системы. Статус галочки означает наличие файла в /misc. Когда есть изменения, приложение временно открывает BOOT для записи, обновляет только разрешённые маркеры выбранной вкладки, синхронизирует запись и возвращает BOOT в режим чтения. При ошибке проверьте сообщение и фактическое состояние.

Язык определяется как в System Info. Приоритет у /mnt/mmc/CFW/language.flag, затем у [General] language=ru или language=en в config.ini рядом с исполняемым файлом. При отсутствии настроек создаётся английская конфигурация.

Сборка: ./build.sh с Buildroot SDK для RG35XX (путь можно передать через SDK), patch не требуется. Код переработанного приложения находится в src, оригинальный USB Manager — в upstream.

## English

BOOT marker editor for GarlicOS Enhanced PowerVR on the original RG35XX. Extract the ZIP from BuildApp to the applications card root. L/R switches tabs, Up/Down selects a row, A toggles a checkbox or activates Apply, and B exits. Selections stay in memory until you apply the current tab. Exiting discards pending edits.

USB Host excludes ADB and MTP. ADB and MTP can coexist. Select at most one ZRAM size. Swap is independent. Advanced and experimental settings may prevent the system from working. Each checkbox reflects a file in /misc. Applying changes temporarily remounts BOOT writable, updates the selected tab, syncs and restores read-only mode. Check the status message after applying.

Language selection follows System Info: shell language first, local config.ini beside the executable second, English by default. Build with ./build.sh and the RG35XX Buildroot SDK. Set SDK to override the toolchain path.
