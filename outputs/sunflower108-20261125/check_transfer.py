from work import *
from collections import defaultdict,Counter
pa=np.frombuffer(ts.attrs['@passages'].data[20:],'<i2')
used=Counter((t,p) for n in nums for g in groups(n)[2] for l in g for c,t,p in l if c==70 and t!=255)
mapped=defaultdict(set)
shapes=defaultdict(set)
unmapped=0
for (t,p),n in used.items():
 img=src.tile(70,t,p)
 if img is None or not img.getchannel('A').getbbox():continue
 keys=[k for k in lookup.get(key(np.asarray(img)),[]) if k>=384]
 if not keys:unmapped+=n;continue
 prop=src.chip(70)[1][t]
 for k in keys:
  mapped[k].add((prop[0],prop[1],prop[4]))
  shapes[k].add(t)
print('mapped',len(mapped),'unmapped',unmapped)
print('pass conflicts',[(k,sorted(shapes[k]),v) for k,v in mapped.items() if len({x[2] for x in v})>1])
print('draw conflicts',[(k,sorted(shapes[k]),v) for k,v in mapped.items() if len({x[:2] for x in v})>1])
print('changes pass',[(k,int(pa[k]&15),next(iter(v))[2]) for k,v in sorted(mapped.items()) if len({x[2] for x in v})==1 and int(pa[k]&15)!=next(iter(v))[2]])
print('matrix',Counter((next(iter(v)),int(pr[k]),int(pa[k]&15)) for k,v in mapped.items() if len(v)==1))
infos=load(Path('Data/MapInfos.rxdata'))
for mid,o in infos.items():
 f=Path(f'Data/Map{mid:03}.rxdata')
 if f.exists() and load(f).attrs['@tileset_id']==108:print('used',mid,ascii(plain(o.attrs['@name'])))
