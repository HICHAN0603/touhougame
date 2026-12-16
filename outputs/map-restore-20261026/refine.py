from restore import *
from scipy.ndimage import binary_dilation, label

tiles=atlas()
opaque={k:v[:,:,:3] for k,v in tiles.items() if np.all(v[:,:,3]==255)}
partial={v.tobytes():(k,v) for k,v in reversed(list(tiles.items())) if np.any(v[:,:,3]) and not np.all(v[:,:,3]==255)}
partial=dict(partial.values())
baseids=list(opaque); bases=np.stack(list(opaque.values())).astype(np.int32)
comps=list(opaque.values()); combos=[[b,0,0] for b in baseids]
for ti,top in partial.items():
    a=top[...,3:4].astype(np.int32)
    r=((bases*(255-a)+top[...,:3].astype(np.int32)*a)//255).astype(np.uint8)
    comps.extend(r);combos.extend([[b,ti,0] for b in baseids])
comps=np.array(comps).reshape(-1,1024,3)
combos=np.array(combos)
z=np.load(OUT/'matches.npz');matches={bytes(k).ljust(3072,b'\x00'):v.tolist() for k,v in zip(z['keys'],z['values'])}
refs={}; unique={}
for name in ['5304','5305','5310','5311']:
    im=np.array(Image.open(f'MapSnapshots/{name}.png').convert('RGB'))
    h,w=im.shape[0]//32,im.shape[1]//32
    refs[name]=im.reshape(h,32,w,32,3).transpose(0,2,1,3,4)
    unique.update({a.tobytes():a for row in refs[name] for a in row})

def nearest(target,mask,top=None):
    valid=np.flatnonzero(mask)
    if len(valid)==0:return None
    sample=valid[np.linspace(0,len(valid)-1,min(48,len(valid))).astype(int)]
    if top is None:
        t=target[sample].astype(np.int16)
        d=np.mean(np.abs(comps[:,sample].astype(np.int16)-t),axis=(1,2))
    else:
        a=top[sample,3:4].astype(np.int32)
        t=target[sample].astype(np.int32)*255-top[sample,:3].astype(np.int32)*a
        d=np.mean(np.abs(comps[:,sample].astype(np.int32)*(255-a)-t),axis=(1,2))/255
    shortlist=np.argpartition(d, min(32,len(d)-1))[:32]
    best=None
    for ci in shortlist:
        r=comps[ci] if top is None else over(comps[ci].reshape(32,32,3),top.reshape(32,32,4)).reshape(1024,3)
        diff=np.abs(r.astype(np.int16)-target)
        mae=diff[mask].mean();maxd=diff[mask].max()
        if best is None or mae<best[0]:best=(mae,maxd,ci,r)
    return best

pending=[(k,t) for k,t in unique.items() if k not in matches]
results=[]
for idx,(key,tile) in enumerate(pending):
    target=tile.reshape(1024,3).astype(np.int16)
    mask=np.ones(1024,bool)
    best=nearest(target,mask)
    chosen=combos[best[2]].tolist()
    if best[0]>0.02:
        for ti,top in partial.items():
            tf=top.reshape(1024,4); solid=tf[:,3]==255
            if np.count_nonzero(solid)<4:continue
            if np.max(np.abs(tf[solid,:3].astype(np.int16)-target[solid]))>1:continue
            b=nearest(target,mask,tf)
            if b and b[0]<best[0]:best=b;chosen=[*combos[b[2],:2].tolist(),ti]
    results.append((key,tile,best,chosen))
    if best[0]<0.8:matches[key]=chosen
    if idx%25==0:print('refine',idx,'matched',len(matches),'current error',best[:2],flush=True)
np.savez_compressed(OUT/'refined.npz',keys=np.array(list(matches),dtype='S3072'),values=np.array(list(matches.values())))
unknown=[(t,b,c) for k,t,b,c in results if k not in matches]
print('remaining',len(unknown),flush=True)
for i,(t,b,c) in enumerate(unknown):
    Image.fromarray(np.concatenate([t,b[3].reshape(32,32,3)],axis=1)).resize((256,128)).save(OUT/f'detail-{i:03}.png')
(OUT/'refine-errors.json').write_text(json.dumps([{'index':i,'mae':float(b[0]),'max':int(b[1]),'tiles':c} for i,(t,b,c) in enumerate(unknown)],indent=2))
