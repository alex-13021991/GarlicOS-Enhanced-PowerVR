"""Test the actual config reader and interval request with an SDL stub."""
from pathlib import Path
import subprocess as sp,tempfile
src=Path('sources/pvz/src')
p=(src/'SexyAppFramework/platform/default/Window.cpp').read_text()
code=p[p.index('const int requested = Settings21'):p.index('mWindow =',p.index('const int requested = Settings21'))]
with tempfile.TemporaryDirectory(prefix='Test21 config ') as t:
 d=Path(t)
 (d/'SDL.h').write_text('char* SDL_GetBasePath(){return nullptr;} void SDL_free(void*){}')
 stub='''#include "Video21.h"
 int interval;
 int SDL_GL_SetSwapInterval(int x){interval=x;return 0;}
 int SDL_GL_GetSwapInterval(){return interval;}
 const char* SDL_GetError(){return "";}
 int main(){'''+code+'''printf("%d %d",interval,Settings21().width);}'''
 sp.run(['g++','-std=c++17','-I'+str(src),'-I'+t,'-x','c++','-','-o',d/'PvZ'],input=stub,text=True,check=True)
 def run(a,b):
  assert sp.check_output([d/'PvZ'],cwd=t,stderr=sp.DEVNULL,text=True)==f'{a} {b}'
 ini=d/'config.ini'
 run(1,640)
 assert ini.read_bytes()==b'[Video]\nVSync=1\nRenderWidth=640\n'
 ini.write_bytes(Path('config.ini').read_bytes())
 run(1,800)
 for v in (0,1):
  for w in (320,400,480,640,800):
   raw=f'\ufeff[Video]\r\nVSync = {v} ;test\r\nRenderWidth={w}\r\n'.encode()
   ini.write_bytes(raw)
   run(v,w)
   assert ini.read_bytes()==raw
 ini.write_text('VSync=2\nRenderWidth=400oops')
 run(1,640)
 print('PASS packaged INI, missing file, invalid settings, BOM/CRLF, 10 combinations')
