from pathlib import Path
import sys,json
import numpy as np
from PIL import Image,ImageDraw
sys.path.insert(0,str(Path('outputs/babel-correction-20261102').resolve()))
from inspect_structures import tiles,over,load
OUT=Path(__file__).parent
def cell(ids):
    r=np.zeros((32,32,3),np.uint8)
    for k in ids:
        if k:r=over(r,tiles[int(k)])
    return r
def render(a):
    z,h,w=a.shape;cs,inv=np.unique(a.transpose(1,2,0).reshape(-1,z),axis=0,return_inverse=True)
    return np.array([cell(ids) for ids in cs])[inv].reshape(h,w,32,32,3).transpose(0,2,1,3,4).reshape(h*32,w*32,3)
def purple(a):
    r,g,b=a.astype(float).transpose(2,0,1)
    return (r>g*1.16+1)&(b>r*1.12)&(r>8)

proposals=json.loads((OUT/'proposals.json').read_text(encoding='utf8'))
refs=json.loads(Path('outputs/babel-restore-20261102/report.json').read_text(encoding='utf8'))['maps'];refs={r['map_id']:r['reference'] for r in refs}
pillarids={1376+y*8+x for y in range(7) for x in range(4)}
waters=[k for k,v in tiles.items() if k>=1382 and np.all(v[:,:,3]>=254) and purple(v[:,:,:3]).mean()>.99]
watercombos=np.array([[k,0,0] for k in waters]+[[k,608,0] for k in waters]);waterrenders=np.array([cell(ids) for ids in watercombos])
extra=[]
for record in proposals:
    mid=record['map_id'];a=np.load(OUT/f'Map{mid:03}-map.npy');_,h,w=a.shape
    ref=np.array(Image.open(f'MapSnapshots/{refs[mid]}.png').convert('RGB'))
    if mid==548:
        ref=render(a).copy()
        for p in record['reference_parts']:
            x,y=p['x'],p['y'];ref[y*32:(y+25)*32,x*32:(x+32)*32]=np.array(Image.open(f"MapSnapshots/{p['reference']}.png").convert('RGB'))
    fixes=[]
    # Tiny native corner/stone fragments in otherwise continuous water are removed even when their mean error is small.
    for y in range(h):
        for x in range(w):
            wanted=ref[y*32:y*32+32,x*32:x*32+32]
            if purple(wanted).mean()<.995:continue
            old=cell(a[:,y,x]);missing=np.count_nonzero(purple(wanted)&~purple(old))
            if missing<2:continue
            errors=np.abs(waterrenders.astype(float)-wanted).mean((1,2,3));best=int(errors.argmin());before=float(np.abs(old.astype(float)-wanted).mean())
            if errors[best]<3 and errors[best]+.02<before:
                a[:,y,x]=watercombos[best];fixes.append(dict(kind='water_fragment',x=x,y=y,removed_nonwater_pixels=int(missing)))
    # For reviewed shore joins, prefer the complete existing edge even when lighting differs from the reference.
    for p in record['unresolved']:
        ids=p['candidate'];native=[k for k in ids if k>=1382 and k not in pillarids and k not in [1537,1538,1545,1546]]
        if not native or p['candidate_error']>11 or p['geometry_difference']>.025 or p['candidate_error']+1>=p['error']:continue
        x,y=p['x'],p['y'];a[:,y,x]=ids;fixes.append(dict(kind='shore_integrity_before_lighting',x=x,y=y,tiles=ids))
    # The 7054 vertical wall end is the exposed right edge of a pillar. Continue its native body/base sequence.
    if mid==571:
        for y,tid,floor in [(26,1411,489),(27,1419,505),(28,1427,481)]:
            wanted=ref[y*32:y*32+32,9*32:10*32]
            options=[[floor,tid,608],[floor,608,tid],[floor,tid,0]]
            best=int(np.argmin([np.abs(cell(ids).astype(float)-wanted).mean() for ids in options]))
            a[:,y,9]=options[best];fixes.append(dict(kind='wall_end_native_sequence',x=9,y=y,source=tid))
    np.save(OUT/f'Map{mid:03}-map.npy',a);Image.fromarray(render(a)).save(OUT/f'Map{mid:03}-proposed.png')
    extra.append(dict(map_id=mid,fixes=fixes));print(mid,'finishing fixes',len(fixes),flush=True)
(OUT/'finishing.json').write_text(json.dumps(extra,ensure_ascii=False,indent=2),encoding='utf8')

examples=[(554,8,11),(556,9,11),(557,65,32),(562,9,8),(565,3,14),(569,30,12),(570,31,11),(571,9,24),(545,48,32),(574,26,9)]
image=Image.new('RGB',(768,1100),(40,50,60));d=ImageDraw.Draw(image)
for i,(mid,x,y) in enumerate(examples):
    before=Image.open(f'outputs/babel-audit-20261102/Map{mid:03}-composite.png');after=Image.open(OUT/f'Map{mid:03}-proposed.png')
    box=(max(0,x-2)*32,max(0,y-2)*32,min(before.width,(x+4)*32),min(before.height,(y+4)*32));xx=i%2*384;yy=i//2*220
    image.paste(before.crop(box),(xx,yy+24));image.paste(after.crop(box),(xx+192,yy+24));d.text((xx,yy),f'{mid} {x},{y} BEFORE / AFTER',fill='white')
image.save(OUT/'structure-before-after.png')
