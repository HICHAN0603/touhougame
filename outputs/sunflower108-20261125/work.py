from pathlib import Path
import sys,collections
import numpy as np
from PIL import Image,ImageDraw
sys.dont_write_bytecode=True
R=next(Path(r'E:\Google Download').glob('**/3DMGAME-Touhou.Soujinengi.RPG.1.07'))
sys.path[:0]=[str(R),r'E:\Google Download\dfhxml\dfhxml\map_tools','outputs/map-restore-20261026']
import render_maps as src
from rxmarshal import *
from restore import PATTERNS
out=Path(__file__).parent
ts=load(Path('Data/Tilesets.rxdata'))[108]
sheet=np.array(Image.open(Path('Graphics/Tilesets')/(ts.attrs['@tileset_name'].decode()+'.png')).convert('RGBA'))
pr=np.frombuffer(ts.attrs['@priorities'].data[20:],'<i2')
def key(a):
 a=a.copy();a[a[:,:,3]==0]=0;return a.tobytes()
tiles={};lookup=collections.defaultdict(list)
def add(k,a):
 tiles[k]=a;lookup[key(a)].append(k)
for y in range(sheet.shape[0]//32):
 for x in range(8):
  a=sheet[y*32:y*32+32,x*32:x*32+32]
  if a[:,:,3].any() and not np.any(np.all(a==[26,116,36,255],2)):add(384+y*8+x,a)
for i,name in enumerate(ts.attrs['@autotile_names'],1):
 if not name:continue
 a=np.array(Image.open(Path('Graphics/Autotiles')/(name.decode()+'.png')).convert('RGBA'))
 for j,parts in enumerate(PATTERNS):
  v=np.zeros((32,32,4),np.uint8)
  if a.shape[0]==32:v=a[:32,:32]
  else:
   for q,k in enumerate(parts):
    y,x=divmod(k-1,6);dy,dx=divmod(q,2);v[dy*16:dy*16+16,dx*16:dx*16+16]=a[y*16:y*16+16,x*16:x*16+16]
  add(i*48+j,v)
nums=(5501,5502,5510,5515)
def groups(n):return src.parse(R/'asset'/'Data'/'map'/f'{n}.MAP')
if __name__=='__main__':
 print('colors',collections.Counter(map(tuple,sheet.reshape(-1,4))).most_common(4))
 items=collections.Counter((c,t,p) for n in nums for g in groups(n)[2] for l in g for c,t,p in l if c!=65535 and t!=255)
 missing=[]
 ck=collections.Counter()
 for (c,t,p),count in items.items():
  tile=src.tile(c,t,p)
  if tile is None or not tile.getchannel('A').getbbox():continue
  hit=lookup.get(key(np.asarray(tile)))
  ck[c,'exact' if hit else 'miss']+=count
  if not hit:missing.append((c,t,p,count,tile))
 print(ck)
 for c in sorted(set(k[0] for k in ck)):
  names,prop=src.chip(c);print(c,ascii(names[-1]),src.texture(names[-1]).size,[(x,y,z) for cc,x,y,z,a in sorted(missing,key=lambda x:-x[3]) if c==cc][:15])
 missing=sorted(missing,key=lambda x:(x[0],-x[3]))
 im=Image.new('RGB',(1000,((len(missing)+11)//12)*57),(55,55,55));d=ImageDraw.Draw(im)
 for i,(c,t,p,num,a) in enumerate(missing):
  x=i%12*83;y=i//12*57;d.text((x,y),f'{c}:{t} {num}',fill='white');im.paste(a,(x,y+17),a)
 im.save(out/'missing.jpg')
