from work import *
from collections import Counter
for n in nums:
 print(n)
 for z,g in enumerate(groups(n)[2]):
  for l,ls in enumerate(g):
   c=Counter()
   for ci,t,p in ls:
    if ci==65535 or t==255:continue
    v=src.tile(ci,t,p)
    if v is None or not v.getchannel('A').getbbox():continue
    k=lookup.get(key(np.asarray(v)),[None])[0]
    c[(ci,src.chip(ci)[1][t][0],int(pr[k]) if k is not None else None)]+=1
   if c:print(z,l,c)
print('atlas slots',[(k,int(pr[k])) for k,v in tiles.items() if k>=384][:25])
