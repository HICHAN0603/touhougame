from pathlib import Path
import sys,json,struct,hashlib,copy
import numpy as np
from PIL import Image,ImageDraw
sys.path.insert(0,str(Path(__file__).resolve().parent.parent/'map-restore-20261026'))
from rxmarshal import load,dump,Obj,User,plain,Reader
from restore import PATTERNS,over
OUT=Path(__file__).resolve().parent
NAMES=['5122','5126','5128','5132','5135']

def atlas():
    ts=load(Path('Data/Tilesets.rxdata'))[103]
    sheet=np.array(Image.open(Path('Graphics/Tilesets')/(ts.attrs['@tileset_name'].decode()+'.png')).convert('RGBA'))
    tiles={0:np.zeros((32,32,4),np.uint8)}
    for y in range(sheet.shape[0]//32):
        for x in range(8):tiles[384+y*8+x]=sheet[y*32:y*32+32,x*32:x*32+32]
    for slot,raw in enumerate(ts.attrs['@autotile_names']):
        if not raw:continue
        im=np.array(Image.open(Path('Graphics/Autotiles')/(raw.decode()+'.png')).convert('RGBA'))
        if im.shape[0]==32:
            for p in range(48):tiles[48+slot*48+p]=im[:32,:32]
            continue
        if im.shape[0]<128:im=np.pad(im,((0,128-im.shape[0]),(0,0),(0,0)))
        for pat,qq in enumerate(PATTERNS):
            a=np.zeros((32,32,4),np.uint8)
            for q,v in enumerate(qq):
                sy,sx=divmod(v-1,6)
                a[q//2*16:q//2*16+16,q%2*16:q%2*16+16]=im[sy*16:sy*16+16,sx*16:sx*16+16]
            tiles[48+slot*48+pat]=a
    return tiles

def inputs():
    refs={};unique={}
    for n in NAMES:
        im=np.array(Image.open(f'MapSnapshots/{n}.png').convert('RGB'))
        h,w=im.shape[0]//32,im.shape[1]//32
        refs[n]=im.reshape(h,32,w,32,3).transpose(0,2,1,3,4)
        unique.update({a.tobytes():a for row in refs[n] for a in row})
    return refs,unique

def match():
    tiles=atlas();refs,unique=inputs()
    opaque=dict({v[:,:,:3].tobytes():(k,v[:,:,:3]) for k,v in reversed(list(tiles.items())) if np.all(v[:,:,3]==255)}.values())
    partial=dict({v.tobytes():(k,v) for k,v in reversed(list(tiles.items())) if np.any(v[:,:,3]) and not np.all(v[:,:,3]==255)}.values())
    targets=np.array(list(unique.values())).reshape(-1,1024,3).astype(np.int16)
    # An opaque base must be visible somewhere in these five maps. Keep a
    # partly-lit tile when most of its unmodified pixels still match.
    keep={}
    sample=np.linspace(0,1023,48).astype(int)
    for k,v in opaque.items():
        eq=np.max(np.abs(targets[:,sample]-v.reshape(1024,3)[sample]),axis=2)<=1
        if np.max(eq.mean(axis=1))>=0.62:keep[k]=v
    opaque=keep
    keep={}
    for k,v in partial.items():
        vf=v.reshape(1024,4);solid=np.flatnonzero(vf[:,3]==255)
        if len(solid)<8:continue
        sample=solid[np.linspace(0,len(solid)-1,min(36,len(solid))).astype(int)]
        eq=np.max(np.abs(targets[:,sample]-vf[sample,:3]),axis=2)<=1
        if np.max(eq.mean(axis=1))>=0.6:keep[k]=v
    partial=keep
    print('atlas',len(tiles),'opaque',len(opaque),'partial',len(partial),'unique',len(unique),flush=True)
    matches={v.tobytes():[k,0,0] for k,v in opaque.items() if v.tobytes() in unique}
    bases=np.stack(list(opaque.values())).astype(np.int32);baseids=list(opaque)
    comps=list(opaque.values());combos=[[b,0,0] for b in baseids]
    for ti,top in partial.items():
        a=top[:,:,3:4].astype(np.int32)
        rr=((bases*(255-a)+top[:,:,:3].astype(np.int32)*a)//255).astype(np.uint8)
        comps.extend(rr);combos.extend([[b,ti,0] for b in baseids])
        for bi,r in enumerate(rr):
            key=r.tobytes()
            if key in unique and key not in matches:matches[key]=[baseids[bi],ti,0]
    print('exact single/pair',len(matches),'remaining',len(unique)-len(matches),flush=True)
    comps=np.array(comps).reshape(-1,1024,3);combos=np.array(combos)
    def nearest(target,top=None):
        if top is None:valid=np.arange(1024)
        else:valid=np.flatnonzero(top[:,3]<255)
        if len(valid)==0:return None
        sample=valid[np.linspace(0,len(valid)-1,min(36,len(valid))).astype(int)]
        if top is None:
            diff=np.abs(comps[:,sample].astype(np.int16)-target[sample])
            d=np.mean(np.max(diff,axis=2)>1,axis=1)+np.mean(diff,axis=(1,2))*0.0001
        else:
            a=top[sample,3:4].astype(np.int32)
            t=target[sample].astype(np.int32)*255-top[sample,:3].astype(np.int32)*a
            diff=np.abs(comps[:,sample].astype(np.int32)*(255-a)-t)/255
            d=np.mean(np.max(diff,axis=2)>1,axis=1)+np.mean(diff,axis=(1,2))*0.0001
        d+=np.count_nonzero(combos,axis=1)*0.01
        ids=np.argpartition(d,24)[:24];best=None
        for ci in ids:
            rr=comps[ci] if top is None else over(comps[ci].reshape(32,32,3),top.reshape(32,32,4)).reshape(1024,3)
            diff=np.abs(rr.astype(np.int16)-target);mae=diff.mean()
            score=np.mean(np.max(diff,axis=1)>1)+mae*0.0001+np.count_nonzero(combos[ci])*0.01+(0.01 if top is not None else 0)
            if best is None or score<best[4]:best=(mae,int(diff.max()),ci,rr,score)
        return best
    errors=[]
    pending=[(k,t) for k,t in unique.items() if k not in matches]
    for idx,(key,tile) in enumerate(pending):
        target=tile.reshape(1024,3).astype(np.int16)
        best=nearest(target);chosen=combos[best[2]].tolist()
        if best[0]>0.01:
            for ti,top in partial.items():
                tf=top.reshape(1024,4);solid=tf[:,3]==255
                if solid.sum()<8:continue
                if np.mean(np.max(np.abs(tf[solid,:3].astype(np.int16)-target[solid]),axis=1)<=1)<0.7:continue
                bb=nearest(target,tf)
                if bb and bb[4]<best[4]:best=bb;chosen=[*combos[bb[2],:2].tolist(),ti]
        matches[key]=chosen
        errors.append({'index':idx,'mae':float(best[0]),'max':best[1],'tiles':chosen})
        if best[0]>0.8:Image.fromarray(np.concatenate([tile,best[3].reshape(32,32,3)],axis=1)).resize((256,128),Image.Resampling.NEAREST).save(OUT/f'error-{idx:03}.png')
        if idx%20==0:print('refine',idx,'/',len(pending),'mae',round(float(best[0]),3),flush=True)
    np.savez_compressed(OUT/'matches.npz',keys=np.array(list(matches),dtype='S3072'),values=np.array(list(matches.values())))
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
    print('renders ready',flush=True)

if __name__=='__main__':match()
