# 014-GPU-Test11 · Диагностика

[Оглавление](../README-RU.md) · Основа [013](../013-GPU-Test10/README-RU.md)

Профилирование выявило дорогую отрисовку и задержки звука. В одном кадре из 430 мс на декодирование ушло 379 мс.

[patches/013-to-014.patch](patches/013-to-014.patch) · [Manifest](manifest.json)

`./scripts/restore-version.sh 014`

[CSV](benchmarks/results.csv) · [Методика / Method](../docs/BENCHMARKS.md)
