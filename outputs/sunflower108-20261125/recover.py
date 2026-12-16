from work import *
from rebuild import order
import itertools,struct,os,json,copy

data=out/'before-logic-transfer'
live=Path('Data')
tp=data/'Tilesets.rxdata'
tb=tp.read_bytes()
db=Reader(tb).read()
t=db[108]
pa=np.frombuffer(t.attrs['@passages'].data[20:],'<i2').copy()
pri=np.frombuffer(t.attrs['@priorities'].data[20:],'<i2').copy()
oldpa=pa.copy(); oldpri=pri.copy()
def xyimg(cid,tid,pat):
 im=src.tile(cid,tid,pat)
 if im is None or not im.getchannel('A').getbbox():return None
 return key(np.asarray(im))
def role(tid):
 v=src.chip(70)[1][tid]
 mode,depth,mask=v[0],v[1],v[4]
 assert mode in (0,2) and 0<=depth<=2 and mask in (0,15)
 return mask,0 if mode==0 else depth+1

# Keep established uses on the two older maps on their closest existing variant.
legacy=collections.Counter()
for mid in (387,388):
 m=load(live/f'Map{mid:03}.rxdata')
 assert m.attrs['@tileset_id']==108
 legacy.update(map(int,np.frombuffer(m.attrs['@data'].data[20:],'<i2')))
sourcecells={}
rolecount=collections.defaultdict(collections.Counter)
for n in nums:
 w,h,g=groups(n)
 members=collections.defaultdict(list)
 sourcecells[n]=members
 for z,group in enumerate(g):
  for layer,plane in enumerate(group):
   for i,(cid,tid,pat) in enumerate(plane):
    if cid!=70 or tid==255:continue
    im=xyimg(cid,tid,pat)
    if im is None:continue
    properties=role(tid)
    rolecount[im][properties]+=1
    members[divmod(i,w)].append((order(cid,tid,z,layer,i//w),im,properties))
variant={}
for image,byrole in rolecount.items():
 ids=[k for k in lookup[image] if k>=384 and k<len(pri)]
 roles=list(byrole)
 assert len(ids)>=len(roles),(ids,roles)
 def cost(k,r):
  mask,v=r
  return (8*((pa[k]&15)!=mask)+abs(int(pri[k])-v))*(1+legacy[k])
 def total(seq):
  return sum(cost(k,r) for k,r in zip(seq,roles))
 chosen=min(itertools.permutations(ids,len(roles)),key=total)
 assigned=dict(zip(chosen,roles))
 for k in ids:
  if k not in assigned:assigned[k]=min(roles,key=lambda r:cost(k,r))
 for k,(mask,value) in assigned.items():
  pa[k]=(int(pa[k])&~15)|mask
  pri[k]=value
 variant[image]=assigned
pending={}
counts={}
uncertain={}
for n,mid,(dy,dx) in zip(nums,range(608,612),[(8,7),(19,0),(20,5),(8,12)]):
 p=data/f'Map{mid:03}.rxdata'
 raw=p.read_bytes()
 m=Reader(raw).read()
 a=m.attrs
 assert a['@tileset_id']==108
 tab=a['@data']
 grid=np.frombuffer(tab.data[20:],'<i2').reshape(3,a['@height'],a['@width']).copy()
 before=grid.copy()
 missed=0
 for y,x in zip(*np.where(np.any(grid>=384,axis=0))):
  source=sourcecells[n].get((y+dy,x+dx),[])
  perimage=collections.defaultdict(list)
  for z,k in enumerate(grid[:,y,x]):
   if k>=384 and int(k) in tiles:
    im=key(tiles[int(k)])
    if im in variant:perimage[im].append((z,int(k)))
  for im,dest in perimage.items():
   options=variant[im]
   if len(set(options.values()))==1:continue
   seq=[r for _,encoded,r in sorted(source,key=lambda a:-a[0]) if encoded==im]
   if not seq or (len(set(seq))>1 and len(seq)!=len(dest)):
    missed+=len(dest)
    continue
   for i,(z,k) in enumerate(sorted(dest,key=lambda pair:(oldpri[pair[1]],pair[0]))):
    intended=seq[i] if len(set(seq))>1 else seq[0]
    if options[k]!=intended:
     choices=[j for j,r in options.items() if r==intended]
     grid[z,y,x]=min(choices,key=lambda j:abs(j-k))
 counts[mid]=int((before!=grid).sum())
 uncertain[mid]=missed
 if counts[mid]:
  a['@data']=User('Table',tab.data[:20]+grid.tobytes())
  payload=dump(m)
  assert Reader(payload).read()==m
  pending[p]=(raw,payload)
for name,array in (('@passages',pa),('@priorities',pri)):
 tab=t.attrs[name]
 t.attrs[name]=User('Table',tab.data[:20]+array.tobytes())
payload=dump(db)
assert Reader(payload).read()==db
before=Reader(tb).read()
for index,record in enumerate(db):
 if index!=108:assert record==before[index]
 else:
  for prop,v in record.attrs.items():
   if prop not in ('@passages','@priorities'):assert before[index].attrs[prop]==v
pending[tp]=(tb,payload)

folder=out/'before-passage-recovery'
folder.mkdir()
restored=[]
for staged,(before,after) in pending.items():
 path=live/staged.name
 raw=path.read_bytes()
 obj=Reader(raw).read()
 orig=Reader(before).read()
 predicted=Reader(after).read()
 if path==live/'Tilesets.rxdata':
  stats=[]
  for name in ('@passages','@priorities'):
   buf=obj[108].attrs[name]
   a=np.frombuffer(buf.data[20:],'<i2').copy()
   b=np.frombuffer(orig[108].attrs[name].data[20:],'<i2')
   c=np.frombuffer(predicted[108].attrs[name].data[20:],'<i2')
   changed=(b!=c)&(a==c)
   a[changed]=b[changed]
   obj[108].attrs[name]=User('Table',buf.data[:20]+a.tobytes())
   stats.append(int(changed.sum()))
 else:
  tb=obj.attrs['@data']
  a=np.frombuffer(tb.data[20:],'<i2').copy()
  b=np.frombuffer(orig.attrs['@data'].data[20:],'<i2')
  c=np.frombuffer(predicted.attrs['@data'].data[20:],'<i2')
  assert tb.data[:20]==orig.attrs['@data'].data[:20]
  changed=(b!=c)&(a==c)
  a[changed]=b[changed]
  obj.attrs['@data']=User('Table',tb.data[:20]+a.tobytes())
  stats=[int(changed.sum())]
 cooked=dump(obj)
 assert Reader(cooked).read()==obj
 restored.append((path,raw,cooked,stats))
for path,raw,cooked,stats in restored:
 (folder/path.name).write_bytes(raw)
 (folder/(path.stem+'.pending')).write_bytes(cooked)
done=[]
try:
 for path,raw,cooked,stats in restored:
  assert path.read_bytes()==raw
  os.replace(folder/(path.stem+'.pending'),path)
  done.append((path,raw))
  assert path.read_bytes()==cooked
  print(path.name,stats)
except Exception:
 for path,raw in reversed(done):path.write_bytes(raw)
 raise
