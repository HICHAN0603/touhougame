from pathlib import Path
import os,sys,tempfile
from collections import defaultdict
from functools import lru_cache
import numpy as np
from scipy.ndimage import binary_dilation, uniform_filter
from scipy.spatial import cKDTree
from PIL import Image, ImageDraw
sys.path.insert(0,'outputs/forest101-original')
from build import data,out,load,Reader,dump,User,tiles,paint,priority,passage
path=data/'Map612.rxdata'
assert b'5151' in load(data/'MapInfos.rxdata')[612].attrs['@name']
raw=path.read_bytes(); m=Reader(raw).read();v=m.attrs
w,h=v['@width'],v['@height'];assert (w,h,v['@tileset_id'])==(100,90,101)
orig=np.frombuffer(v['@data'].data[20:],'<i2').reshape(3,h,w)
new=orig.copy()
ref=np.array(Image.open('MapSnapshots/5151.png').convert('RGB')).reshape(h,32,w,32,3).transpose(0,2,1,3,4)
dark=(ref==tiles[460][0,0,:3]).all(axis=-1).sum(axis=(-1,-2))
edge=binary_dilation(dark>0,iterations=1)&(dark<1024)
def mask(s):
 result=0
 for k in reversed(s):
  if not k:continue
  result|=int(passage[k])&15
  if priority[k]==0:break
 return result
oldsets={tuple(map(int,s)) for s in orig.transpose(1,2,0).reshape(-1,3)}
historical=np.load('outputs/forest-restore-20261026/5151-map.npy')
stacks=oldsets|{tuple(map(int,s)) for s in historical.transpose(1,2,0).reshape(-1,3) if all(k==0 or k in tiles for k in s)}
# Use source-matched foliage and shadow silhouettes over the local terrain.
foliage=sorted({k for s in stacks for k in s if 384<=k<496 and k in tiles and (priority[k]>=2 or k in (409,460))})
bases={k for s in oldsets for k in s[:1]}|{409,460}
for b in bases:
 for u in [0,*foliage]:
  for t in [0,*foliage]:
   if u and u==t:continue
   stacks.add((b,u,t))
def roots(s):return tuple(k for k in s if 504<=k<651)
def feat(a):
 return a.reshape(8,4,8,4,3).mean(axis=(1,3)).ravel()
bins=defaultdict(dict)
for s in sorted(stacks):
 im=paint(s)
 sig=feat(im).astype(np.uint8).tobytes()
 group=bins[mask(s),roots(s)]
 if sig not in group or sum(bool(k) for k in s)<sum(bool(k) for k in group[sig]):group[sig]=s
indices={k:(cKDTree(np.array([np.frombuffer(t,np.uint8) for t in group])),list(group.values())) for k,group in bins.items()}
core=dark==1024
gain=np.zeros((h,w));count=0
for y,x in zip(*np.where(core|edge)):
 s=tuple(map(int,orig[:,y,x]));r=ref[y,x].astype(np.int16)
 if core[y,x] and mask(s)==15 and not roots(s):
  new[:,y,x]=(460,0,0);continue
 err=lambda ss:np.abs(paint(ss).astype(np.int16)-r).mean()
 start=err(s)
 if start<=0.25:continue
 tree,ss=indices[mask(s),roots(s)]
 _,idx=tree.query(feat(r),k=min(48,len(ss)))
 opts=[ss[int(i)] for i in np.atleast_1d(idx)]
 best=min(opts,key=err);delta=start-err(best)
 if delta>0.25:
  new[:,y,x]=best;gain[y,x]=delta;count+=1
def render(a):
 return np.array([[paint(tuple(s)) for s in row] for row in a.transpose(1,2,0)]).transpose(0,2,1,3,4).reshape(h*32,w*32,3)
before=render(orig);after=render(new);reference=ref.transpose(0,2,1,3,4).reshape(h*32,w*32,3)
# Select three separate edge regions with the largest visible improvements.
weight=uniform_filter(gain,size=5);sheet=Image.new('RGB',(3*224,3*248),(30,33,35));d=ImageDraw.Draw(sheet)
for i in range(3):
 y,x=np.unravel_index(weight.argmax(),weight.shape);x=int(np.clip(x,3,w-4));y=int(np.clip(y,3,h-4))
 for j,(arr,title) in enumerate(zip([reference,before,after],['Reference','Before','After'])):
  sheet.paste(Image.fromarray(arr[(y-3)*32:(y+4)*32,(x-3)*32:(x+4)*32]),(j*224,i*248+22))
  d.text((j*224+5,i*248+4),f'{title}  ({x},{y})',fill='white')
 weight[max(0,y-7):y+8,max(0,x-7):x+8]=0
assert all(mask(tuple(s))==mask(tuple(t)) for s,t in zip(orig.reshape(3,-1).T,new.reshape(3,-1).T))
backup=out/'5151-before-edge.rxdata'
if not backup.exists():backup.write_bytes(raw)
v['@data']=User('Table',v['@data'].data[:20]+new.tobytes());encoded=dump(m);assert Reader(encoded).read()==m and path.read_bytes()==raw
with tempfile.NamedTemporaryFile(dir=data,delete=False) as f:f.write(encoded);tmp=Path(f.name)
os.replace(tmp,path);assert load(path)==m
sheet.save(out/'5151-edge-comparison.png')
print('core',np.sum(core&(new[0]==460)),'of',np.sum(core),'edge improved',count,'mae',np.abs(before.astype(np.int16)-reference).mean(),np.abs(after.astype(np.int16)-reference).mean())
