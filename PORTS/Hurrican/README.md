# Hurrican — GarlicOS Enhanced PowerVR

**Compatibility Patch v1.0.2**

## 🇷🇺 Описание

Hurrican — бесплатный экшен-платформер, созданный по мотивам
классической серии Turrican.

Патч адаптирует оригинальный порт JohnnyonFlame для Anbernic
RG35XX (2022) под прошивку GarlicOS Enhanced PowerVR.

### Особенности

- Аппаратное ускорение PowerVR SGX544MP1.
- OpenGL ES 2.0 и поддержка текстур PVRTC.
- Исправление мерцания экрана.
- Корректная вертикальная синхронизация.
- Поддержка SDL2 PowerVR 0.1.0.
- Регулировка громкости физическими кнопками.
- Запуск через системный загрузчик `powervr-run`.
- Исправлен отказ запуска после выхода из других PowerVR-игр.
- Автоматическое восстановление framebuffer после выхода.
- Логирование скрипта отключено по умолчанию.
- Оригинальный игровой движок и ресурсы не изменены.

### Скачать

- [Скачать оригинальную игру v0.1 (ZIP)](https://github.com/JohnnyonFlame/Hurrican/releases/download/0.1/HurricanPkg_v0.1.zip)
- [Скачать патч v1.0.2 (ZIP)](BuildApp/Hurrican-Patch-1.0.2.zip?raw=true)
- [Исходный код оригинального порта](https://github.com/JohnnyonFlame/Hurrican/tree/0.1)
- [Страница оригинального порта](https://github.com/JohnnyonFlame/Hurrican)
- [Страница оригинального релиза](https://github.com/JohnnyonFlame/Hurrican/releases/tag/0.1)

### Установка

1. Скачать оригинальный архив игры.
2. Распаковать его в каталог Roms/PORTS.
3. Скачать архив патча.
4. Распаковать патч в тот же каталог с заменой файлов.
5. Запустить Hurrican из раздела PORTS.

Требуется GarlicOS Enhanced PowerVR с установленной
SDL2 PowerVR 0.1.0.

---

## 🇬🇧 Description

Hurrican is a freeware action platformer inspired by
the classic Turrican series.

This patch adapts the original JohnnyonFlame port for
Anbernic RG35XX (2022) to GarlicOS Enhanced PowerVR.

### Features

- PowerVR SGX544MP1 hardware acceleration.
- OpenGL ES 2.0 and PVRTC texture support.
- Fixed screen flickering.
- Correct vertical synchronization.
- SDL2 PowerVR 0.1.0 support.
- Working hardware volume controls.
- Launch through the system `powervr-run` wrapper.
- Fixed launch failure after exiting other PowerVR games.
- Automatic framebuffer restoration on exit.
- Launcher logging is disabled by default.
- Original game executable and assets remain unchanged.

### Downloads

- [Download original game v0.1 (ZIP)](https://github.com/JohnnyonFlame/Hurrican/releases/download/0.1/HurricanPkg_v0.1.zip)
- [Download compatibility patch v1.0.2 (ZIP)](BuildApp/Hurrican-Patch-1.0.2.zip?raw=true)
- [Original port source code](https://github.com/JohnnyonFlame/Hurrican/tree/0.1)
- [Original port repository](https://github.com/JohnnyonFlame/Hurrican)
- [Original release page](https://github.com/JohnnyonFlame/Hurrican/releases/tag/0.1)

### Installation

1. Download the original game archive.
2. Extract it into the Roms/PORTS directory.
3. Download the compatibility patch.
4. Extract the patch into the same directory, replacing files.
5. Launch Hurrican from the PORTS section.

GarlicOS Enhanced PowerVR with SDL2 PowerVR 0.1.0
is required.

---

## Credits / Благодарности

- Poke53280 / Eiswuxe — original game.
- Hurrican contributors — game engine development.
- JohnnyonFlame — original RG35XX port.
- GarlicOS Enhanced PowerVR — compatibility patch.

Only compatibility modifications are hosted in this repository.
The original game and its resources are distributed separately.

В данном репозитории размещены только модификации для
обеспечения совместимости. Оригинальная игра и её ресурсы
распространяются отдельно.
