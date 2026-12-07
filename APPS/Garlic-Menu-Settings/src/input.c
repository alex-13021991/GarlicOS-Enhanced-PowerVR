/* RG35XX Original evdev mapping from TechnicalProfile/Controls.md.
   Built into the executable; no uClibc j2k.so or SDL joystick indices. */
#include "input.h"
#include <SDL.h>
#include <errno.h>
#include <fcntl.h>
#include <linux/input.h>
#include <stdio.h>
#include <string.h>
#include <sys/ioctl.h>
#include <unistd.h>
static int pad=-1;
static SDLKey axes[2]={SDLK_UNKNOWN,SDLK_UNKNOWN};
static unsigned char held[SDLK_LAST];
static Uint32 repeat_at[SDLK_LAST];
static void key(SDLKey k,int on) {
    if (k==SDLK_UNKNOWN || held[k]==!!on) return;
    held[k]=!!on;
    repeat_at[k]=SDL_GetTicks()+380;
    SDL_Event e;
    memset(&e,0,sizeof e);
    e.type=on ? SDL_KEYDOWN : SDL_KEYUP;
    e.key.state=on ? SDL_PRESSED : SDL_RELEASED;
    e.key.keysym.sym=k;
    SDL_PushEvent(&e);
}
static SDLKey button(unsigned code) {
    switch (code) {
    case 0x130: return SDLK_RETURN;
    case 0x131: return SDLK_ESCAPE;
    case 0x133: return SDLK_x;
    case 0x134: return SDLK_y;
    case 0x136: return SDLK_PAGEUP;
    case 0x137: return SDLK_PAGEDOWN;
    default: return SDLK_UNKNOWN;
    }
}
void input_init(void) {
    for (int i=0;i<32;i++) {
        char path[64],name[128]={0};
        snprintf(path,sizeof path,"/dev/input/event%d",i);
        int fd=open(path,O_RDONLY|O_NONBLOCK|O_CLOEXEC);
        if (fd<0) continue;
        if (ioctl(fd,EVIOCGNAME(sizeof name),name)>=0 && !strcmp(name,"RG35XX Gamepad")) {
            if (!ioctl(fd,EVIOCGRAB,1)) { pad=fd; return; }
        }
        close(fd);
    }
}
void input_pump(void) {
    if (pad<0) return;
    struct input_event e;
    ssize_t n;
    while ((n=read(pad,&e,sizeof e))==(ssize_t)sizeof e) {
        if (e.type==EV_KEY && e.value!=2) key(button(e.code),e.value!=0);
        if (e.type==EV_ABS && (e.code==ABS_HAT0X || e.code==ABS_HAT0Y)) {
            int axis=e.code==ABS_HAT0Y;
            SDLKey next=e.value<0 ? (axis?SDLK_UP:SDLK_LEFT) :
                e.value>0 ? (axis?SDLK_DOWN:SDLK_RIGHT) : SDLK_UNKNOWN;
            if (axes[axis]!=next) { key(axes[axis],0); key(next,1); axes[axis]=next; }
        }
    }
    if (!n || (n<0 && errno!=EAGAIN && errno!=EWOULDBLOCK && errno!=EINTR)) {
        for (int k=1;k<SDLK_LAST;k++) if (held[k]) key((SDLKey)k,0);
        input_close();
    }
    const SDLKey keys[]={SDLK_UP,SDLK_DOWN,SDLK_LEFT,SDLK_RIGHT,SDLK_PAGEUP,SDLK_PAGEDOWN};
    Uint32 now=SDL_GetTicks();
    for (unsigned i=0;i<sizeof keys/sizeof *keys;i++) {
        SDLKey k=keys[i];
        if (held[k] && (Sint32)(now-repeat_at[k])>=0) {
            SDL_Event out; memset(&out,0,sizeof out);
            out.type=SDL_KEYDOWN; out.key.state=SDL_PRESSED; out.key.keysym.sym=k;
            SDL_PushEvent(&out); repeat_at[k]=now+95;
        }
    }
}
void input_close(void) {
    if (pad>=0) { ioctl(pad,EVIOCGRAB,0); close(pad); pad=-1; }
}
