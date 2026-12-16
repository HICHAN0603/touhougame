import sys,json,collections
from pathlib import Path
sys.path.insert(0,str(Path('outputs/babel2-restore-20261103').resolve()))
from common import *
D=Path('outputs/babel2-cleanup-20261103');rs=json.loads((D/'maps.json').read_text(encoding='utf8'))
for n,box in [('7222',(38,30,56,48)),('7202',(26,0,52,10))]:
 r=next(r for r in rs if r['n']==n);m=load(Path(f"Data/Map{r['id']:03}.rxdata"));a=np.frombuffer(m.attrs['@data'].data[20:],dtype='<i2').reshape(r['shape']);cur=render(a);ref=np.array(Image.open(f'MapSnapshots/{n}.png').convert('RGB'))
 # selected full map coordinate preview
 im=Image.new('RGB',(ref.shape[1],ref.shape[0]));im.paste(Image.fromarray(cur));draw=ImageDraw.Draw(im)
 for y in range(a.shape[1]):
  for x in range(a.shape[2]):
   if x%5==0 and y%5==0:draw.text((x*32,y*32),f'{x},{y}',fill=(255,100,0))
 im.save(D/f'{n}-coords.png')
# Tile combinations that resemble gradients / shadows in dark exterior or blood.
counts=collections.Counter();samples={}
for r in rs:
 n=r['n'];m=load(Path(f"Data/Map{r['id']:03}.rxdata"));a=np.frombuffer(m.attrs['@data'].data[20:],dtype='<i2').reshape(r['shape']);ref=np.array(Image.open(f'MapSnapshots/{n}.png').convert('RGB'))
 for y in range(a.shape[1]):
  for x in range(a.shape[2]):
   ids=tuple(map(int,a[:,y,x]));v=ref[y*32:y*32+32,x*32:x*32+32];red=bloodmask(v)
   if ids in [(913,0,0),(464,0,0)]:continue
   # no bright stone, near blood or very dark reference
   if (red.mean()>.2 and (v.max(2)>100).mean()<.15) or (v.max()<110 and v.mean()<65):
    counts[ids]+=1;samples.setdefault(ids,(n,x,y))
items=counts.most_common();(D/'suspect-combos.json').write_text(json.dumps([dict(ids=ids,count=c,sample=samples[ids]) for ids,c in items],indent=2))
im=Image.new('RGB',(1000,96*((len(items)+9)//10)),(55,45,55));dr=ImageDraw.Draw(im)
for i,(ids,c) in enumerate(items):
 x=i%10*100;y=i//10*96;n,cx,cy=samples[ids];ref=Image.open(f'MapSnapshots/{n}.png').convert('RGB').crop((cx*32,cy*32,cx*32+32,cy*32+32));im.paste(ref,(x,y+30));im.paste(Image.fromarray(cell(ids)),(x+34,y+30));dr.text((x,y),','.join(map(str,ids)),fill='white');dr.text((x,y+14),f'{c} {n} {cx},{cy}',fill='white')
im.save(D/'suspects.png');print('suspect combinations',len(items));print(json.dumps([dict(ids=ids,count=c,sample=samples[ids]) for ids,c in items[:25]]))
