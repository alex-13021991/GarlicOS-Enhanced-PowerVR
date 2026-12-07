"""Run the unchanged production ELF against the real read-only firmware libraries."""
from pathlib import Path
import subprocess,os,shutil,json,sys,shlex
p=Path(__file__).resolve().parents[1]
root=Path(sys.argv[1]).resolve()
sdk=Path(sys.argv[2]).resolve()
v=p/"build/production-smoke"; v.mkdir(exist_ok=True)
app=v/"app"; app.mkdir(exist_ok=True)
shutil.copy2(p/"build/garlic-menu-settings",app/"garlic-menu-settings")
shutil.copytree(p/"assets",app/"assets",dirs_exist_ok=True)
cfw=v/"CFW"; (cfw/"skin").mkdir(parents=True,exist_ok=True)
capture=v/"captures"; capture.mkdir(exist_ok=True)
cc=sdk/"bin/arm-buildroot-linux-gnueabihf-gcc"
sysroot=Path(subprocess.check_output([cc,"-print-sysroot"],text=True).strip())
subprocess.run([cc,"-shared","-fPIC","-I"+str(sysroot/"usr/include/SDL"),"tests/smoke.c",
               "-o",str(v/"smoke.so"),"-lSDL","-ldl"],cwd=p,check=True)
cmd=["qemu-arm","-L",str(root),"-E","LD_LIBRARY_PATH="+str(root/"usr/lib")+":"+str(root/"lib"),
     "-E","LD_PRELOAD="+str(v/"smoke.so")+":"+str(root/"usr/lib/libSDL-1.2.so.0.11.4"),
     str(app/"garlic-menu-settings")]
env=os.environ|{"SDL_VIDEODRIVER":"dummy","GMS_SMOKE_CFW":str(cfw),
                "GMS_SMOKE_CAPTURE":str(capture/"release.bmp")}
for lang,flag,local in (("en","English",None),("ru","Русский язык",None),("fallback-ru",None,"ru"),("create-en",None,None)):
 cfg=cfw/"skin/settings.json"
 original='{"text-alignment":"left","text-margin":16}'
 cfg.write_text(original)
 f=cfw/"language.flag"
 if f.exists(): f.unlink()
 if flag: f.write_text(flag)
 ini=app/"config.ini"
 if ini.exists(): ini.unlink()
 if local: ini.write_text("[General]\nlanguage="+local+"\n")
 r=subprocess.run(cmd,capture_output=True,text=True,timeout=30,env=env,cwd="/")
 assert r.returncode==0,(lang,r.stdout,r.stderr)
 assert cfg.read_text()==original
 assert (capture/"release.bmp").exists()
 shutil.copy2(capture/"release.bmp",capture/(lang+".bmp"))
 if flag: assert not ini.exists()
 if lang=="create-en": assert ini.read_text()=="[General]\nlanguage=en\n"
assert (capture/"en.bmp").read_bytes()!=(capture/"ru.bmp").read_bytes()
for lang in ("en","ru"):
    reference=p/"build/validation/screens"/(lang+"-editor")/"00-0.bmp"
    if reference.exists(): assert (capture/(lang+".bmp")).read_bytes()==reference.read_bytes(),"not the expected editor"

assert (capture/"ru.bmp").read_bytes()==(capture/"fallback-ru.bmp").read_bytes()
print("PASS: production ELF under QEMU: RU, EN, fallback, INI creation, arbitrary CWD")
