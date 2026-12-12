#include "Test07Memory.h"
#include <cstdio>
#include <cstring>
#include <malloc.h>
#include <SDL.h>

namespace Test07 {
Group resourceGroup(const std::string& name)
{
    if (name == "DelayLoad_Almanac") return Almanac;
    if (name.find("DelayLoad_Background") == 0) return Background;
    if (name.find("DelayLoad_") == 0) return Delayed;
    return Shared;
}

unsigned heapUsage()
{
    const auto info = mallinfo();
    return info.uordblks + info.hblkhd;
}

void sample()
{
    const Uint32 start = SDL_GetTicks();
    unsigned freeRam = 0, available = 0, swap = 0, cma = 0, cached = 0, buffers = 0;
    if (FILE* file = std::fopen("/proc/meminfo", "r")) {
        char line[128];
        while (std::fgets(line, sizeof(line), file)) {
            if (std::sscanf(line, "MemFree: %u", &freeRam) == 1) continue;
            if (std::sscanf(line, "MemAvailable: %u", &available) == 1) continue;
            if (std::sscanf(line, "SwapFree: %u", &swap) == 1) continue;
            if (std::sscanf(line, "CmaFree: %u", &cma) == 1) continue;
            if (std::sscanf(line, "Cached: %u", &cached) == 1) continue;
            std::sscanf(line, "Buffers: %u", &buffers);
        }
        std::fclose(file);
    }
    const auto info = mallinfo();
    std::fprintf(stderr, "System12 ms=%u free_kib=%u available_kib=%u swap_free_kib=%u cma_free_kib=%u "
        "cached_kib=%u buffers_kib=%u heap_used=%u heap_free=%u heap_top=%u mapped=%u sounds=%u pcm_bytes=%u\n",
        start, freeRam, available, swap, cma, cached, buffers, unsigned(info.uordblks),
        unsigned(info.fordblks), unsigned(info.keepcost), unsigned(info.hblkhd), sounds.load(), soundBytes.load());
    std::fprintf(stderr, "Audio12 limit=%u sounds=%u pcm_bytes=%u reloads=%u evictions=%u freed_bytes=%u max_decode_ms=%u\n",
        pcmTarget, sounds.load(), soundBytes.load(), reloads.exchange(0), evictions.exchange(0),
        freedBytes.exchange(0), maxDecodeMs.exchange(0));
    const char* names[] = {"dynamic", "file", "background", "almanac", "delayed", "shared", "plant", "zombie", "atlas"};
    unsigned gpu = 0, paired = 0;
    std::fprintf(stderr, "Groups12");
    for (int i = 0; i < GroupCount; ++i) {
        const auto& group = usage[i];
        const unsigned size = group.gpu.load();
        const unsigned cpu = group.pairedCpu.load();
        gpu += size;
        paired += cpu;
        std::fprintf(stderr, " %s=%u:%u:%u", names[i], group.images.load(), size, cpu);
    }
    std::fprintf(stderr, " gpu_bytes=%u paired_cpu_bytes=%u sample_ms=%u\n", gpu, paired, SDL_GetTicks() - start);
}
}
