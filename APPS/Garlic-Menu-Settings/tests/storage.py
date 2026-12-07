from pathlib import Path
import subprocess,tempfile,json,sys,os
p=Path(__file__).resolve().parents[1]; root=Path(sys.argv[1])
exe=p/"build/core-test-arm"
count=0
with tempfile.TemporaryDirectory(prefix="gms-storage-") as tmp:
 d=Path(tmp); (d/"skin").mkdir(); cfg=d/"skin/settings.json"
 command=["qemu-arm","-L",str(root),"-E","LD_LIBRARY_PATH="+str(root/"lib")+":"+str(root/"usr/lib"),str(exe),str(d)]
 def run(op,success):
  global count
  r=subprocess.run(command+[op],capture_output=True)
  assert (r.returncode==0)==success,(op,r.stdout,r.stderr); count+=1
 original='{"text-alignment":"left","huge":12345678901234567890123456789,"nested":{"a":[true,null]}}'
 cfg.write_text(original); run("save",True)
 assert "12345678901234567890123456789" in cfg.read_text()
 assert json.loads(cfg.read_text())["text-margin"]==42
 assert json.loads(cfg.read_text())["nested"]=={"a":[True,None]}
 before=cfg.read_bytes()
 run("conflict",True)
 assert cfg.read_bytes()!=before and json.loads(cfg.read_text())=={"external":True}
 cfg.write_text(original); (d/"skin").chmod(0o555)
 try:
  run("save",False); assert cfg.read_text()==original
 finally: (d/"skin").chmod(0o755)
 cfg.write_text('{"duplicate":1,"duplicate":2}'); run("save",False)
 assert cfg.read_text()=='{"duplicate":1,"duplicate":2}'
 cfg.unlink(); cfg.symlink_to(d/"elsewhere")
 (d/"elsewhere").write_text(original); run("save",False)
 assert (d/"elsewhere").read_text()==original
 assert not list((d/"skin").glob(".gms-settings-*"))
print(f"PASS: {count} storage scenarios")
