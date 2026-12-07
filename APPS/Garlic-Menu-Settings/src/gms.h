#ifndef GMS_H
#define GMS_H
#include <stddef.h>
#include <sys/types.h>
#include "yyjson.h"
#include "i18n.h"

#define CFG "skin/settings.json"
#define FILE_LIMIT (4u*1024u*1024u)
typedef char Hash[65];
typedef struct { char *data; size_t len; mode_t mode; Hash hash; } Blob;
typedef enum { CENTER, LEFT, RIGHT } Alignment; /* Garlic main's enum */
typedef struct { Alignment align; int margin,width,scroll,speed,delay,pause; } Settings;
typedef struct { int x, width, offset; } Row;
extern char problem[512];
int fail(const char *fmt, ...);
int read_blob(const char *path, Blob *b);
void fingerprint(Blob *b);
int exists(const char *path); /* 0 absent, 1 present, -1 error */
int enter_system(const char *cfw);
int inspect(Settings *s, Hash version);
int save(const Settings *s, const Hash version);
yyjson_doc *json_object(const Blob *b);
int settings_read(const Blob *b, Settings *s);
int settings_write(const Blob *old,const Blob *add,const Settings *edit,Blob *out);
Settings defaults(void);
Row layout(Settings s,int cover,int width,int selected,unsigned elapsed);
#endif

