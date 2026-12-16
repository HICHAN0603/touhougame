import sys,json,collections
from pathlib import Path
sys.path.insert(0,str(Path('outputs/babel2-restore-20261103').resolve()))
from common import *
from scipy.ndimage import label
D=Path('outputs/babel2-cleanup-20261103')
SHADOW=set(range(616,637))|set(range(1120,1128))|set(range(1264,1268))
PILLARS={878,886,894,902}
rows=json.loads((D/'maps.json').read_text(encoding='utf8'));results=[]
for r in sorted(rows,key=lambda r:r['n']):
 n=r['n'];p=Path(f"Data/Map{r['id']:03}.rxdata");m=load(p);old=np.frombuffer(m.attrs['@data'].data[20:],dtype='<i2').reshape(r['shape']).copy();a=old.copy();_,h,w=a.shape
 ref=np.array(Image.open(f'MapSnapshots/{n}.png').convert('RGB'));rc=ref.reshape(h,32,w,32,3).transpose(0,2,1,3,4).astype(np.int16)
 red=bloodmask(ref).reshape(h,32,w,32).transpose(0,2,1,3).mean((2,3))
 bg=(abs(rc[...,0]-rc[...,1])<=2)&(rc[...,2]>=rc[...,1])&(rc[...,2]-rc[...,1]<=20)&(rc.max(4)<=155)
 bgfrac=bg.mean((2,3));purebg=bgfrac>.998
 removedsh=int(np.isin(a,list(SHADOW)).sum());removedpill=int(np.isin(a,list(PILLARS)).sum())
 a[np.isin(a,list(SHADOW|PILLARS))]=0
 # Small wall pieces were used to imitate diagonal eaves in otherwise open blood.
 # They have no place on these platform sides; retain actual floor/stair/roof tiles.
 for y in range(h):
  for x in range(w):
   if a[0,y,x]==464:
    for z in [1,2]:
     if 464<int(a[z,y,x])<1018:a[z,y,x]=0
 # Supply the same first-layer background behind native transparent outer trim.
 for y in range(h):
  for x in range(w):
   if a[0,y,x]==0 and bgfrac[y,x]>.15 and red[y,x]<.001:
    a[0,y,x]=913
 # Exterior gradients are authoring effects, replaced with the existing first-layer void tile.
 for y,x in zip(*np.where(purebg)):
  a[:,y,x]=[913,0,0]
 # Native empty transparent slots do not provide visible structure.
 for y in range(h):
  for x in range(w):
   ids=a[:,y,x]
   if not any(k and TILES[int(k)][...,3].any() for k in ids):a[:,y,x]=[464 if red[y,x]>.1 else 913,0,0]
 # Separate the pixel components of blood-side decoration from the continuous platforms.
 # Real floor, walls, trim and stairs anchor their connected pieces; detached eave fragments do not.
 fg=np.zeros((h*32,w*32),bool);anchor=np.zeros_like(fg)
 for y in range(h):
  for x in range(w):
   ids=a[:,y,x];base=int(ids[0]);ys=slice(y*32,(y+1)*32);xs=slice(x*32,(x+1)*32)
   if base in (913,0) and red[y,x]<.01:continue
   f=np.zeros((32,32),bool)
   for k in ids:
    k=int(k)
    if k not in (0,464,913):f|=TILES[k][...,3]>32
   fg[ys,xs]=f
   # Continuous floors and substantial native wall bodies anchor the actual platform.
   if (384<=base<=463) or (base not in (0,464,913) and np.mean(TILES[base][...,3]>250)>.95):anchor[ys,xs]=f
 labels,count=label(fg,structure=np.ones((3,3)))
 anchored=np.zeros(count+1,bool);anchored[np.unique(labels[anchor])]=True;anchored[0]=True
 # Preserve sizeable structures even if the reference has no exposed floor in their center.
 sizes=np.bincount(labels.ravel());anchored[sizes>2400]=True
 detached=(~anchored[labels])&fg;detachcells=[]
 for y in range(h):
  for x in range(w):
   if a[0,y,x]!=464:continue
   ys=slice(y*32,(y+1)*32);xs=slice(x*32,(x+1)*32);f=fg[ys,xs]
   if f.any() and np.all(detached[ys,xs][f]):
    detachcells.append((x,y));a[:,y,x]=[464,0,0]
 # No new geometry or tileset changes; only remove effects/isolated artifacts.
 changes=[]
 for y,x in zip(*np.where(np.any(a!=old,axis=0))):changes.append(dict(x=int(x),y=int(y),old=old[:,y,x].tolist(),new=a[:,y,x].tolist()))
 np.save(D/f'{n}-clean.npy',a);Image.fromarray(render(a)).save(D/f'{n}-after.png')
 results.append(dict(**r,before_sha=sha(p),changed_cells=len(changes),removed_shadow_tiles=removedsh,removed_pillar_tiles=removedpill,detached_cells=detachcells,changes=changes))
 print(n,len(changes),'shadow tiles',removedsh,'pillar tiles',removedpill,'detached',len(detachcells),flush=True)
(D/'draft-report.json').write_text(json.dumps(results,ensure_ascii=False,indent=2),encoding='utf8')
cs=Image.new('RGB',(1500,400*((len(results)+3)//4)),(45,45,45));draw=ImageDraw.Draw(cs)
for i,r in enumerate(results):
 im=Image.open(D/f"{r['n']}-after.png");im.thumbnail((370,370));x=i%4*375;y=i//4*400;cs.paste(im,(x,y+22));draw.text((x,y),f"{r['id']} / {r['n']}",fill='white')
cs.save(D/'overview-after.jpg')
Image.open(D/'7222-after.png').crop((40*32,31*32,55*32,48*32)).save(D/'l-after.png')
