from common import *
from scipy.spatial import cKDTree

# Rebuild native pairs without heuristic omission of opaque pixels hidden by a roof.
refs={};unique={};required={};oldmatch={}
for n in NAMES:
    ref,blood,lines=prepare_ref(n);h,w=blood.shape;cells=ref.reshape(h,32,w,32,3).transpose(0,2,1,3,4);a=np.load(OUT/f'{n}-map.npy')
    refs[n]=(ref,blood,lines,cells)
    for y in range(h):
        for x in range(w):
            target=cells[y,x];key=target.tobytes();unique[key]=target;oldmatch[key]=a[:,y,x].tolist()
            r,g,b=target.astype(float).transpose(2,0,1)
            white=((r>135)&(g>135)&(b>135)&(b>r*.85)&(g>r*.9)).mean()>.55
            if blood[y,x] or white:required[key]=True
opaque={k:v for k,v in PROXY.items() if np.all(v[:,:,3]==255)}
partial={k:v for k,v in PROXY.items() if np.any(v[:,:,3]) and not np.all(v[:,:,3]==255)}
if (OUT/'pair-candidates.npz').exists():
    p=np.load(OUT/'pair-candidates.npz');renders=p['renders'];combos=p['combos'];runtime=p['runtime']
else:
    targets=np.array(list(unique.values()));flat=targets.reshape(-1,1024,3).astype(np.int16);sample=np.linspace(0,1023,48).astype(int);bases={}
    for k,v in opaque.items():
        d=np.max(np.abs(flat[:,sample]-v[:,:,:3].reshape(1024,3)[sample].astype(np.int16)),axis=2)
        if np.max(np.mean(d<=2,axis=1))>=.5 or k in [464,913,490,979,933,935]:bases[k]=v
    rr=[];cc=[];rt=[];seen=set()
    def add(ids):
        image=cell(ids,True);blocked=not any(passable(ids,d) for d in [2,4,6,8]);key=(image.tobytes(),blocked)
        if key in seen:return
        seen.add(key);rr.append(image);cc.append(ids);rt.append(blocked)
    for k in opaque:add([k,0,0])
    for k in partial:add([0,k,0])
    for base in bases:
        if PR[base]>0:continue
        for top in partial:add([base,top,0])
    renders=np.array(rr);combos=np.array(cc,dtype='<i2');runtime=np.array(rt)
    np.savez_compressed(OUT/'pair-candidates.npz',renders=renders,combos=combos,runtime=runtime)
print('pairs',len(combos),flush=True);tree=cKDTree(feat(renders));matches={};diagnostics=[]
flatrenders=renders.reshape(-1,1024,3).astype(np.int16)
for index,(key,target) in enumerate(unique.items()):
    old=oldmatch[key];wanted=required.get(key,False);current=cell(old,True);best=float(np.abs(current.astype(float)-target).mean());ids=old
    if np.all(target==[128,0,0]):matches[key]=[464,0,0];continue
    if np.max(target)<55 and np.std(target.astype(float),axis=(0,1)).max()<.1:matches[key]=[913,0,0];continue
    valid_old=not wanted or not any(passable(ids,d) for d in [2,4,6,8])
    if not valid_old:best=1e9
    if best>1.2:
        flat=target.reshape(1024,3).astype(np.int16);tops=[]
        for top,v in partial.items():
            solid=v[:,:,3].reshape(-1)>=250
            if solid.sum()<8:continue
            d=np.max(np.abs(v[:,:,:3].reshape(-1,3)[solid].astype(np.int16)-flat[solid]),axis=1)
            if (d<=2).mean()>=.92:tops.append((top,v))
        for top,v in tops[:14]:
            alpha=v[:,:,3:4].astype(float)/255;mask=np.flatnonzero(v[:,:,3].reshape(-1)<245)
            if len(mask)<12:continue
            pts=mask[np.linspace(0,len(mask)-1,min(32,len(mask))).astype(int)]
            inverse=np.clip((target.astype(float)-v[:,:,:3]*alpha)/np.maximum(1-alpha,.01),0,255).reshape(1024,3)
            distances=np.abs(flatrenders[:,pts]-inverse[pts]).mean((1,2));cs=np.argpartition(distances,32)[:32]
            for ci in cs:
                combo=[int(combos[ci,0]),int(combos[ci,1]),top]
                if wanted and any(passable(combo,d) for d in [2,4,6,8]):continue
                e=float(np.abs(cell(combo,True).astype(float)-target).mean())
                if e+.001<best:best=e;ids=combo
        if best>1.2:
            _,cs=tree.query(feat(target)[0],k=160);cs=cs[runtime[cs]] if wanted else cs
            if len(cs):
                ds=np.abs(renders[cs].astype(np.int16)-target).mean((1,2,3));ci=cs[ds.argmin()]
                if ds.min()<best:best=float(ds.min());ids=combos[ci].tolist()
    matches[key]=ids;diagnostics.append(dict(error=best,tiles=ids,required_blocked=wanted))
    if index%200==0:print('polish',index,'/',len(unique),'error',round(best,2),flush=True)
(OUT/'polish-errors.json').write_text(json.dumps(diagnostics,indent=2))
for n,(ref,blood,lines,cells) in refs.items():
    h,w=blood.shape;a=np.zeros((3,h,w),dtype='<i2')
    for y in range(h):
        for x in range(w):a[:,y,x]=matches[cells[y,x].tobytes()]
    np.save(OUT/f'{n}-map.npy',a);np.save(OUT/f'{n}-blood.npy',blood);np.save(OUT/f'{n}-line-removal.npy',lines);Image.fromarray(render(a)).save(OUT/f'{n}-draft.png')
    print(n,'polished, blood',blood.sum(),'ignored line cells',lines.sum(),flush=True)
