from work import *
from collections import Counter,defaultdict
import struct
pa=np.frombuffer(ts.attrs['@passages'].data[20:],'<i2')
names,props=src.chip(70);print('source70 slots',len(names))
all70=Counter(); sources=Counter()
for n in nums:
 w,h,g=groups(n);raw=(R/'asset/Data/map'/f'{n}.MAP').read_bytes()
 pos=11
 print(n)
 for z,layers in enumerate(g):
  mark=np.frombuffer(raw,np.uint8,count=w*h,offset=pos+1);pos+=1+w*h*(1+5*len(layers))
  flowers=np.zeros(w*h,bool)
  for l in layers:
   for i,(c,t,p) in enumerate(l):
    if c==70 and t!=255:
     f=src.tile(c,t,p)
     if f is not None and f.getchannel('A').getbbox():
      all70[t]+=1;flowers[i]=True
  print(z,Counter(mark.tolist()),'flower',int(flowers.sum()),Counter(mark[flowers].tolist()))
for c,tt in [(70,all70),(29,[1,5,6]),(64,[209,225,194])]:
 p=src.chip(c)[1]; d=defaultdict(list)
 for t in tt:d[tuple(p[t])].append(t)
 print('PROPS',c,[(k,len(v),v[:15],sum(all70[i] for i in v) if c==70 else 0) for k,v in d.items()])
for mid in range(608,612):
 m=load(Path(f'Data/Map{mid}.rxdata'));print(mid,m.attrs['@tileset_id'])
 if m.attrs['@tileset_id']!=108:continue
 a=np.frombuffer(m.attrs['@data'].data[20:],'<i2').reshape(3,-1)
 for z in range(3):
  print(z,Counter(zip((pa[a[z]]&15).tolist(),pr[a[z]].tolist())))
