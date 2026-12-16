from pathlib import Path
import json, struct, time
import numpy as np
from PIL import Image
import sys
sys.path.insert(0,str(Path(__file__).resolve().parent.parent / 'map-restore-20261026'))
from rxmarshal import load, dump, Obj, User

OUT=Path(__file__).parent
# RPG Maker XP's 48 autotile patterns, in 16-pixel quarter-tile coordinates.
PATTERNS=[
[27,28,33,34],[5,28,33,34],[27,6,33,34],[5,6,33,34],
[27,28,33,12],[5,28,33,12],[27,6,33,12],[5,6,33,12],
[27,28,11,34],[5,28,11,34],[27,6,11,34],[5,6,11,34],
[27,28,11,12],[5,28,11,12],[27,6,11,12],[5,6,11,12],
[25,26,31,32],[25,6,31,32],[25,26,31,12],[25,6,31,12],
[15,16,21,22],[15,16,21,12],[15,16,11,22],[15,16,11,12],
[29,30,35,36],[29,30,11,36],[5,30,35,36],[5,30,11,36],
[39,40,45,46],[5,40,45,46],[39,6,45,46],[5,6,45,46],
[25,30,31,36],[15,16,45,46],[13,14,19,20],[13,14,19,12],
[17,18,23,24],[17,18,11,24],[41,42,47,48],[5,42,47,48],
[37,38,43,44],[37,6,43,44],[13,18,19,24],[13,14,43,44],
[37,42,43,48],[17,18,47,48],[13,18,43,48],[1,2,7,8]]

