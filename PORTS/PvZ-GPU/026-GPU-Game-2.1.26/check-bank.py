import os,zipfile,struct,collections
import sys,hashlib
with zipfile.ZipFile(sys.argv[1]) as z:
 p=z.read(next(n for n in z.namelist() if n.endswith('/main_mmp.pak')))
import tempfile,csv,hashlib
code=open('check-cache.py').read()
exec(code[:code.index('source=')])
with tempfile.TemporaryDirectory() as t:
 d=Path(t)
 source=code.split("'''")[1].split('extern "C"')[0]+r"""
#include "paklib/PakInterface.h"
#include <functional>
extern void PrepareBank20(const std::function<bool(int)>&);
extern "C" int __wrap_main(int,char**){
 Manager m;
 assert(m.Initialized());
 assert(gPakInterface->AddPakFile("main_mmp.pak"));
 int count=0;
 PrepareBank20([&](int n){++count;return !getenv("CANCEL20") || n<3;});
 fprintf(stderr,"steps=%d\n",count);
 assert(m.LoadSound(0,"sounds/hugewave"));m.PreloadSound(0);
 assert(m.get(0) && m.get(0)->alen==1158596);
 return 0;
}
"""
 sp.run(compile_args+['-UNDEBUG','-x','c++','-c','-','-o',d/'m.o'],cwd=build,input=source,text=True,check=True)
 link=shlex.split(commands[-1].split('&&')[1]);link[link.index('-o')+1]=d/'probe'
 sp.run(link+[d/'m.o','-Wl,--wrap=main'],cwd=build,check=True)
 (d/'main_mmp.pak').write_bytes(p)
 def run(cancel=False):
  env=['-E','CANCEL20=1'] if cancel else []
  r=sp.run(['qemu-arm','-L',root,'-E','SDL_AUDIODRIVER=dummy','-E','PVZ_WAVE=pcm','-E','LD_LIBRARY_PATH='+str(Path('.work/mpt/lib').resolve()),*env,d/'probe'],cwd=d,capture_output=True,text=True)
  print(r.stderr,flush=True)
  r.check_returncode()
  return r.stderr
 bank=d/'sounds.pcm'
 bank.write_bytes(b'incomplete')
 run(True)
 assert bank.read_bytes()==b'incomplete' and not (d/'sounds.pcm.tmp').exists()
 bank.unlink()
 (d/'sounds.pcm.tmp').write_bytes(b'interrupted')
 log=run()
 assert 'steps=168' in log
 digest=hashlib.sha256(bank.read_bytes()).hexdigest()
 print(digest)
 before=bank.stat().st_mtime_ns
 log=run()
 assert 'steps=0' in log and bank.stat().st_mtime_ns==before
 assert not (d/'sounds.pcm.tmp').exists()
 if len(sys.argv)>2:
  with zipfile.ZipFile(sys.argv[2]) as ref:
   assert bank.read_bytes()==ref.read(next(n for n in ref.namelist() if n.endswith('/sounds.pcm')))
  print('PASS identical Test19 bank')
 print('PASS cancelled, fallback, cold start and reuse')
