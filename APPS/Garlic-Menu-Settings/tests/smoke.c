/* QEMU-only driver for the unmodified production ELF; never distributed with app. */
#include <SDL.h>
#include <dlfcn.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <fcntl.h>
#include <stdarg.h>
#include <limits.h>
#include <errno.h>
int SDL_Flip(SDL_Surface *screen) {
    int (*flip)(SDL_Surface *)=dlsym(RTLD_NEXT,"SDL_Flip");
    if (SDL_SaveBMP(screen,getenv("GMS_SMOKE_CAPTURE"))<0) abort();
    return flip(screen);
}
int SDL_PollEvent(SDL_Event *event) {
    static int done;
    memset(event,0,sizeof *event);
    if (done++) { event->type=SDL_QUIT; return 1; }
    event->type=SDL_KEYDOWN;
    event->key.keysym.sym=getenv("GMS_SMOKE_SAVE") ? SDLK_RETURN : SDLK_ESCAPE;
    return 1;
}

/* Redirect only production CFW paths to a disposable fixture. */
int open(const char *path,int flags,...) {
    int (*real_open)(const char *,int,...)=dlsym(RTLD_NEXT,"open");
    mode_t mode=0;
    if (flags&O_CREAT) {
        va_list ap; va_start(ap,flags); mode=va_arg(ap,int); va_end(ap);
    }
    const char prefix[]="/mnt/mmc/CFW";
    char mapped[PATH_MAX];
    if (!strncmp(path,prefix,sizeof prefix-1) &&
        (path[sizeof prefix-1]==0 || path[sizeof prefix-1]=='/')) {
        const char *fixture=getenv("GMS_SMOKE_CFW");
        if (!fixture || snprintf(mapped,sizeof mapped,"%s%s",fixture,path+sizeof prefix-1)>=(int)sizeof mapped) {
            errno=ENAMETOOLONG; return -1;
        }
        path=mapped;
    }
    return real_open(path,flags,mode);
}
