# PvZ-GPU · History / История

001 → 002 → 004 → 005 → 008 → 009 → 010 → 011 → 012 → 013 → 014 → 015 → 016

001 → 003 · 005 → 006 · 005 → 007 (experimental branches / отдельные эксперименты)

## 001-CPU-1.0.2

GarlicOS 1.4.9, uClibc, 640×480, NEON. Preserves the 1.0.2 almanac fixes and Miyoo source archive.

GarlicOS 1.4.9, uClibc, 640×480, NEON. Сохранены исправления альманаха 1.0.2 и исходный архив Miyoo.

## 002-GPU-Initial

First working GLES2 port. Heavy scenes ran with 64 MiB ZRAM. Seed icons could be corrupted.

Первый рабочий порт GLES2. Тяжёлые сцены запускались с ZRAM 64 МиБ. Часть пиктограмм повреждалась.

## 003-GPU-Diagnostic

32-bit atlases, full updates, LOW_MEMORY disabled. Early diagnostics could hang the console. Return to 002.

32-битные атласы, полные обновления, LOW_MEMORY отключён. Ранние диагностики сопровождались зависаниями. Вернулись к 002.

## 004-GPU-Test01

Restored the first GPU path and added frame, texture, purge and recovery counters.

Вернули первую GPU-версию. Добавили счётчики кадров, текстур, освобождения и восстановления пикселей.

## 005-GPU-Test02

Retaining ARGB4444 CPU buffers fixed seed and almanac icons. Higher memory cost motivated 008.

Хранение ARGB4444 на CPU исправило карточки и альманах. Для снижения расхода памяти перешли к 008.

## 006-GPU-Test03

Updating attachments every tick did not restore missing heads in the old save. Excluded from 008.

Обновление дочерних анимаций на каждом такте не вернуло головы в старом сохранении. В 008 не вошло.

## 007-GPU-Test04

Only zombies entered the matrix prepass. Replanting and resaving also worked on Test02. Cause unresolved.

Предрасчёт матриц оставили зомби. Пересадка с повторным сохранением помогала и в Test02. Причина дефекта не доказана.

## 008-GPU-Test05

Released CPU atlas pixels after upload and restored in strips as ARGB4444. Card rendering held up in hardware tests.

Вернули освобождение CPU-копий атласов и восстановление полосами в ARGB4444. Карточки прошли проверку на приставке.

## 009-GPU-Test06

Tracked texture formats and memory. ADB and MTP dropped on a second level entry. Cause unknown.

Учёт форматов текстур и памяти. Повторный вход сопровождался потерей ADB и MTP. Причина не установлена.

## 010-GPU-Test07

Separated resource groups, PCM and kernel samples. Test run retained ADB.

Разделили группы ресурсов, PCM и сообщения ядра. При проверке ADB сохранился.

## 011-GPU-Test08

Load the second music player only for Moongrains. Use 2-1 for testing, since 4-1 uses the fog theme.

Второй проигрыватель загружается по требованию для Moongrains. Проверять на 2-1. На 4-1 звучит тема тумана.

## 012-GPU-Test09

Two players share 198 samples in patched libopenmpt. The second allocation measured about 4.62 MiB on 2-1.

Два проигрывателя разделяют 198 семплов в локальной libopenmpt. Второй занял около 4,62 МиБ по аллокатору на 2-1.

## 013-GPU-Test10

12 MiB soft LRU target for decoded effects. Keep referenced buffers. Removed the 65 MiB log warning.

Мягкий лимит LRU для эффектов 12 МиБ. Занятые буферы защищены. Убрано предупреждение RSS 65 МиБ.

## 014-GPU-Test11

Frame timing isolated draw cost and synchronous decoding spikes. One 430 ms frame spent 379 ms decoding.

Профилирование выявило дорогую отрисовку и задержки звука. В одном кадре из 430 мс на декодирование ушло 379 мс.

## 015-GPU-Test12

Client arrays by default. The use-vbo marker restores the original path. Matched 3-7 samples reached 29.71 vs 19.58 FPS.

По умолчанию Client Arrays. Маркер use-vbo возвращает VBO. На сопоставимых участках 3-7 получено 29,71 против 19,58 FPS.


## 016-GPU-Game-2.1.16

PlantsVsZombies GPU • Test12 client arrays, profiling removed. Первая игровая сборка без диагностических журналов. Test12 сохранена для замеров.

## 017 GPU Test13

015 → 017. Experimental GLES2 state cache. 016 remains the gameplay build.

Эксперимент с кешированием состояний GLES2 на базе Test12. Игровая версия 016 сохранена.

## 018 GPU Test14

017 → 018. Batch diagnostics only. Анализ размеров пакетов и изменений состояния GLES2.

## 019 GPU Test15

018 → 019. Adjacent batching, use-test14 selects immediate mode. Объединение соседних пакетов с переключением на режим Test14.

## 020 GPU Test16

019 → 020. SDL swap interval comparison and frame timing histograms. Сравнение интервалов 0 и 1 с сохранением пакетной отрисовки Test15.

RG35XX • Test16 — перед игровой сборкой проверить разрывы при начальной панораме уровня. Подробности в [020](../020-GPU-Test16/README-RU.md).

## 021 GPU Test17

020 → 021. On-demand PCM for four wave sounds. Маркер use-test16 возвращает OGG.

## 022 GPU Test18

021 → 022. Single on-demand bank. В sounds.pcm включены все 169 звуков.

## 023 GPU Test19

022 → 023. Removed the duplicate credits PCM. Песня титров сохранена в PAK.

## 024 GPU Test20

023 → 024. Automatic generation of sounds.pcm. Игра создаёт банк при первом запуске.

## 025 GPU Test21

024 → 025. Video configuration in config.ini. По умолчанию VSync=1, RenderWidth=640.

## 026-GPU-Game-2.1.26

025 → 026. Test21 gameplay build without profiling or log files. VSync on, 800×600 supplied, 640×480 fallback.
Игровая сборка Test21 без профилирования и журналов. VSync включена. В комплекте 800×600, без файла настроек 640×480.
