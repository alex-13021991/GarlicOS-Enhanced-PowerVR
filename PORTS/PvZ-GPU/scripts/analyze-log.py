#!/usr/bin/env python3
"""Summarize runs. Weight per-frame numbers by presented frames."""
import sys,re,csv
from pathlib import Path
def report(p):
 text=p.read_text(errors='replace')
 def one(rx):
  m=re.search(rx,text,re.M);return m[1] if m else ''
 runs=[];row={}
 for line in text.splitlines():
  if re.match(r'^(Sync|Batch|Perf|Time|Test|Memory)\d+ ',line):
   row.update(re.findall(r'(\w+)=([\w.]+)',line))
   if line.startswith('Memory'):
    if 'fps' in row:runs.append(row)
    row={}
 game=[r for r in runs if r.get('scene')=='playing']
 total=lambda key:sum(float(r.get(key,0)) for r in game)
 count=total('frames')
 def mean(k):
  return round(sum(int(r['frames'])*float(r[k]) for r in game)/count,3) if count and all(k in r for r in game) else ''
 fps=round(1000/mean('mean_ms'),2) if count and mean('mean_ms') else ''
 ticks=re.findall(r'^Test\d+ fps=([\d.]+)',text,re.M)
 sync=dict(wave_source=one(r"^Wave[0-9]+ requested=([a-z]+)"),requested=one(r'^Interval[0-9]+ requested=(\d+)'),status=one(r'^Interval[0-9]+ requested=\d+ status=(-?\d+)'),reported=one(r'^Interval[0-9]+ .*reported=(-?\d+)'),pre_ms=mean('pre_ms'))
 for k in 'pre_peak swap_peak draw_peak'.split():
  sync[k]=max((float(r[k]) for r in game if k in r),default='')
 for k in 'le12 le18 le25 le35 le50 le100 gt100 u0 u1 u2 u3 u4 u5plus'.split():
  sync[k]=int(total(k)) if game and all(k in r for r in game) else ''
 return dict(**sync,file=p.name,all_samples=len(ticks),texture_peak_bytes=max([int(v) for v in re.findall(r'estimated_bytes=(\d+)',text)] or ['']),failed_restores=sum(int(v) for v in re.findall(r'atlas16_failed=(\d+)',text)) if 'atlas16_failed=' in text else '',mode=one(r'^Vertex\d+ mode=(\w+)'),state=one(r'^State\d+ mode=(\w+)'),exit=one(r'FINAL EXIT CODE: (\d+)'),merge=one(r"^Merge[0-9]+ mode=([a-z]+)"),samples=len(game),frames=int(count) or '',fps=fps,draw_ms=mean('draw'),swap_ms=mean('swap'),batches=mean('batches_pf'),binds=mean('binds_pf'),filters=mean('filters_pf'),uniforms=mean('uniforms_pf'),**{k:mean(k+"_pf") for k in "requests merged first barrier line texture blend filter clamp uv same tris tiny strip fan list".split()},over100=int(total('over100')) if count else '',peak_rss_kib=max([int(v) for v in re.findall(r'peak_kib=(\d+)',text)] or ['']),audio_pcm_max=max([int(v) for v in re.findall(r'pcm_bytes=(\d+)',text)] or ['']))
def export(paths,out):
 result=[report(p) for p in paths]
 if result:
  w=csv.DictWriter(out,fieldnames=result[0],lineterminator='\n');w.writeheader();w.writerows(result)
if __name__=='__main__':
 if len(sys.argv)<2:sys.exit('Usage: analyze-log.py run.log [other.log ...]')
 export(map(Path,sys.argv[1:]),sys.stdout)
