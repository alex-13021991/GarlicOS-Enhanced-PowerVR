# Music and PCM

011 loads percussion on demand. 012 shares the decoded sample bank only for the known mainmusic.mo3. Each player keeps independent state. 013 evicts idle PCM by least recent use with a soft 12 MiB target. Referenced sounds stay resident.

Проверка музыки — обычный уровень 2-1, поскольку 4-1 использует другую композицию. Название Music09 сохранено. Повторная загрузка не объясняет все задержки. В Test11 долгие первые декодирования наблюдались и без вытеснения.