def atlas():
    ts=load(Path('Data/Tilesets.rxdata'))[112]
    name=ts.attrs['@tileset_name'].decode('utf-8')
    sheet=np.array(Image.open(Path('Graphics/Tilesets')/(name+'.png')).convert('RGBA'))
    tiles={0:np.zeros((32,32,4),np.uint8)}
    for y in range(sheet.shape[0]//32):
        for x in range(8):tiles[384+y*8+x]=sheet[y*32:y*32+32,x*32:x*32+32]
    for slot,raw in enumerate(ts.attrs['@autotile_names']):
        if not raw:continue
        im=np.array(Image.open(Path('Graphics/Autotiles')/(raw.decode('utf-8')+'.png')).convert('RGBA'))
        if im.shape[0]<128:
            im=np.pad(im,((0,128-im.shape[0]),(0,0),(0,0)))
        for pat,quarters in enumerate(PATTERNS):
            a=np.zeros((32,32,4),np.uint8)
            for q,v in enumerate(quarters):
                sy,sx=divmod(v-1,6)
                a[(q//2)*16:(q//2+1)*16,(q%2)*16:(q%2+1)*16]=im[sy*16:sy*16+16,sx*16:sx*16+16]
            tiles[48+slot*48+pat]=a
    # Cyan cells and Japanese lettering are authoring notes, never map tiles.
    return {k:v for k,v in tiles.items() if not np.any(np.all(v[:,:,:3]==[34,138,156],axis=2)&(v[:,:,3]>0))}

def over(base,top):
    a=top[...,3:4].astype(np.int32)
    return ((base.astype(np.int32)*(255-a)+top[...,:3].astype(np.int32)*a+127)//255).astype(np.uint8)

def main():
    tiles=atlas()
    np.savez_compressed(OUT/'atlas.npz',**{str(k):v for k,v in tiles.items()})
    opaque={k:v[:,:,:3] for k,v in tiles.items() if np.all(v[:,:,3]==255)}
    print('atlas',len(tiles),'opaque',len(opaque),flush=True)
    lookup={v.tobytes():[k,0,0] for k,v in reversed(list(opaque.items()))}
    refs={}
    for name in ['5151','5152','5154','5156','5158','5159','5162']:
        im=np.array(Image.open(f'MapSnapshots/{name}.png').convert('RGB'))
        h,w=im.shape[0]//32,im.shape[1]//32
        refs[name]=im.reshape(h,32,w,32,3).transpose(0,2,1,3,4)
    unique={a.tobytes():a for ref in refs.values() for row in ref for a in row}
    print('unique',len(unique),'exact single',sum(k in lookup for k in unique),flush=True)
    # Export a quick single-layer diagnostic before inverse compositing.
    unknown=[v for k,v in unique.items() if k not in lookup]
    Image.fromarray(np.concatenate([np.concatenate(unknown[i:i+16]+[np.zeros((32,32,3),np.uint8)]*(16-len(unknown[i:i+16])),axis=1) for i in range(0,min(len(unknown),256),16)],axis=0)).save(OUT/'unmatched-initial.png')
    (OUT/'stats-initial.json').write_text(json.dumps({'unique':len(unique),'single':sum(k in lookup for k in unique)}))
    partial={k:v for k,v in tiles.items() if np.any(v[:,:,3]) and not np.all(v[:,:,3]==255)}
    partial={v.tobytes():(k,v) for k,v in reversed(list(partial.items()))}
    partial=dict(partial.values())
    bases=np.stack(list(opaque.values())).astype(np.int32)
    baseids=list(opaque)
    matches={k:v for k,v in lookup.items() if k in unique}
    for topid,top in partial.items():
        a=top[...,3:4].astype(np.int32)
        rgb=top[...,:3].astype(np.int32)
        for rounding in [0,127]:
            rendered=((bases*(255-a)+rgb*a+rounding)//255).astype(np.uint8)
            for bi,r in enumerate(rendered):
                key=r.tobytes()
                if key in unique and key not in matches:matches[key]=[baseids[bi],topid,0]
    print('matched pairs',len(matches),'remaining',len(unique)-len(matches),flush=True)
    np.savez_compressed(OUT/'matches.npz',keys=np.array(list(matches),dtype='S3072'),values=np.array(list(matches.values())))
    unknown=[v for k,v in unique.items() if k not in matches]
    if unknown:
        Image.fromarray(np.concatenate([np.concatenate(unknown[i:i+16]+[np.zeros((32,32,3),np.uint8)]*(16-len(unknown[i:i+16])),axis=1) for i in range(0,len(unknown),16)],axis=0)).save(OUT/'unmatched-pairs.png')
    # Match a third layer by first rejecting top tiles whose opaque pixels differ.
    pids=list(partial)
    composites=[]; combos=[]
    for ti,top in partial.items():
        a=top[...,3:4].astype(np.int32)
        rendered=((bases*(255-a)+top[...,:3].astype(np.int32)*a)//255).astype(np.uint8)
        composites.extend(rendered); combos.extend([[b,ti] for b in baseids])
    composites=np.array(composites).reshape(-1,1024,3)
    combos=np.array(combos)
    for ui,target in enumerate(unknown):
        flat=target.reshape(1024,3)
        for ti,top in partial.items():
            tf=top.reshape(1024,4); solid=tf[:,3]==255; clear=np.flatnonzero(tf[:,3]==0)
            if np.count_nonzero(solid)<4 or len(clear)<4:continue
            if not np.array_equal(tf[solid,:3],flat[solid]):continue
            sample=clear[np.linspace(0,len(clear)-1,min(24,len(clear))).astype(int)]
            cand=np.flatnonzero(np.all(composites[:,sample]==flat[sample],axis=(1,2)))
            for ci in cand:
                r=over(composites[ci].reshape(32,32,3),top)
                if np.max(np.abs(r.astype(int)-target))<=1:
                    matches[target.tobytes()]=[*combos[ci].tolist(),ti];break
            if target.tobytes() in matches:break
        if ui%50==0:print('triples progress',ui,'matched',len(matches),flush=True)
    print('matched triples',len(matches),'remaining',len(unique)-len(matches),flush=True)
    np.savez_compressed(OUT/'matches.npz',keys=np.array(list(matches),dtype='S3072'),values=np.array(list(matches.values())))
    unknown=[v for k,v in unique.items() if k not in matches]
    if unknown:
        Image.fromarray(np.concatenate([np.concatenate(unknown[i:i+16]+[np.zeros((32,32,3),np.uint8)]*(16-len(unknown[i:i+16])),axis=1) for i in range(0,len(unknown),16)],axis=0)).save(OUT/'unmatched-triples.png')

if __name__=='__main__':main()

