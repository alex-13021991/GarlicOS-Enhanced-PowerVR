#include "gpu.h"
#include <SDL.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <dlfcn.h>

/* Keep SDL2 symbols private: SDL 1.2 still handles sound and image decoding. */
#define API(X) X(Init) X(Quit) X(GetError) X(GetCurrentVideoDriver) X(GetNumRenderDrivers) X(GetRenderDriverInfo) X(GL_SetAttribute) X(CreateWindow) X(CreateRenderer) X(GetRendererInfo) X(CreateTexture) X(SetTextureBlendMode) X(UpdateTexture) X(SetTextureAlphaMod) X(RenderCopy) X(SetRenderTarget) X(RenderPresent) X(RenderReadPixels) X(SetRenderDrawBlendMode) X(SetRenderDrawColor) X(RenderFillRect) X(RenderDrawLine) X(RenderClear) X(DestroyTexture) X(DestroyRenderer) X(DestroyWindow) X(PumpEvents)
#define DECL(n) static __typeof__(&SDL_##n) p##n;
API(DECL)
static SDL_Window *window;
static SDL_Renderer *renderer;
static SDL_Texture *frame;
static int width,height;
static void fail(const char *op) {
    fprintf(stderr,"PowerVR %s: %s\n",op,pGetError());
    exit(1);
}
#define CHECK(op) do { if ((op)<0) fail(#op); } while(0)
static void shutdown_gpu(void) {
    pDestroyTexture(frame);
    pDestroyRenderer(renderer);
    pDestroyWindow(window);
    pQuit();
}
void gpu_init(int w,int h) {
    if (!renderer) {
        void *lib=dlopen("libSDL2-2.0.so.0",RTLD_NOW|RTLD_LOCAL|RTLD_DEEPBIND);
        if (!lib) { fprintf(stderr,"PowerVR SDL2: %s\n",dlerror()); exit(1); }
#define LOAD(n) p##n=dlsym(lib,"SDL_" #n); if (!p##n) { fprintf(stderr,"%s\n",dlerror()); exit(1); }
        API(LOAD)
        setenv("SDL_VIDEODRIVER","powervr",1);
        CHECK(pInit(SDL_INIT_VIDEO));
        if (strcmp(pGetCurrentVideoDriver(),"powervr")) fail("video driver");
        SDL_RendererInfo info;
        int driver=-1;
        for(int i=0;i<pGetNumRenderDrivers();i++)
            if (!pGetRenderDriverInfo(i,&info) && !strcmp(info.name,"opengles2")) { driver=i; break; }
        if(driver<0) fail("missing GLES2 renderer");
        CHECK(pGL_SetAttribute(SDL_GL_CONTEXT_PROFILE_MASK,SDL_GL_CONTEXT_PROFILE_ES));
        CHECK(pGL_SetAttribute(SDL_GL_CONTEXT_MAJOR_VERSION,2));
        CHECK(pGL_SetAttribute(SDL_GL_CONTEXT_MINOR_VERSION,0));
        CHECK(pGL_SetAttribute(SDL_GL_DEPTH_SIZE,0));
        CHECK(pGL_SetAttribute(SDL_GL_STENCIL_SIZE,0));
        window=pCreateWindow("SuperTux GPU",0,0,640,480,SDL_WINDOW_OPENGL|SDL_WINDOW_FULLSCREEN);
        if(!window) fail("create window");
        renderer=pCreateRenderer(window,driver,SDL_RENDERER_ACCELERATED|SDL_RENDERER_PRESENTVSYNC|SDL_RENDERER_TARGETTEXTURE);
        if(!renderer) fail("create renderer");
        CHECK(pGetRendererInfo(renderer,&info));
        fprintf(stderr,"SuperTux GPU: %s / %s flags=%x\n",pGetCurrentVideoDriver(),info.name,info.flags);
        atexit(shutdown_gpu);
    }
    if(frame && w==width && h==height) return;
    CHECK(pSetRenderTarget(renderer,NULL));
    if(frame) pDestroyTexture(frame);
    width=w; height=h;
    frame=pCreateTexture(renderer,SDL_PIXELFORMAT_RGBA8888,SDL_TEXTUREACCESS_TARGET,w,h);
    if(!frame) fail("create game frame");
    CHECK(pSetTextureBlendMode(frame,SDL_BLENDMODE_NONE));
    CHECK(pSetRenderTarget(renderer,frame));
    gpu_clear(0,0,0);
}
void gpu_present(void) {
    CHECK(pSetRenderTarget(renderer,NULL));
    CHECK(pRenderCopy(renderer,frame,NULL,NULL));
    pRenderPresent(renderer);
    CHECK(pSetRenderTarget(renderer,frame));
    pPumpEvents();
}
void gpu_capture(void *pixels,int pitch) {
    CHECK(pRenderReadPixels(renderer,NULL,SDL_PIXELFORMAT_RGBA32,pixels,pitch));
}
void *gpu_upload(int w,int h,const void *pixels,int pitch) {
    SDL_Texture *t=pCreateTexture(renderer,SDL_PIXELFORMAT_RGBA32,SDL_TEXTUREACCESS_STATIC,w,h);
    if(!t) fail("upload sprite");
    CHECK(pUpdateTexture(t,NULL,pixels,pitch));
    CHECK(pSetTextureBlendMode(t,SDL_BLENDMODE_BLEND));
    return t;
}
void gpu_free(void *t) { if(t) pDestroyTexture(t); }
void gpu_copy(void *t,int sx,int sy,int sw,int sh,int x,int y,int w,int h,int a) {
    SDL_Rect src={sx,sy,sw,sh},dst={x,y,w,h};
    CHECK(pSetTextureAlphaMod(t,a));
    CHECK(pRenderCopy(renderer,t,&src,&dst));
}
static void color(int r,int g,int b,int a) {
    CHECK(pSetRenderDrawColor(renderer,r,g,b,a));
    CHECK(pSetRenderDrawBlendMode(renderer,a==255?SDL_BLENDMODE_NONE:SDL_BLENDMODE_BLEND));
}
void gpu_rect(int x,int y,int w,int h,int r,int g,int b,int a) {
    SDL_Rect rect={x,y,w,h}; color(r,g,b,a); CHECK(pRenderFillRect(renderer,&rect));
}
void gpu_line(int x,int y,int x2,int y2,int r,int g,int b,int a) {
    color(r,g,b,a); CHECK(pRenderDrawLine(renderer,x,y,x2,y2));
}
void gpu_clear(int r,int g,int b) { color(r,g,b,255); CHECK(pRenderClear(renderer)); }
