#define _DEFAULT_SOURCE 1
#include <assert.h>
#include <errno.h>
#include <stdlib.h>
#include <stdio.h>
#include <string.h>
#include <sys/ioctl.h>
#include <sys/time.h>
#include <stdint.h>
typedef uint8_t Uint8;
typedef uint16_t Uint16;
typedef uint32_t Uint32;
typedef struct { Uint8 data[16]; } SDL_JoystickGUID;
typedef enum { SDL_FALSE, SDL_TRUE } SDL_bool;
#define SDL_VIDEO_DRIVER_POWERVR 1
#include "SDL_sysjoystick_c.h"
typedef struct { const char *name; struct joystick_hwdata *hwdata; } SDL_Joystick;
#define SDL_PRESSED 1
#define SDL_RELEASED 0
#define SDL_HAT_UP 1
#define SDL_HAT_RIGHT 2
#define SDL_HAT_DOWN 4
#define SDL_HAT_LEFT 8
#define SDL_HAT_CENTERED 0
#define SDL_JOYSTICK_AXIS_MIN (-32768)
#define SDL_JOYSTICK_AXIS_MAX 32767
#define SDL_Log(...) ((void)0)
#define SDL_AssertJoysticksLocked() ((void)0)
#define SDL_FALLTHROUGH __attribute__((fallthrough))
#define SDL_assert assert
#define SDL_arraysize(a) ((int)(sizeof(a)/sizeof(*(a))))
#define SDL_zeroa(a) memset(a,0,sizeof(a))
#define SDL_getenv getenv
#define SDL_strcmp strcmp
#define NBITS(k) (((k)+63)/64)
#define test_bit(i,a) (((a)[(i)/64]>>((i)%64))&1UL)
#define AxisCorrect(j,i,v) (v)
#define HandleBall(j,b,i,v) ((void)0)
static int axes[8], buttons[16], hat_seen, raw[ABS_MAX], select_raw, shoulders_raw, sent, count;
static struct input_event queue[64];
static struct joystick_hwdata hw;
static SDL_Joystick pad;
static int mockread(int fd, struct input_event *ev, size_t size){
    (void)fd;
    if(!count){errno=EAGAIN;return -1;}
    assert(size>=count*sizeof(*ev));
    memcpy(ev,queue,count*sizeof(*ev));
    int n=count; count=0;return (int)(n*sizeof(*ev));
}
static int mockioctl(int fd, unsigned long req, void *buf){
    (void)fd;
    if(req==EVIOCGKEY(NBITS(KEY_MAX)*sizeof(unsigned long))){
        ((unsigned long *)buf)[BTN_SELECT/64]=(unsigned long)select_raw<<(BTN_SELECT%64);
        if(shoulders_raw){
            ((unsigned long *)buf)[BTN_TL/64]|=1UL<<(BTN_TL%64);
            ((unsigned long *)buf)[BTN_TR/64]|=1UL<<(BTN_TR%64);
        }
        return 0;
    }
    for(int i=0;i<ABS_MAX;i++) if(req==EVIOCGABS(i)){
        ((struct input_absinfo *)buf)->value=raw[i];
        return 0;
    }
    return -1;
}
#define read mockread
#define ioctl mockioctl
#define SDL_PrivateJoystickAxis(j,i,v) (axes[(i)]=(v))
#define SDL_PrivateJoystickButton(j,i,v) do{buttons[i]=v;if((i)==3 && (v))sent++;}while(0)
#define SDL_PrivateJoystickHat(j,i,v) do{assert((i)==1);hat_seen=(v);}while(0)
#define HandleHat(j,idx,axis,v) do{(void)(idx);(void)(axis);hat_seen=(v)?99:0;}while(0)
/* INSERT_DRIVER */
static void add(int type,int code,int value){
    assert(count<32);
    queue[count++]=(struct input_event){.type=type,.code=code,.value=value};
}
static void flush(void){add(EV_SYN,SYN_REPORT,0);HandleInputEvents(&pad);}
static void init(int mode,int hot,const char *name){
    memset(&hw,0,sizeof hw);memset(raw,0,sizeof raw);memset(buttons,0,sizeof buttons);
    memset(axes,0,sizeof axes);shoulders_raw=select_raw=sent=count=hat_seen=0;
    char mode_str[16];
    snprintf(mode_str,sizeof mode_str,"%d",mode);
    setenv("SDL_RG35XX_DPAD_ANALOG",mode_str,1);
    setenv("SDL_RG35XX_DPAD_ANALOG_SWITCH",hot?"1":"0",1);
    hw.fresh=hw.has_hat[0]=SDL_TRUE;hw.hats_indices[0]=1;
    hw.has_abs[ABS_X]=hw.has_abs[ABS_Y]=hw.has_abs[ABS_Z]=hw.has_abs[ABS_RZ]=SDL_TRUE;
    hw.abs_map[ABS_X]=4;hw.abs_map[ABS_Y]=2;hw.abs_map[ABS_Z]=5;hw.abs_map[ABS_RZ]=0;
    hw.has_key[BTN_SELECT]=hw.has_key[BTN_MODE]=SDL_TRUE;
    hw.key_map[BTN_SELECT]=3;hw.key_map[BTN_MODE]=9;
    hw.has_key[BTN_TL]=hw.has_key[BTN_TR]=SDL_TRUE;
    hw.key_map[BTN_TL]=6;hw.key_map[BTN_TR]=7;
    pad=(SDL_Joystick){name,&hw};
}
static void direction(int x,int y){add(EV_ABS,ABS_HAT0X,x);add(EV_ABS,ABS_HAT0Y,y);flush();}
static void select_key(int v){add(EV_KEY,BTN_SELECT,v);flush();}
static void shoulders(int mask){
    add(EV_KEY,BTN_TL,mask&1);add(EV_KEY,BTN_TR,!!(mask&2));flush();
    assert(buttons[6]==(mask&1)&&buttons[7]==!!(mask&2));
}
int main(void){
    const char *name="RG35XX Gamepad";
    init(0,0,name);direction(0,-1);assert(!hw.dpad.active&&hat_seen==99);
    init(1,1,"USB Pad");direction(0,1);assert(!hw.dpad.active&&hat_seen==99);
    init(1,1,name);hw.has_abs[ABS_Y]=SDL_FALSE;flush();assert(!hw.dpad.active);
    init(1,0,name);raw[ABS_HAT0X]=1;flush();assert(axes[4]==32767);
    select_key(1);assert(buttons[3]);direction(0,-1);assert(buttons[3]&&hw.dpad.mode);
    select_key(0);assert(!buttons[3]);
    puts("OK default, external pad, missing axis, initial snapshot, unmodified SELECT");
    for(int mode=0;mode<3;mode++){
        init(mode,1,name);flush();
        for(int x=-1;x<=1;x++) for(int y=-1;y<=1;y++){
            direction(x,y);
            assert(hat_seen==(mode==1?0:((x<0?8:x>0?2:0)|(y<0?1:y>0?4:0))));
            assert(axes[4]==(mode!=0?(x<0?-32768:x>0?32767:0):0));
            assert(axes[2]==(mode!=0?(y<0?-32768:y>0?32767:0):0));
        }
        for(int mask=0;mask<4;mask++){
            add(EV_ABS,ABS_Z,(mask&1)?255:0);add(EV_ABS,ABS_RZ,(mask&2)?255:0);
            add(EV_KEY,BTN_MODE,mask&1);flush();
            assert(axes[5]==((mask&1)?255:0)&&axes[0]==((mask&2)?255:0));
            assert(buttons[9]==(mask&1)&&(int)hw.dpad.mode==mode);
        }
    }
    puts("OK 27 direction states, MENU, L2, R2, L2+R2 (raw passthrough)");
    init(0,1,name);flush();
    select_key(1);assert(buttons[3]&&sent==1);direction(0,-1);
    assert(hat_seen==1&&!hw.dpad.mode);select_key(0);assert(!buttons[3]);
    for(int mask=1;mask<=2;mask++){
        direction(0,0);shoulders(mask);direction(0,-1);
        assert(!hw.dpad.mode&&hat_seen==1);
    }
    shoulders(3);assert(!hw.dpad.mode&&hat_seen==1);
    direction(0,0);direction(1,-1);assert(!hw.dpad.mode&&hat_seen==3);
    direction(0,0);direction(0,-1);assert(hw.dpad.mode&&!hat_seen&&!axes[2]);
    shoulders(0);direction(0,-1);assert(!axes[2]);
    direction(0,0);direction(-1,1);assert(axes[4]==-32768&&axes[2]==32767);
    direction(0,0);shoulders(3);direction(0,-1);assert(hw.dpad.mode&&!axes[2]);
    direction(0,0);direction(0,1);assert(!hw.dpad.mode&&!hat_seen&&!axes[2]);
    direction(0,0);direction(0,1);assert(!hw.dpad.mode&&!hat_seen);
    shoulders(0);direction(0,0);direction(0,1);assert(hat_seen==4&&sent==1);
    add(EV_SYN,SYN_REPORT,0);direction(0,0);
    add(EV_ABS,ABS_HAT0Y,-1);add(EV_KEY,BTN_TL,1);add(EV_KEY,BTN_TR,1);flush();
    assert(hw.dpad.mode&&!axes[2]&&!hat_seen);
    puts("OK SELECT passthrough, L1/R1, explicit modes, repeat, center lock, event order");
    init(0,1,name);shoulders_raw=1;raw[ABS_HAT0Y]=-1;flush();
    assert(!hw.dpad.mode&&buttons[6]&&buttons[7]);
    direction(0,0);
    add(EV_ABS,ABS_HAT0Y,-1);add(EV_SYN,SYN_DROPPED,0);add(EV_KEY,BTN_TR,0);flush();
    assert(!hw.dpad.mode&&!sent);
    init(1,1,name);direction(-1,-1);add(EV_SYN,SYN_DROPPED,0);flush();
    assert(hw.dpad.mode&&!axes[2]&&!axes[4]);
    puts("OK held keys at open, SYN_DROPPED recovery");

    /* Combined mode without runtime switching. */
    init(2,0,name);flush();
    assert(hw.dpad.active && hw.dpad.mode==2);
    shoulders(3);direction(0,-1);
    assert(hw.dpad.mode==2 && hat_seen==1 && axes[2]==-32768);
    direction(0,0);shoulders(0);

    /* Invalid mode must preserve normal SDL behavior. */
    init(3,0,name);flush();
    assert(!hw.dpad.active);

    /* Combined mode: every transition between all three modes. */
    for(int from=0;from<3;from++){
        for(int to=0;to<3;to++){
            init(from,1,name);flush();
            assert(hw.dpad.mode==from);

            shoulders(3);

            /* Left and diagonals must not switch modes. */
            direction(-1,0);
            assert(hw.dpad.mode==from);
            direction(0,0);
            direction(1,-1);
            assert(hw.dpad.mode==from);
            direction(0,0);

            /* Explicit mode selection. */
            direction(to==2?1:0,to==1?-1:to==0?1:0);
            assert(hw.dpad.mode==to);
            assert(!hat_seen && !axes[4] && !axes[2]);

            /* Direction remains consumed until centered. */
            shoulders(0);
            direction(to==2?1:0,to==1?-1:to==0?1:0);
            assert(!hat_seen && !axes[4] && !axes[2]);

            direction(0,0);
            direction(1,-1);
            assert(hat_seen==(to==1?0:3));
            assert(axes[4]==(to==0?0:32767));
            assert(axes[2]==(to==0?0:-32768));

            direction(0,0);
            assert(!hat_seen && !axes[4] && !axes[2]);
        }
    }

    /* Restore combined mode after dropped kernel events. */
    init(2,1,name);flush();
    direction(-1,-1);
    raw[ABS_HAT0X]=1;
    raw[ABS_HAT0Y]=1;
    add(EV_SYN,SYN_DROPPED,0);flush();

    assert(hw.dpad.mode==2);
    assert(hat_seen==6);
    assert(axes[4]==32767 && axes[2]==32767);

    direction(0,0);
    assert(!hat_seen && !axes[4] && !axes[2]);

    puts("OK combined mode, invalid mode, all 9 mode transitions");
    puts("OK combined mode SYN_DROPPED recovery");
    puts("ALL TEST03 CHECKS PASSED");
}
