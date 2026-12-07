#ifndef APP_LANGUAGE_H
#define APP_LANGUAGE_H
#include <stddef.h>
#ifdef __cplusplus
extern "C" {
#endif
typedef enum { APP_EN, APP_RU } AppLanguage;
/* Resolve /proc/self/exe, independent of CWD, symlinks used to launch, and env. */
int app_directory(char *out, size_t size);
/* shell_flag and local_dir are absolute paths. Shell is read-only.
   Existing INI files are never modified; creation failures return APP_EN. */
AppLanguage app_language_detect(const char *shell_flag, const char *local_dir);
#ifdef __cplusplus
}
#endif
#endif
