#include "language.h"
#include <limits.h>
#include <stdio.h>
int main(void) {
    char dir[PATH_MAX];
    AppLanguage lang=APP_EN;
    if (app_directory(dir,sizeof dir))
        lang=app_language_detect("/mnt/mmc/CFW/language.flag",dir);
    puts(lang==APP_RU ? "ru" : "en");
    return 0;
}
