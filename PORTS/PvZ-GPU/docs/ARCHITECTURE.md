# RG35XX • Architecture / Архитектура

CPU 001 — GarlicOS 1.4.9, uClibc, softfp. GPU 002–016 — Enhanced PowerVR, glibc, hard-float. See the [original CPU notes](../001-CPU-1.0.2/docs/ARCHITECTURE.md) and [current GPU notes](../015-GPU-Test12/ORIGINAL.md). The two toolchains are not interchangeable.

Основной поток запрашивает CPU0, ComputeWorker и загрузчик — CPU1, микшер — CPU2. Профилировщик Test11 измеряет время между показами кадров. Время вложенных вызовов нельзя складывать. CPU3 остаётся кандидатом для отдельного эксперимента со звуком.

016 — игровая версия на основе 015. 017 — эксперимент на базе 015. 018 добавляет диагностику к 017. У нового эксперимента свой каталог и манифест. Сохраните исходный 015 до проверки на устройстве. Архивы в BuildApp предназначены для принятых этапов.
