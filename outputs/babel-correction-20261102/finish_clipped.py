from inspect_structures import *

def rr(ids):
    out=np.zeros((32,32,3),np.uint8)
    for tid in ids:
        if tid:out=over(out,tiles[int(tid)])
    return out

def visible_fit(top,target):
    mask=(top[:,:,3]>245)&(top[:,:,:3].mean(2)>12)
    if mask.sum()<30:return False,100
    a=top[:,:,:3][mask].astype(float);b=target[mask].astype(float)
    ac=a-a.mean(0);bc=b-b.mean(0)
    scale=(ac*bc).sum(0)/np.maximum((ac*ac).sum(0),.01)
    offset=b.mean(0)-a.mean(0)*scale
    error=np.sqrt(np.mean((a*scale+offset-b)**2))
    return bool(error<3.2 and np.all((scale>.25)&(scale<1.5)) and np.max(np.abs(offset))<30),float(error)

found=json.loads((OUT/'clipped-pillar-locations.json').read_text());results=[]
floors=[480+y*8+x for y in range(4) for x in range(4)]
bgid=next(k for k,v in tiles.items() if np.all(v[:,:,:3]==[5,7,13]) and np.all(v[:,:,3]==255))
pillarids={1376+y*8+x for y in range(7) for x in range(4)}
groundcombos=[[f,0] for f in floors+[bgid]]+[[f,608] for f in floors+[bgid]]
for r in records:
    n=r['reference'];data=np.load(OUT/f'{n}-map.npy');reference=np.array(Image.open(f'MapSnapshots/{n}.png').convert('RGB'))
    changes=[]
    for _,ox,oy in [p for p in found if p[0]==n]:
        for dy in range(7):
            for dx in range(4):
                x,y=ox+dx,oy+dy;tid=1376+dy*8+dx;top=tiles[tid];target=reference[y*32:y*32+32,x*32:x*32+32]
                ok,error=visible_fit(top,target)
                if not ok:continue
                old=data[:,y,x].tolist();candidates=list(groundcombos)
                existing=[k for k in old if k and k not in pillarids]
                if len(existing)<=2:candidates.append((existing+[0,0])[:2])
                candidates.append([old[0] if old[0] not in pillarids else bgid,0])
                weight=(1-top[:,:,3]/255.)**2
                if weight.sum()>1:
                    errors=[(np.abs(rr(ids).astype(float)-target)*weight[:,:,None]).sum() for ids in candidates];ci=int(np.argmin(errors))
                else:ci=0
                new=[*candidates[ci],tid]
                if new!=old:data[:,y,x]=new;changes.append(dict(x=x,y=y,source=tid,fit_error=error))
    np.save(OUT/f'{n}-map.npy',data);results.append(dict(reference=n,cells=len(changes),changes=changes))
    if changes:print(n,'clipped visible cells',len(changes),flush=True)
(OUT/'clipped-changes.json').write_text(json.dumps(results,indent=2))
