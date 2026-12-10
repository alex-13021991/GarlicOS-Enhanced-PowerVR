#pragma once
enum { TABS=4, MAX_ROWS=6 };
extern const char *const names[TABS][MAX_ROWS];
extern const int counts[TABS];
typedef int (*Remount)(int writable);
enum Result { OK, UNCHANGED, READ_ERROR, CONFLICT, INVALID, RW_ERROR, WRITE_ERROR, RO_ERROR };
int read_tab(int dir,int tab);
int toggle(int tab,int mask,int row);
enum Result apply_tab(int dir,int tab,int saved,int wanted,Remount remount);
