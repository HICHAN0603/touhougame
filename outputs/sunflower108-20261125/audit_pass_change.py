from work import *
f=out/'before-logic-transfer'
def tbl(t,k):return np.frombuffer(t.attrs[k].data[20:],'<i2')
old=load(f/'Tilesets.rxdata')[108]
new=load(Path('Data/Tilesets.rxdata'))[108]
def mask(a,t):
 pa,pr=(tbl(t,k) for k in ('@passages','@priorities'))
 out=np.zeros(a.shape[1],np.uint8)
 for bit in (1,2,4,8):
  pending=np.ones(a.shape[1],bool)
  for lay in a[::-1]:
   blocked=(pa[lay]&bit)!=0
   out[pending&blocked]|=bit
   pending&=~blocked&(pr[lay]!=0)
 return out
for mid in (387,388,608,609,610,611):
 p=Path(f'Data/Map{mid:03}.rxdata')
 pre=load(f/p.name if (f/p.name).exists() else p);post=load(p)
 a=np.frombuffer(pre.attrs['@data'].data[20:],'<i2').reshape(3,-1)
 b=np.frombuffer(post.attrs['@data'].data[20:],'<i2').reshape(3,-1)
 t0,t1=mask(a,old),mask(b,new)
 print(mid,'newly opened',sum(t0==15)-sum((t0==15)&(t1==15)),'newly blocked',sum(t1==15)-sum((t0==15)&(t1==15)),'partial directional differences',sum((t0!=t1)&(t0!=15)&(t1!=15)))
