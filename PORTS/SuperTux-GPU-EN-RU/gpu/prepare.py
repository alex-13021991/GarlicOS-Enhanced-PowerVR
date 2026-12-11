"""Apply the PowerVR renderer after the common EN/RU port changes."""
from pathlib import Path
import sys, shutil
root = Path(sys.argv[1])
here = Path(__file__).parent
shutil.copy2(here / 'gpu.h', root / 'platform')

def body(source, signature, replacement):
    pos = source.index('{', source.index(signature))
    end = source.index('\n}', pos)
    return source[:pos] + '{\n' + replacement + '\n' + source[end:]

p = root / 'platform/rg35xx.cpp'
s = p.read_text()
s = s[:s.index('    if(fb<0)')] + '''    if(pad<0) {
        gpu_init(w,h);
        atexit(cleanup);
''' + s[s.index('        for(int n=0;n<16;'): ]
s = s.replace('    return SDL_SetVideoMode','    gpu_init(w,h);\n    return SDL_SetVideoMode')
s = s.replace('va.xres,va.yres,pad','(unsigned)w,(unsigned)h,pad').replace('framebuffer %ux%u','PowerVR %ux%u')
s = body(s, 'int rg_flip(', '    gpu_present();\n    return 0;')
p.write_text('#include "gpu.h"\n' + s)

p = root / 'src/texture.h'
s = p.read_text().replace('class SurfaceSDL : public SurfaceImpl\n{','class SurfaceSDL : public SurfaceImpl\n{\n  void *texture;\n  void upload();')
p.write_text(s)
p = root / 'src/texture.cpp'
s = p.read_text()
start = s.index('SurfaceSDL::SurfaceSDL(')
s = s[:start] + s[start:].replace('h = sdl_surface->h;', 'h = sdl_surface->h;\n  upload();')
s = body(s, 'Surface* Surface::CaptureScreen()', '''  SDL_Surface *snapshot = SDL_CreateRGBSurface(0,screen->w,screen->h,32,0xff,0xff00,0xff0000,0xff000000);
  if (!snapshot) st_abort("GPU capture",SDL_GetError());
  gpu_capture(snapshot->pixels,snapshot->pitch);
  Surface *result = new Surface(snapshot,IGNORE_ALPHA);
  SDL_FreeSurface(snapshot);
  return result;''')
s = body(s, 'int SurfaceImpl::resize(', '  w=w_; h=h_; return 0;')
for sig,args in [
 ('draw(', '0,0,sdl_surface->w,sdl_surface->h,x,y,w,h'),
 ('draw_bg(', '0,0,sdl_surface->w,sdl_surface->h,0,0,screen->w,screen->h'),
 ('draw_part(', 'sx,sy,w,h,x,y,w,h'),
 ('draw_stretched(', '0,0,sdl_surface->w,sdl_surface->h,x,y,sw,sh')]:
    s = body(s, 'SurfaceSDL::'+sig, '  gpu_copy(texture,' + args + ',alpha);\n  if (update) gpu_present();\n  return 0;')
s = s.replace('SurfaceSDL::~SurfaceSDL()\n{}', '''void SurfaceSDL::upload()
{
  SDL_Surface *src = sdl_surface;
  SDL_Surface *rgba = SDL_CreateRGBSurface(0,src->w,src->h,32,0xff,0xff00,0xff0000,0xff000000);
  if (!rgba) st_abort("GPU texture",SDL_GetError());
  if (SDL_LockSurface(src)<0) st_abort("GPU texture lock",SDL_GetError());
  for (int y=0;y<src->h;++y) {
    const Uint8 *row=(const Uint8*)src->pixels+y*src->pitch;
    Uint8 *out=(Uint8*)rgba->pixels+y*rgba->pitch;
    for (int x=0;x<src->w;++x,out+=4) {
      Uint32 pixel=0;
      memcpy(&pixel,row+x*src->format->BytesPerPixel,src->format->BytesPerPixel);
      SDL_GetRGBA(pixel,src->format,out,out+1,out+2,out+3);
      if ((src->flags & SDL_SRCCOLORKEY) && pixel==src->format->colorkey) out[3]=0;
    }
  }
  SDL_UnlockSurface(src);
  texture=gpu_upload(rgba->w,rgba->h,rgba->pixels,rgba->pitch);
  SDL_FreeSurface(rgba);
}
SurfaceSDL::~SurfaceSDL()
{ gpu_free(texture); }''')
p.write_text('#include "../platform/gpu.h"\n' + s)
p = root / 'src/screen.cpp'
s = p.read_text()
for sig,replacement in [('void clearscreen(', 'gpu_clear(r,g,b);'), ('void drawline(', 'gpu_line(x1,y1,x2,y2,r,g,b,a);'), ('void fillrect(', 'if(w<0){ x+=w; w=-w; }\n  if(h<0){ y+=h; h=-h; }\n  gpu_rect(x,y,w,h,r,g,b,a);'), ('void update_rect(', 'gpu_present();')]:
    s=body(s,sig,'  '+replacement)
p.write_text('#include "../platform/gpu.h"\n'+s)

# SDL 1.2 provides only an offscreen surface for asset conversion.
# SDL2 initializes the real PowerVR display in gpu_init.
p = root / 'src/setup.cpp'
s = p.read_text()
mark = '  if (SDL_Init(SDL_INIT_VIDEO) < 0)'
assert s.count(mark) == 1
p.write_text(s.replace(mark, '  setenv("SDL_VIDEODRIVER","dummy",1);\n' + mark))
# The SDL2 backend owns volume keys while the game retains other evdev bindings.
p = root / 'platform/rg35xx.cpp'
s = p.read_text()
start = s.index('static void volume(')
s = s[:start] + s[s.index('static void input()',start):]
p.write_text('\n'.join(line for line in s.split('\n') if 'volume(1)' not in line and 'volume(-1)' not in line))
