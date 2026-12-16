from inspect_structures import *
from shore_diagnostic import purple
from scipy.spatial import cKDTree
from scipy.ndimage import binary_dilation
import hashlib,struct
from rxmarshal import User,dump,Reader

def render(data):
    _,h,w=data.shape;im=np.zeros((h*32,w*32,3),np.uint8)
    for y in range(h):
        for x in range(w):
            rr=np.zeros((32,32,3),np.uint8)
            for tid in data[:,y,x]:
                if tid:rr=over(rr,tiles[int(tid)])
            im[y*32:y*32+32,x*32:x*32+32]=rr
    return im

def cell_render(ids):
    rr=np.zeros((32,32,3),np.uint8)
    for k in ids:
        if k:rr=over(rr,tiles[int(k)])
    return rr

floors=[480+y*8+x for y in range(4) for x in range(4)]
bgid=next(k for k,v in tiles.items() if np.all(v[:,:,:3]==[5,7,13]) and np.all(v[:,:,3]==255))
pillarids={384+y*8+x for y in range(124,131) for x in range(4)}
shoreids=[k for k,v in tiles.items() if k>=1382 and k not in pillarids and np.any(v[:,:,3])]
shoreids=[k for k in shoreids if not np.all(purple(tiles[k][:,:,:3]))]
combos=[];renders=[];seen=set()
for k in shoreids:
    for f in floors+[bgid]:
        options=[[f,k,0],[f,k,608],[f,608,k]]
        for ids in options:
            rr=cell_render(ids);key=rr.tobytes()
            if key not in seen:combos.append(ids);renders.append(rr);seen.add(key)
renders=np.array(renders);combos=np.array(combos)
def feature(a):return a.reshape(-1,4,8,4,8,3).mean((2,4)).reshape(-1,48)
tree=cKDTree(feature(renders));rmasks=np.array([purple(r) for r in renders]);cache={}
print('shore candidates',len(combos),flush=True)
locations=json.loads((OUT/'pillar-locations.json').read_text())
reports=[]
for record in records:
    n=record['reference'];mid=record['map_id'];m=load(OUT/'backup'/f'Map{mid:03}.rxdata')
    h,w=m.attrs['@height'],m.attrs['@width'];data=np.frombuffer(m.attrs['@data'].data[20:],dtype='<i2').reshape(3,h,w).copy();original=data.copy()
    ref=np.array(Image.open(f'MapSnapshots/{n}.png').convert('RGB'));before=render(data)
    refcells=ref.reshape(h,32,w,32,3).transpose(0,2,1,3,4)
    counts=np.array([[purple(r).sum() for r in row] for row in refcells])
    border=(counts>20)&(counts<1000);roi=binary_dilation(border,structure=np.ones((3,3)))
    occupied=np.zeros((h,w),bool)
    for p in locations[n]:occupied[p['y']:p['y']+7,p['x']:p['x']+4]=True
    shorechanges=[]
    for y,x in zip(*np.where(roi&~occupied)):
        target=refcells[y,x];old=data[:,y,x];oldrr=before[y*32:y*32+32,x*32:x*32+32]
        olde=float(np.abs(oldrr.astype(float)-target).mean())
        if olde<.02:continue
        key=target.tobytes()
        if key not in cache:
            _,cs=tree.query(feature(target)[0],k=80)
            mismatch=(rmasks[cs]!=purple(target)).mean((1,2))
            ds=np.abs(renders[cs].astype(np.int16)-target).mean((1,2,3))
            # Outline and continuous purple/stone boundary take precedence over lighting.
            score=ds+12*mismatch
            ci=cs[score.argmin()]
            cache[key]=(combos[ci],float(ds[score.argmin()]),float(mismatch[score.argmin()]))
        ids,e,maskerr=cache[key]
        if e>olde+3 or e>8 or maskerr>.08:continue
        if not np.array_equal(ids,old):
            data[:,y,x]=ids;shorechanges.append(dict(x=int(x),y=int(y),before=old.tolist(),after=ids.tolist(),error=e,mask_error=maskerr))
    # Place each pillar as a single native 4 by 7 block. Only the background is fitted.
    groundcombos=[[f,0] for f in floors+[bgid]]+[[f,608] for f in floors+[bgid]]
    groundrenders=np.array([cell_render(ids) for ids in groundcombos])
    pillarstats=[]
    for p in locations[n]:
        ox,oy=p['x'],p['y']
        for dy in range(7):
            for dx in range(4):
                x,y=ox+dx,oy+dy;tid=1376+dy*8+dx;top=tiles[tid];target=refcells[y,x]
                old=data[:,y,x].tolist()
                # Retain existing wall backgrounds at wall ends, but remove former pillar fragments.
                candidates=list(groundcombos)
                existing=[k for k in old if k and k not in pillarids]
                if len(existing)<=2:candidates.append((existing+[0,0])[:2])
                candidates.append([old[0] if old[0] not in pillarids else bgid,0])
                rr=np.array([cell_render(c) for c in candidates])
                alpha=top[:,:,3]/255.;weight=(1-alpha)**2
                # The visible background decides floor versus wall, never the pillar's shadow.
                if weight.sum()>1:
                    ds=(np.abs(rr.astype(float)-target)*weight[None,:,:,None]).sum((1,2,3))/(weight.sum()*3)
                    best=int(ds.argmin())
                else:best=0
                data[:,y,x]=[*candidates[best],tid]
        pillarstats.append(p)
    changed=np.any(data!=original,axis=0)
    np.save(OUT/f'{n}-map.npy',data)
    image=render(data);Image.fromarray(image).save(OUT/f'{n}-corrected.png')
    if n in ['7002','7005','7012','7056']:
        Image.fromarray(before).save(OUT/f'{n}-before.png')
    reports.append(dict(reference=n,map_id=mid,changed_cells=int(changed.sum()),shore_cells=len(shorechanges),pillars=len(pillarstats),pillar_locations=pillarstats,shore_changes=shorechanges,
        before_error=float(np.abs(before.astype(float)-ref).mean()),after_error=float(np.abs(image.astype(float)-ref).mean())))
    print(n,'pillars',len(pillarstats),'shore',len(shorechanges),'changed',changed.sum(),flush=True)
(OUT/'changes.json').write_text(json.dumps(reports,ensure_ascii=False,indent=2),encoding='utf8')
