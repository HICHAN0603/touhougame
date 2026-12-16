from restore_forest import *
from scipy.spatial import cKDTree

tiles=atlas();refs={};unique={}
for n in ['7002', '7003', '7004', '7005', '7006', '7007', '7008', '7009', '7010', '7011', '7012', '7013', '7014', '7015', '7016', '7017', '7018', '7019', '7020', '7021', '7022', '7023', '7024', '7051', '7052', '7053', '7054', '7055', '7056', '7057']:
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
def compact(f):
    return f.reshape(-1,2,2,2,2,3).mean(axis=(2,4)).reshape(-1,12)
tree=cKDTree(compact(features(comps)))
matches={v.tobytes():[k,0,0] for k,v in opaque.items() if v.tobytes() in unique}
for ci,rr in enumerate(comps):
    key=rr.tobytes()
    if key in unique and key not in matches:matches[key]=combos[ci].tolist()
pending=[(k,v) for k,v in unique.items() if k not in matches]
feat=features(np.array([t for _,t in pending]));_,candidates=tree.query(compact(feat),k=48,workers=2)
pure=[(ti,top) for ti,top in partial.items() if top[:,:,3].max()<255 and top[:,:,3].mean()>1]
print('pending',len(pending),'composites',len(comps),'translucent tops',len(pure),flush=True)
errors=[]
pure_images=np.array([im for _,im in pure])
pure_a=pure_images[:,:,:,3:4].reshape(-1,4,8,4,8,1).mean(axis=(2,4))/255
pure_rgb=features(pure_images[:,:,:,:3]).reshape(-1,4,4,3)
for idx,((key,target),cis) in enumerate(zip(pending,candidates)):
    diff=np.abs(comps[cis].astype(np.int16)-target.astype(np.int16));maes=diff.mean(axis=(1,2,3))
    bi=np.argmin(maes);best=float(maes[bi]);best_ids=combos[cis[bi]].tolist()
    # Third layers include translucent shadows, which have no opaque anchor.
    # Select promising shadow/light slices before full-resolution inverse matching.
    beam=features(comps[cis[:16]]).reshape(1,-1,4,4,3)
    approx=beam*(1-pure_a[:,None])+pure_rgb[:,None]*pure_a[:,None]
    pd=np.abs(approx-feat[idx].reshape(1,1,4,4,3)).mean(axis=(2,3,4)).min(axis=1)
    shortlist=np.argsort(pd)[:6]
    for pi in shortlist:
        ti,top=pure[pi]
        a=top[:,:,3:4].astype(np.float32)
        inverse=np.clip((target.astype(np.float32)*255-top[:,:,:3]*a)/(255-a),0,255)
        _,cs=tree.query(compact(features(inverse))[0],k=8)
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
    top_candidates.sort(key=lambda v:np.count_nonzero(v[1][:,:,3]==255),reverse=True)
    for ti,top in top_candidates[:10]:
        tf=top.reshape(1024,4);valid=np.flatnonzero(tf[:,3]<245)
        if len(valid)<12:continue
        sample=valid[np.linspace(0,len(valid)-1,min(32,len(valid))).astype(int)]
        aa=top[:,:,3:4].astype(np.float32)
        estimate=comps[cis[bi]].astype(np.float32).copy()
        vv=top[:,:,3]<245
        inv=np.clip((target.astype(np.float32)*255-top[:,:,:3]*aa)/np.maximum(255-aa,1),0,255)
        estimate[vv]=inv[vv]
        _,cs=tree.query(compact(features(estimate))[0],k=32)
        cs=np.unique(np.concatenate([cs,cis]));rr=over(comps[cs],top)
        ds=np.abs(rr.astype(np.int16)-target.astype(np.int16)).mean(axis=(1,2,3));ii=ds.argmin()
        if ds[ii]<best:best=float(ds[ii]);best_ids=[*combos[cs[ii],:2].tolist(),ti]
    matches[key]=best_ids
    errors.append({'index':idx,'mae':best,'tiles':best_ids})
    if idx%100==0:print('refine',idx,'/',len(pending),'mae',round(best,3),flush=True)
np.savez_compressed(OUT/'refined.npz',keys=np.array(list(matches),dtype='S3072'),values=np.array(list(matches.values())))
(OUT/'errors.json').write_text(json.dumps(errors,indent=2))
for n,ref in refs.items():
    h,w=ref.shape[:2];data=np.zeros((3,h,w),np.int16);canvas=np.zeros((h*32,w*32,3),np.uint8)
    for y in range(h):
        for x in range(w):
            ids=matches[ref[y,x].tobytes()];data[:,y,x]=ids;rr=np.zeros((32,32,3),np.uint8)
            for ti in ids:
                if ti:rr=over(rr,tiles[ti])
            canvas[y*32:y*32+32,x*32:x*32+32]=rr
    np.save(OUT/f'{n}-map.npy',data);Image.fromarray(canvas).save(OUT/f'{n}-restored.png')
print('previews ready',flush=True)
