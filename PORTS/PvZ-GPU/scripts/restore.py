#!/usr/bin/env python3
"""Reconstruct an exact public source tree in a new directory. No user Git index is touched."""
import os, sys, subprocess as sp, tempfile, json, shutil
from pathlib import Path
root=Path(__file__).resolve().parents[1]
dirs={p.name[:3]:p for p in root.glob('[0-9][0-9][0-9]-*') if p.is_dir()}
meta={k:json.loads((d/'manifest.json').read_text()) for k,d in dirs.items()}
import hashlib
def fingerprint(folder):
    h=hashlib.sha256()
    for f in sorted(folder.rglob('*')):
        if f.is_file():
            h.update(f.relative_to(folder).as_posix().encode()+bytes([0]))
            h.update(hashlib.sha256(f.read_bytes()).digest())
    return h.hexdigest()
def snapshot(k,target):
    for f in dirs[k].iterdir():
        if f.name in ('manifest.json','README.md','README-RU.md','benchmarks','.work','BuildApp','.gpu-build.log'):continue
        dest=target/('README.md' if f.name=='ORIGINAL.md' else f.name)
        if f.is_dir(): shutil.copytree(f,dest)
        else: shutil.copy2(f,dest)
    if meta[k]['patch']:(target/meta[k]['patch']).unlink()
def restore(k,dest):
    with tempfile.TemporaryDirectory() as tmp:
        db=Path(tmp)/'db'
        sp.run(['git','init','-q','--bare',db],check=True)
        def git(*args):
            return sp.check_output(['git','--git-dir='+str(db),'--work-tree='+str(dest),'-c','core.autocrlf=false',*args],cwd=dest)
        def verify(x):
            if fingerprint(dest)!=meta[x]['sha256']:raise SystemExit('SHA256 mismatch: '+x)
            git('add','-f','--all','.')
            if git('write-tree').decode().strip()!=meta[x]['tree']:raise SystemExit('Tree mismatch: '+x)
        chain=[]
        while k:
            if k in chain:raise SystemExit('Parent cycle')
            chain.append(k);k=meta[k]['parent']
        snapshot('001',dest);verify('001')
        for x in reversed(chain[:-1]):
            git('apply','--whitespace=nowarn',str(dirs[x]/meta[x]['patch']))
            verify(x)
        if chain[0] in ('015','016','026'):
            ref=Path(tmp)/'current';ref.mkdir();snapshot(chain[0],ref)
            dest=ref;git('read-tree','--empty');verify(chain[0])
if sys.argv[1:]==['--all']:
    for k in sorted(dirs):
        with tempfile.TemporaryDirectory() as tmp:restore(k,Path(tmp))
        print(k,'OK',flush=True)
else:
    if len(sys.argv) not in (2,3) or sys.argv[1] not in dirs:raise SystemExit('restore-version.sh 001..026 [NEW_DIRECTORY]')
    k=sys.argv[1]
    out=Path(sys.argv[2] if len(sys.argv)==3 else root/'.work'/k).resolve()
    out.mkdir(parents=True,exist_ok=False)
    restore(k,out)
    print(out)
