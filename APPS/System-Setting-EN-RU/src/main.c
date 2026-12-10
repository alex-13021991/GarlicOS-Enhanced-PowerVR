#include "ui.h"
#include "markers.h"
#include "language.h"
#include <fcntl.h>
#include <unistd.h>
#include <stdio.h>
#include <errno.h>
#include <sys/file.h>
#include <sys/wait.h>
static AppLanguage lang;
#define T(ru,en) (lang==APP_RU ? (ru) : (en))
static const char *const titles[][2]={{"USB Manager","USB Manager"},{"Swap и ZRAM","Swap and ZRAM"},{"Расширенные функции","Advanced features"},{"Экспериментальные функции","Experimental features"}};
static const char *const labels[][6][2]={
 {{"ADB","ADB"},{"MTP","MTP"},{"USB Host","USB Host"}},
 {{"Swap 512 МиБ","Swap 512 MiB"},{"ZRAM 8 МиБ","ZRAM 8 MiB"},{"ZRAM 16 МиБ","ZRAM 16 MiB"},{"ZRAM 32 МиБ","ZRAM 32 MiB"},{"ZRAM 64 МиБ","ZRAM 64 MiB"},{"ZRAM 128 МиБ","ZRAM 128 MiB"}},
 {{"Расширенная диагностика","Extended diagnostics"},{"Задержка инициализации USB","Wait for USB"},{"Ускоритель PowerVR","PowerVR acceleration"}},
 {{"Тесты GPU","GPU tests"},{"Запуск XSGX","Start XSGX"},{"Окружение PowerVR Koriki","Legacy PowerVR environment"}}
};
static int saved[TABS],draft[TABS],cursor[TABS],tab;
static const char *notice;
static int remount(int writable) {
    pid_t p=fork(); if(p<0) return -1;
    if(!p) { execl("/bin/mount","mount","-o",writable?"remount,rw":"remount,ro","/misc",(char*)0); _exit(127); }
    int status; while(waitpid(p,&status,0)<0) if(errno!=EINTR) return -1;
    return WIFEXITED(status) && !WEXITSTATUS(status) ? 0 : -1;
}
static void draw(void) {
    int en=lang==APP_EN;
    const char *tabs[]={"USB","Swap / ZRAM",T("Расширенные","Advanced"),T("Эксперимент.","Experimental")};
    page("System Setting",NULL);
    for(int i=0;i<TABS;i++){
        box(10+155*i,58,150,32,i==tab?(i>=2?0x75373a:0x305265):0x202832);
        center(10+155*i,63,150,tabs[i],small,i>=2?(SDL_Color){255,165,157,0}:C_TEXT);
    }
    text(20,97,titles[tab][en],font,tab>=2?C_RED:C_TEXT,605);
    if(tab>=2){
        text(20,128,T("Опасные функции. Изменение этих настроек","Dangerous features. Changing these settings"),small,C_RED,605);
        text(20,150,T("может привести к неработоспособности системы.","may prevent the system from working."),small,C_RED,605);
    }
    for(int i=0;i<counts[tab];i++){
        int y=(tab>=2?180:128)+i*32;
        if(i==cursor[tab]) box(16,y,608,30,0x305265);
        outline(28,y+4,21,21,0xaabac5);
        if(saved[tab]>=0 && (draft[tab]&(1<<i))) {
            for(int k=0;k<6;k++) box(30+k,y+13+k,2,2,0xbfeaca);
            for(int k=0;k<11;k++) box(35+k,y+18-k,2,2,0xbfeaca);
        }
        text(62,y+2,labels[tab][i][en],small,C_TEXT,540);
    }
    text(20,330,notice?notice:saved[tab]<0?T("Не удалось прочитать /misc.","Cannot read /misc."):
        draft[tab]!=saved[tab]?T("Есть неприменённые изменения","Unapplied changes"):"",small,C_ACCENT,605);
    button(18,360,250,T("Применить","Apply"),cursor[tab]==counts[tab],0);
    text(18,410,T("Применяются изменения только текущей вкладки","Applies changes to the current tab only"),small,C_TEXT,605);
    footer(T("L/R Вкладки    ↑↓ Выбор    A Подтвердить    B Выход","L/R Tabs    ↑↓ Select    A Confirm    B Exit")); flip();
}
int main(void) {
    char dir[4096];
    if(!app_directory(dir,sizeof dir)||chdir(dir)) return 1;
    lang=app_language_detect("/mnt/mmc/CFW/language.flag",dir);
    if(!ui_init("System Setting")) return 1;
    int fd=open("/misc",O_RDONLY|O_DIRECTORY|O_NOFOLLOW);
    for(int i=0;i<TABS;i++) saved[i]=draft[i]=read_tab(fd,i);
    int redraw=1;
    while(!stopping){
        if(redraw) draw();
        int k=key(); redraw=k!=KEY_NONE;
        if(k==KEY_B||k==KEY_MENU||k==KEY_QUIT) break;
        if(k==KEY_LEFT||k==KEY_L||k==KEY_RIGHT||k==KEY_R){tab=(tab+(k==KEY_LEFT||k==KEY_L?3:1))%4;notice=NULL;}
        else if(k==KEY_UP||k==KEY_DOWN) cursor[tab]=(cursor[tab]+(k==KEY_UP?counts[tab]:1))%(counts[tab]+1);
        else if(k==KEY_A && cursor[tab]<counts[tab] && saved[tab]>=0){draft[tab]=toggle(tab,draft[tab],cursor[tab]);notice=NULL;}
        else if(k==KEY_A && cursor[tab]==counts[tab]){
            if(fd<0) fd=open("/misc",O_RDONLY|O_DIRECTORY|O_NOFOLLOW);
            enum Result r=READ_ERROR;
            if(fd>=0 && !flock(fd,LOCK_EX|LOCK_NB)){
                r=apply_tab(fd,tab,saved[tab],draft[tab],remount);
                if(r!=INVALID && r!=RW_ERROR) saved[tab]=draft[tab]=read_tab(fd,tab);
                flock(fd,LOCK_UN);
            }
            const char *messages[]={T("Сохранено","Saved"),T("Нет изменений","No changes"),T("Ошибка доступа к /misc","Cannot access /misc"),T("Маркеры изменились. Проверьте выбор.","Markers changed. Review your selection."),T("Выберите совместимые режимы.","Select compatible modes."),T("Не удалось открыть BOOT для записи.","Could not remount BOOT writable."),T("Ошибка записи. Проверьте галочки.","Write failed. Check the selections."),T("Ошибка: не удалось вернуть BOOT в RO.","Error: could not restore read-only BOOT.")};
            notice=messages[r];
        }
        SDL_Delay(24);
    }
    if(fd>=0)close(fd);
    ui_close();return 0;
}
