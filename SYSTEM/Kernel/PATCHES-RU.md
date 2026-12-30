# Серия патчей ядра · v0.21

[English](PATCHES.md) | [Описание ядра](README-RU.md)

Все 33 патча применяются в порядке нумерации.

## Оригинальные патчи MiaUI (0001–0026)

Оригинальные патчи скачиваются из зафиксированной
[ревизии MiaUI-GPU-RG35XX](https://github.com/miaui-cfw/MiaUI-GPU-RG35XX/tree/97135d63c67c231ed6acd49af1a7f09d49a77fe7) без изменений.
Авторство этих патчей принадлежит разработчикам MiaUI.

| Патч | Описание |
|---|---|
| [0001](https://github.com/miaui-cfw/MiaUI-GPU-RG35XX/blob/97135d63c67c231ed6acd49af1a7f09d49a77fe7/src/kernel-rg35xx/patches/0001-owl-pm-owl_force_shutdown-power-off-without-charger-.patch) | Выключение без пробуждения от подключённого зарядного устройства. |
| [0002](https://github.com/miaui-cfw/MiaUI-GPU-RG35XX/blob/97135d63c67c231ed6acd49af1a7f09d49a77fe7/src/kernel-rg35xx/patches/0002-atc260x_power-RG35XX-board-support-recovered-from-th.patch) | Восстановление поддержки управления питанием платы RG35XX. |
| [0003](https://github.com/miaui-cfw/MiaUI-GPU-RG35XX/blob/97135d63c67c231ed6acd49af1a7f09d49a77fe7/src/kernel-rg35xx/patches/0003-owlfb-RG35XX-framebuffer-layout-and-flip-path-recove.patch) | Восстановление организации framebuffer и переключения страниц. |
| [0004](https://github.com/miaui-cfw/MiaUI-GPU-RG35XX/blob/97135d63c67c231ed6acd49af1a7f09d49a77fe7/src/kernel-rg35xx/patches/0004-owl-dss-DE-MMU-table-1-MB-NV21-chroma-order-HDMI-deb.patch) | Исправления MMU дисплейного контроллера, порядка NV21 и журналирования HDMI. |
| [0005](https://github.com/miaui-cfw/MiaUI-GPU-RG35XX/blob/97135d63c67c231ed6acd49af1a7f09d49a77fe7/src/kernel-rg35xx/patches/0005-owl-pwm-backlight-optional-enable-GPIO-no-NULL-deref.patch) | Исправление обработки необязательного GPIO включения подсветки. |
| [0006](https://github.com/miaui-cfw/MiaUI-GPU-RG35XX/blob/97135d63c67c231ed6acd49af1a7f09d49a77fe7/src/kernel-rg35xx/patches/0006-owl-hdmi-EDID-mode-check-by-CEA-code-per-mode-aspect.patch) | Улучшение обработки режимов EDID и пропорций изображения HDMI. |
| [0007](https://github.com/miaui-cfw/MiaUI-GPU-RG35XX/blob/97135d63c67c231ed6acd49af1a7f09d49a77fe7/src/kernel-rg35xx/patches/0007-atc2603c-audio-RG35XX-volume-export-earphone-poll-no.patch) | Восстановление управления громкостью и определения наушников ATC2603C. |
| [0008](https://github.com/miaui-cfw/MiaUI-GPU-RG35XX/blob/97135d63c67c231ed6acd49af1a7f09d49a77fe7/src/kernel-rg35xx/patches/0008-usb-monitor-RG35XX-plug-messages-as-the-running-kern.patch) | Восстановление совместимых с оригинальным ядром сообщений подключения USB. |
| [0009](https://github.com/miaui-cfw/MiaUI-GPU-RG35XX/blob/97135d63c67c231ed6acd49af1a7f09d49a77fe7/src/kernel-rg35xx/patches/0009-owl-dss-run-time-tunable-DE-FIFO-critical-settings-R.patch) | Настройка параметров FIFO дисплейного контроллера во время работы. |
| [0010](https://github.com/miaui-cfw/MiaUI-GPU-RG35XX/blob/97135d63c67c231ed6acd49af1a7f09d49a77fe7/src/kernel-rg35xx/patches/0010-s500-cpufreq-vendor-RG35XX-operating-points-240-MHz-.patch) | Восстановление штатных частот процессора RG35XX. |
| [0011](https://github.com/miaui-cfw/MiaUI-GPU-RG35XX/blob/97135d63c67c231ed6acd49af1a7f09d49a77fe7/src/kernel-rg35xx/patches/0011-owl-PL310-prefetch-selectable-at-run-time-cpu_owl.l2.patch) | Управление предварительной выборкой кеша L2 PL310 во время работы. |
| [0012](https://github.com/miaui-cfw/MiaUI-GPU-RG35XX/blob/97135d63c67c231ed6acd49af1a7f09d49a77fe7/src/kernel-rg35xx/patches/0012-atc260x-pm-a-reboot-never-boots-the-mini-charger-cha.patch) | Предотвращение перезагрузки в экран зарядки. |
| [0013](https://github.com/miaui-cfw/MiaUI-GPU-RG35XX/blob/97135d63c67c231ed6acd49af1a7f09d49a77fe7/src/kernel-rg35xx/patches/0013-owlfb-release-the-boot-logo-reservation-9-MB-after-t.patch) | Освобождение памяти загрузочного логотипа после инициализации framebuffer. |
| [0014](https://github.com/miaui-cfw/MiaUI-GPU-RG35XX/blob/97135d63c67c231ed6acd49af1a7f09d49a77fe7/src/kernel-rg35xx/patches/0014-atc260x_power-drop-the-charger-event-log-720-KB-stat.patch) | Удаление неиспользуемого буфера журнала событий зарядки. |
| [0015](https://github.com/miaui-cfw/MiaUI-GPU-RG35XX/blob/97135d63c67c231ed6acd49af1a7f09d49a77fe7/src/kernel-rg35xx/patches/0015-owl-CMA-size-from-CONFIG_CMA_SIZE_MBYTES-only-not-fr.patch) | Задание размера CMA через конфигурацию ядра. |
| [0016](https://github.com/miaui-cfw/MiaUI-GPU-RG35XX/blob/97135d63c67c231ed6acd49af1a7f09d49a77fe7/src/kernel-rg35xx/patches/0016-fs-exfat-behind-CONFIG_EXFAT_FS-default-y.patch) | Управление встроенной поддержкой exFAT через конфигурацию ядра. |
| [0017](https://github.com/miaui-cfw/MiaUI-GPU-RG35XX/blob/97135d63c67c231ed6acd49af1a7f09d49a77fe7/src/kernel-rg35xx/patches/0017-usb-android-gadget-accessory-function-only-with-buil.patch) | Ограничение поддержки Android USB Accessory условием встроенного HID. |
| [0018](https://github.com/miaui-cfw/MiaUI-GPU-RG35XX/blob/97135d63c67c231ed6acd49af1a7f09d49a77fe7/src/kernel-rg35xx/patches/0018-atc260x-pm-a-long-Power-press-switches-a-hung-consol.patch) | Реализация исходной политики MiaUI для длительного удержания POWER. |
| [0019](https://github.com/miaui-cfw/MiaUI-GPU-RG35XX/blob/97135d63c67c231ed6acd49af1a7f09d49a77fe7/src/kernel-rg35xx/patches/0019-arm-dma-mapping-read-only-atomic-coherent-pool-usage.patch) | Добавление счётчиков использования атомарного пула когерентной DMA. |
| [0020](https://github.com/miaui-cfw/MiaUI-GPU-RG35XX/blob/97135d63c67c231ed6acd49af1a7f09d49a77fe7/src/kernel-rg35xx/patches/0020-owl-atomic-coherent-DMA-pool-14-MB-1-MB.patch) | Уменьшение атомарного пула когерентной DMA с 14 до 1 МиБ. |
| [0021](https://github.com/miaui-cfw/MiaUI-GPU-RG35XX/blob/97135d63c67c231ed6acd49af1a7f09d49a77fe7/src/kernel-rg35xx/patches/0021-owlfb-no-memory-for-fb1-HDMI-at-boot.patch) | Отказ от выделения памяти framebuffer HDMI при загрузке. |
| [0022](https://github.com/miaui-cfw/MiaUI-GPU-RG35XX/blob/97135d63c67c231ed6acd49af1a7f09d49a77fe7/src/kernel-rg35xx/patches/0022-pvr-omaplfb-re-read-the-fbdev-on-every-first-DC-open.patch) | Обновление параметров framebuffer при открытии дисплея PowerVR. |
| [0023](https://github.com/miaui-cfw/MiaUI-GPU-RG35XX/blob/97135d63c67c231ed6acd49af1a7f09d49a77fe7/src/kernel-rg35xx/patches/0023-atc260x_cap_gauge-port-the-installed-vendor-gauge-bu.patch) | Восстановление оригинального драйвера измерения заряда аккумулятора. |
| [0024](https://github.com/miaui-cfw/MiaUI-GPU-RG35XX/blob/97135d63c67c231ed6acd49af1a7f09d49a77fe7/src/kernel-rg35xx/patches/0024-input-gpio_keys_polled-RG35XX-Gamepad-Driver-recover.patch) | Восстановление оригинального GPIO-драйвера геймпада RG35XX. |
| [0025](https://github.com/miaui-cfw/MiaUI-GPU-RG35XX/blob/97135d63c67c231ed6acd49af1a7f09d49a77fe7/src/kernel-rg35xx/patches/0025-pvr-pvrsrvkm-can-be-built-in-fb_reinit-parameter-for.patch) | Возможность встроить драйвер PowerVR и повторно инициализировать framebuffer. |
| [0026](https://github.com/miaui-cfw/MiaUI-GPU-RG35XX/blob/97135d63c67c231ed6acd49af1a7f09d49a77fe7/src/kernel-rg35xx/patches/0026-owlfb-fb0-sized-to-3-panel-pages-12-MB-3.6-MB-of-pin.patch) | Уменьшение выделяемой памяти framebuffer до трёх страниц дисплея. |

## Дополнительные патчи GarlicOS Enhanced (0027–0033)

Патчи 0029–0030 восстанавливают изменения более поздних ядер MiaUI.
Патчи 0031–0032 изменяют аппаратную логику кнопок из патча 0018.

| Патч | Описание |
|---|---|
| [0027](patches/0027-input-restore-garlicos-legacy-gamepad-axes.patch) | Восстановление совместимых с GarlicOS осей крестовины и курков. |
| [0028](patches/0028-mm-fix-swap-cache-radix-tree-preload.patch) | Исправление предварительной загрузки radix tree в кеше подкачки. |
| [0029](patches/0029-atc2603c-fix-mono-playback.patch) | Ограничение воспроизведения ATC2603C стереорежимом для совместимости с монозвуком. |
| [0030](patches/0030-input-gamepad-polling-10ms.patch) | Уменьшение интервала опроса геймпада до 10 мс (100 Гц). |
| [0031](patches/0031-atc260x-pm-restore-reset-wakeup.patch) | Восстановление аппаратного перезапуска по кнопке RESET. |
| [0032](patches/0032-atc2603c-power-off-on-8s-power-hold.patch) | Независимое аппаратное выключение по удержанию POWER восемь секунд с сохранением RESET. |
| [0033](patches/0033-input-restore-garlicos-power-button.patch) | Восстановление передачи KEY_POWER в BTN_Z для совместимости с GarlicOS. |
