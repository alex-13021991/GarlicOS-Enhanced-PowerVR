"""Verify Test12 counters on ARM using a controlled clock."""
from pathlib import Path
import shlex, subprocess as sp
cmds=sp.check_output(['ninja','-C','.work/build','-t','commands','PvZ'],text=True)
args=shlex.split(next(c for c in cmds.splitlines() if c.endswith('/SDLSoundManager.cpp')).split(' -MD ')[0])
root=next(x.split('=',1)[1] for x in args if x.startswith('--sysroot='))
src=r'''
#include <SDL.h>
#include <cassert>
static Uint64 clock11=100;
#define SDL_GetPerformanceCounter() clock11
#define SDL_GetPerformanceFrequency() 1000
#include "Perf11.h"
int main(){
 using namespace Perf11;
 present(false);
 {Timer t(Update); clock11+=8;}
 current.batches=10;
 clock11+=8;present(false);
 {Timer t(Draw);clock11+=90;{Timer w(Wait);clock11+=11;}}
 current.batches=30;
 present(true);
 assert(!window.frames && !current.batches);
 clock11+=20;present(true);
}
'''
sp.run(args+['-UNDEBUG','-x','c++','-','-o','perf-test'],cwd='.work/build',input=src,text=True,check=True)
log=sp.check_output(['qemu-arm','-L',root,'./perf-test'],cwd='.work/build',stderr=sp.STDOUT,text=True)
print(log)
for token in ['frames=2 over50=1 over100=1 worst_ms=101.00','batches_pf=20.0','update=4.000/0.000','draw=50.500/101.000','worker_wait=5.500/11.000','worst_batches=30','frames=1 over50=0 over100=0 worst_ms=20.00']:
 assert token in log,token
