# RG35XX Firmware Image Tools

[Русский](#русский) | [English](#english)

## Русский

Набор инструментов для распаковки, модификации и обратной сборки образов прошивок оригинальной Anbernic RG35XX (2022), а также создания исходного GPT-образа GarlicOS Enhanced PowerVR. Скрипты выполняются на компьютере под Linux (Ubuntu 24.04 LTS / WSL 2), а не на консоли. Поддержка RG35XX 2024, Plus, H, SP, Pro и других устройств не заявлена.

### 1. Установка зависимостей (Ubuntu 24.04 LTS / WSL 2)

В PowerShell Windows проверьте, что дистрибутив работает в WSL 2:

```powershell
wsl --list --verbose
```

Если Ubuntu ещё не установлена, её можно установить командой `wsl --install -d Ubuntu-24.04` (при необходимости перезагрузить Windows). В Ubuntu выполните:

```bash
sudo apt update
sudo apt install -y bash coreutils findutils grep sed diffutils gzip \
    util-linux mount fdisk gdisk dosfstools e2fsprogs \
    rsync cpio python3 u-boot-tools
```

Дополнительно для работы с репозиторием и ZIP-архивами: `sudo apt install -y git unzip`.

| Пакет | Назначение |
| --- | --- |
| `bash`, `coreutils`, `findutils`, `grep`, `sed`, `diffutils`, `gzip` | Оболочка, операции с файлами, контрольные суммы, сравнение, сжатие |
| `util-linux`, `mount`, `fdisk` | Loop-устройства, монтирование, `blkid`, `lsblk`, `mkswap`, `sfdisk`, `fdisk` |
| `gdisk` | `sgdisk` — создание и проверка GPT |
| `dosfstools` | `mkfs.fat`, `fsck.fat` — создание и проверка FAT |
| `e2fsprogs` | `mkfs.ext4`, `e2fsck`, `tune2fs` — работа с EXT |
| `rsync` | Копирование данных, сохранение метаданных Linux, проверка содержимого |
| `cpio`, `python3`, `u-boot-tools` | CPIO, пересборка legacy U-Boot ramdisk и контроль CRC, `dumpimage` |

Для первых двух скриптов `gdisk` и `u-boot-tools` не обязательны; общий список покрывает все три. Python использует стандартную библиотеку; pip, ARM SDK и кросс-компилятор не требуются.

Проверьте доступность loop-устройств:

```bash
sudo losetup -f
```

Команда должна вернуть путь вида `/dev/loop0` (номер может отличаться). Требуется ядро Linux с поддержкой loop, таблиц разделов, FAT и EXT; установка пакетов сама по себе не добавляет недостающие возможности ядра. При проблемах в WSL проверьте версию WSL и ядра, при необходимости обновите WSL через `wsl --update` в PowerShell.

### 2. Подготовка рабочего каталога

Храните рабочие каталоги и промежуточные образы внутри файловой системы Linux (например, `~/RG35XX/RG35XX-FirmWare`), а не на `/mnt/c` или `/mnt/d`: необходимо сохранять владельцев, права, символические и жёсткие ссылки, специальные файлы, ACL и xattr. Готовый IMG можно затем скопировать в Windows.

```bash
mkdir -p ~/RG35XX/RG35XX-FirmWare
cd ~/RG35XX/RG35XX-FirmWare
cp ~/RG35XX/git/GarlicOS-Enhanced-PowerVR/TOOLS/Firmware-Image-Tools/*.sh .
chmod +x unpack-rg35xx.sh pack-rg35xx.sh pack-garlicos-enhanced.sh
```

Примеры ниже предполагают, что исходные IMG уже находятся в этом каталоге. Используйте только доверенные образы и рабочие каталоги: скрипты запускаются с правами root, монтируют файловые системы и распаковывают архивы. Не передавайте им физические диски или карты памяти. Оставьте резервную копию исходника, закройте приложения, работающие с рабочими файлами, и обеспечьте несколько объёмов исходного IMG свободного места (шаблон, распакованные данные, новый образ и временные файлы). В WSL учитывайте также свободное место на диске Windows, где расположен виртуальный диск WSL.

### 3. Распаковка — `unpack-rg35xx.sh`

```bash
sudo bash ./unpack-rg35xx.sh firmware.img firmware-work
```

Первый аргумент — существующий файл IMG, второй — новый, ещё не существующий каталог (его родительский каталог должен существовать).

Скрипт копирует оригинальный образ в `template.img` (sparse-копия, reflink при наличии), задаёт ему режим 0444, записывает SHA-256 и описание таблицы разделов. Подключает шаблон через read-only loop-устройство с обнаружением разделов, извлекает FAT и EXT2/3/4, не воспроизводя журнал EXT3/4. Остальные разделы (например, SWAP) не распаковываются, но остаются в шаблоне. Вложенные файловые системы EXT и legacy U-Boot ramdisk (несжатый или gzip, CPIO newc/crc) распаковываются отдельно. Проверяются размер и CRC заголовка/данных ramdisk. Поддерживается не более одного вложенного rootfs и одного ramdisk.

Распознаваемые пути внутри разделов:

- `rootfs.img` — Native;
- `CFW/rootfs.img` — GarlicOS;
- `boot/batocera` — Koriki/Batocera (EXT, не SquashFS);
- `ramdisk.img` — legacy U-Boot, в корне раздела.

Пример структуры (реальные номера и наличие каталогов зависят от образа):

```text
firmware-work/
├── template.img
├── template.sha256
├── layout.sfdisk
├── layout.txt
├── partitions.tsv
├── nested.tsv
├── READY
├── partitions/
│   ├── p1/
│   └── p4/
├── rootfs/       # только при наличии вложенного rootfs
└── ramdisk/      # только при наличии поддерживаемого ramdisk
```

`partitions.tsv` содержит номер, тип файловой системы и способ обработки; `nested.tsv` — тип и относительный путь вложенного образа. `READY` со значением `RG35XX-WORKSPACE-1` создаётся после успешной распаковки. При ошибке рабочий каталог может остаться неполным: не используйте его для сборки, распакуйте исходник в новый каталог.

### 4. Редактирование прошивки

Изменяйте `partitions/pN/` для обычных файлов разделов, `rootfs/` для вложенной корневой файловой системы и `ramdisk/` для initramfs. В GarlicOS Enhanced с отдельным разделом SYSTEM (EXT4) системные файлы будут непосредственно в `partitions/p2/`, а не в `rootfs/`, если вложенной системы нет. Например, для Enhanced с разделами BOOT/SYSTEM/SWAP/DATA:

| Путь | Содержимое |
| --- | --- |
| `partitions/p1/` | BOOT, ядро, DTB, исходный файл ramdisk |
| `partitions/p2/` | SYSTEM — корневая файловая система Linux |
| `ramdisk/` | Распакованный initramfs |
| `partitions/p4/CFW/` | Оболочка, RetroArch, приложения, настройки |

Вложенные образы из `nested.tsv` пересобираются на основании соответствующих распакованных каталогов; не заменяйте их бинарники вручную в `partitions/`. Не удаляйте `template.img`, контрольную сумму, TSV и `READY`. Не изменяйте вручную шаблон и служебные метаданные. Для системных файлов используйте `sudo` там, где это необходимо; не применяйте рекурсивные `chmod`/`chown` к rootfs.

### 5. Обратная сборка — `pack-rg35xx.sh`

```bash
sudo bash ./pack-rg35xx.sh firmware-work firmware-modified.img
```

Выходной файл не должен существовать и должен находиться за пределами рабочего каталога. Скрипт проверяет `READY` и SHA-256 шаблона, пересобирает вложенный rootfs в копии оригинальной файловой системы того же размера и формата, формирует новый ramdisk с сохранением полей загрузочного заголовка и обновлением CRC. Клонирует `template.img`, обновляет распаковываемые разделы с помощью `rsync --delete` (удалённые из рабочего каталога файлы удаляются и из нового образа). Необрабатываемые разделы и загрузочные данные вне разделов сохраняются. Выполняет проверки FAT/EXT до и после изменения, сравнивает нормализованные таблицы разделов и размер IMG. Готовый файл публикуется без намеренной перезаписи существующего файла, выводится SHA-256.

Размеры разделов не меняются. Если новые файлы не помещаются, сборка завершится ошибкой. Скрипт не создаёт маркер авторасширения автоматически: содержимое BOOT берётся из рабочей копии. Он не меняет MBR на GPT, не собирает ядро и не прошивает карту. Для регулярной модификации уже готового GarlicOS Enhanced используйте именно эту пару скриптов.

### 6. Первоначальная сборка GPT — `pack-garlicos-enhanced.sh`

Специализированный инструмент создания исходного образа проекта. **Это не автоматический сборщик GarlicOS Enhanced из двух оригинальных прошивок.** Он ожидает уже подготовленные вручную компоненты системы, ядро, оболочку, RetroArch, initramfs и инструменты авторасширения. Скрипт не выполняет слияние исходных прошивок, компиляцию или установку PowerVR.

Пути определяются относительно самого файла скрипта, а не текущего каталога:

```text
RG35XX-FirmWare/
├── pack-garlicos-enhanced.sh
├── Native-v0.3-RC2.img
├── batocera-rg35xx-rg35xx--20240105.img
└── GarlicOS-Enhanced/
    ├── ramdisk/
    ├── rootfs/
    └── partitions/
        ├── p1/
        └── p4/
```

В `partitions/p1/` должны быть `uImage`, `kernel.dtb`, `uEnv.txt`, `ramdisk.img`, `native-autoresize-tools.tar.gz`, `modules/gpio_keys_polled.ko`, `modules/atc260x_cap_gauge.ko`. Не допускаются `boot/batocera`, `boot/autoresize`, `autoresize.in-progress`. FAT-каталоги p1/p4 могут содержать только обычные файлы и каталоги.

В `ramdisk/` необходимы `init`, `bin/busybox`, `cfw.sh`, `shutdown.sh`, `autoresize.sh`, `resize-layout.conf`; в `rootfs/` — `usr/sbin/garlicos-session`; в `partitions/p4/` — `CFW/main`, `CFW/start`, `CFW/retroarch/retroarch.bin`. Это минимальный перечень проверяемых файлов, а не полный состав рабочей прошивки.

Проверяются SHA-256 первых 8 МиБ обоих донорских IMG (не всего файла); требуются именно проверенные ревизии:

| Донор | SHA-256 первых 8 МиБ |
| --- | --- |
| Native | `d53246512091e81a526c5476cd508fe43581dbb732dbe5d1fd0cfb0505f65c44` |
| Koriki/Batocera | `a32750c77865fd79d0631ba053c39cd6094c9142c207efe44e5dcbb8418a0eae` |

Проверка вручную: `head -c 8388608 Native-v0.3-RC2.img | sha256sum` (аналогично для Koriki). Загрузочный код копируется только из Native (байты 0–439 и LBA 34–16383); Koriki используется для проверки соответствия донорского префикса, его содержимое напрямую не копируется в новый IMG.

```bash
sudo bash ./pack-garlicos-enhanced.sh GarlicOS-Enhanced-1.4.9-0.1.img
```

Без аргумента создаётся `GarlicOS-Enhanced-1.4.9-0.1.img` рядом со скриптом. Номер версии в имени — только имя выходного файла. Родитель выходного файла должен существовать; перезапись запрещена.

Фиксированная геометрия нового GPT (сектор 512 байт):

| Раздел | ФС | Начальный LBA | Секторы | Размер |
| --- | --- | ---: | ---: | ---: |
| p1 BOOT | FAT32 | 16384 | 524288 | 256 МиБ |
| p2 SYSTEM | EXT4 | 540672 | 2621440 | 1280 МиБ |
| p3 SWAP | swap | 3162112 | 1048576 | 512 МиБ |
| p4 DATA | FAT32 | 4210688 | 2097152 | 1024 МиБ |

Полный образ: 6 309 888 секторов (3 230 662 656 байт; 3081 МиБ), включая загрузочную область и резерв в конце. В `resize-layout.conf` должны совпасть значения `SECTOR_SIZE`, `P1_START`, `P1_SIZE`, …, `P4_START`, `P4_SIZE` и порядок строк с генерируемым конфигом (пустые строки и комментарии игнорируются).

Этапы сборки:

1. Проверка исходных компонентов и геометрии; упаковка ramdisk в CPIO newc + gzip с обновлением U-Boot CRC и проверкой через `dumpimage`.
2. Создание GPT, перенос проверенного загрузочного кода Native без перезаписи GPT, проверка размеров, типов и имён разделов.
3. Создание FAT32, SWAP и EXT4 с явно заданным набором возможностей для старого ядра (без `64bit`, `metadata_csum`, `orphan_file`).
4. Заполнение BOOT новым ramdisk и создание маркера `autoresize` только в новом IMG; заполнение SYSTEM из `rootfs/`, DATA из `partitions/p4/`. Создание `Roms`, `BIOS`, `Screenshots` и каталогов профиля `Saves/CurrentProfile`.
5. Проверка копирования, FAT/EXT, соответствия FAT BPB геометрии GPT, SWAP, размеров и загрузочной области. Отсоединение loop и публикация завершённого образа через жёсткую ссылку без перезаписи; SHA-256.

Авторасширение DATA при первом запуске зависит от корректности встроенных `autoresize.sh` и сопутствующих компонентов: скрипт только подготавливает образ и маркер. Эта геометрия и требования относятся к данной исторической версии скрипта, не обязательно к более поздним версиям прошивки.

### 7. Проверка и безопасность

```bash
bash -n unpack-rg35xx.sh
bash -n pack-rg35xx.sh
bash -n pack-garlicos-enhanced.sh
sha256sum firmware-modified.img
fdisk -l firmware-modified.img
sudo losetup -a
```

Скрипты используют строгий режим Bash и очистку временных mount/loop при обычном завершении и обработанных ошибках. При занятой точке монтирования очистка может остановиться; изучите сообщение об ошибке, проверьте `findmnt` и `sudo losetup -a`, освободите только соответствующую точку/устройство. Не используйте `losetup -D` или массовое размонтирование. При аварийном завершении WSL/Windows временные файлы могут остаться. Исходные образы не должны изменяться в нормальном сценарии, но это не заменяет резервную копию. Проверки IMG не гарантируют загрузку устройства: проверяйте новый образ на отдельной карте памяти.

Донорские IMG, рабочие каталоги и собранные прошивки в этот каталог инструментов не входят. Их следует хранить отдельно от Git. В данном наборе три исходных скрипта сохранены без изменений; проверен синтаксис, повторная сборка и загрузка на устройстве в рамках подготовки этой документации не выполнялись.

## English

A toolset for extracting, modifying and repacking firmware images for the original Anbernic RG35XX (2022), and for creating the initial GarlicOS Enhanced PowerVR GPT image. These scripts run on a Linux host (Ubuntu 24.04 LTS / WSL 2), not on the handheld. Support for RG35XX 2024, Plus, H, SP, Pro and other devices is not claimed.

### 1. Install dependencies (Ubuntu 24.04 LTS / WSL 2)

In Windows PowerShell, verify that the distribution uses WSL 2:

```powershell
wsl --list --verbose
```

If Ubuntu is not installed yet, run `wsl --install -d Ubuntu-24.04` (restart Windows if required). In Ubuntu, run:

```bash
sudo apt update
sudo apt install -y bash coreutils findutils grep sed diffutils gzip \
    util-linux mount fdisk gdisk dosfstools e2fsprogs \
    rsync cpio python3 u-boot-tools
```

Optionally, for repository and ZIP archive operations: `sudo apt install -y git unzip`.

| Package | Purpose |
| --- | --- |
| `bash`, `coreutils`, `findutils`, `grep`, `sed`, `diffutils`, `gzip` | Shell, file operations, checksums, comparison, compression |
| `util-linux`, `mount`, `fdisk` | Loop devices, mounting, `blkid`, `lsblk`, `mkswap`, `sfdisk`, `fdisk` |
| `gdisk` | `sgdisk` — GPT creation and verification |
| `dosfstools` | `mkfs.fat`, `fsck.fat` — FAT creation and verification |
| `e2fsprogs` | `mkfs.ext4`, `e2fsck`, `tune2fs` — EXT filesystem utilities |
| `rsync` | File copying, Linux metadata preservation, content checks |
| `cpio`, `python3`, `u-boot-tools` | CPIO, legacy U-Boot ramdisk rebuilding and CRC validation, `dumpimage` |

The first two scripts do not require `gdisk` or `u-boot-tools`; the combined list covers all three. Python uses its standard library. No pip packages, ARM SDK or cross-compiler are required.

Check loop device availability:

```bash
sudo losetup -f
```

This should return a path such as `/dev/loop0` (the number may differ). A Linux kernel supporting loop devices, partition tables, FAT and EXT filesystems is required; installing packages alone cannot supply missing kernel capabilities. If WSL fails, check the WSL and kernel versions and update WSL using `wsl --update` in PowerShell if necessary.

### 2. Prepare the working directory

Keep workspaces and intermediate images on the Linux filesystem (for example, `~/RG35XX/RG35XX-FirmWare`), not on `/mnt/c` or `/mnt/d`, to preserve ownership, permissions, symbolic and hard links, special files, ACLs and extended attributes. The finished IMG can be copied to Windows afterwards.

```bash
mkdir -p ~/RG35XX/RG35XX-FirmWare
cd ~/RG35XX/RG35XX-FirmWare
cp ~/RG35XX/git/GarlicOS-Enhanced-PowerVR/TOOLS/Firmware-Image-Tools/*.sh .
chmod +x unpack-rg35xx.sh pack-rg35xx.sh pack-garlicos-enhanced.sh
```

The following examples assume the source IMG files are already present in this directory. Use only trusted images and workspaces: the scripts run as root, mount filesystems and extract archives. Do not pass physical disks or SD cards to the scripts. Keep an independent backup, close programs accessing the workspace and allow several times the source IMG size in free disk space (template, extracted files, new image and temporary files). Under WSL, also check free space on the Windows drive containing the WSL virtual disk.

### 3. Extract an image — `unpack-rg35xx.sh`

```bash
sudo bash ./unpack-rg35xx.sh firmware.img firmware-work
```

The first argument is an existing IMG file, the second is a new, non-existing workspace directory (its parent must exist).

The script copies the original image to `template.img` (sparse copy, reflink when available), sets mode 0444, records its SHA-256 and partition layout. It attaches the template to a read-only loop device with partition scanning, extracts FAT and EXT2/3/4 filesystems and prevents EXT3/4 journal replay. Other partitions (e.g. SWAP) are not extracted but remain in the template. Nested EXT filesystems and legacy U-Boot ramdisks (uncompressed or gzip, CPIO newc/crc) are extracted separately. Ramdisk payload size and header/data CRCs are validated. At most one nested rootfs and one ramdisk are supported.

Recognized paths inside partitions:

- `rootfs.img` — Native;
- `CFW/rootfs.img` — GarlicOS;
- `boot/batocera` — Koriki/Batocera (EXT, not SquashFS);
- `ramdisk.img` — legacy U-Boot, at the partition root.

Example workspace layout (partition numbers and directory availability depend on the image):

```text
firmware-work/
├── template.img
├── template.sha256
├── layout.sfdisk
├── layout.txt
├── partitions.tsv
├── nested.tsv
├── READY
├── partitions/
│   ├── p1/
│   └── p4/
├── rootfs/       # only if a nested rootfs exists
└── ramdisk/      # only if a supported ramdisk exists
```

`partitions.tsv` records partition number, filesystem and processing mode; `nested.tsv` records nested image type and relative path. The `READY` marker containing `RG35XX-WORKSPACE-1` is created after successful extraction. A failed extraction may leave an incomplete workspace: do not use it to build an image; extract the original again into a new directory.

### 4. Edit the firmware

Modify `partitions/pN/` for regular partition files, `rootfs/` for a nested root filesystem, and `ramdisk/` for the initramfs. For GarlicOS Enhanced with a separate EXT4 SYSTEM partition, system files are directly under `partitions/p2/`, not `rootfs/`, if there is no nested filesystem. For example, on Enhanced with BOOT/SYSTEM/SWAP/DATA partitions:

| Path | Contents |
| --- | --- |
| `partitions/p1/` | BOOT, kernel, DTB, original ramdisk file |
| `partitions/p2/` | SYSTEM — Linux root filesystem |
| `ramdisk/` | Extracted initramfs |
| `partitions/p4/CFW/` | Frontend, RetroArch, apps, settings |

Nested images listed in `nested.tsv` are rebuilt from their extracted directories; do not manually replace their binaries in `partitions/`. Keep `template.img`, its checksum, TSV files and `READY`. Do not manually modify the template or its metadata. Use `sudo` for system files where necessary; do not recursively change ownership or permissions of the root filesystem.

### 5. Repack an image — `pack-rg35xx.sh`

```bash
sudo bash ./pack-rg35xx.sh firmware-work firmware-modified.img
```

The output must not exist and must be outside the workspace. The script checks `READY` and the template SHA-256, rebuilds the nested rootfs in a copy of its original filesystem with the same size and format, and generates a new ramdisk preserving boot header fields and updating CRCs. It clones `template.img`, updates extractable partitions using `rsync --delete` (files removed from the workspace are removed from the new image). Unprocessed partitions and boot data outside partitions are preserved. It checks FAT/EXT before and after modification, compares normalized partition tables and IMG size. The completed file is published without intentionally overwriting an existing file, and its SHA-256 is printed.

Partition sizes do not change. If new files do not fit, the build fails. The script does not automatically create a first-boot resize marker: BOOT contents are taken from the workspace. It does not convert MBR to GPT, compile the kernel or flash an SD card. Use this pair of scripts for regular modifications of existing GarlicOS Enhanced images.

### 6. Initial GPT image creation — `pack-garlicos-enhanced.sh`

A specialized tool for creating the project's initial image. **This is not an automated builder that produces GarlicOS Enhanced from two stock firmwares.** It expects manually prepared system components, kernel, frontend, RetroArch, initramfs and resize tools. It does not merge donor firmwares, compile source code or install PowerVR.

Paths are resolved relative to the script file, not the current working directory:

```text
RG35XX-FirmWare/
├── pack-garlicos-enhanced.sh
├── Native-v0.3-RC2.img
├── batocera-rg35xx-rg35xx--20240105.img
└── GarlicOS-Enhanced/
    ├── ramdisk/
    ├── rootfs/
    └── partitions/
        ├── p1/
        └── p4/
```

`partitions/p1/` must contain `uImage`, `kernel.dtb`, `uEnv.txt`, `ramdisk.img`, `native-autoresize-tools.tar.gz`, `modules/gpio_keys_polled.ko`, `modules/atc260x_cap_gauge.ko`. `boot/batocera`, `boot/autoresize` and `autoresize.in-progress` must be absent. FAT directories p1/p4 may contain only regular files and directories.

`ramdisk/` must contain `init`, `bin/busybox`, `cfw.sh`, `shutdown.sh`, `autoresize.sh`, `resize-layout.conf`; `rootfs/` must contain `usr/sbin/garlicos-session`; `partitions/p4/` must contain `CFW/main`, `CFW/start`, `CFW/retroarch/retroarch.bin`. This is the minimum list checked by the script, not the complete contents of a working firmware.

The SHA-256 hashes of the first 8 MiB of both donor images (not the entire files) are verified; the audited revisions are required:

| Donor | SHA-256 of the first 8 MiB |
| --- | --- |
| Native | `d53246512091e81a526c5476cd508fe43581dbb732dbe5d1fd0cfb0505f65c44` |
| Koriki/Batocera | `a32750c77865fd79d0631ba053c39cd6094c9142c207efe44e5dcbb8418a0eae` |

Manual check: `head -c 8388608 Native-v0.3-RC2.img | sha256sum` (repeat for Koriki). Boot code is copied only from Native (bytes 0–439 and LBA 34–16383); Koriki is used to validate the donor prefix and its contents are not directly copied to the new IMG.

```bash
sudo bash ./pack-garlicos-enhanced.sh GarlicOS-Enhanced-1.4.9-0.1.img
```

Without an argument, `GarlicOS-Enhanced-1.4.9-0.1.img` is created next to the script. The version in the filename is only the output filename. The output parent directory must exist; overwriting is prohibited.

Fixed geometry of the new GPT (512-byte sectors):

| Partition | Filesystem | Start LBA | Sectors | Size |
| --- | --- | ---: | ---: | ---: |
| p1 BOOT | FAT32 | 16384 | 524288 | 256 MiB |
| p2 SYSTEM | EXT4 | 540672 | 2621440 | 1280 MiB |
| p3 SWAP | swap | 3162112 | 1048576 | 512 MiB |
| p4 DATA | FAT32 | 4210688 | 2097152 | 1024 MiB |

Total image: 6,309,888 sectors (3,230,662,656 bytes; 3081 MiB), including the boot area and trailing reserve. The `resize-layout.conf` values `SECTOR_SIZE`, `P1_START`, `P1_SIZE`, …, `P4_START`, `P4_SIZE` and line order must match the generated configuration (blank lines and comments are ignored).

Build stages:

1. Validate components and geometry; pack the ramdisk into CPIO newc + gzip, update U-Boot CRCs and inspect it with `dumpimage`.
2. Create a GPT, copy the verified Native boot code without overwriting the GPT, verify partition sizes, types and names.
3. Create FAT32, SWAP and EXT4 with an explicit feature set compatible with the older kernel (without `64bit`, `metadata_csum`, `orphan_file`).
4. Populate BOOT with the new ramdisk and create the `autoresize` marker only in the new IMG; populate SYSTEM from `rootfs/` and DATA from `partitions/p4/`. Create `Roms`, `BIOS`, `Screenshots` and `Saves/CurrentProfile` subdirectories.
5. Verify copied files, FAT/EXT, FAT BPB versus GPT geometry, SWAP, image size and boot area. Detach the loop device, publish the completed image using a hard link without overwriting, and print SHA-256.

First-boot DATA expansion depends on the correct operation of the embedded `autoresize.sh` and related components: the script only prepares the image and marker. This geometry and these requirements describe this historical version of the script, not necessarily later firmware versions.

### 7. Verification and safety

```bash
bash -n unpack-rg35xx.sh
bash -n pack-rg35xx.sh
bash -n pack-garlicos-enhanced.sh
sha256sum firmware-modified.img
fdisk -l firmware-modified.img
sudo losetup -a
```

The scripts use Bash strict mode and clean up temporary mounts and loop devices on normal completion and handled errors. If a mount is busy, cleanup may stop; inspect the error, `findmnt` and `sudo losetup -a`, then release only the corresponding mount/device. Do not use `losetup -D` or mass unmounting. An abrupt WSL/Windows shutdown may leave temporary files. Source images should remain unchanged in normal operation, but this is not a substitute for a backup. Image verification does not guarantee that the device will boot: test new images on a separate SD card.

Donor IMG files, workspaces and built firmware are not included in this toolset and should be kept outside Git. The three original scripts are preserved without changes; Bash syntax has been checked, but image rebuilding and on-device boot tests were not repeated as part of preparing this documentation.
