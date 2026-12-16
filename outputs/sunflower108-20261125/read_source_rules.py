from work import *
from collections import Counter,defaultdict
for cid in (29,62,64,70):
 names,p=src.chip(cid)
 live=[v for v in p if v[3]]
 print(cid,[dict(Counter(v[i] for v in live)) for i in range(11)])
for n in nums:
 w,h,g=groups(n)
 raw=(R/'asset/Data/map'/f'{n}.MAP').read_bytes()
 flags=np.frombuffer(raw,dtype=np.uint8,count=w*h,offset=12)
 c=Counter(); samples=[]
 for i in np.flatnonzero(flags):
  zstack=[(z,l,cid,tid,src.chip(cid)[1][tid][4]) for z,ls in enumerate(g) for l,ll in enumerate(ls) for cid,tid,p in [ll[i]] if cid!=65535 and tid!=255]
  c[(int(flags[i]),any(v[4] for v in zstack))]+=1
  if len(samples)<6:samples.append((int(i%w),int(i//w),zstack))
 print(n,c,samples)
