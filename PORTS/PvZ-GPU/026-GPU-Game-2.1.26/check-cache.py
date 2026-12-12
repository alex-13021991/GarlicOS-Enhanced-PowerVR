"""Run from 2.1.26 root after build-gpu.sh. Uses the linked ARM game objects."""
import subprocess as sp, shlex, wave
from pathlib import Path
build=Path('.work/build')
commands=sp.check_output(['ninja','-C',str(build),'-t','commands','PvZ'],text=True).splitlines()
compile_args=shlex.split(next(x for x in commands if x.endswith('/SDLSoundManager.cpp')).split(' -MD ')[0])
root=next(x.split('=',1)[1] for x in compile_args if x.startswith('--sysroot='))
source=r'''
#include "sound/SDLSoundManager.h"
#include "sound/SDLSoundInstance.h"
#include <cassert>
#include <cstdio>
struct Manager : Sexy::SDLSoundManager {
 unsigned bytes() const {unsigned total=0; for(auto &slot:mSourceSounds) if(auto* c=slot.load()) total+=c->alen; return total;}
 Mix_Chunk *get(int i){return mSourceSounds[i].load();}
};
extern "C" int __wrap_main(int,char**){
 Manager m;
 assert(m.Initialized());
 for(int i=0;i<4;i++){
   assert(m.LoadSound(i,"cachetest"));
   m.PreloadSound(i);
   assert(m.get(i) && m.get(i)->alen==4194304);
 }
 auto *held=m.GetSoundInstance(0);
 assert(held);
 auto *p=m.get(0);
 auto hash=[](Mix_Chunk*c){unsigned h=0;for(unsigned i=0;i<c->alen;i++) h=h*31+c->abuf[i];return h;};
 auto before=hash(m.get(1));
 SDL_Delay(1050);m.Flush();
 assert(m.get(0)==p && !m.get(1) && m.get(2) && m.get(3));
 assert(m.bytes()==12*1024*1024);
 m.PreloadSound(1);
 assert(m.get(1) && before==hash(m.get(1)));
 auto b=m.GetSoundInstance(2),c=m.GetSoundInstance(3),d=m.GetSoundInstance(1);
 assert(b && c && d);
 SDL_Delay(1050);m.Flush();
 assert(m.bytes()==16*1024*1024);
 held->Release();
 SDL_Delay(1050);m.Flush();
 assert(!m.get(0) && m.bytes()==12*1024*1024);
 b->Release();c->Release();d->Release();
 puts("PASS LRU, PCM reload, pinned instances, temporary overflow, release");
 return 0;
}
'''
sp.run(compile_args+['-UNDEBUG','-x','c++','-c','-','-o','cachetest.o'],cwd=build,input=source,text=True,check=True)
link=shlex.split(commands[-1].split('&&')[1])
link[link.index('-o')+1]='cachetest'
sp.run(link+['cachetest.o','-Wl,--wrap=main'],cwd=build,check=True)
with wave.open(str(build/'cachetest.wav'),'wb') as w:
 w.setparams((2,2,44100,0,'NONE',''))
 w.writeframes(bytes(range(256))*16384)
sp.run(['qemu-arm','-L',root,'-E','SDL_AUDIODRIVER=dummy','-E','LD_LIBRARY_PATH='+str(Path('.work/mpt/lib').resolve()),'./cachetest'],cwd=build,check=True,timeout=45)
