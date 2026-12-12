# GLES2 • 640×480

The launcher passes LD_LIBRARY_PATH after powervr-run. The system owns framebuffer setup. Test12 keeps draw order, alpha blending and geometry. Client arrays point to the staging vector, and larger batches rebind attributes after storage growth. VBO mode uploads each batch. See [measurements](BENCHMARKS.md).

Сравнивайте режимы по Vertex12 в журнале и одинаковому сохранению. Результат Mesa проверяет передачу вершин на синтетической сцене. Реальную скорость проверяли на PowerVR. Режим VBO сохранён для контрольных запусков.
