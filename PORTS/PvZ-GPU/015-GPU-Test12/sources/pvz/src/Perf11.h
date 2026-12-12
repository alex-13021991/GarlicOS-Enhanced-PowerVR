#pragma once
#include <SDL.h>
#include <cstdio>

// Main thread wall times. A loading thread has its own counters and never
// contributes to the time between presents on the game thread.
namespace Perf11 {
enum Phase { Update, Plants, Zombies, Shots, Draw, Rigs, Wait, Swap, Pace,
             Decode, Images, Sweep, Report, Count };
using T = Uint64;
struct Frame {
    T ticks[Count];
    unsigned calls[Count], batches, binds, uploads, rigs;
};
struct Window {
    Frame sum, worst;
    T longest;
    unsigned frames, slow50, slow100;
};
inline thread_local Frame current{};
inline thread_local Window window{};
inline thread_local T previous{};
inline T now() { return SDL_GetPerformanceCounter(); }
struct Timer {
    Phase phase;
    T start = now();
    explicit Timer(Phase p):phase(p) {}
    ~Timer() {
        current.ticks[phase] += now()-start;
        ++current.calls[phase];
    }
};
inline void present(bool emit) {
    const T end = now();
    auto &w = window;
    if (previous) {
        const T dt = end-previous;
        static const T hz = SDL_GetPerformanceFrequency();
        ++w.frames;
        w.slow50 += dt > hz/20;
        w.slow100 += dt > hz/10;
        for(int i=0;i<Count;++i) {
            w.sum.ticks[i]+=current.ticks[i];
            w.sum.calls[i]+=current.calls[i];
        }
        w.sum.batches+=current.batches;
        w.sum.binds+=current.binds;
        w.sum.uploads+=current.uploads;
        w.sum.rigs+=current.rigs;
        if(dt>w.longest) { w.longest=dt; w.worst=current; }
        if(emit) {
            const double ms=1000.0/hz;
            const double n=w.frames;
            auto &s=w.sum;
            auto &p=w.worst;
            std::fprintf(stderr,"Perf12 frames=%u over50=%u over100=%u worst_ms=%.2f update_calls=%u waits=%u decodes=%u batches_pf=%.1f binds_pf=%.1f uploads=%u rigs_pf=%.1f\n",
                w.frames,w.slow50,w.slow100,w.longest*ms,s.calls[Update],s.calls[Wait],
                s.calls[Decode],s.batches/n,s.binds/n,s.uploads,s.rigs/n);
            const char* names[]={"update","plants","zombies","shots","draw","rig_eval","worker_wait","swap","pace","decode","images","sweep","report"};
            char line[640];
            int pos=0;
            for(int i=0;i<Count && pos<int(sizeof(line));++i)
                pos+=std::snprintf(line+pos,sizeof(line)-pos," %s=%.3f/%.3f",names[i],s.ticks[i]*ms/n,p.ticks[i]*ms);
            std::fprintf(stderr,"Time12 mean_ms/worst_frame_ms%s worst_updates=%u worst_batches=%u worst_uploads=%u worst_decodes=%u\n",
                line,p.calls[Update],p.batches,p.uploads,p.calls[Decode]);
            w={};
        }
    }
    current={};
    previous=end;
}
}
