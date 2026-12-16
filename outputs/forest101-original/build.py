from pathlib import Path
import collections, functools, itertools, os, struct, sys
import numpy as np
from PIL import Image, ImageDraw
sys.dont_write_bytecode=True
sys.path.insert(0,'outputs/sunflower108-20261125')
from work import src, groups, key, load, Obj, User, Reader, dump
sys.path.insert(0,'outputs/forest-restore-20261026')
from restore_forest import atlas, over
out=Path(__file__).parent
data=Path('Data')
ts=load(data/'Tilesets.rxdata')[101]
priority,passage=[np.frombuffer(ts.attrs[s].data[20:],'<i2') for s in ('@priorities','@passages')]
tiles=atlas()
guides=[(242,101,34),(25,123,48),(57,181,74)]
def guide(a):
 return any(np.any(np.all(a[:,:,:3]==rgb,axis=2)&(a[:,:,3]>0)) for rgb in guides)
tiles={k:v for k,v in tiles.items() if k and v[:,:,3].any() and not guide(v)}
lookup=collections.defaultdict(list)
for k,v in tiles.items():lookup[key(v)].append(k)
def feature(a):
 a=a.astype(np.float32);a[:,:,:3]*=a[:,:,3:]/255
 return a
features={k:feature(v) for k,v in tiles.items()}
def distance(a,b):return np.mean(np.abs(a-b))
@functools.lru_cache(None)
def match(c,t,p):
 if c not in (28,29,30,31,88):return 0
 if c in (28,29) and t in (3,4):return 48
 im=src.tile(c,t,p)
 if im is None or not im.getbbox():return 0
 v=np.asarray(im); opt=lookup.get(key(v),[])
 if t<31 and c in (28,29) and t==1:opt=[k for k in opt if 48<=k<96]
 if opt:
  if c==28 and t>=31:
   # Neighbour matches disambiguate repeated root tiles and preserve the footprint.
   sy,sx=divmod(t-31,16)
   def coherence(k):
    hits=0
    for dy,dx in itertools.product(range(-2,3),repeat=2):
     if not(0<=sx+dx<16 and 0<=sy+dy<14 and 0<=(k-384)%8+dx<8):continue
     tile=src.tile(c,31+(sy+dy)*16+sx+dx,0)
     if tile and tile.getbbox() and k+dy*8+dx in lookup.get(key(np.asarray(tile)),[]):hits+=1/(1+abs(dx)+abs(dy))
    return hits
   return max(opt,key=coherence)
  return opt[0]
 if guide(v):return 0
 if c in (28,29) and t==1:pool=range(48,96)
 elif c in (28,29) and t==0:pool=list(range(480,486))+list(range(651,696))
 elif c in (28,29) and t in (2,5,6):return 0
 elif c==28:pool=range(504,696)
 elif c==29:pool=range(384,496)
 elif c==30:pool=list(range(600,648))+list(range(696,720))
 elif c==31:pool=range(952,1184)
 else:return 0
 f=feature(v);candidates=[k for k in pool if k in tiles]
 if not candidates:return 0
 best=min(candidates,key=lambda k:distance(features[k],f))
 err=distance(features[best],f)
 if err>24 and c in (30,31):return 0
 return best
def source_order(c,t,z,l,y):
 m=src.chip(c)[1][t]
 if m[0]==2:return 57368-(z*125+m[1])*32-y*32
 return ((563 if m[0]==1 else 588)-40*z-l)*100
@functools.lru_cache(None)
def paint(stack):
 im=np.zeros((32,32,3),np.uint8)
 for i,k in sorted(enumerate(stack),key=lambda p:(priority[p[1]],p[0])):
  if k:im=over(im,tiles[k])
 return im
opaque={k for k,a in tiles.items() if a[:,:,3].min()==255}
@functools.lru_cache(None)
def candidates(entries,wet):
 ground=48 if wet else 384
 rest=[]
 for z,l,c,t,k in entries:
  if z==0 and k in opaque and priority[k]==0 and c in (28,29) and (t in (1,31) or k==384):
   if not wet:ground=k
  elif not (wet and c in (28,29) and t in (1,3,4)):
   if k!=ground:rest.append((c,t,k,z))
 roots={k for c,t,k,z in rest if c==28 and t>=31 and 504<=k<696}
 choices=[]
 for positions in itertools.combinations(range(len(rest)),min(2,len(rest))):
  used=[rest[j][2] for j in positions]
  if roots and not roots.intersection(used):continue
  # With different display priorities a blocking root may occupy XP's top data layer.
  if len(used)==2 and priority[used[0]]!=priority[used[1]] and passage[used[0]]&15 and not passage[used[1]]&15:used.reverse()
  choices.append((ground,*(used+[0,0])[:2]))
 return tuple(dict.fromkeys(choices)) or ((ground,0,0),)
