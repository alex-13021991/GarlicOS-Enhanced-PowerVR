#define _GNU_SOURCE
#include <SDL.h>
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
#include <sys/stat.h>
#include <dlfcn.h>

#define INK 0xf1f5fb
#define DIM 0xa5b6cb
#define BG 0x0c1421
#define CARD 0x172435
#define TRACK 0x31445c
#define MINT 0x54e4b6
#define GOLD 0xffbd61
static SDL_Renderer *r;
static const char chars[]="0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ-+./:";
static const unsigned char glyph[][7]={
{14,17,19,21,25,17,14},{4,12,4,4,4,4,14},{14,17,1,2,4,8,31},{30,1,1,14,1,1,30},{2,6,10,18,31,2,2},
{31,16,16,30,1,1,30},{6,8,16,30,17,17,14},{31,1,2,4,8,8,8},{14,17,17,14,17,17,14},{14,17,17,15,1,2,12},
{14,17,17,31,17,17,17},{30,17,17,30,17,17,30},{15,16,16,16,16,16,15},{30,17,17,17,17,17,30},{31,16,16,30,16,16,31},
{31,16,16,30,16,16,16},{15,16,16,23,17,17,15},{17,17,17,31,17,17,17},{14,4,4,4,4,4,14},{7,2,2,2,2,18,12},
{17,18,20,24,20,18,17},{16,16,16,16,16,16,31},{17,27,21,21,17,17,17},{17,25,25,21,19,19,17},{14,17,17,17,17,17,14},
{30,17,17,30,16,16,16},{14,17,17,17,21,18,13},{30,17,17,30,20,18,17},{15,16,16,14,1,1,30},{31,4,4,4,4,4,4},
{17,17,17,17,17,17,14},{17,17,17,17,17,10,4},{17,17,17,21,21,21,10},{17,17,10,4,10,17,17},{17,17,10,4,4,4,4},{31,1,2,4,8,16,31},
{0,0,0,31,0,0,0},{0,4,4,31,4,4,0},{0,0,0,0,0,6,6},{1,1,2,4,8,16,16},{0,6,6,0,6,6,0}};
static void color(int c){ SDL_SetRenderDrawColor(r,c>>16,(c>>8)&255,c&255,255); }
static void box(int x,int y,int w,int h,int c){
    SDL_Rect b={x,y,w,h}; color(c); SDL_RenderFillRect(r,&b);
}
static void label(int x,int y,int size,int c,const char *s){
    color(c);
    for(;*s;s++,x+=6*size){
        const char *p=strchr(chars,*s);
        if(!p)continue;
        for(int a=0;a<7;a++)for(int b=0;b<5;b++)if(glyph[p-chars][a]&(16>>b)){
            SDL_Rect q={x+b*size,y+a*size,size,size};SDL_RenderFillRect(r,&q);
        }
    }
}
static void disc(int x,int y,int radius,int c){
    color(c);
    for(int i=-radius;i<=radius;i++){
        int d=radius;while(d*d+i*i>radius*radius)d--;
        SDL_RenderDrawLine(r,x-d,y+i,x+d,y+i);
    }
}
typedef struct {int hat,axis[6],key[16];} State;
static void paint(State s,int n,int secs){
    char t[80]; int h=s.hat,x=s.axis[0],y=s.axis[1];
    color(BG);SDL_RenderClear(r);
    label(18,16,3,INK,"RG35XX / PAD TEST");
    label(433,20,2,DIM,"TEST03");
    snprintf(t,sizeof t,"%03d S",secs); label(562,20,2,MINT,t);
    box(16,52,296,201,CARD);box(328,52,296,201,CARD);
    label(32,66,2,MINT,"D-PAD / HAT0");label(344,66,2,GOLD,"LEFT STICK");
    box(140,135,48,38,TRACK);
    box(145,98,38,36,(h&1)?MINT:TRACK);box(145,174,38,36,(h&4)?MINT:TRACK);
    box(108,135,36,38,(h&8)?MINT:TRACK);box(184,135,36,38,(h&2)?MINT:TRACK);
    disc(164,154,10,BG);
    snprintf(t,sizeof t,"HAT %02d",h);label(128,224,2,h?MINT:DIM,t);
    box(422,99,109,109,TRACK);box(424,101,105,105,BG);
    box(476,101,1,105,TRACK);box(424,153,105,1,TRACK);
    disc(476+x*42/32767,153+y*42/32767,10,(x||y)?GOLD:DIM);
    snprintf(t,sizeof t,"X %6d  Y %6d",x,y);label(370,224,2,(x||y)?GOLD:DIM,t);
    for(int k=0;k<2;k++){
        int v=s.axis[k?5:2],left=k?328:16;
        box(left,263,296,37,CARD);
        snprintf(t,sizeof t,"%s %6d",k?"R2":"L2",v);label(left+12,275,2,INK,t);
        box(left+137,276,145,11,TRACK);
        if(v>-32768) box(left+137,276,(v+32768)*145/65535,11,GOLD);
    }
    label(18,314,2,DIM,"BUTTON INDEX");
    snprintf(t,sizeof t,"RX %6d  RY %6d",s.axis[3],s.axis[4]);label(384,314,2,DIM,t);
    for(int i=0;i<n;i++){
        int w=608/n,xx=16+i*w;
        box(xx,338,w-3,33,s.key[i]?MINT:CARD);
        snprintf(t,sizeof t,"%02d",i);label(xx+w/2-13,348,2,s.key[i]?BG:INK,t);
    }
    box(16,386,608,2,TRACK);
    label(18,399,2,INK,"HOLD L1 + R1");
    label(18,422,2,GOLD,"UP / STICK");
    label(213,422,2,MINT,"DOWN / D-PAD");
    label(412,422,2,INK,"RIGHT / BOTH");
    label(18,452,2,DIM,"HOLD START 2S TO EXIT");label(395,452,2,DIM,"AUTO EXIT AT ZERO");
    SDL_RenderPresent(r);
}
#ifndef PREVIEW
static int check_lib(void){
    Dl_info info;struct stat a,b;
    if(!dladdr(dlsym(RTLD_DEFAULT,"SDL_Init"),&info))return 0;
    printf("SDL loaded: %s\n",info.dli_fname);
    return !stat(info.dli_fname,&a)&&!stat("lib/libSDL2-2.0.so.0",&b)
        &&a.st_dev==b.st_dev&&a.st_ino==b.st_ino;
}
int main(int argc,char **argv){
    SDL_Window *w=NULL;SDL_Joystick *j=NULL;SDL_GameController *gc=NULL;
    int rc=1,idx=-1,nb=0,start=8; Uint32 held=0; State last={0};
    (void)argc;(void)argv;
    setvbuf(stdout,NULL,_IOLBF,0);
    if(!check_lib()){puts("Wrong SDL2 library");return 1;}
    SDL_SetHint(SDL_HINT_RENDER_DRIVER,"opengles2");
    if(SDL_Init(SDL_INIT_VIDEO|SDL_INIT_GAMECONTROLLER)<0)goto done;
    SDL_GL_SetAttribute(SDL_GL_CONTEXT_PROFILE_MASK,SDL_GL_CONTEXT_PROFILE_ES);
    SDL_GL_SetAttribute(SDL_GL_CONTEXT_MAJOR_VERSION,2);
    SDL_GL_SetAttribute(SDL_GL_CONTEXT_MINOR_VERSION,0);
    w=SDL_CreateWindow("PadView",0,0,640,480,SDL_WINDOW_FULLSCREEN|SDL_WINDOW_OPENGL);
    if(!w)goto done;
    r=SDL_CreateRenderer(w,-1,SDL_RENDERER_ACCELERATED|SDL_RENDERER_PRESENTVSYNC);
    if(!r)r=SDL_CreateRenderer(w,-1,SDL_RENDERER_ACCELERATED);
    if(!r)goto done;
    for(int i=0;i<SDL_NumJoysticks();i++){
        const char *s=SDL_JoystickNameForIndex(i);printf("pad %d %s\n",i,s?s:"?");
        if(s&&!strcmp(s,"RG35XX Gamepad")){idx=i;break;}
    }
    if(idx<0){puts("RG35XX Gamepad missing");goto done;}
    j=SDL_JoystickOpen(idx);if(!j)goto done;
    nb=SDL_JoystickNumButtons(j);
    printf("axes=%d hats=%d buttons=%d\n",SDL_JoystickNumAxes(j),SDL_JoystickNumHats(j),nb);
    if(SDL_JoystickNumAxes(j)<6||SDL_JoystickNumHats(j)<1||nb<1||nb>16)goto done;
    if(SDL_IsGameController(idx)){
        gc=SDL_GameControllerOpen(idx);
        if(gc){
            char *m=SDL_GameControllerMapping(gc);printf("mapping=%s\n",m?m:"none");SDL_free(m);
            SDL_GameControllerButtonBind b=SDL_GameControllerGetBindForButton(gc,SDL_CONTROLLER_BUTTON_START);
            if(b.bindType==SDL_CONTROLLER_BINDTYPE_BUTTON)start=b.value.button;
        }
    }
    printf("start index=%d\n",start);
    Uint32 begin=SDL_GetTicks();
    for(;;){
        SDL_Event e;State s={0};Uint32 now=SDL_GetTicks(),dt=now-begin;
        while(SDL_PollEvent(&e))if(e.type==SDL_QUIT){rc=0;goto done;}
        if(!SDL_JoystickGetAttached(j)){puts("disconnected");goto done;}
        if(dt>=180000)break;
        s.hat=SDL_JoystickGetHat(j,0);
        for(int i=0;i<6;i++)s.axis[i]=SDL_JoystickGetAxis(j,i);
        unsigned bits=0;
        for(int i=0;i<nb;i++){s.key[i]=SDL_JoystickGetButton(j,i);if(s.key[i])bits|=1u<<i;}
        if(start>=0&&start<nb&&s.key[start]){if(!held)held=now;else if(now-held>=2000)break;}else held=0;
        if(!dt||memcmp(&s,&last,sizeof s)){
            printf("%u hat=%d xy=%d,%d z=%d rz=%d buttons=%04x",dt,s.hat,s.axis[0],s.axis[1],s.axis[2],s.axis[5],bits);
            if(gc)printf(" controller_xy=%d,%d",SDL_GameControllerGetAxis(gc,SDL_CONTROLLER_AXIS_LEFTX),SDL_GameControllerGetAxis(gc,SDL_CONTROLLER_AXIS_LEFTY));
            puts("");last=s;
        }
        paint(s,nb,180-(int)(dt/1000));SDL_Delay(12);
    }
    rc=0;
done:
    if(rc)fprintf(stderr,"Test failed: %s\n",SDL_GetError());
    if(gc)SDL_GameControllerClose(gc);
    if(j)SDL_JoystickClose(j);
    if(r)SDL_DestroyRenderer(r);
    if(w)SDL_DestroyWindow(w);
    SDL_Quit();return rc;
}
#endif
