#include "Perf11.h"
#pragma once
#include "Test07Memory.h"
#include <atomic>
#include <cstdio>
#include <SDL.h>

namespace Test07 {
inline std::atomic<unsigned> textures{0}, bytes{0}, purge{0}, recover{0};
inline std::atomic<unsigned> atlasBytes{0}, atlasCount{0}, atlasRecover{0};
inline std::atomic<unsigned> residentBytes{0}, atlasPurges{0}, atlasFailures{0};
inline std::atomic<unsigned> ordinary{0}, plants{0}, zombies{0};
inline std::atomic<unsigned> arena{0}, arenaPlants{0}, arenaZombies{0};
inline std::atomic<unsigned> created{0}, deleted{0};
inline std::atomic<unsigned> noTexture{0}, wrongThread{0}, stale{0}, invalidAtlas{0};
inline std::atomic<unsigned> fileFormat{0}, fboFailed{0}, readFailed{0};
inline std::atomic<unsigned> noFile{0}, missingFile{0}, sizeMismatch{0}, reloaded{0};
inline std::atomic<unsigned> almanacExits{0}, levelExits{0};
const char* scene();
struct Format {
    std::atomic<unsigned> count{0}, bytes{0};
};
inline Format rgba8, rgba4, rgb565, palette, other;

inline void reportMemory() {
    unsigned rss = 0, peak = 0, swap = 0;
    if (auto* file = std::fopen("/proc/self/status", "r")) {
        char line[160];
        while (std::fgets(line, sizeof(line), file)) {
            if (std::sscanf(line, "VmRSS: %u", &rss) == 1) continue;
            if (std::sscanf(line, "VmHWM: %u", &peak) == 1) continue;
            if (std::sscanf(line, "VmSwap: %u", &swap) == 1) break;
        }
        std::fclose(file);
    }
    std::fprintf(stderr,
        "Memory12 scene=%s almanac_exits=%u level_exits=%u rss_kib=%u peak_kib=%u swap_kib=%u "
        "ordinary_bytes=%u plant_bytes=%u zombie_bytes=%u "
        "arena_bytes=%u arena_plant_used=%u arena_zombie_used=%u "
        "created=%u deleted=%u rgba8=%u:%u rgba4=%u:%u rgb565=%u:%u palette=%u:%u other=%u:%u "
        "no_texture=%u wrong_thread=%u stale=%u invalid_atlas=%u file_format=%u "
        "fbo_failed=%u read_failed=%u no_file=%u missing_file=%u size_mismatch=%u reloaded=%u\n",
        scene(), almanacExits.exchange(0), levelExits.exchange(0), rss, peak, swap,
        ordinary.load(), plants.load(), zombies.load(),
        arena.load(), arenaPlants.load(), arenaZombies.load(), created.exchange(0), deleted.exchange(0),
        rgba8.count.load(), rgba8.bytes.load(), rgba4.count.load(), rgba4.bytes.load(),
        rgb565.count.load(), rgb565.bytes.load(), palette.count.load(), palette.bytes.load(),
        other.count.load(), other.bytes.load(), noTexture.exchange(0), wrongThread.exchange(0),
        stale.exchange(0), invalidAtlas.exchange(0), fileFormat.exchange(0), fboFailed.exchange(0),
        readFailed.exchange(0), noFile.exchange(0), missingFile.exchange(0), sizeMismatch.exchange(0),
        reloaded.exchange(0));
}
struct Errors {
    unsigned count = 0;
    unsigned last = 0;
    void add(unsigned code) {
        if (code) { ++count; last = code; }
    }
};
inline Errors createErrors, updateErrors;
inline void presented() {
    static bool started = false;
    static Uint32 start = 0;
    static unsigned frames = 0;
    const Uint32 now = SDL_GetTicks();
    if (!started) {
        Perf11::present(false);
        start = now;
        started = true;
        return;
    }
    ++frames;
    const Uint32 span = now - start;
    Perf11::present(span >= 5000);
    if (span < 5000) return;
    Perf11::Timer report11(Perf11::Report);
    std::fprintf(stderr,
        "Test12 fps=%.1f mean_ms=%.1f textures=%u estimated_bytes=%u "
        "teximage_errors=%u last=0x%x subimage_errors=%u last=0x%x purge=%u recover=%u atlas16_count=%u atlas16_bytes=%u atlas16_recover=%u atlas16_cpu_bytes=%u atlas16_purged=%u atlas16_failed=%u\n",
        frames*1000.0/span, double(span)/frames, textures.load(), bytes.load(),
        createErrors.count, createErrors.last, updateErrors.count, updateErrors.last,
        purge.exchange(0), recover.exchange(0),
        atlasCount.load(), atlasBytes.load(), atlasRecover.exchange(0),
        residentBytes.load(), atlasPurges.exchange(0), atlasFailures.exchange(0));
    reportMemory();
    sample();
    createErrors = {}; updateErrors = {}; frames = 0; start = now;
}
}