def build(n):
 w,h,gs=groups(n)
 ref=np.asarray(Image.open(f'MapSnapshots/{n}.png').convert('RGB'))
 assert ref.shape==(h*32,w*32,3)
 by=[[] for _ in range(w*h)];wet=np.zeros(w*h,bool)
 for z,g in enumerate(gs):
  for l,plane in enumerate(g):
   for i,(c,t,p) in enumerate(plane):
    if c in (28,29) and t in (3,4):wet[i]=True;continue
    if c in (0,1,65535) or t==255:continue
    k=match(c,t,p if t<31 else 0)
    if k:by[i].append((source_order(c,t,z,l,i//w),z,l,c,t,k))
 a=np.zeros((3,h,w),'<i2');thumb=np.zeros((h*8,w*8,3),np.uint8)
 for i,rows in enumerate(by):
  y,x=divmod(i,w);entries=tuple(row[1:] for row in sorted(rows,key=lambda r:-r[0]))
  choices=candidates(entries,bool(wet[i]))
  refcell=ref[32*y:32*y+32,32*x:32*x+32]
  if len(choices)>1:
   target=refcell.astype(np.int16)
   if wet[i]:
    target=tiles[48][:,:,:3].copy()
    for z,l,c,t,k in entries:
     if not (c in (28,29) and t in (1,3,4,31)):target=over(target,tiles[k])
    target=target.astype(np.int16)
   stack=min(choices,key=lambda v:np.abs(paint(v).astype(np.int16)-target).sum())
  else:stack=choices[0]
  a[:,y,x]=stack
  thumb[y*8:y*8+8,x*8:x*8+8]=paint(stack).reshape(8,4,8,4,3).mean(axis=(1,3))
 assert np.all(a[0].ravel()[wet]==48)
 assert set(np.unique(a))<=set(tiles)|{0}
 print(n,w,h,int(wet.sum()),np.count_nonzero(a,axis=(1,2)).tolist(),flush=True)
 return a,Image.fromarray(thumb)
def main():
 overview=Image.new('RGB',(4*360,3*210),(26,30,29));draw=ImageDraw.Draw(overview)
 maps={}
 for n in range(5151,5163):
  a,preview=build(n);maps[n]=a
  x=(n-5151)%4*360;y=(n-5151)//4*210
  for j,im in enumerate([Image.open(f'MapSnapshots/{n}.png'),preview]):
   im.thumbnail((176,184));overview.paste(im,(x+180*j,y+19))
  draw.text((x,y),f'{n}   original / XP',fill='white')
 overview.save(out/'comparison.jpg',quality=94)
 if '--install' not in sys.argv:return
 ip=data/'MapInfos.rxdata';raw=ip.read_bytes();infos=Reader(raw).read()
 assert 234 in infos and all(f'-{n} (101)'.encode() not in v.attrs['@name'] for v in infos.values() for n in maps)
 first=max(max(infos),max(int(p.stem[3:]) for p in data.glob('Map[0-9]*.rxdata')))+1
 pos=max(i.attrs['@order'] for i in infos.values());pending={}
 for j,(n,a) in enumerate(maps.items()):
  mid=first+j;_,h,w=a.shape
  name=ts.attrs['@name']+f'-{n} (101)'.encode()
  infos[mid]=Obj('RPG::MapInfo',{'@name':name,'@parent_id':234,'@order':pos+j+1,'@expanded':False,'@scroll_x':0,'@scroll_y':0})
  audio=lambda v:Obj('RPG::AudioFile',{'@name':b'','@volume':v,'@pitch':100})
  m=Obj('RPG::Map',{'@tileset_id':101,'@width':w,'@height':h,'@autoplay_bgm':False,'@bgm':audio(100),'@autoplay_bgs':False,'@bgs':audio(80),'@encounter_list':[],'@encounter_step':30,'@data':User('Table',struct.pack('<5I',3,w,h,3,w*h*3)+a.tobytes()),'@events':{}})
  encoded=dump(m);assert Reader(encoded).read()==m
  pending[data/f'Map{mid:03}.rxdata']=encoded
 new=dump(infos);assert Reader(new).read()==infos
 tmp=out/'MapInfos.pending';tmp.write_bytes(new)
 backup=out/'MapInfos.before.rxdata'
 with backup.open('xb') as f:f.write(raw)
 created=[]
 try:
  for p,b in pending.items():
   with p.open('xb') as f:created.append(p);f.write(b)
   assert p.read_bytes()==b
  assert ip.read_bytes()==raw
  os.replace(tmp,ip);assert load(ip)==infos
 except BaseException:
  if ip.read_bytes()==new:ip.write_bytes(raw)
  for p in created:p.unlink()
  raise
 print('Installed',first,first+11)
if __name__=='__main__':main()
