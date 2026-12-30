# Kernel patch series · v0.21

[Русский](PATCHES-RU.md) | [Kernel README](README.md)

All 33 patches are applied in numerical order.

## MiaUI upstream patches (0001–0026)

The original patches are downloaded from the pinned
[MiaUI-GPU-RG35XX revision](https://github.com/miaui-cfw/MiaUI-GPU-RG35XX/tree/97135d63c67c231ed6acd49af1a7f09d49a77fe7) without modification.
Credit for these patches belongs to the MiaUI developers.

| Patch | Description |
|---|---|
| [0001](https://github.com/miaui-cfw/MiaUI-GPU-RG35XX/blob/97135d63c67c231ed6acd49af1a7f09d49a77fe7/src/kernel-rg35xx/patches/0001-owl-pm-owl_force_shutdown-power-off-without-charger-.patch) | Power-off without charger wake-up. |
| [0002](https://github.com/miaui-cfw/MiaUI-GPU-RG35XX/blob/97135d63c67c231ed6acd49af1a7f09d49a77fe7/src/kernel-rg35xx/patches/0002-atc260x_power-RG35XX-board-support-recovered-from-th.patch) | Restore RG35XX board power management support. |
| [0003](https://github.com/miaui-cfw/MiaUI-GPU-RG35XX/blob/97135d63c67c231ed6acd49af1a7f09d49a77fe7/src/kernel-rg35xx/patches/0003-owlfb-RG35XX-framebuffer-layout-and-flip-path-recove.patch) | Restore RG35XX framebuffer layout and page flipping. |
| [0004](https://github.com/miaui-cfw/MiaUI-GPU-RG35XX/blob/97135d63c67c231ed6acd49af1a7f09d49a77fe7/src/kernel-rg35xx/patches/0004-owl-dss-DE-MMU-table-1-MB-NV21-chroma-order-HDMI-deb.patch) | Display engine MMU, NV21 chroma order and HDMI logging fixes. |
| [0005](https://github.com/miaui-cfw/MiaUI-GPU-RG35XX/blob/97135d63c67c231ed6acd49af1a7f09d49a77fe7/src/kernel-rg35xx/patches/0005-owl-pwm-backlight-optional-enable-GPIO-no-NULL-deref.patch) | Fix optional backlight enable GPIO handling. |
| [0006](https://github.com/miaui-cfw/MiaUI-GPU-RG35XX/blob/97135d63c67c231ed6acd49af1a7f09d49a77fe7/src/kernel-rg35xx/patches/0006-owl-hdmi-EDID-mode-check-by-CEA-code-per-mode-aspect.patch) | Improve HDMI EDID mode and aspect ratio handling. |
| [0007](https://github.com/miaui-cfw/MiaUI-GPU-RG35XX/blob/97135d63c67c231ed6acd49af1a7f09d49a77fe7/src/kernel-rg35xx/patches/0007-atc2603c-audio-RG35XX-volume-export-earphone-poll-no.patch) | Restore ATC2603C audio volume and headphone detection. |
| [0008](https://github.com/miaui-cfw/MiaUI-GPU-RG35XX/blob/97135d63c67c231ed6acd49af1a7f09d49a77fe7/src/kernel-rg35xx/patches/0008-usb-monitor-RG35XX-plug-messages-as-the-running-kern.patch) | Restore vendor-compatible USB plug messages. |
| [0009](https://github.com/miaui-cfw/MiaUI-GPU-RG35XX/blob/97135d63c67c231ed6acd49af1a7f09d49a77fe7/src/kernel-rg35xx/patches/0009-owl-dss-run-time-tunable-DE-FIFO-critical-settings-R.patch) | Runtime adjustment of display engine FIFO settings. |
| [0010](https://github.com/miaui-cfw/MiaUI-GPU-RG35XX/blob/97135d63c67c231ed6acd49af1a7f09d49a77fe7/src/kernel-rg35xx/patches/0010-s500-cpufreq-vendor-RG35XX-operating-points-240-MHz-.patch) | Restore original RG35XX CPU frequency operating points. |
| [0011](https://github.com/miaui-cfw/MiaUI-GPU-RG35XX/blob/97135d63c67c231ed6acd49af1a7f09d49a77fe7/src/kernel-rg35xx/patches/0011-owl-PL310-prefetch-selectable-at-run-time-cpu_owl.l2.patch) | Runtime control of PL310 L2 cache prefetch. |
| [0012](https://github.com/miaui-cfw/MiaUI-GPU-RG35XX/blob/97135d63c67c231ed6acd49af1a7f09d49a77fe7/src/kernel-rg35xx/patches/0012-atc260x-pm-a-reboot-never-boots-the-mini-charger-cha.patch) | Prevent reboot into the mini-charger screen. |
| [0013](https://github.com/miaui-cfw/MiaUI-GPU-RG35XX/blob/97135d63c67c231ed6acd49af1a7f09d49a77fe7/src/kernel-rg35xx/patches/0013-owlfb-release-the-boot-logo-reservation-9-MB-after-t.patch) | Release reserved boot logo memory after framebuffer initialization. |
| [0014](https://github.com/miaui-cfw/MiaUI-GPU-RG35XX/blob/97135d63c67c231ed6acd49af1a7f09d49a77fe7/src/kernel-rg35xx/patches/0014-atc260x_power-drop-the-charger-event-log-720-KB-stat.patch) | Remove the unused charger event log buffer. |
| [0015](https://github.com/miaui-cfw/MiaUI-GPU-RG35XX/blob/97135d63c67c231ed6acd49af1a7f09d49a77fe7/src/kernel-rg35xx/patches/0015-owl-CMA-size-from-CONFIG_CMA_SIZE_MBYTES-only-not-fr.patch) | Set CMA size using the kernel configuration. |
| [0016](https://github.com/miaui-cfw/MiaUI-GPU-RG35XX/blob/97135d63c67c231ed6acd49af1a7f09d49a77fe7/src/kernel-rg35xx/patches/0016-fs-exfat-behind-CONFIG_EXFAT_FS-default-y.patch) | Make native exFAT support configurable. |
| [0017](https://github.com/miaui-cfw/MiaUI-GPU-RG35XX/blob/97135d63c67c231ed6acd49af1a7f09d49a77fe7/src/kernel-rg35xx/patches/0017-usb-android-gadget-accessory-function-only-with-buil.patch) | Restrict Android USB accessory support to built-in HID. |
| [0018](https://github.com/miaui-cfw/MiaUI-GPU-RG35XX/blob/97135d63c67c231ed6acd49af1a7f09d49a77fe7/src/kernel-rg35xx/patches/0018-atc260x-pm-a-long-Power-press-switches-a-hung-consol.patch) | Implement the original MiaUI long POWER hold policy. |
| [0019](https://github.com/miaui-cfw/MiaUI-GPU-RG35XX/blob/97135d63c67c231ed6acd49af1a7f09d49a77fe7/src/kernel-rg35xx/patches/0019-arm-dma-mapping-read-only-atomic-coherent-pool-usage.patch) | Expose atomic coherent DMA pool usage counters. |
| [0020](https://github.com/miaui-cfw/MiaUI-GPU-RG35XX/blob/97135d63c67c231ed6acd49af1a7f09d49a77fe7/src/kernel-rg35xx/patches/0020-owl-atomic-coherent-DMA-pool-14-MB-1-MB.patch) | Reduce atomic coherent DMA pool from 14 MiB to 1 MiB. |
| [0021](https://github.com/miaui-cfw/MiaUI-GPU-RG35XX/blob/97135d63c67c231ed6acd49af1a7f09d49a77fe7/src/kernel-rg35xx/patches/0021-owlfb-no-memory-for-fb1-HDMI-at-boot.patch) | Avoid allocating HDMI framebuffer memory at boot. |
| [0022](https://github.com/miaui-cfw/MiaUI-GPU-RG35XX/blob/97135d63c67c231ed6acd49af1a7f09d49a77fe7/src/kernel-rg35xx/patches/0022-pvr-omaplfb-re-read-the-fbdev-on-every-first-DC-open.patch) | Refresh framebuffer parameters when opening the PowerVR display. |
| [0023](https://github.com/miaui-cfw/MiaUI-GPU-RG35XX/blob/97135d63c67c231ed6acd49af1a7f09d49a77fe7/src/kernel-rg35xx/patches/0023-atc260x_cap_gauge-port-the-installed-vendor-gauge-bu.patch) | Restore the original battery capacity gauge driver. |
| [0024](https://github.com/miaui-cfw/MiaUI-GPU-RG35XX/blob/97135d63c67c231ed6acd49af1a7f09d49a77fe7/src/kernel-rg35xx/patches/0024-input-gpio_keys_polled-RG35XX-Gamepad-Driver-recover.patch) | Restore the original RG35XX GPIO gamepad driver. |
| [0025](https://github.com/miaui-cfw/MiaUI-GPU-RG35XX/blob/97135d63c67c231ed6acd49af1a7f09d49a77fe7/src/kernel-rg35xx/patches/0025-pvr-pvrsrvkm-can-be-built-in-fb_reinit-parameter-for.patch) | Allow built-in PowerVR driver and framebuffer reinitialization. |
| [0026](https://github.com/miaui-cfw/MiaUI-GPU-RG35XX/blob/97135d63c67c231ed6acd49af1a7f09d49a77fe7/src/kernel-rg35xx/patches/0026-owlfb-fb0-sized-to-3-panel-pages-12-MB-3.6-MB-of-pin.patch) | Reduce framebuffer allocation to three panel pages. |

## Additional GarlicOS Enhanced patches (0027–0033)

Patches 0029–0030 reconstruct changes from later MiaUI kernels.
Patches 0031–0032 revise the hardware button policy of patch 0018.

| Patch | Description |
|---|---|
| [0027](patches/0027-input-restore-garlicos-legacy-gamepad-axes.patch) | Restore GarlicOS-compatible D-pad and trigger axes. |
| [0028](patches/0028-mm-fix-swap-cache-radix-tree-preload.patch) | Fix radix tree preloading in the swap cache. |
| [0029](patches/0029-atc2603c-fix-mono-playback.patch) | Restrict ATC2603C playback to stereo to fix mono playback compatibility. |
| [0030](patches/0030-input-gamepad-polling-10ms.patch) | Reduce gamepad polling interval to 10 ms (100 Hz). |
| [0031](patches/0031-atc260x-pm-restore-reset-wakeup.patch) | Restore hardware RESET wake-up and reboot behavior. |
| [0032](patches/0032-atc2603c-power-off-on-8s-power-hold.patch) | Implement independent eight-second POWER shutdown while preserving RESET. |
| [0033](patches/0033-input-restore-garlicos-power-button.patch) | Restore KEY_POWER-to-BTN_Z forwarding for GarlicOS compatibility. |
