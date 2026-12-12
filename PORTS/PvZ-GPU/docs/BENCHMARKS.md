# RG35XX • Test12 • 3-7

| Mode | Frames | FPS | Draw ms | Swap ms | Batches/frame | Rigs/frame | Frames >50 ms |
|---|---:|---:|---:|---:|---:|---:|---:|
| Client arrays | 448 | 29.71 | 15.75 | 11.15 | 298.67 | 72.04 | 0 |
| VBO | 295 | 19.58 | 33.79 | 8.44 | 297.71 | 72.42 | 26 |

Сопоставлены три пятисекундных окна на режим. Конец последнего окна по System12 ms равен 90944 в run.log и 96352 в run3.log. Разница FPS около 52% относится к этим участкам. Пользователь не заметил субъективной разницы. Отдельные задержки при загрузке звуков сохранились. Прямая загрузка GPU не измерялась.

The table uses matched intervals. Per-stage CSVs instead summarize the entire run. all_samples includes every FPS report. samples counts windows labelled playing. FPS uses frame counts and rounded mean_ms. Frame timing fields require Test11 or later. Blanks mean unavailable. Peak RSS, peak texture estimates, failed atlas restores and maximum PCM payload span all scenes. Missing exit code does not establish a crash. Raw logs remain in the private archive.

Reproduce the CSV with python3 scripts/analyze-log.py run.log run3.log. Retain each log before restarting. Use the same save, CPU frequency, 1x speed and 64 MiB ZRAM. For the alternate path put an empty use-vbo file beside launch.sh before launch. Remove it to return to client arrays.
