#include "markers.h"
#include <sys/stat.h>
#include <errno.h>
#include <fcntl.h>
#include <unistd.h>
const int counts[TABS]={3,6,3,3};
const char *const names[TABS][MAX_ROWS]={
    {"enableADB","enableMTP","enableUSBHost"},
    {"enableSwap","enableZRAM8","enableZRAM16","enableZRAM32","enableZRAM64","enableZRAM128"},
    {"enableDebug","waitForUSB","enablePowerVR"},
    {"enablePVRTests","enableXSGX","enablePVRLegacyEnv"}
};
int read_tab(int dir,int tab) {
    int mask=0;
    for(int i=0;i<counts[tab];i++) {
        struct stat st;
        if(fstatat(dir,names[tab][i],&st,AT_SYMLINK_NOFOLLOW)==0) {
            if(!S_ISREG(st.st_mode)) return -1;
            mask |= 1<<i;
        } else if(errno!=ENOENT) return -1;
    }
    return mask;
}
int toggle(int tab,int mask,int row) {
    int bit=1<<row;
    if(mask&bit) return mask & ~bit;
    if(tab==0) mask &= row==2 ? ~3 : ~4;
    if(tab==1 && row>0) mask &= 1;
    return mask|bit;
}
static int update(int dir,int tab,int from,int to) {
    /* Remove conflicting markers before enabling their replacement. */
    for(int i=0;i<counts[tab];i++)
        if((from & ~to) & (1<<i))
            if(unlinkat(dir,names[tab][i],0)) return -1;
    for(int i=0;i<counts[tab];i++)
        if((to & ~from) & (1<<i)) {
            int fd=openat(dir,names[tab][i],O_CREAT|O_EXCL|O_WRONLY|O_NOFOLLOW,0644);
            if(fd<0 || close(fd)) return -1;
        }
    return read_tab(dir,tab)==to ? 0 : -1;
}
enum Result apply_tab(int dir,int tab,int saved,int wanted,Remount remount) {
    int actual=read_tab(dir,tab);
    if(actual<0) return READ_ERROR;
    if(actual!=saved) return CONFLICT;
    if(actual==wanted) return UNCHANGED;
    unsigned sizes=(unsigned)wanted>>1;
    if((tab==0 && (wanted&4) && (wanted&3)) ||
       (tab==1 && (sizes & (sizes-1)))) return INVALID;
    if(remount(1)) return RW_ERROR;
    enum Result rc=OK;
    actual=read_tab(dir,tab);
    if(actual!=saved) rc=CONFLICT;
    else if(update(dir,tab,saved,wanted)) {
        rc=WRITE_ERROR;
        int partial=read_tab(dir,tab);
        if(partial>=0) (void)update(dir,tab,partial,saved);
    }
    sync();
    return remount(0) ? RO_ERROR : rc;
}
