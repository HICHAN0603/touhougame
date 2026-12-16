from restore import *
from scipy.ndimage import binary_dilation,label,find_objects
from copy import deepcopy

tiles=atlas()
tiles={k:v for k,v in tiles.items() if not 144<=k<192}
opaque={k:v[:,:,:3] for k,v in tiles.items() if np.all(v[:,:,3]==255)}
partial={v.tobytes():(k,v) for k,v in reversed(list(tiles.items())) if np.any(v[:,:,3]) and not np.all(v[:,:,3]==255)}
partial=dict(partial.values());baseids=list(opaque);bases=np.stack(list(opaque.values())).astype(np.int32)
comps=list(opaque.values());combos=[[b,0,0] for b in baseids]
for ti,top in partial.items():
    a=top[...,3:4].astype(np.int32)
    rr=((bases*(255-a)+top[...,:3].astype(np.int32)*a)//255).astype(np.uint8)
    comps.extend(rr);combos.extend([[b,ti,0] for b in baseids])
comps=np.array(comps).reshape(-1,1024,3);combos=np.array(combos)
z=np.load(OUT/'refined.npz');matches={bytes(k).ljust(3072,b'\x00'):v.tolist() for k,v in zip(z['keys'],z['values'])}
refs={};unique={}; masks={}; flamecounts={}
for name in ['5304','5305','5310','5311']:
    im=np.array(Image.open(f'MapSnapshots/{name}.png').convert('RGB'));r,g,b=im.astype(int).transpose(2,0,1)
    neon=(r>165)&(r-g>20)&(b-g>30)&(b>165)
    labs,n=label(binary_dilation(neon,iterations=2)); fire=np.zeros(neon.shape,bool);count=0
    for sl in find_objects(labs):
        sy,sx=sl
        if sy.stop-sy.start>60 or sx.stop-sx.start>34:continue
        if neon[sl].sum()<3:continue
        fire[max(0,sy.start-5):sy.stop+6,max(0,sx.start-5):sx.stop+6]=True;count+=1
    flamecounts[name]=count
    overlay=im.copy();overlay[fire]=[255,0,0]
    Image.fromarray(overlay).resize((im.shape[1]//2,im.shape[0]//2)).save(OUT/f'{name}-omitted-flames.png')
    h,w=im.shape[0]//32,im.shape[1]//32
    refs[name]=im.reshape(h,32,w,32,3).transpose(0,2,1,3,4)
    fm=fire.reshape(h,32,w,32).transpose(0,2,1,3)
    for y in range(h):
        for x in range(w):
            t=refs[name][y,x];key=t.tobytes();unique[key]=t
            masks[key]=masks.get(key,np.zeros((32,32),bool))|fm[y,x]
print('flame counts',flamecounts,flush=True)

def nearest(target,mask,top=None):
    valid=np.flatnonzero(mask)
    sample=valid[np.linspace(0,len(valid)-1,min(40,len(valid))).astype(int)]
    if top is None:d=np.mean(np.abs(comps[:,sample].astype(np.int16)-target[sample]),axis=(1,2))
    else:
        a=top[sample,3:4].astype(np.int32)
        t=target[sample].astype(np.int32)*255-top[sample,:3].astype(np.int32)*a
        d=np.mean(np.abs(comps[:,sample].astype(np.int32)*(255-a)-t),axis=(1,2))/255
    shortlist=np.argpartition(d,32)[:32];best=None
    for ci in shortlist:
        rr=comps[ci] if top is None else over(comps[ci].reshape(32,32,3),top.reshape(32,32,4)).reshape(1024,3)
        diff=np.abs(rr.astype(np.int16)-target)
        mae=diff[mask].mean();maxd=diff[mask].max()
        if best is None or mae<best[0]:best=(mae,maxd,ci,rr)
    return best

errors=[];pending=[(k,t) for k,t in unique.items() if k not in matches or masks[k].any()]
for idx,(key,tile) in enumerate(pending):
    target=tile.reshape(1024,3).astype(np.int16);valid=~masks[key].reshape(1024)
    best=nearest(target,valid);chosen=combos[best[2]].tolist()
    if best[0]>0.03:
        for ti,top in partial.items():
            tf=top.reshape(1024,4);solid=(tf[:,3]==255)&valid
            if np.count_nonzero(solid)<4:continue
            if np.max(np.abs(tf[solid,:3].astype(np.int16)-target[solid]))>1:continue
            bb=nearest(target,valid,tf)
            if bb[0]<best[0]:best=bb;chosen=[*combos[bb[2],:2].tolist(),ti]
    matches[key]=chosen
    errors.append({'index':idx,'mae':float(best[0]),'max':int(best[1]),'tiles':chosen,'fire':bool(masks[key].any())})
    if idx%20==0:print('finish',idx,'/',len(pending),'mae',round(float(best[0]),3),flush=True)
np.savez_compressed(OUT/'final-matches.npz',keys=np.array(list(matches),dtype='S3072'),values=np.array(list(matches.values())))
(OUT/'final-errors.json').write_text(json.dumps(errors,indent=2))
for name,ref in refs.items():
    h,w=ref.shape[:2];data=np.zeros((3,h,w),np.int16);render=np.zeros((h*32,w*32,3),np.uint8)
    for y in range(h):
        for x in range(w):
            ids=matches[ref[y,x].tobytes()];data[:,y,x]=ids;rr=np.zeros((32,32,3),np.uint8)
            for ti in ids:
                if ti:rr=over(rr,tiles[ti])
            render[y*32:y*32+32,x*32:x*32+32]=rr
    np.save(OUT/f'{name}-map.npy',data)
    Image.fromarray(render).save(OUT/f'{name}-restored.png')
print('renders ready',flush=True)
