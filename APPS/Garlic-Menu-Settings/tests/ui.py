"""ARM/QEMU UI tests. Firmware is read-only; all edits use synthetic CFW."""
from pathlib import Path
import json,os,shutil,subprocess,sys
p=Path(__file__).resolve().parents[1]
root=Path(sys.argv[1]).resolve()
v=p/"build/validation"
app=v/"app"; app.mkdir(parents=True,exist_ok=True)
shutil.copy2(p/"build/ui-test-arm",app/"ui-test-arm")
shutil.copytree(p/"assets",app/"assets",dirs_exist_ok=True)
cfw=v/"CFW"; (cfw/"skin").mkdir(parents=True,exist_ok=True)
cfg=cfw/"skin/settings.json"
base={"text-alignment":"left","text-margin":16,"text-max-width":313,"text-scroll":True,
"text-scroll-speed":40,"text-scroll-delay":1000,"text-scroll-pause":1000,"extension":{"nested":[1,2,3]}}
protected={"main":b"enhanced main: must not be changed","main.bak":b"original main backup",
".garlic-menu.original":b"legacy receipt","skin/settings.json.bak":b"original settings backup",
".garlic-menu.work/plan":b"old installer journal: must not be processed"}
for name,data in protected.items():
 f=cfw/name; f.parent.mkdir(parents=True,exist_ok=True); f.write_bytes(data)
count=0
def run(name,keys,language="English",data=base,pages=None,local=None):
 global count
 cfg.write_text(json.dumps(data) if isinstance(data,dict) else data)
 before=cfg.read_bytes()
 ini=app/"config.ini"
 if ini.exists(): ini.unlink()
 if local is not None: ini.write_bytes(local)
 shell=cfw/"language.flag"
 if shell.exists(): shell.unlink()
 if language is not None: shell.write_text(language)
 flag=shell.read_bytes() if shell.exists() else None
 frames=v/"screens"/name; frames.mkdir(parents=True,exist_ok=True)
 for old in frames.glob("*.bmp"): old.unlink()
 env=os.environ.copy()
 env.update(SDL_VIDEODRIVER="dummy",SDL_AUDIODRIVER="dummy",GMS_KEYS=keys,
            GMS_FIXTURE=str(cfw),GMS_FRAMES=str(frames))
 cmd=["qemu-arm","-L",str(root),"-E","LD_LIBRARY_PATH="+str(root/"usr/lib")+":"+str(root/"lib"),
      "-E","LD_PRELOAD="+str(root/"usr/lib/libSDL-1.2.so.0.11.4"),str(app/"ui-test-arm")]
 r=subprocess.run(cmd,cwd="/",env=env,capture_output=True,text=True,timeout=30)
 assert r.returncode==0,(name,r.stdout,r.stderr)
 assert not r.stderr,(name,r.stderr)
 paths=sorted(frames.glob("*.bmp"))
 if pages is not None: assert [int(f.stem.split("-")[1]) for f in paths]==pages,name
 assert (shell.read_bytes() if shell.exists() else None)==flag
 if local is not None: assert ini.read_bytes()==local
 for f,data in protected.items(): assert (cfw/f).read_bytes()==data,(name,f)
 if not keys.endswith("a"): assert cfg.read_bytes()==before,(name,"cancel changed settings")
 assert not list((cfw/"skin").glob(".gms-settings-*"))
 count+=1
 return paths
run("en-editor","b",pages=[0])
run("ru-editor","b","Русский язык",pages=[0])
run("en-preview","ybb",pages=[0,1,0])
run("ru-preview","ybb","Русский язык",pages=[0,1,0])
run("en-error","b",data="{broken",pages=[2])
run("ru-error","b","Русский язык",data="{broken",pages=[2])
run("save-margin","sda",pages=[0]*3)
got=json.loads(cfg.read_text()); assert got["text-margin"]==17 and got["extension"]==base["extension"]
run("save-fast-margin","sla",pages=[0]*3); assert json.loads(cfg.read_text())["text-margin"]==26
run("save-right","dda",pages=[0]*3); assert json.loads(cfg.read_text())["text-alignment"]=="right"
run("save-center","da",pages=[0]*2)
got=json.loads(cfg.read_text()); assert got["text-alignment"]=="center" and got["text-scroll"] is False
run("zero-width","ssqa",data=base|{"text-max-width":1},pages=[0]*4)
got=json.loads(cfg.read_text()); assert got["text-max-width"]==0 and got["text-scroll"] is False
run("zero-width-navigation","ssswb",data=base|{"text-max-width":0},pages=[0]*5)
run("reset","sdxa",pages=[0]*4); assert json.loads(cfg.read_text())==base
run("cover-preview-only","ssssda",pages=[0]*6); assert json.loads(cfg.read_text())==base
run("side-preview-only","sssssqa",pages=[0]*7); assert json.loads(cfg.read_text())==base
run("row-wrap","wwb",pages=[0]*3)
# No obsolete restore row: going up from row zero selects side, where A saves.
run("no-restore-row","wa",pages=[0]*2); assert json.loads(cfg.read_text())==base
run("empty-settings","a",data={},pages=[0])
got=json.loads(cfg.read_text()); assert set(got)=={"text-alignment","text-margin","text-max-width","text-scroll"}
assert not (app/"config.ini").exists(),"shell priority unexpectedly created INI"
en=(v/"screens/en-editor/00-0.bmp").read_bytes()
ru=(v/"screens/ru-editor/00-0.bmp").read_bytes()
assert en!=ru
cases=[
 ("local-ru",None,b"[General]\nlanguage=ru\n",ru),
 ("local-en",None,b"[General]\nlanguage=en\n",en),
 ("shell-wins-ru","Русский язык",b"[General]\nlanguage=en\n",ru),
 ("shell-wins-en","English",b"[General]\nlanguage=ru\n",en),
 ("other-wins","Deutsch",b"[General]\nlanguage=ru\n",en),
 ("broken-shell","damaged",b"[General]\nlanguage=ru\n",ru),
 ("invalid-local",None,b"[General]\nlanguage=invalid\n",en),
 ("create-default",None,None,en)]
for name,shell,ini,want in cases:
 paths=run(name,"b",shell,pages=[0],local=ini)
 assert paths[0].read_bytes()==want,name
 if name=="create-default": assert (app/"config.ini").read_bytes()==b"[General]\nlanguage=en\n"
print(f"PASS: {count} ARM UI scenarios; both languages, save/cancel/reset/preview, patch files unchanged")
