#include "gms.h"
#include <stdio.h>
#include <string.h>
int main(int argc,char **argv) {
    if (argc!=3 || !enter_system(argv[1])) return 2;
    Settings s; Hash version;
    if (!inspect(&s,version)) { puts(problem); return 3; }
    if (!strcmp(argv[2],"save")) {
        s.margin=42;
        if (!save(&s,version)) { puts(problem); return 4; }
    }
    if (!strcmp(argv[2],"conflict")) {
        FILE *f=fopen(CFG,"w");
        if (!f) return 5;
        fputs("{\"external\":true}",f); fclose(f);
        if (save(&s,version)) return 6;
    }
    return 0;
}
