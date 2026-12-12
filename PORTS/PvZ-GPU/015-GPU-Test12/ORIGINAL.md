# PvZ GPU Test12 • RG35XX

## Проверка передачи вершин

При запуске через штатный скрипт выбран client. Драйвер GLES2 получает адреса позиций, цветов и UV в рабочем массиве игры. После увеличения массива адреса регистрируются заново. Порядок команд, текстуры, фильтрация и смешивание сохранены. Это эксперимент с передачей геометрии без изменения числа вызовов отрисовки. Драйвер может копировать данные внутри себя.

1. С установленной Test12 и закрытой игрой сохраните копию исходного save. Сравните один и тот же участок уровня 3-7 при 1x, одинаковой частоте CPU и ZRAM 64 МиБ.
2. Первый запуск без маркера. Проверьте Vertex12 mode=client в run.log. Сохраните журнал под именем client.log перед перезапуском.
3. Восстановите ту же копию save. Создайте пустой файл use-vbo без расширения рядом с launch.sh в Roms/PORTS/PlantsVsZombiesGPU-Test12. Проверьте Vertex12 mode=vbo и сохраните vbo.log. Для возврата удалите маркер.
4. Сравните draw, swap, FPS, over50 и over100 при близких batches_pf, binds_pf и rigs_pf. Отметьте артефакты на растениях, воде, снарядах и в альманахе.

## Vertex submission comparison

The launcher selects GLES2 client vertex arrays by default. An empty use-vbo file beside launch.sh selects the original Test11 dynamic buffer upload. Verify Vertex12 mode in run.log. Save each log before launching again. Compare matched saves, CPU clock, 1x speed and 64 MiB ZRAM. The fallback preserves the original GL command order. No driver changes are required.

Run python3 check-vertices.py on a Mesa EGL host with g++ and SDK headers. This standalone test compares pixels for both paths with alpha, UVs and vertex storage growth. Its framebuffer readback runs only in the external test. Hardware performance remains unverified.

Based on PvZ-GPU-Test11. ARGB4444 animation atlases release CPU pixels after successful GLES upload. On demand, the render thread reads texture pieces in strips and repacks them to ARGB4444. Other LOW_MEMORY paths remain enabled. For comparison, copy save from PlantsVsZombiesGPU-Test11 to PlantsVsZombiesGPU-Test12 with the game closed and replay level 3-7 with 64 MiB ZRAM.

atlas16_count and atlas16_bytes report live animation atlases and their theoretical pixel payload (excluding padding and allocator overhead). atlas16_recover counts calls to GLInterface::RecoverBits for these atlases per interval, including failed calls.

Строка Test12 в run.log записывается после завершения кадра примерно раз в пять секунд. FPS и mean_ms относятся к завершившемуся интервалу. textures — количество живых имён текстур движка. estimated_bytes — суммарная запрошенная ёмкость частей текстур по размерам и формату, включая округление, без внутренних расходов драйвера. Ошибки glTexImage2D и glTexSubImage2D учитываются отдельно, с последним кодом каждого типа за интервал. purge и recover — вызовы MemoryImage::PurgeBits и GLInterface::RecoverBits за интервал. При полной остановке вывода кадров новые строки не появляются.

Сборка: ./build-gpu.sh. Упаковка без коммерческих ресурсов: ./package-gpu.sh. Для личного архива передайте скрипту путь к своему CPU ready-to-play ZIP и абсолютный путь к выходному ZIP.

atlas16_cpu_bytes reports allocated CPU pixel payload. atlas16_purged counts actual releases and atlas16_failed counts unsuccessful restores per interval. Compare atlas16_bytes minus atlas16_cpu_bytes for logical savings. Test the almanac, seed packets and a saved game.

## Memory12

The second line of each five-second sample reports the scene and Linux process memory from /proc/self/status in KiB. Zero can also mean an unavailable field. Scene is sampled at report time. almanac_exits and level_exits count dialog closures and board teardown requests in this interval.

ordinary_bytes, plant_bytes and zombie_bytes represent live MemoryImage pixel payloads including indexed data and palettes. The two cache categories cover ReanimatorCache plant and zombie frames. Animation atlases are reported separately in atlas16_cpu_bytes. arena_bytes is the SpriteCachePool reservation, including arena_plant_used and arena_zombie_used. These are logical sizes, not additional amounts to add to RSS.

created and deleted count texture names per interval. Format entries are live count:estimated_bytes for engine TextureData, including padding. Recovery counters distinguish no_texture, wrong_thread, stale generation, invalid_atlas, file_format fallback, fbo_failed and read_failed. A file fallback may then produce reloaded, no_file, missing_file or size_mismatch. New blank images are excluded from no_texture.

Repeat menu, almanac, menu, level, menu twice. Stay at each step for at least ten seconds. Compare the final menu samples and keep run.log.

## Test12 — музыка

Первый экземпляр mainmusic.mo3 загружается для титульного экрана. Второй нужен для Moongrains, где мелодия и ударные имеют независимые позиции. До запуска ночной темы или продолжения ночного сохранения игра проверяет наличие второго экземпляра в карте микшера. Пауза сохраняет оба потока. Остановка темы освобождает второй через UnloadMusic. При ошибке загрузки играет основная партия, следующая попытка возможна при повторном запуске темы.

В run.log ищите Music09 id=1 (основная музыка), id=2 (ночная партия) и id=4 (титры). drums=load содержит время синхронной загрузки в миллисекундах, drums=release — изменение памяти аллокатора в байтах. Это общепроцессные оценки. System12, Groups12 и Memory12 выводятся каждые пять секунд. Периодическое чтение smaps отключено. Kernel12 сохраняет отфильтрованные сообщения ядра до и после запуска.

