# BusyBox-RG35XX

Специализированная сборка BusyBox 1.36.1
для оригинальной Anbernic RG35XX и прошивки
GarlicOS Enhanced PowerVR.

## Характеристики сборки

- ARMv7 Cortex-A9
- NEON
- Hard-float ABI
- Статическая линковка с glibc
- Совместимость с Linux 3.10.0
- 406 встроенных утилит
- Поддержка разделов GPT
- Расширенный диапазон Unicode (U+FFFF)

Дополнительные утилиты: ar, unlzop, lzopcat и nuke.

Оригинальный исходный код BusyBox не изменялся.
Все изменения выполнены через конфигурацию сборки.

## Сборка

    ./build-rg35xx.sh

Новый исполняемый файл сохраняется в build/busybox.
Оригинальный бинарник остаётся неизменным.

Путь к SDK можно переопределить переменной SDK.

## Лицензия

GNU General Public License версии 2.
См. файл LICENSE.

[English documentation](README.md)
