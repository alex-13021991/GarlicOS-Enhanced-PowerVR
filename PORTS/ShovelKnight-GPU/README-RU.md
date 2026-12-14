# Shovel Knight — GarlicOS Enhanced PowerVR

[English version](README.md)

**Версия адаптации:** 1.0.0

**Устройство:** оригинальный Anbernic RG35XX (2022)

**Проверенная версия игры:** Shovel Knight: Treasure Trove 4.1 (GOG Linux)

## Описание

Проект представляет собой проверенную адаптацию оригинального
порта Shovel Knight для RG35XX/Koriki под прошивку
GarlicOS Enhanced PowerVR.

Оригинальная 32-битная версия игры для Linux x86 запускается
через Box86 с динамической трансляцией инструкций,
gl4es и аппаратным ускорением графики PowerVR.

Дополнительная модификация прошивки не требуется
при наличии необходимых компонентов Runtime.

## Особенности

- Динамическая трансляция x86 в ARM через Box86.
- Аппаратное ускорение PowerVR SGX544MP1.
- Совместимость с OpenGL через gl4es.
- SDL2 PowerVR Runtime 0.1.0.
- Оригинальная звуковая система FMOD через ALSA.
- Поддержка аппаратных кнопок громкости.
- Выход из игры кнопкой MENU.
- Локальное хранение сохранений.
- Русская локализация в проверенной версии GOG.
- Отключаемое диагностическое логирование.
- Автоматическая сборка игрового пакета.

## Требования

- Оригинальный Anbernic RG35XX (2022).
- Прошивка GarlicOS Enhanced PowerVR.
- SDL2 PowerVR Runtime 0.1.0.
- Оригинальный архив ShovelKnightPkg_v3.zip.
- Легально приобретённые игровые файлы для Linux.

Проверенная конфигурация:

| Параметр | Значение |
|---|---|
| SWAP | 512 МиБ |
| ZRAM | 16 МиБ |
| Частота CPU | 1008 МГц |

Перед запуском включите SWAP и ZRAM в System Settings.

Минимальный необходимый размер подкачки пока не определён.

## Ссылки для скачивания

