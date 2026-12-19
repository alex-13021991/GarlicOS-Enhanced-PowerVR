# Установка и настройка Docker

[English](README.md)

Docker является рекомендуемым окружением сборки
ядра Linux 3.10.37 для GarlicOS Enhanced PowerVR
на оригинальной Anbernic RG35XX (2022).

## Требования

- Ubuntu на архитектуре x86_64.
- Поддержка Docker Engine.
- Работающий systemd.
- Доступ к интернету.
- Права sudo.
- Для Windows — WSL2 с установленной Ubuntu.

Установка и работа проверены на Ubuntu 24.04.5 LTS
под WSL2 с Docker Engine 29.1.3.

Docker Desktop для Windows не требуется.

## 1. Настройка systemd в WSL2

Проверьте:

    ps -p 1 -o comm=

Если команда выводит systemd, переходите
к следующему разделу.

В противном случае откройте:

    sudo nano /etc/wsl.conf

Добавьте или измените соответствующий раздел,
сохранив остальные настройки файла:

    [boot]
    systemd=true

Затем выполните в Windows PowerShell:

    wsl --shutdown

Внимание: команда остановит все запущенные
дистрибутивы WSL.

Повторно запустите Ubuntu.

## 2. Автоматическая установка Docker

Из каталога SYSTEM/Kernel выполните:

    ./docker/install-docker.sh

Скрипт устанавливает Docker Engine из штатного
репозитория Ubuntu, запускает службу Docker,
настраивает права пользователя и проверяет
работоспособность контейнеров.

При необходимости подтвердите добавление
пользователя в группу docker.

Внимание: членство в группе docker фактически
предоставляет полномочия уровня root.

После установки активируйте группу:

    newgrp docker

## 3. Ручная установка Docker

При необходимости все действия можно выполнить
вручную:

    sudo apt-get update
    sudo apt-get install -y docker.io
    sudo systemctl enable --now docker
    sudo usermod -aG docker "$USER"
    newgrp docker

## 4. Проверка Docker

    docker version
    docker info
    docker run --rm hello-world
    docker run --rm ubuntu:22.04 cat /etc/os-release

Все команды должны выполняться без sudo.

## 5. Сборка ядра

Из каталога SYSTEM/Kernel:

    ./build.sh

Скрипт автоматически создаёт контейнерное
окружение Ubuntu 22.04, загружает и проверяет
исходники, применяет патчи и компилирует ядро.

Для ограничения количества потоков:

    JOBS=4 ./build.sh

Результаты сборки сохраняются в каталоге output/.

## 6. Управление службой Docker

Проверка состояния:

    sudo systemctl status docker --no-pager

Остановка:

    sudo systemctl stop docker docker.socket

Запуск:

    sudo systemctl start docker

Отключение автоматического запуска:

    sudo systemctl disable --now docker docker.socket

Просмотр занятого дискового пространства:

    docker system df

## 7. Результаты проверки

Дата проверки: 19 декабря 2026 года.

- Хост: Ubuntu 24.04.5 LTS / WSL2.
- Docker Engine: 29.1.3.
- Containerd: 2.2.1.
- Драйвер хранения: overlayfs.
- Cgroups: v1.
- Контейнер: Ubuntu 22.04.5 LTS.
- Компилятор: Linaro GCC 4.9.4.
- Ядро: Linux 3.10.37.
- Символов ядра: 43 289.
- Внешних модулей: 53.
- Размер uImage: 3 271 512 байт.
- Время сборки: 1 минута 57 секунд, 12 потоков.

Конфигурация ядра, имена и типы символов,
а также список встроенных модулей совпадают
с эталонной сборкой Test03.

Список внешних модулей совпадает с нативной
сборкой Ubuntu 24.04.

Проверки заголовка uImage, CRC32 и SHA256
успешно пройдены.

Побайтовая идентичность бинарников не заявляется.
19 декабря 2026 года ядро, собранное через Docker,
успешно проверено на оригинальной Anbernic RG35XX.
Ядро нормально функционирует на реальном устройстве.

## 8. Дополнительная информация

Dockerfile использует Ubuntu 22.04.
Версии пакетов внутри образа могут изменяться
при обновлении репозиториев Ubuntu.

Нативная сборка без Docker также поддерживается:

    ./install-dependencies.sh
    ./build-wsl.sh
