#include "gms.h"
#include "sha256.h"
#include <errno.h>
#include <fcntl.h>
#include <stdarg.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/file.h>
#include <sys/stat.h>
#include <unistd.h>

char problem[512];
int fail(const char *fmt,...) {
    va_list ap; va_start(ap,fmt); vsnprintf(problem,sizeof problem,fmt,ap); va_end(ap);
    return 0;
}
void fingerprint(Blob *b) {
    SHA256_CTX ctx; unsigned char digest[32];
    sha256_init(&ctx); sha256_update(&ctx,(const unsigned char *)b->data,b->len);
    sha256_final(&ctx,digest);
    for (size_t i=0;i<sizeof digest;i++) sprintf(b->hash+2*i,"%02x",digest[i]);
}
int exists(const char *path) {
    struct stat st;
    if (lstat(path,&st)==0) return 1;
    if (errno==ENOENT) return 0;
    fail(TR("Не удалось проверить %s (%d).","Could not check %s (%d)."),path,errno);
    return -1;
}
int read_blob(const char *path,Blob *b) {
    struct stat st;
    int fd=open(path,O_RDONLY|O_NOFOLLOW|O_NONBLOCK);
    if (fd<0) return fail(TR("Не удалось открыть %s (%d).","Could not open %s (%d)."),path,errno);
    int ok=fstat(fd,&st)==0 && S_ISREG(st.st_mode) && st.st_size>=0 && st.st_size<=(off_t)FILE_LIMIT;
    if (ok) {
        b->len=(size_t)st.st_size; b->mode=st.st_mode&0777;
        b->data=malloc(b->len+1);
        ok=b->data!=NULL;
    }
    size_t pos=0;
    while (ok && pos<b->len) {
        ssize_t n=read(fd,b->data+pos,b->len-pos);
        if (n<0 && errno==EINTR) continue;
        if (n<=0) ok=0; else pos+=(size_t)n;
    }
    char extra;
    if (ok) ok=read(fd,&extra,1)==0;
    if (close(fd)) ok=0;
    if (!ok) { free(b->data); b->data=NULL; return fail(TR("Ошибка чтения или типа файла %s.","Read error or invalid file type: %s."),path); }
    b->data[b->len]=0; fingerprint(b);
    return 1;
}
int enter_system(const char *cfw) {
    static int lockfd=-1;
    int fd=open(cfw,O_RDONLY|O_DIRECTORY|O_NOFOLLOW);
    if (fd<0) return fail(TR("Системная папка CFW на TF1 недоступна.","The CFW system directory on TF1 is unavailable."));
    if (flock(fd,LOCK_EX|LOCK_NB) || fchdir(fd)) {
        close(fd); return fail(TR("Системная папка занята или недоступна.","The system directory is busy or unavailable."));
    }
    struct stat skin,base;
    if (lstat("skin",&skin) || fstat(fd,&base) || !S_ISDIR(skin.st_mode) || skin.st_dev!=base.st_dev) {
        close(fd); return fail(TR("Папка CFW/skin недоступна на системной карте.","CFW/skin is unavailable on the system card."));
    }
    if (lockfd>=0) close(lockfd);
    lockfd=fd;
    return 1;
}

