#ifndef GMS_I18N_H
#define GMS_I18N_H
#include "language.h"
extern AppLanguage gms_language;
#define TR(ru,en) (gms_language==APP_RU ? (ru) : (en))
#endif
