from restore_forest import *
from scipy.spatial import cKDTree
tiles=atlas();names=json.loads((OUT/'names.json').read_text());bg=np.full((32,32,3),[5,7,13],np.uint8)
bgid=next(k for k,v in tiles.items() if np.all(v[:,:,:3]==[5,7,13]) and np.all(v[:,:,3]==255))
renders=[];combos=[]
for tid,im in tiles.items():
    if not np.any(im[:,:,3]):continue
    if np.all(im[:,:,3]==255):rr=im[:,:,:3];base=[tid,0,0]
    else:rr=over(bg,im);base=[bgid,tid,0]
    renders.append(rr);combos.append(base)
    for shade in [608,857]:
        r=over(rr,tiles[shade]);renders.append(r)
        combos.append([tid,shade,0] if base[1]==0 else [bgid,tid,shade])
renders=np.array(renders);combos=np.array(combos)
def feature(a):return a.reshape(-1,2,16,2,16,3).mean(axis=(2,4)).reshape(-1,12)
tree=cKDTree(feature(renders));cache={};changes=0
for n in names:
    im=np.array(Image.open(f'MapSnapshots/{n}.png').convert('RGB'));h,w=im.shape[0]//32,im.shape[1]//32
    ref=im.reshape(h,32,w,32,3).transpose(0,2,1,3,4);data=np.load(OUT/f'{n}-map.npy')
    for y in range(h):
        for x in range(w):
            target=ref[y,x];key=target.tobytes();old=data[:,y,x];rr=np.zeros((32,32,3),np.uint8)
            for tid in old:
                if tid:rr=over(rr,tiles[int(tid)])
            error=np.abs(rr.astype(np.int16)-target).mean()
            if error<=0.02:continue
            if key not in cache:
                _,cs=tree.query(feature(target)[0],k=32)
                ds=np.abs(renders[cs].astype(np.int16)-target).mean(axis=(1,2,3));best=ds.argmin()
                cache[key]=(float(ds[best]),combos[cs[best]])
            e,ids=cache[key]
            if e+0.005<error:data[:,y,x]=ids;changes+=1
    np.save(OUT/f'{n}-map.npy',data)
print('lighting/purple texture cells improved',changes,flush=True)
(OUT/'lighting-polish.json').write_text(json.dumps({'improved_cells':changes,'source_floor_shadow':608}))
