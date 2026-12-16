from common import *
from scipy.spatial import cKDTree

refs={};unique={};kinds={}
for n in NAMES:
    image,blood,lines=prepare_ref(n);h,w=blood.shape;cells=image.reshape(h,32,w,32,3).transpose(0,2,1,3,4)
    refs[n]=(cells,blood,lines);np.save(OUT/f'{n}-blood.npy',blood);np.save(OUT/f'{n}-line-removal.npy',lines)
    for y in range(h):
        for x in range(w):
            t=cells[y,x];key=t.tobytes();unique[key]=t
            if blood[y,x]:kinds[key]='blocked'
            elif np.max(t)<55 and np.std(t.astype(float),axis=(0,1)).max()<1:kinds[key]='blocked'
targets=np.array(list(unique.values()));print('unique',len(targets),flush=True)
opaque={k:v for k,v in PROXY.items() if np.all(v[:,:,3]==255)}
partial={k:v for k,v in PROXY.items() if np.any(v[:,:,3]) and not np.all(v[:,:,3]==255)}
# Retain every native partial graphic. Bases need exposed pixels in the references.
sample=np.linspace(0,1023,48).astype(int);flat=targets.reshape(-1,1024,3).astype(np.int16);bases={}
for k,v in opaque.items():
    d=np.max(np.abs(flat[:,sample]-v[:,:,:3].reshape(1024,3)[sample].astype(np.int16)),axis=2)
    if np.max(np.mean(d<=2,axis=1))>=.50 or k in [464,913,490,979]:bases[k]=v
print('bases',len(bases),'partial',len(partial),flush=True)
renders=[];combos=[];runtime=[];seen=set()
def add(ids):
    rr=cell(ids,True);block=not any(passable(ids,d) for d in [2,4,6,8]);key=(rr.tobytes(),block)
    if key in seen:return
    seen.add(key);renders.append(rr);combos.append(ids);runtime.append(block)
for k in opaque:add([k,0,0])
for k in partial:add([0,k,0])
for base in bases:
    if PR[base]>0:continue
    for top in partial:add([base,top,0])
renders=np.array(renders);combos=np.array(combos,dtype='<i2');runtime=np.array(runtime);tree=cKDTree(feat(renders))
np.savez_compressed(OUT/'pair-candidates.npz',renders=renders,combos=combos,runtime=runtime)
print('composites',len(combos),flush=True)
exact={}
for i,r in enumerate(renders):exact.setdefault(r.tobytes(),[]).append(i)
matches={};errors=[];unknown=[]
for key,target in unique.items():
    cs=exact.get(key,[])
    if kinds.get(key)=='blocked':cs=[c for c in cs if runtime[c]]
    if cs:matches[key]=combos[cs[0]].tolist()
    else:unknown.append((key,target))
print('exact',len(matches),'pending',len(unknown),flush=True)
if unknown:
    features=feat(np.array([t for _,t in unknown]));_,near=tree.query(features,k=96,workers=2)
pure=[(k,v) for k,v in partial.items() if v[:,:,3].max()<255 and v[:,:,3].mean()>1]
pureimages=np.array([v for _,v in pure]);purealpha=pureimages[:,:,:,3:4].reshape(-1,4,8,4,8,1).mean((2,4))/255 if pure else None
purerGB=feat(pureimages[:,:,:,:3]).reshape(-1,4,4,3) if pure else None
for index,((key,target),cs) in enumerate(zip(unknown,near)):
    required=kinds.get(key)=='blocked';valid=cs[runtime[cs]] if required else cs
    if not len(valid):valid=np.flatnonzero(runtime)
    ds=np.abs(renders[valid].astype(np.int16)-target).mean((1,2,3));ii=int(ds.argmin());best=float(ds[ii]);ids=combos[valid[ii]].tolist()
    if best>.05:
        targetflat=target.reshape(1024,3).astype(np.int16)
        tops=[]
        for top,v in partial.items():
            solid=v[:,:,3].reshape(-1)>=250
            if solid.sum()<8:continue
            d=np.max(np.abs(v[:,:,:3].reshape(-1,3)[solid].astype(np.int16)-targetflat[solid]),axis=1)
            if (d<=2).mean()>=.85:tops.append((top,v))
        for top,v in tops[:20]:
            alpha=v[:,:,3:4].astype(float)/255
            estimated=renders[valid[ii]].astype(float).copy();mask=v[:,:,3]<245
            inv=np.clip((target.astype(float)-v[:,:,:3]*alpha)/np.maximum(1-alpha,.01),0,255);estimated[mask]=inv[mask]
            _,candidates=tree.query(feat(estimated)[0],k=24)
            for ci in np.unique(np.concatenate([candidates,cs[:24]])):
                if combos[ci,2]!=0:continue
                combo=[int(combos[ci,0]),int(combos[ci,1]),top]
                if required and any(passable(combo,d) for d in [2,4,6,8]):continue
                r=cell(combo,True);e=float(np.abs(r.astype(np.int16)-target).mean())
                if e<best:best=e;ids=combo
        if pure and best>.2:
            beam=feat(renders[cs[:12]]).reshape(1,-1,4,4,3)
            approx=beam*(1-purealpha[:,None])+purerGB[:,None]*purealpha[:,None]
            score=np.abs(approx-features[index].reshape(1,1,4,4,3)).mean((2,3,4)).min(1)
            for pi in np.argsort(score)[:5]:
                top,v=pure[pi];alpha=v[:,:,3:4].astype(float)/255
                inv=np.clip((target.astype(float)-v[:,:,:3]*alpha)/np.maximum(1-alpha,.01),0,255)
                _,candidates=tree.query(feat(inv)[0],k=12)
                for ci in candidates:
                    combo=[int(combos[ci,0]),int(combos[ci,1]),top]
                    if required and any(passable(combo,d) for d in [2,4,6,8]):continue
                    r=cell(combo,True);e=float(np.abs(r.astype(np.int16)-target).mean())
                    if e<best:best=e;ids=combo
    matches[key]=ids;errors.append(dict(index=index,error=best,tiles=ids,blocked=required))
    if index%100==0:print('refine',index,'/',len(unknown),'error',round(best,3),flush=True)
np.savez_compressed(OUT/'matches.npz',keys=np.array(list(matches),dtype='S3072'),values=np.array(list(matches.values()),dtype='<i2'))
(OUT/'errors.json').write_text(json.dumps(errors,indent=2))
stats=[]
for n,(ref,blood,lines) in refs.items():
    h,w=blood.shape;a=np.zeros((3,h,w),dtype='<i2')
    for y in range(h):
        for x in range(w):a[:,y,x]=matches[ref[y,x].tobytes()]
    for y,x in zip(*np.where(blood)):
        assert not any(passable(a[:,y,x],d) for d in [2,4,6,8]),(n,x,y)
    np.save(OUT/f'{n}-map.npy',a);Image.fromarray(render(a)).save(OUT/f'{n}-draft.png')
    target=ref.transpose(0,2,1,3,4).reshape(h*32,w*32,3);proxy=render(a,True);diff=np.abs(proxy.astype(float)-target)
    stats.append(dict(reference=n,width=w,height=h,blood_cells=int(blood.sum()),removed_line_cells=int(lines.sum()),mean_difference=float(diff.mean()),pixels_within_1=float(np.mean(diff.max(2)<=1))))
    print(n,'draft',round(float(diff.mean()),3),flush=True)
(OUT/'draft-stats.json').write_text(json.dumps(stats,indent=2))
print('Drafts ready; Data untouched',flush=True)
