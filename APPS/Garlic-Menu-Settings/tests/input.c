/* Exercise the real evdev decoder with a synthetic ARM input_event stream. */
#include <SDL.h>
#include <linux/input.h>
#include <assert.h>
#include <stdarg.h>
#include <errno.h>
#include <string.h>
#include <stdio.h>
#include <sys/types.h>
static struct input_event pending[32];
static int n_pending,at,n_events,closed,grabbed;
static SDL_Event events[128];
static Uint32 ticks;
static int fake_open(const char *path,int flags,...) { (void)flags; return !strcmp(path,"/dev/input/event1") ? 42 : -1; }
static int fake_close(int fd) { assert(fd==42); closed++; return 0; }
static int fake_ioctl(int fd,unsigned long request,...) {
    assert(fd==42);
    va_list ap; va_start(ap,request);
    if (request==EVIOCGNAME(128)) strcpy(va_arg(ap,char *),"RG35XX Gamepad");
    else if (request==EVIOCGRAB) grabbed=va_arg(ap,int);
    else assert(0);
    va_end(ap); return 0;
}
static ssize_t fake_read(int fd,void *out,size_t n) {
    assert(fd==42 && n==sizeof pending[0]);
    if (at==n_pending) { errno=EAGAIN; return -1; }
    memcpy(out,&pending[at++],n); return (ssize_t)n;
}
Uint32 SDL_GetTicks(void) { return ticks; }
int SDL_PushEvent(SDL_Event *e) { assert(n_events<128); events[n_events++]=*e; return 0; }
#define open fake_open
#define close fake_close
#define ioctl fake_ioctl
#define read fake_read
#include "../src/input.c"
#undef open
#undef close
#undef ioctl
#undef read
static void push(unsigned type,unsigned code,int value) {
    assert(n_pending<32);
    pending[n_pending++]=(struct input_event){.type=type,.code=code,.value=value};
}
int main(void) {
    input_init(); assert(grabbed);
    const unsigned codes[]={0x130,0x131,0x133,0x134,0x136,0x137};
    const SDLKey expected[]={SDLK_RETURN,SDLK_ESCAPE,SDLK_x,SDLK_y,SDLK_PAGEUP,SDLK_PAGEDOWN};
    for (int i=0;i<6;i++) { push(EV_KEY,codes[i],1); push(EV_KEY,codes[i],0); }
    input_pump(); assert(n_events==12);
    for (int i=0;i<6;i++) {
        assert(events[i*2].type==SDL_KEYDOWN && events[i*2].key.keysym.sym==expected[i]);
        assert(events[i*2+1].type==SDL_KEYUP && events[i*2+1].key.keysym.sym==expected[i]);
    }
    push(EV_ABS,ABS_HAT0Y,-1); input_pump();
    assert(events[12].key.keysym.sym==SDLK_UP);
    ticks=379; input_pump(); assert(n_events==13);
    ticks=380; input_pump(); assert(n_events==14 && events[13].type==SDL_KEYDOWN);
    ticks=475; input_pump(); assert(n_events==15);
    push(EV_ABS,ABS_HAT0Y,1); input_pump();
    assert(events[15].type==SDL_KEYUP && events[15].key.keysym.sym==SDLK_UP);
    assert(events[16].type==SDL_KEYDOWN && events[16].key.keysym.sym==SDLK_DOWN);
    push(EV_ABS,ABS_HAT0Y,0);
    push(EV_ABS,ABS_HAT0X,-1); push(EV_ABS,ABS_HAT0X,1); push(EV_ABS,ABS_HAT0X,0);
    input_pump(); assert(n_events==22);
    assert(events[18].key.keysym.sym==SDLK_LEFT && events[20].key.keysym.sym==SDLK_RIGHT);
    push(EV_KEY,0x130,1); input_pump(); int count=n_events;
    ticks=5000; input_pump(); assert(n_events==count); /* Never repeat A/B/X/Y. */
    push(EV_KEY,0x130,0); input_pump();
    input_close(); assert(!grabbed && closed==1);
    puts("PASS: ARM evdev buttons, axes, repeat timing, single-shot actions and release");
    return 0;
}
