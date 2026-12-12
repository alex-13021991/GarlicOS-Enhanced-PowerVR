"""Build a standalone Mesa EGL comparison from the port's actual vertex functions."""
from pathlib import Path
import re, os, subprocess as sp, tempfile
sdk=Path(os.environ.get("SDK",Path.home()/"RG35XX/RG35XX-SDK/arm-buildroot-linux-gnueabihf_sdk-buildroot"))
inc=sdk/"arm-buildroot-linux-gnueabihf/sysroot/usr/include"
g=Path('sources/pvz/src/SexyAppFramework/graphics/GLInterface.cpp')
s=g.read_text()
h=g.with_suffix('.h').read_text()
def part(a,b):return s[s.index(a):s.index(b,s.index(a))]
code=h[h.index("struct GLVertex\n"):h.index("struct VertexList\n")]
code+=part('constexpr const int MAX_VERTICES',';')+';\n'
code+=part('static std::vector<GLVertex> gVertices;', 'static GLenum gBlendSrc')
code+=part('static void GfxEnd()', 'static void GfxAddVertices(VertexList')
code+='\nvoid setup(){\n'+part('const char *mode = std::getenv("PVZ_VERTEX_MODE")','\n\t}\n\n\tint aMaxSize')+'\n}\n'
code+=r'''
int main(){
 auto d=eglGetDisplay(EGL_DEFAULT_DISPLAY);assert(eglInitialize(d,nullptr,nullptr));
 EGLint attr[]={EGL_SURFACE_TYPE,EGL_PBUFFER_BIT,EGL_RENDERABLE_TYPE,EGL_OPENGL_ES2_BIT,EGL_NONE};
 EGLConfig cfg; EGLint n; assert(eglChooseConfig(d,attr,&cfg,1,&n)&&n);
 EGLint size[]={EGL_WIDTH,64,EGL_HEIGHT,64,EGL_NONE},ver[]={EGL_CONTEXT_CLIENT_VERSION,2,EGL_NONE};
 auto surface=eglCreatePbufferSurface(d,cfg,size);
 auto ctx=eglCreateContext(d,cfg,EGL_NO_CONTEXT,ver);
 assert(eglMakeCurrent(d,surface,surface,ctx));
 printf("%s %s\n",glGetString(GL_RENDERER),glGetString(GL_VERSION));
 auto pr=glCreateProgram();
 auto attach=[&](int type,const char*src){auto sh=glCreateShader(type);glShaderSource(sh,1,&src,nullptr);glCompileShader(sh);glAttachShader(pr,sh);};
 attach(GL_VERTEX_SHADER,"attribute vec3 pos;attribute vec4 col;attribute vec2 uv;varying mediump vec4 v;void main(){gl_Position=vec4(pos,1.);v=col*vec4(uv,1.,1.);}");
 attach(GL_FRAGMENT_SHADER,"varying mediump vec4 v;void main(){gl_FragColor=v;}");
 glBindAttribLocation(pr,0,"pos");glBindAttribLocation(pr,1,"col");glBindAttribLocation(pr,2,"uv");
 glLinkProgram(pr);glUseProgram(pr);
 glEnable(GL_BLEND);glBlendFunc(GL_SRC_ALPHA,GL_ONE_MINUS_SRC_ALPHA);
 unsigned char result[2][64*64*4];
 for(int i=0;i<2;i++){
  setenv("PVZ_VERTEX_MODE",i?"client":"vbo",1);
  gVertexMode=GLenum(-1);gVertices.resize(MAX_VERTICES);setup();assert(gClientVertices==bool(i));
  glClearColor(0,0,0,1);glClear(GL_COLOR_BUFFER_BIT);
  GLVertex v[]={{-1,-1,0,0x80ff00ff,1,1},{1,-1,0,0x8000ffff,0,1},{-1,1,0,0x80ffffff,1,0},{1,1,0,0x8000ff00,1,1}};
  for(int j=0;j<5;j++){
   GfxBegin(GL_TRIANGLE_STRIP);GfxAddVertices(v,4);GfxEnd();
   v[0].sx+=0.15f;
   if(j==1){
    std::vector<GLVertex> big(3*MAX_VERTICES,v[2]);big[0]=v[0];big[1]=v[1];
    GfxBegin(GL_TRIANGLES);GfxAddVertices(big.data(),big.size());GfxEnd();
   }
  }
  glReadPixels(0,0,64,64,GL_RGBA,GL_UNSIGNED_BYTE,result[i]);assert(glGetError()==GL_NO_ERROR);
 }
 assert(memcmp(result[0],result[1],sizeof result[0])==0);
 assert(memcmp(result[0]+64*4*32,result[0]+64*4*32+128,4)!=0);
 puts("PASS identical pixels, alpha, UV, vertex reuse, oversized batch");
}
'''
prefix='''#include <EGL/egl.h>
#include <GLES2/gl2.h>
#include <vector>
#include <cstddef>
#include <cstring>
#include <cstdint>
#include <cstdlib>
#include <cstdio>
#include <cassert>
namespace Perf11 { struct {unsigned batches;} current; }
'''
for name in sorted(set(re.findall(r'\bgl[A-Z]\w+(?=\()',code))):
 prefix+=f'#define {name} ((decltype(&::{name}))eglGetProcAddress("{name}"))\n'
with tempfile.TemporaryDirectory() as tmp:
 for k in ('EGL','GLES2','KHR'):(Path(tmp)/k).symlink_to(inc/k)
 exe=tmp+'/check'
 sp.run(['g++','-std=c++17','-I'+tmp,'-x','c++','-','-l:libEGL.so.1','-o',exe],input=prefix+code,text=True,check=True)
 sp.run([exe],env=dict(os.environ,EGL_PLATFORM='surfaceless',LIBGL_ALWAYS_SOFTWARE='1',MESA_GLES_VERSION_OVERRIDE='2.0'),check=True)
