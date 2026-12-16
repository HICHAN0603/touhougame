from pathlib import Path
import sys,copy,struct,json,hashlib
import numpy as np
sys.path.insert(0,str(Path('outputs/map-restore-20261026').resolve()))
from rxmarshal import load,dump,Reader
D=Path(__file__).parent;p=Path('Data/Animations.rxdata');raw=p.read_bytes();old=Reader(raw).read();new=copy.deepcopy(old);targets={1919,1921,1923};report=[]
protected={str(q):hashlib.sha256(q.read_bytes()).hexdigest() for q in Path('Data').glob('*.rxdata') if q!=p}
for aid in sorted(targets):
 a=new[aid];o=old[aid];assert a.attrs['@id']==aid;frames=a.attrs['@frames'];assert len(frames)==a.attrs['@frame_max']>40
 for f in frames[:40]:
  t=f.attrs['@cell_data'];dim,x,y,z,size=struct.unpack('<5I',t.data[:20]);v=np.frombuffer(t.data[20:],dtype='<i2').reshape(z,y,x);assert not np.any(v[0,0,:f.attrs['@cell_max']]>=0)
 assert all(t.attrs['@frame']>=40 for t in a.attrs['@timings'])
 a.attrs['@frames']=frames[40:];a.attrs['@frame_max']-=40
 for t in a.attrs['@timings']:t.attrs['@frame']-=40
 report.append(dict(id=aid,name=o.attrs['@name'].decode('utf8'),old_frames=o.attrs['@frame_max'],new_frames=a.attrs['@frame_max'],timings_shifted=len(a.attrs['@timings']),sound_entries_shifted=sum(bool(t.attrs['@se'].attrs['@name']) for t in a.attrs['@timings']),timing_frames_before=[t.attrs['@frame']+1 for t in o.attrs['@timings']],timing_frames_after=[t.attrs['@frame']+1 for t in a.attrs['@timings']]))
out=dump(new);check=Reader(out).read();assert len(check)==len(old)
for i,(o,n) in enumerate(zip(old,check)):
 if i not in targets:assert o==n,('unrelated animation',i)
 else:
  assert n.attrs['@frames']==o.attrs['@frames'][40:]
  assert n.attrs['@frame_max']==o.attrs['@frame_max']-40
  for k,v in o.attrs.items():
   if k not in ('@frames','@frame_max','@timings'):assert n.attrs[k]==v
  assert len(n.attrs['@timings'])==len(o.attrs['@timings'])
  for before,after in zip(o.attrs['@timings'],n.attrs['@timings']):
   assert after.attrs['@frame']==before.attrs['@frame']-40
   for k,v in before.attrs.items():
    if k!='@frame':assert after.attrs[k]==v
backup=D/'Animations.before.rxdata';assert not backup.exists(),'Backup already exists';assert p.read_bytes()==raw;backup.write_bytes(raw);(D/'Animations.shifted.rxdata').write_bytes(out);p.write_bytes(out)
assert load(p)==check
for q,h in protected.items():assert hashlib.sha256(Path(q).read_bytes()).hexdigest()==h,q
(D/'report.json').write_text(json.dumps(dict(animations=report,shift_frames=40,all_other_animations_unchanged=True,other_data_unchanged=True,all_retained_frames_exactly_equal=True,all_timing_parameters_preserved=True),ensure_ascii=False,indent=2),encoding='utf8')
print(json.dumps(report,ensure_ascii=True,indent=2))
