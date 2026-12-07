#include "language.h"
#include <limits.h>
#include <stdio.h>
#include <string.h>
int main(int argc,char **argv) {
    char dir[PATH_MAX];
    if (argc!=3) return 2;
    const char *p=argv[2];
    if (!strcmp(p,"self")) {
        if (!app_directory(dir,sizeof dir)) return 3;
        p=dir;
    }
    puts(app_language_detect(argv[1],p)==APP_RU ? "ru" : "en");
    return 0;
}
