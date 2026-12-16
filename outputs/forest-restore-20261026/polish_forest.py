from restore_forest import *
from scipy.spatial import cKDTree

tiles={k:v for k,v in atlas().items() if k<784};refs={};unique={}
for n in ['5151','5152','5154','5156','5158','5159','5162']:
    im=np.array(Image.open(f'MapSnapshots/{n}.png').convert('RGB'));h,w=im.shape[0]//32,im.shape[1]//32
    refs[n]=im.reshape(h,32,w,32,3).transpose(0,2,1,3,4)
    unique.update({a.tobytes():a for row in refs[n] for a in row})
targets=np.array(list(unique.values())).reshape(-1,1024,3).astype(np.int16)
opaque=dict({v[:,:,:3].tobytes():(k,v[:,:,:3]) for k,v in reversed(list(tiles.items())) if np.all(v[:,:,3]==255)}.values())
partial=dict({v.tobytes():(k,v) for k,v in reversed(list(tiles.items())) if np.any(v[:,:,3]) and not np.all(v[:,:,3]==255)}.values())
sample=np.linspace(0,1023,48).astype(int);keep={}
for k,v in opaque.items():
    diff=np.max(np.abs(targets[:,sample]-v.reshape(1024,3)[sample]),axis=2)
    if np.max(np.mean(diff<=2,axis=1))>=0.52:keep[k]=v
opaque=keep
keep={}
for k,v in partial.items():
    vf=v.reshape(1024,4);solid=np.flatnonzero(vf[:,3]>=250)
    if len(solid)<8:
        if np.any(v[:,:,3]>0):keep[k]=v
        continue
    sample=solid[np.linspace(0,len(solid)-1,min(32,len(solid))).astype(int)]
    eq=np.max(np.abs(targets[:,sample]-vf[sample,:3]),axis=2)<=2
    if np.max(eq.mean(axis=1))>=0.52:keep[k]=v
partial=keep
print('candidates',len(opaque),len(partial),flush=True)
bases=np.stack(list(opaque.values()));baseids=list(opaque)
comps=list(bases);combos=[[b,0,0] for b in baseids]
for ti,top in partial.items():
    rr=over(bases,top);comps.extend(rr);combos.extend([[b,ti,0] for b in baseids])
comps=np.array(comps);combos=np.array(combos)
def features(a):
    return a.reshape(-1,4,8,4,8,3).mean(axis=(2,4)).reshape(-1,48)
tree=cKDTree(features(comps))
z=np.load(OUT/'refined.npz');matches={bytes(k).ljust(3072,b'\0'):v.tolist() for k,v in zip(z['keys'],z['values'])}
building_keys={refs['5162'][y,x].tobytes() for y in range(27,42) for x in range(20,44)}
pending=[(k,v) for k,v in unique.items() if k not in building_keys and any(t>=784 for t in matches[k])]
feat=features(np.array([t for _,t in pending]));_,candidates=tree.query(feat,k=48,workers=2)
pure=[(ti,top) for ti,top in partial.items() if top[:,:,3].max()<255 and top[:,:,3].mean()>1]
print('pending',len(pending),'composites',len(comps),'translucent tops',len(pure),flush=True)
errors=[]
for idx,((key,target),cis) in enumerate(zip(pending,candidates)):
    diff=np.abs(comps[cis].astype(np.int16)-target.astype(np.int16));maes=diff.mean(axis=(1,2,3))
    bi=np.argmin(maes);best=float(maes[bi]);best_ids=combos[cis[bi]].tolist()
    # Third layers include translucent shadows, which have no opaque anchor.
    for ti,top in pure:
        a=top[:,:,3:4].astype(np.float32)
        inverse=np.clip((target.astype(np.float32)*255-top[:,:,:3]*a)/(255-a),0,255)
        _,cs=tree.query(features(inverse)[0],k=8)
        rr=over(comps[cs],top)
        ds=np.abs(rr.astype(np.int16)-target.astype(np.int16)).mean(axis=(1,2,3));ii=ds.argmin()
        if ds[ii]<best:best=float(ds[ii]);best_ids=[*combos[cs[ii],:2].tolist(),ti]
    # Beam search for opaque details over a two-layer ground.
    flat=target.reshape(1024,3).astype(np.int16)
    top_candidates=[]
    for ti,top in partial.items():
        tf=top.reshape(1024,4);solid=tf[:,3]==255
        if solid.sum()<8:continue
        if np.mean(np.max(np.abs(tf[solid,:3].astype(np.int16)-flat[solid]),axis=1)<=2)>=0.72:top_candidates.append((ti,top))
    for ti,top in top_candidates:
        tf=top.reshape(1024,4);valid=np.flatnonzero(tf[:,3]<245)
        if len(valid)<12:continue
        sample=valid[np.linspace(0,len(valid)-1,min(32,len(valid))).astype(int)]
        a=tf[sample,3:4].astype(np.int32)
        tv=flat[sample].astype(np.int32)*255-tf[sample,:3].astype(np.int32)*a
        d=np.mean(np.abs(comps.reshape(-1,1024,3)[:,sample].astype(np.int32)*(255-a)-tv),axis=(1,2))
        cs=np.argpartition(d,12)[:12];rr=over(comps[cs],top)
        ds=np.abs(rr.astype(np.int16)-target.astype(np.int16)).mean(axis=(1,2,3));ii=ds.argmin()
        if ds[ii]<best:best=float(ds[ii]);best_ids=[*combos[cs[ii],:2].tolist(),ti]
    matches[key]=best_ids
    errors.append({'index':idx,'mae':best,'tiles':best_ids})
    if idx%100==0:print('refine',idx,'/',len(pending),'mae',round(best,3),flush=True)
np.savez_compressed(OUT/'polished.npz',keys=np.array(list(matches),dtype='S3072'),values=np.array(list(matches.values())))
(OUT/'polish-errors.json').write_text(json.dumps(errors,indent=2))
tiles=atlas()
for n,ref in refs.items():
    h,w=ref.shape[:2];data=np.zeros((3,h,w),np.int16);canvas=np.zeros((h*32,w*32,3),np.uint8)
    for y in range(h):
        for x in range(w):
            ids=matches[ref[y,x].tobytes()];data[:,y,x]=ids;rr=np.zeros((32,32,3),np.uint8)
            for ti in ids:
                if ti:rr=over(rr,tiles[ti])
            canvas[y*32:y*32+32,x*32:x*32+32]=rr
    if n=='5162':
        # Assemble the complete existing tower roof, retaining original tile IDs.
        for dy in range(5):
            for dx in range(7):
                source=384+(87+dy)*8+dx
                data[2,28+dy,36+dx]=source
        for y in range(h):
            for x in range(w):
                rr=np.zeros((32,32,3),np.uint8)
                for ti in data[:,y,x]:
                    if ti:rr=over(rr,tiles[int(ti)])
                canvas[y*32:y*32+32,x*32:x*32+32]=rr
    np.save(OUT/f'{n}-map.npy',data);Image.fromarray(canvas).save(OUT/f'{n}-restored.png')
print('previews ready',flush=True)
