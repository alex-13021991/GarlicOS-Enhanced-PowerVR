#include "markers.h"
#include <fcntl.h>
#include <unistd.h>
#include <assert.h>
#include <stdlib.h>
#include <stdio.h>
static int calls,deny,deny_ro;
static int mock(int rw){calls=calls*10+(rw?1:2);return rw?deny:deny_ro;}
int main(int argc,char **argv){
 assert(argc==2);
 int fd=open(argv[1],O_DIRECTORY|O_RDONLY);
 assert(fd>=0);
 int usb=toggle(0,toggle(0,0,0),1),ram=toggle(1,toggle(1,1,2),4);
 assert(usb==3 && ram==17 && toggle(1,ram,4)==1);
 assert(toggle(0,usb,2)==4 && toggle(0,4,0)==1 && toggle(0,4,1)==2);
 assert(read_tab(fd,0)==0 && read_tab(fd,1)==0 && calls==0);
 assert(apply_tab(fd,1,0,ram,mock)==OK && calls==12);
 assert(read_tab(fd,0)==0 && read_tab(fd,1)==17);
 calls=0;
 assert(apply_tab(fd,1,17,17,mock)==UNCHANGED && calls==0);
 assert(apply_tab(fd,0,0,usb,mock)==OK && calls==12);
 calls=0;deny=1;
 assert(apply_tab(fd,0,3,4,mock)==RW_ERROR && calls==1 && read_tab(fd,0)==3);
 calls=0;deny=0;
 assert(apply_tab(fd,0,3,4,mock)==OK && calls==12 && read_tab(fd,0)==4);
 calls=0;
 assert(apply_tab(fd,0,0,2,mock)==CONFLICT && !calls);
 assert(apply_tab(fd,1,17,7,mock)==INVALID && !calls);
 deny_ro=1;
 assert(apply_tab(fd,2,0,7,mock)==RO_ERROR && calls==12);
 assert(read_tab(fd,3)==0 && read_tab(fd,1)==17);
 assert(symlinkat("/unrelated",fd,"enablePVRTests")==0);
 calls=0;
 assert(apply_tab(fd,3,0,1,mock)==READ_ERROR && !calls);
 puts("PASS: staged selection, tab isolation, conflict rules, remount errors and symlink handling");
}
