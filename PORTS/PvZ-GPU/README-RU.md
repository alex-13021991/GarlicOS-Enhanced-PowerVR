# PvZ-GPU

Оригинальная RG35XX • GarlicOS Enhanced PowerVR. [English](README.md)

**Основная версия** [PlantsVsZombies GPU 2.1.16](BuildApp/PvZ-GPU-Game-2.1.16.zip). Распакуйте Roms на карту. Скопируйте свои main_mmp.pak и properties/ рядом с launch.sh в Roms/PORTS/PlantsVsZombies GPU. Переносите save/ при закрытой игре. CPU-база рассчитана на GarlicOS 1.4.9.

На оригинальной RG35XX подтверждена работа версии 2.1.16 без журналов. [Тестовые сохранения 2-1 и 3-7](save/PvZ_save.zip) упакованы отдельно. Закройте игру, сохраните резервную копию своего прогресса и перенесите папку `save` из выбранного уровня в `Roms/PORTS/PlantsVsZombies GPU/`.

[Build / Сборка](docs/BUILD.md) · [Benchmarks](docs/BENCHMARKS.md) · [History](CHANGELOG.md) · [Licenses](LICENSE)

| Этап | Основа | Статус | Решение |
|---|---|---|---|
| [001-CPU-1.0.2](001-CPU-1.0.2/README-RU.md) | — | База CPU | GarlicOS 1.4.9, uClibc, 640×480, NEON. Сохранены исправления альманаха 1.0.2 и исходный архив Miyoo. |
| [002-GPU-Initial](002-GPU-Initial/README-RU.md) | 001 | Историческая | Первый рабочий порт GLES2. Тяжёлые сцены запускались с ZRAM 64 МиБ. Часть пиктограмм повреждалась. |
| [003-GPU-Diagnostic](003-GPU-Diagnostic/README-RU.md) | 001 | Тупиковая | 32-битные атласы, полные обновления, LOW_MEMORY отключён. Ранние диагностики сопровождались зависаниями. Вернулись к 002. |
| [004-GPU-Test01](004-GPU-Test01/README-RU.md) | 002 | Диагностика | Вернули первую GPU-версию. Добавили счётчики кадров, текстур, освобождения и восстановления пикселей. |
| [005-GPU-Test02](005-GPU-Test02/README-RU.md) | 004 | Контрольная | Хранение ARGB4444 на CPU исправило карточки и альманах. Для снижения расхода памяти перешли к 008. |
| [006-GPU-Test03](006-GPU-Test03/README-RU.md) | 005 | Тупиковая | Обновление дочерних анимаций на каждом такте не вернуло головы в старом сохранении. В 008 не вошло. |
| [007-GPU-Test04](007-GPU-Test04/README-RU.md) | 005 | Тупиковая | Предрасчёт матриц оставили зомби. Пересадка с повторным сохранением помогала и в Test02. Причина дефекта не доказана. |
| [008-GPU-Test05](008-GPU-Test05/README-RU.md) | 005 | Принята | Вернули освобождение CPU-копий атласов и восстановление полосами в ARGB4444. Карточки прошли проверку на приставке. |
| [009-GPU-Test06](009-GPU-Test06/README-RU.md) | 008 | Диагностика | Учёт форматов текстур и памяти. Повторный вход сопровождался потерей ADB и MTP. Причина не установлена. |
| [010-GPU-Test07](010-GPU-Test07/README-RU.md) | 009 | Диагностика | Разделили группы ресурсов, PCM и сообщения ядра. При проверке ADB сохранился. |
| [011-GPU-Test08](011-GPU-Test08/README-RU.md) | 010 | Принята | Второй проигрыватель загружается по требованию для Moongrains. Проверять на 2-1. На 4-1 звучит тема тумана. |
| [012-GPU-Test09](012-GPU-Test09/README-RU.md) | 011 | Принята | Два проигрывателя разделяют 198 семплов в локальной libopenmpt. Второй занял около 4,62 МиБ по аллокатору на 2-1. |
| [013-GPU-Test10](013-GPU-Test10/README-RU.md) | 012 | Принята | Мягкий лимит LRU для эффектов 12 МиБ. Занятые буферы защищены. Убрано предупреждение RSS 65 МиБ. |
| [014-GPU-Test11](014-GPU-Test11/README-RU.md) | 013 | Диагностика | Профилирование выявило дорогую отрисовку и задержки звука. В одном кадре из 430 мс на декодирование ушло 379 мс. |
| [015-GPU-Test12](015-GPU-Test12/README-RU.md) | 014 | Профилирование | По умолчанию Client Arrays. Маркер use-vbo возвращает VBO. На сопоставимых участках 3-7 получено 29,71 против 19,58 FPS. |
| [016-GPU-Game-2.1.16](016-GPU-Game-2.1.16/README-RU.md) | 015 | Игровая | Первая игровая сборка на базе Test12. Client Arrays, без профилирования и журналов. |

This product includes portions of the PopCap Games Framework, © 2005-2009 PopCap Games, Inc. All rights reserved. (http://popcapframework.sourceforge.net/).

[Architecture](docs/ARCHITECTURE.md) · [GLES2](docs/GPU-RENDERER.md) · [Memory](docs/MEMORY-OPTIMIZATION.md) · [Audio](docs/AUDIO-OPTIMIZATION.md)
