#include "gms.h"
#include <errno.h>
#include <fcntl.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>
#include <unistd.h>
/* Enhanced firmware is already patched: only edit skin/settings.json. */
int inspect(Settings *s,Hash version) {
    Blob b={0};
    if (!read_blob(CFG,&b)) return 0;
    int ok=settings_read(&b,s);
    if (ok) memcpy(version,b.hash,sizeof(Hash));
    free(b.data);
    return ok;
}
int save(const Settings *s,const Hash version) {
    Blob old={0},next={0},check={0};
    char temp[]="skin/.gms-settings-XXXXXX";
    int fd=-1,ok=read_blob(CFG,&old),created=0;
    if (ok && strcmp(version,old.hash))
        ok=fail(TR("Настройки изменились на карте. Откройте заново.","Settings changed on the card. Reopen the application."));
    if (ok) ok=settings_write(&old,NULL,s,&next);
    if (ok) { fd=mkstemp(temp); created=fd>=0; ok=created; }
    if (ok) {
        struct stat st;
        ok=!fstat(fd,&st);
        if (ok && (st.st_mode&0777)!=old.mode && fchmod(fd,old.mode) && errno!=EPERM) ok=0;
    }
    size_t pos=0;
    while (ok && pos<next.len) {
        ssize_t n=write(fd,next.data+pos,next.len-pos);
        if (n<0 && errno==EINTR) continue;
        if (n<=0) ok=0; else pos+=(size_t)n;
    }
    if (ok && fsync(fd)) ok=0;
    if (fd>=0 && close(fd)) ok=0;
    if (ok) ok=read_blob(CFG,&check) && !strcmp(version,check.hash);
    if (ok) ok=!rename(temp,CFG);
    if (ok) {
        int dir=open("skin",O_RDONLY|O_DIRECTORY);
        if (dir<0) ok=0;
        else { ok=!fsync(dir); close(dir); }
    }
    if (created) unlink(temp);
    free(old.data); free(next.data); free(check.data);
    return ok || fail(TR("Не удалось сохранить настройки. Откройте приложение заново.",
                        "Could not save settings. Reopen the application."));
}
