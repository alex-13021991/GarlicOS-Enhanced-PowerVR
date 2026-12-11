# Game Ports — GarlicOS Enhanced PowerVR

## 🇷🇺 О разделе

Данный раздел содержит нативные игровые порты, патчи
совместимости и адаптированные скрипты запуска для прошивки
**GarlicOS Enhanced PowerVR** на оригинальной портативной
игровой консоли **Anbernic RG35XX (2022)**.

Основные направления разработки:

- Адаптация существующих игровых портов.
- Портирование игр из открытых исходных кодов.
- Использование аппаратного ускорителя PowerVR SGX544MP1.
- Поддержка OpenGL ES и SDL2 PowerVR.
- Оптимизация производительности и потребления памяти.
- Адаптация управления под кнопки консоли.
- Обеспечение стабильной работы игр и корректной интеграции
  с оболочкой GarlicOS.

Каждая игра размещается в отдельном каталоге, содержащем
описание, инструкции по установке, необходимые файлы,
исходные коды собственных доработок и ссылки на оригинальные
проекты.

В зависимости от игры могут потребоваться оригинальные
игровые ресурсы, дополнительные библиотеки или программные
компоненты.

Сторонние игровые ресурсы и программные компоненты
распространяются только в соответствии с условиями
их лицензий. При необходимости пользователю предоставляются
ссылки на оригинальные источники.

Раздел находится в активной разработке и будет постепенно
пополняться новыми игровыми портами и улучшениями.

---

## 🇬🇧 About This Section

This section contains native game ports, compatibility
patches, and adapted launch scripts for **GarlicOS Enhanced
PowerVR** on the original **Anbernic RG35XX (2022)**
handheld gaming console.

Main development areas:

- Adaptation of existing game ports.
- Porting games from open-source code.
- PowerVR SGX544MP1 hardware acceleration.
- OpenGL ES and SDL2 PowerVR support.
- Performance and memory usage optimization.
- Adaptation of controls to the console's hardware buttons.
- Stable game operation and proper integration with
  the GarlicOS frontend.

Each game is organized in a separate directory containing
a description, installation instructions, required files,
source code for project-specific modifications, and links
to the original projects.

Depending on the game, original game assets, additional
libraries, or software components may be required.

Third-party game assets and software components are
distributed only in accordance with their respective
licenses. Links to original sources are provided
when necessary.

This section is under active development and will gradually
be expanded with new game ports and improvements.

---

## 🇷🇺 Стандарт запуска PowerVR-портов

Все нативные игровые порты, использующие аппаратное
ускорение PowerVR, должны запускаться через системный
загрузчик `/usr/sbin/powervr-run`.

### Назначение powervr-run

- Проверка готовности графической подсистемы PowerVR.
- Проверка наличия загруженного драйвера GPU.
- Проверка доступности дисплея.
- Защита от одновременного запуска PowerVR-приложений.
- Подготовка framebuffer перед запуском игры.
- Восстановление и очистка framebuffer после выхода.

### Конфигурация framebuffer

| Параметр | GarlicOS | PowerVR |
|---|---|---|
| Физическое разрешение | 640x480 | 640x480 |
| Виртуальное разрешение | 640x1440 | 640x960 |
| Глубина цвета | 16 bpp | 32 bpp |

Управление framebuffer выполняется системным загрузчиком.
Игровые скрипты не должны дублировать эти операции.

### Пример стандартного скрипта запуска

```sh
#!/bin/sh

GAMEDIR="$(cd "$(dirname "$0")/game" && pwd)" || exit 1
cd "$GAMEDIR" || exit 1

unset LD_PRELOAD LD_LIBRARY_PATH DISPLAY

export HOME="$GAMEDIR"

SDL2DIR="/mnt/mmc/CFW/SDL2-PowerVR-0.1.0/lib"

exec /usr/sbin/powervr-run env \
    LD_LIBRARY_PATH="$SDL2DIR" \
    SDL_VIDEODRIVER=powervr \
    SDL_AUDIODRIVER=alsa \
    SDL_RG35XX_VOLUME_KEYS=1 \
    ./game
```

Переменные LD_LIBRARY_PATH и LD_PRELOAD необходимо
передавать через env после powervr-run, поскольку
системный загрузчик очищает унаследованное
библиотечное окружение.

Дополнительные библиотеки, параметры рендеринга,
настройки контроллера и аргументы запуска определяются
индивидуально для каждого игрового движка.

### Общие требования

- Нативное окружение glibc ARM hard-float.
- Использование SDL2 PowerVR 0.1.0 (SDL 2.28.4).
- Отсутствие конфликтов с окружением uClibc GarlicOS.
- Корректная вертикальная синхронизация.
- Поддержка физических кнопок консоли.
- Регулировка громкости.
- Корректное завершение приложения.
- Повторный и последовательный запуск игр без перезагрузки.
- Отключение дополнительного логирования по умолчанию.
- Отсутствие необязательных изменений системных настроек.
- Соблюдение лицензий оригинальных проектов.

Данный стандарт относится к портам с аппаратным
ускорением PowerVR. Игры с программным рендерингом
не обязаны использовать powervr-run.

---

## 🇬🇧 PowerVR Port Launch Standard

All native game ports using PowerVR hardware acceleration
must be launched through the system wrapper
`/usr/sbin/powervr-run`.

### Purpose of powervr-run

- PowerVR graphics subsystem readiness checks.
- GPU driver availability checks.
- Display availability checks.
- Prevention of simultaneous PowerVR applications.
- Framebuffer preparation before game launch.
- Framebuffer restoration and clearing on exit.

### Framebuffer Configuration

| Parameter | GarlicOS | PowerVR |
|---|---|---|
| Physical resolution | 640x480 | 640x480 |
| Virtual resolution | 640x1440 | 640x960 |
| Color depth | 16 bpp | 32 bpp |

Framebuffer management is handled by the system wrapper.
Game launch scripts should not duplicate these operations.

### Standard Launch Script Example

```sh
#!/bin/sh

GAMEDIR="$(cd "$(dirname "$0")/game" && pwd)" || exit 1
cd "$GAMEDIR" || exit 1

unset LD_PRELOAD LD_LIBRARY_PATH DISPLAY

export HOME="$GAMEDIR"

SDL2DIR="/mnt/mmc/CFW/SDL2-PowerVR-0.1.0/lib"

exec /usr/sbin/powervr-run env \
    LD_LIBRARY_PATH="$SDL2DIR" \
    SDL_VIDEODRIVER=powervr \
    SDL_AUDIODRIVER=alsa \
    SDL_RG35XX_VOLUME_KEYS=1 \
    ./game
```

LD_LIBRARY_PATH and LD_PRELOAD must be passed through
env after powervr-run because the system wrapper
clears the inherited library environment.

Additional libraries, rendering parameters, controller
settings, and launch arguments depend on the
requirements of each game engine.

### General Requirements

- Native glibc ARM hard-float environment.
- SDL2 PowerVR 0.1.0 (SDL 2.28.4).
- No conflicts with the GarlicOS uClibc environment.
- Correct vertical synchronization.
- Hardware button support.
- Hardware volume control.
- Clean application termination.
- Repeated and sequential game launches without rebooting.
- Additional debug logging disabled by default.
- No unnecessary modifications to system settings.
- Compliance with original project licenses.

This standard applies to hardware-accelerated PowerVR
ports. Software-rendered games are not required
to use powervr-run.
