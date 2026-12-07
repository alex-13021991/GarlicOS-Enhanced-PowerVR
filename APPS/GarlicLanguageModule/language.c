#include "language.h"
#include <errno.h>
#include <fcntl.h>
#include <limits.h>
#include <stdio.h>
#include <string.h>
#include <sys/stat.h>
#include <unistd.h>
int app_directory(char *out,size_t size) {
    if (!out || size<2) return 0;
    ssize_t n=readlink("/proc/self/exe",out,size-1);
    if (n<=0 || (size_t)n>=size-1) return 0;
    out[n]=0;
    char *p=strrchr(out,'/');
    if (!p) return 0;
    if (p==out) p++;
    *p=0;
    return 1;
}
static int read_text(const char *path,char *out,size_t cap) {
    int fd=open(path,O_RDONLY|O_NONBLOCK);
    if (fd<0) return 0;
    struct stat st;
    size_t used=0;
    int ok=!fstat(fd,&st) && S_ISREG(st.st_mode);
    while (ok && used<cap-1) {
        ssize_t n=read(fd,out+used,cap-1-used);
        if (n<0 && errno==EINTR) continue;
        if (n<0) { ok=0; break; }
        if (!n) break;
        used+=(size_t)n;
    }
    char extra;
    if (ok && used==cap-1 && read(fd,&extra,1)!=0) ok=0;
    close(fd);
    if (!ok || memchr(out,0,used)) return 0;
    out[used]=0;
    return 1;
}
static char *trim(char *s) {
    while (*s==' ' || *s=='\t' || *s=='\r' || *s=='\n') s++;
    size_t n=strlen(s);
    while (n && (s[n-1]==' ' || s[n-1]=='\t' || s[n-1]=='\r' || s[n-1]=='\n')) s[--n]=0;
    return s;
}
static char *bom(char *s) { return !strncmp(s,"\xef\xbb\xbf",3) ? s+3 : s; }
static int shell_language(const char *path,AppLanguage *out) {
    char text[512];
    if (!path || !read_text(path,text,sizeof text)) return 0;
    char *s=trim(bom(text));
    if (!strcmp(s,"Русский язык")) { *out=APP_RU; return 1; }
    /* Verified against the supplied firmware's CFW/lang JSON filenames. */
    static const char *names[]={"English","Bahasa Indonesia","Català","Deutsch",
        "Español","Filipino","Français","Italiano","Nederlands","Português (Brasil)",
        "Português","Tiếng Việt","Ελληνικά","Български","ไทย","日本語","简体中文","繁體中文"};
    for (size_t i=0;i<sizeof names/sizeof *names;i++)
        if (!strcmp(s,names[i])) { *out=APP_EN; return 1; }
    return 0;
}
static AppLanguage ini_language(char *text) {
    int general=0,found=0,bad=0;
    AppLanguage result=APP_EN;
    char *save=NULL;
    for (char *line=strtok_r(bom(text),"\n",&save);line;line=strtok_r(NULL,"\n",&save)) {
        char *s=trim(line);
        if (!*s || *s==';' || *s=='#') continue;
        if (*s=='[') {
            general=!strcmp(s,"[General]");
            if (!strchr(s,']')) bad=1;
            continue;
        }
        if (!general) continue;
        char *eq=strchr(s,'=');
        if (!eq) { bad=1; continue; }
        *eq=0;
        if (strcmp(trim(s),"language")) continue;
        char *value=trim(eq+1);
        if (found++) bad=1;
        if (!strcmp(value,"ru")) result=APP_RU;
        else if (!strcmp(value,"en")) result=APP_EN;
        else bad=1;
    }
    return found && !bad ? result : APP_EN;
}
AppLanguage app_language_detect(const char *shell_flag,const char *local_dir) {
    AppLanguage result;
    if (shell_language(shell_flag,&result)) return result;
    char path[PATH_MAX],text[8192];
    if (!local_dir || local_dir[0]!='/' ||
        snprintf(path,sizeof path,"%s/config.ini",local_dir)>=(int)sizeof path) return APP_EN;
    struct stat st;
    if (!lstat(path,&st)) return read_text(path,text,sizeof text) ? ini_language(text) : APP_EN;
    if (errno!=ENOENT) return APP_EN;
    /* Never truncate an existing INI, including a concurrent creation. */
    int fd=open(path,O_WRONLY|O_CREAT|O_EXCL,0644);
    if (fd>=0) {
        const char initial[]="[General]\nlanguage=en\n";
        size_t pos=0;
        while (pos<sizeof initial-1) {
            ssize_t n=write(fd,initial+pos,sizeof initial-1-pos);
            if (n<0 && errno==EINTR) continue;
            if (n<=0) break;
            pos+=(size_t)n;
        }
        close(fd);
    } else if (errno==EEXIST && read_text(path,text,sizeof text)) return ini_language(text);
    return APP_EN;
}
