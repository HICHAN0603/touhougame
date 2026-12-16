from restore_forest import *
tiles=atlas()
opa={k:v[:,:,:3] for k,v in tiles.items() if k<784 and np.all(v[:,:,3]==255)}
ids=list(opa);images=np.array(list(opa.values())).astype(np.int16)
n='5162';data=np.load(OUT/f'{n}-map.npy');ref=np.array(Image.open(f'MapSnapshots/{n}.png').convert('RGB'))
for dy in range(5):
    for dx in range(7):
        y,x=28+dy,36+dx;tid=384+(87+dy)*8+dx
        mask=tiles[tid][:,:,3]==0
        target=ref[y*32:y*32+32,x*32:x*32+32].astype(np.int16)
        base=ids[int(np.abs(images[:,mask]-target[mask]).mean(axis=(1,2)).argmin())] if mask.any() else 460
        data[:,y,x]=[base,0,tid]
np.save(OUT/f'{n}-map.npy',data)
# Place the complete existing mushroom over its corresponding clearing.
n='5158';data=np.load(OUT/f'{n}-map.npy')
for dy in range(2):
    for dx in range(2):data[2,55+dy,37+dx]=384+(3+dy)*8+5+dx
np.save(OUT/f'{n}-map.npy',data)
print('Tower roof and clearing mushroom assembled from original 101 tiles.')
