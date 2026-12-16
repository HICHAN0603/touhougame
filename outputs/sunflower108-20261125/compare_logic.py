from work import *
from collections import Counter
pa=np.frombuffer(ts.attrs['@passages'].data[20:],'<i2')
tab=Counter()
for n in nums:
 for g in groups(n)[2]:
  for l in g:
   for c,t,p in l:
    if c!=70 or t==255:continue
    a=src.tile(c,t,p)
    if a is None or not a.getchannel('A').getbbox():continue
    ks=lookup[key(np.asarray(a))]
    if ks:
     v=src.chip(c)[1][t]
     tab[(v[0],v[1],v[4],int(pr[ks[0]]),int(pa[ks[0]]&15))]+=1
print('source mode depth mask -> XP priority pass',sorted(tab.items()))
for i in range(608,612):
 m=load(Path(f'Data/Map{i}.rxdata'));w,h=[m.attrs[k] for k in ('@width','@height')]
 a=np.frombuffer(m.attrs['@data'].data[20:],'<i2').reshape(3,-1)
 blocked=np.zeros(a.shape[1],bool);open_=np.ones(a.shape[1],bool)
 for layer in a[::-1]:
  blocked|=open_&((pa[layer]&15)==15)
  open_&=((pa[layer]&15)!=15)&(pr[layer]!=0)
 base=a[0]!=0
 print(i,w,h,'blocked',int((base&blocked).sum()),'open',int((base&~blocked).sum()),'empty base',int((~base).sum()))
