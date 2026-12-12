#pragma once
#include <atomic>
#include <string>

namespace Test07 {
enum Group { Dynamic, File, Background, Almanac, Delayed, Shared, Plant, Zombie, Atlas, GroupCount };
struct Usage {
    std::atomic<unsigned> gpu{0}, pairedCpu{0}, images{0};
};
inline constexpr unsigned pcmTarget = 12u * 1024 * 1024;
inline std::atomic<unsigned> reloads{0}, evictions{0}, freedBytes{0}, maxDecodeMs{0};
inline Usage usage[GroupCount];
inline std::atomic<unsigned> soundBytes{0}, sounds{0};
Group resourceGroup(const std::string& name);
unsigned heapUsage();
void sample();
}
