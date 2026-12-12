#pragma once
#include <atomic>
// Zero outside the first-run bake. Only the UI thread touches the label.
inline std::atomic<int> pcmItem21{0};
