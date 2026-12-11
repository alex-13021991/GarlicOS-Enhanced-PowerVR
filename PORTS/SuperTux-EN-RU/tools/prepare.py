"""Adapt the verified Russian port tree for runtime language selection."""
from pathlib import Path
import json,re,sys,shutil
p=Path(sys.argv[1])
q=lambda s:json.dumps(s,ensure_ascii=False)
pairs=json.loads((p/'translations/interface-ru.json').read_text())
reverse={ru:en for en,ru in pairs.items()}
reverse.update({'Ледяной остров':'Icyisland','Бонусный остров':'Bonus Island','Управление':'Controls'})
for f in (p/'src').glob('*.cpp'):
 s=f.read_bytes().decode('utf8',errors='surrogateescape')
 if not re.search('[А-я]',s):continue
 if f.name=='title.cpp':
  # Keep adjacent C++ literals and the compile-time VERSION macro intact.
  ref=(p.parents[1]/'en/source/src/title.cpp').read_text()
  pattern=r'white_small_text->draw\(" SuperTux " VERSION.*?0, 420, 0\);'
  for ru,en in zip(re.findall(pattern,s,re.S),re.findall(pattern,ref,re.S),strict=True):
   s=s.replace(ru,'if (is_russian) { '+ru+' } else { '+en+' }')
  # The alternative small-screen copyright branch is not used on RG35XX.
 def tr(m):
  value=m.group(1)
  if not re.search('[А-я]',value) or 'Copyright' in value or r'\n' in value:return m.group()
  if value not in reverse:raise ValueError((f,value))
  return '(is_russian ? '+m.group()+' : '+q(reverse[value])+')'
 s=re.sub(r'"([^"\n]*)"',tr,s)
 f.write_bytes(('#include "../platform/locale.h"\n'+s).encode('utf8',errors='surrogateescape'))
(p/'platform/locale.h').write_text('#pragma once\nextern bool is_russian;\n')
f=p/'src/supertux.cpp';s=f.read_text().replace('#undef main','#include "../platform/language.h"\nbool is_russian;\n#undef main').replace('  st_directory_setup();','  char dir[4096];\n  is_russian=app_language_detect("/mnt/mmc/CFW/language.flag",app_directory(dir,sizeof dir)?dir:0)==APP_RU;\n  st_directory_setup();')
f.write_text(s)
f=p/'platform/pak.cpp';s=f.read_text().replace('resource_root+".pak"','resource_root+(is_russian?".ru.pak":".en.pak")');f.write_text('#include "locale.h"\n'+s)
f=p/'src/text.cpp';f.write_text(f.read_text().replace('if(kind==TEXT_TEXT) {','if(is_russian && kind==TEXT_TEXT) {'))
f=p/'platform/rg35xx.cpp';f.write_text(f.read_text().replace('ioctl(pad,EVIOCGRAB,0); ','').replace('ioctl(pad,EVIOCGRAB,1); ',''))
for name in ('language.h','language.c'):shutil.copy2(Path(__file__).parent/name,p/'platform'/name)
# The RG35XX renders to fb0 and has no desktop window icon.
setup = p / 'src/setup.cpp'
source = setup.read_text()
assert source.count('  seticon();') == 1
setup.write_text(source.replace('  seticon();', '  /* No window icon on the framebuffer. */'))