- [Скачать адаптированный скрипт запуска — ShovelKnight.sh](https://raw.githubusercontent.com/alex-13021991/GarlicOS-Enhanced-PowerVR/main/PORTS/ShovelKnight-GPU/launcher/ShovelKnight.sh)
- [Скачать скрипт автоматической сборки — build-package.sh](https://raw.githubusercontent.com/alex-13021991/GarlicOS-Enhanced-PowerVR/main/PORTS/ShovelKnight-GPU/scripts/build-package.sh)
- [Оригинальная игра — GOG](https://www.gog.com/game/shovel_knight)
- [Оригинальная игра — Steam](https://store.steampowered.com/app/250760/)
- [Оригинальный порт RG35XX/Koriki](https://github.com/JohnnyonFlame/BoxofPatches/releases/tag/sk_rg35xx_v3)
- [Скачать ShovelKnightPkg_v3.zip](https://github.com/JohnnyonFlame/BoxofPatches/releases/download/sk_rg35xx_v3/ShovelKnightPkg_v3.zip)
- [SDL2 PowerVR Runtime](../../SYSTEM/SDL2)
- [Box86](https://github.com/ptitSeb/box86)
- [gl4es](https://github.com/ptitSeb/gl4es)

Если оригинальный порт и игровые файлы уже установлены, можно отдельно скачать адаптированный скрипт запуска и заменить `Roms/PORTS/ShovelKnight.sh` на карте памяти. Необходимые компоненты Runtime должны быть установлены.

Успешно проверена Linux-версия GOG 4.1.
Другие версии игры, включая Steam, не тестировались.

## Автоматическая сборка

Ручная и автоматическая сборки проверены
в Ubuntu 24.04 под WSL.

Установите зависимости:

    sudo apt update
    sudo apt install -y git unzip coreutils

Клонируйте репозиторий:

    git clone https://github.com/alex-13021991/GarlicOS-Enhanced-PowerVR.git
    cd GarlicOS-Enhanced-PowerVR/PORTS/ShovelKnight-GPU

Подготовьте файлы:

- ShovelKnightPkg_v3.zip
- shovel_knight_treasure_trove_4_1_36252.sh

Выполните:

    bash scripts/build-package.sh \
        /path/to/ShovelKnightPkg_v3.zip \
        /path/to/shovel_knight_treasure_trove_4_1_36252.sh \
        "$HOME/ShovelKnight-GPU-1.0.0"

Скрипт автоматически:

- Распаковывает оригинальный порт JohnnyonFlame.
- Извлекает игровые файлы из установщика GOG.
- Объединяет необходимые компоненты.
- Удаляет неиспользуемую 64-битную версию игры.
- Устанавливает адаптированный скрипт запуска.
- Создаёт каталог для сохранений.

Исходные архивы остаются неизменными.

Автоматическая сборка успешно проверена.
Сравнение с рабочей ручной сборкой через diff -qr
не выявило различий в содержимом файлов.

## Установка

Скопируйте полученный каталог Roms на карту памяти,
объединив его с существующим каталогом Roms.

Итоговая структура:

    Roms/
    └── PORTS/
        ├── ShovelKnight.sh
        └── shovelknight/
            ├── box86/
            ├── gamedata/
            │   ├── 32/
            │   └── data/
            ├── savedata/
            └── libShovelKnight.so

Размер проверенного игрового пакета — около 454 МиБ.

Запустите игру из раздела PORTS.

Сохранения располагаются в:

    Roms/PORTS/shovelknight/savedata/

## Производительность и тестирование

Первоначальное тестирование игрового процесса
на оригинальном RG35XX завершилось успешно.

Результаты диагностики через ADB:

| Параметр | Значение |
|---|---:|
| ОЗУ, доступная Linux | 232,1 МиБ |
| Резидентная память процесса | 130–159 МиБ |
| Пиковая резидентная память | Около 170 МиБ |
| Использование SWAP процессом | 97–154 МиБ |
| Наблюдаемая сумма RSS + SWAP | 246–284 МиБ |
| Частота CPU | 1008 МГц |
| Загрузка CPU по BusyBox top | Около 11–13% |
| Количество потоков | 6 |

Загрузка процессора приведена в том виде,
в котором её отображает BusyBox top.

Через карту памяти процесса подтверждено использование:

- SDL2 PowerVR 0.1.0.
- gl4es.
- Нативных библиотек PowerVR EGL и GLESv2.
- Библиотек PowerVR PVR2D.
- Оригинальных библиотек FMOD.

Игра предъявляет высокие требования к оперативной памяти.
При загрузке ресурсов возможны кратковременные
подтормаживания.

Во время коротких тестов интенсивность использования
подкачки снижалась после загрузки игровых ресурсов.

Точное количество FPS, загрузка GPU и долговременная
стабильность пока не измерялись.

## Диагностическое логирование

По умолчанию запись журнала отключена.

Для включения логирования откройте ShovelKnight.sh
и раскомментируйте:

    LOG="$GAMEDIR/log.txt"
    exec > "$LOG" 2>&1

Затем закомментируйте:

    exec > /dev/null 2>&1

Дополнительные команды диагностики оперативной памяти
и SWAP сохранены в скрипте в закомментированном виде.

## Авторы и благодарности

- [Yacht Club Games](https://www.yachtclubgames.com/) —
  разработчики оригинальной игры.
- [JohnnyonFlame](https://github.com/JohnnyonFlame) —
  автор оригинального порта Shovel Knight для RG35XX/Koriki.
- [Insaight (4PDA)](https://4pda.to/forum/index.php?showuser=11568136) —
  первоначальная адаптация скрипта запуска под GarlicOS
  Enhanced PowerVR.
- Разработчики и участники проектов Box86 и gl4es.

## Распространение

Репозиторий не содержит коммерческих игровых файлов
и сторонних исполняемых компонентов порта.

Оригинальный архив порта и установщик игры
необходимо получить отдельно.

Сторонние компоненты остаются под действием
собственных лицензий и условий распространения.
