from restore_forest import *
tiles=atlas();names=json.loads((OUT/'names.json').read_text());count=0
for n in names:
    path=OUT/f'{n}-map.npy';a=np.load(path)
    for y,x in zip(*np.where((a[1]==0)&(a[2]!=0))):
        tid=int(a[2,y,x]);im=tiles[tid];visible=im[:,:,3]>0
        if visible.any() and np.max(im[:,:,:3][visible])<=32:
            a[1,y,x]=tid;a[2,y,x]=0;count+=1
    np.save(path,a)
(OUT/'layer-normalization.json').write_text(json.dumps({'floor_shadow_cells_moved_to_second_layer':count}))
print('floor shadows normalized',count)
