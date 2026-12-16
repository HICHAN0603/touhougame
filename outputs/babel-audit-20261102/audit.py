from pathlib import Path
import sys,json,hashlib
import numpy as np
from PIL import Image,ImageDraw
from collections import Counter
sys.path.insert(0,str(Path('outputs/babel-correction-20261102').resolve()))
from inspect_structures import tiles,over,load
OUT=Path(__file__).parent
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def render(a):
    z,h,w=a.shape;combos,inv=np.unique(a.transpose(1,2,0).reshape(-1,z),axis=0,return_inverse=True);cells=[]
    for ids in combos:
        r=np.zeros((32,32,3),np.uint8)
        for k in ids:
            if k:r=over(r,tiles.get(int(k),np.zeros((32,32,4),np.uint8)))
        cells.append(r)
    return np.array(cells)[inv].reshape(h,w,32,32,3).transpose(0,2,1,3,4).reshape(h*32,w*32,3)

infos=load(Path('Data/MapInfos.rxdata'));ts=load(Path('Data/Tilesets.rxdata'))[112]
pr=np.frombuffer(ts.attrs['@priorities'].data[20:],dtype='<i2')
dark_priority={k for k,v in tiles.items() if k and pr[k]>0 and (over(np.zeros((32,32,3),np.uint8),v).max(2)<=16).mean()>.98 and np.any(v[:,:,3])}
stairs=json.loads(Path('outputs/babel-stairs-layers-20261102/report.json').read_text(encoding='utf8'))['maps']
stairs={r['map_id']:r['details'] for r in stairs}
pillars=json.loads(Path('outputs/babel-correction-20261102/changes.json').read_text(encoding='utf8'))
pillars={r['map_id']:r['pillar_locations'] for r in pillars}
original_hashes={str(p):sha(p) for p in Path('Data').glob('*.rxdata')}
records=[];images=[];crops=[]
for mid,info in sorted(infos.items()):
    if info.attrs['@parent_id']!=237:continue
    path=Path(f'Data/Map{mid:03}.rxdata');m=load(path);h,w=m.attrs['@height'],m.attrs['@width'];a=np.frombuffer(m.attrs['@data'].data[20:],dtype='<i2').reshape(3,h,w)
    issues=[];invalid=sorted(set(int(k) for k in np.unique(a))-set(tiles))
    if invalid:issues.append(dict(kind='invalid_or_annotation_tiles',tile_ids=invalid))
    for y,x in zip(*np.where(np.isin(a[0],list(dark_priority))&np.any(a[1:]!=0,axis=0))):
        issues.append(dict(kind='priority_black_under_upper',x=int(x),y=int(y),tile=int(a[0,y,x]),priority=int(pr[a[0,y,x]])))
    stairmask=np.zeros((h,w),bool)
    for p in stairs.get(mid,[]):
        x,y=p['x'],p['y'];stairmask[y:y+5,x:x+4]=True
        base=872+(4 if p['direction']=='down' else 0);native=np.array([[base+dy*8+dx for dx in range(4)] for dy in range(5)])
        if not (np.array_equal(a[0,y:y+3,x:x+4],native[:3]) and np.array_equal(a[1,y+3:y+5,x:x+4],native[3:])):
            issues.append(dict(kind='stairs_changed_since_repair',x=x,y=y))
    for p in pillars.get(mid,[]):
        x,y=p['x'],p['y'];native=np.array([[1376+dy*8+dx for dx in range(4)] for dy in range(7)])
        if x+4>w or y+7>h:continue
        if not np.array_equal(a[2,y:y+7,x:x+4],native):issues.append(dict(kind='pillar_changed_since_repair',x=x,y=y))
    # These are only review candidates: the inverse reconstruction also reused foot shadows outside stairs.
    stray=np.any((a>=904)&(a<=911),axis=0)&~stairmask
    candidates=[dict(x=int(x),y=int(y),tiles=a[:,y,x].tolist()) for y,x in zip(*np.where(stray))]
    image=render(a);Image.fromarray(image).save(OUT/f'Map{mid:03}-composite.png')
    for z in range(3):Image.fromarray(render(a[z:z+1])).save(OUT/f'Map{mid:03}-layer{z+1}.png')
    for issue in issues:
        if 'x' in issue:
            x,y=issue['x'],issue['y'];box=(max(0,x-2)*32,max(0,y-2)*32,min(w,x+4)*32,min(h,y+4)*32)
            crops.append((mid,issue,Image.fromarray(image).crop(box)))
    records.append(dict(map_id=mid,name=info.attrs['@name'].decode('utf8'),width=w,height=h,events=len(m.attrs['@events']),sha256=sha(path),
                        issues=issues,stairs_checked=len(stairs.get(mid,[])),pillars_checked=len(pillars.get(mid,[])),stray_foot_review=candidates))
    images.append((mid,Image.fromarray(image)))
    print(mid,'issues',Counter(i['kind'] for i in issues),'foot candidates',len(candidates),flush=True)

overview=Image.new('RGB',(2000,2000),(5,7,13));d=ImageDraw.Draw(overview)
for i,(mid,im) in enumerate(images):
    im.thumbnail((390,370));x=i%5*400+(400-im.width)//2;y=i//5*400+25;overview.paste(im,(x,y));d.text((i%5*400+8,i//5*400+5),f'Map {mid}',fill='white')
overview.save(OUT/'overview.png')
if crops:
    im=Image.new('RGB',(1200,220*((len(crops)+4)//5)),(40,50,60));d=ImageDraw.Draw(im)
    for i,(mid,issue,crop) in enumerate(crops):
        x=i%5*240;y=i//5*220;im.paste(crop,(x,y+24));d.text((x,y),f"{mid} ({issue['x']},{issue['y']})",fill='white')
    im.save(OUT/'data-issues.png')
(OUT/'audit-data.json').write_text(json.dumps(dict(maps=records,priority_black_ids=sorted(dark_priority),data_unchanged=True),ensure_ascii=False,indent=2),encoding='utf8')
for p,v in original_hashes.items():assert sha(Path(p))==v,p
print('All Data files unchanged',flush=True)