Проверка на приставке. Сравните меню и уровень 3-7 с Test11. На обычном ночном уровне 2-1 проверьте вступление, усиление музыки во время волны, паузу, продолжение сохранения, возврат в меню и повторный вход. Сохраните run.log до следующего запуска.

## Test12 music

The mixer map owns the independent night percussion stream. The main module stays available across tunes. Only Moongrains requests the second instance before starting playback or restoring a night save. Pausing retains both positions. Stopping the tune releases the second stream. Loading is synchronous and Music09 logs its duration. On a failed second load the main part remains audible and a later night start retries. Compare level 3-7 and a normal night stage with Test11. Check the wave transition, pause, saved-game resume, return to the menu and a second night entry. Keep run.log before relaunching.

## Test09 — общий банк семплов / shared sample bank

При первом открытии известного mainmusic.mo3 библиотека сохраняет декодированные семплы вместе с данными для интерполяции. При повторном открытии сверяет длину и FNV-1a 64, пропускает декодирование семплов и подключает общий банк. Каждый проигрыватель хранит свои паттерны, позиции, каналы и эффекты. После закрытия последнего проигрывателя банк освобождается. В run.log ожидаются Music09 bank=created и при входе на обычный ночной уровень Music09 bank=shared.

Only the known XM-in-MO3 track is eligible. The first player publishes a weak reference to the immutable PCM bank. Each live player owns a strong reference. The local libopenmpt takes precedence over the system copy. Test08 lazy percussion loading remains enabled.

## Test12 — кеш эффектов / sound effect cache

После завершения начальной загрузки игра раз в секунду проверяет превышение цели 12 МиБ. Сначала освобождается PCM давно не запрашивавшихся звуков. Имена, громкость и панорама сохраняются. Если все буферы заняты, кеш может временно превышать цель. При следующем запросе выгруженный звук декодируется снова. Удалено только старое предупреждение о RSS свыше 65 МиБ. Диагностика музыки сохраняет префикс Music09.

После сборки запустите `python3 check-cache.py` из каталога проекта для проверки в QEMU. На RG35XX сравните Test11 и Test12 при одинаковых сохранении и ZRAM. Проверьте повторные посадки, выстрелы, взрывы, паузу, выход в меню и повторный вход на 2-1. Сохраните run.log.

After startup the game thread trims idle PCM by least recent use at most once per second. The 12 MiB soft target allows temporary overflow while buffers are referenced. Playback settings and the Test09 music bank are unchanged. The old 65 MiB RSS warning is removed. Run `python3 check-cache.py` after building to exercise the ARM manager under QEMU with dummy audio.

Audio12 reports current limit and pcm_bytes in bytes and sounds as a count. Other fields reset every sample (about five seconds). reloads counts successful redecodes following eviction, evictions counts buffers dropped, freed_bytes counts PCM payload released, max_decode_ms is the longest successful decode including file access. Music09 remains the music log prefix.

## Test12 — время кадра / frame timing

Основа профилирования — Test10 с кешем PCM 12 МиБ и общим банком музыки Test09. Частоты и привязка потоков не менялись. Основной поток запрашивает CPU0, ComputeWorker и загрузчик — CPU1, аудиомикшер — CPU2. При 10 и более скелетах вне кеша Board передаёт часть работы ComputeWorker. При 6 и менее он отключается после 45 последовательных проверок. После своей части основной поток ждёт завершения второй.

Сравните один и тот же участок 3-7 на скорости 1x, затем переход на следующий уровень и повторный вход в 2-1. Для сравнения сохраните run.log до следующего запуска. Для проверки счётчиков и LRU после сборки запустите python3 check-perf.py и python3 check-cache.py.

Perf12 выводит длительность самого долгого интервала между возвратами из SDL_GL_SwapWindow и число интервалов дольше 50 и 100 мс. В Time12 первое число в каждой паре — среднее на показанный кадр, второе — значение именно в самом долгом кадре окна. Это время по часам основного потока, включая ожидания. Вложенные интервалы нельзя суммировать. Отдельного измерения времени работы GPU нет. Расчёт столкновений входит в обновление объектов.

Timing uses the presenting thread's monotonic wall clock. No GPU fences or readbacks are added. Each window covers about five seconds, excludes startup before the first swap and may include scene changes. The scene label is sampled at the end. Time12 values are milliseconds per frame on average / milliseconds during the single longest frame, not independent maxima. Unmeasured code and scheduling contribute to elapsed time.

- update covers LawnApp::UpdateFrames, including cache maintenance and game speed logic. plants, zombies and shots cover the corresponding Board update loops, including collision work inside them.
- draw covers WidgetManager::DrawScreen. rig_eval includes the main rig batch and worker_wait. waits counts dispatch joins, including immediate completions. rigs_pf counts eligible skeletons per presented frame.
- swap covers SDL_GL_SwapWindow wall time only. pace covers the explicit frame pacing wait. report covers the previous Test12 memory and FPS report excluding the two timing lines.
- decode covers main-thread sound decoding and file access. Audio12 includes other threads as well. images covers ResourceManager::DoLoadImage. sweep covers cache maintenance after the limit and timer checks.
- batches_pf and binds_pf count GLInterface draw calls and texture binds per frame. uploads counts texture image and subimage calls per window. worst_* counts refer to the same longest frame.
