from restore_forest import *
tiles=atlas()
NAMES=['5160','5161','5153']
# Tree-foot positions read from the reference layouts. Stamps retain the
# original 101 tile IDs and preserve a transparent canopy above each root.
ROOTS={
 '5160':[(29,29,0),(45,38,1),(33,42,0),(43,50,1),(70,79,0),(83,86,1),(101,96,0),(78,106,1),(95,91,0)],
 '5161':[(38,46,2),(29,42,0),(50,43,1)],
 '5153':[(29,25,0),(21,32,1),(42,30,0),(52,28,1),(33,42,1),(53,52,0)]}
records={}
for n in NAMES:
    data=np.load(OUT/f'{n}-map.npy');_,h,w=data.shape
    mask=np.load(OUT/f'{n}-water-mask.npy')
    water_cells=mask.reshape(h,32,w,32).transpose(0,2,1,3).sum(axis=(2,3))>8
    data[:,water_cells]=np.array([48,0,0])[:,None]
    root_tiles=[]
    for cx,cy,variant in ROOTS[n]:
        sx,sy=(0,1056) if variant==2 else (96 if variant else 0,480)
        for dy in range(3):
            for dx in range(3):
                y,x=cy-2+dy,cx-1+dx
                old=data[:,y,x].copy();canopy=0
                for k in old[::-1]:
                    if not k:continue
                    im=tiles[int(k)]
                    green=(im[:,:,1].astype(int)>im[:,:,0].astype(int)+8)&(im[:,:,1]>im[:,:,2])&(im[:,:,3]>180)
                    if np.count_nonzero(green)>120 and np.any(im[:,:,3]==0) and not 48<=k<96:
                        canopy=int(k);break
                tid=384+(sy//32+dy)*8+sx//32+dx
                base=int(old[0])
                if not np.all(tiles[base][:,:,3]==255):base=48
                data[:,y,x]=[base,tid,canopy]
                root_tiles.append((int(x),int(y),int(tid)))
    assert np.all(data[0,water_cells]==48)
    np.save(OUT/f'{n}-map.npy',data)
    canvas=np.zeros((h*32,w*32,3),np.uint8)
    for y in range(h):
        for x in range(w):
            rr=np.zeros((32,32,3),np.uint8)
            for ti in data[:,y,x]:
                if ti:rr=over(rr,tiles[int(ti)])
            canvas[y*32:y*32+32,x*32:x*32+32]=rr
    Image.fromarray(canvas).save(OUT/f'{n}-restored.png')
    records[n]={'water_cells_replaced':int(water_cells.sum()),'root_groups':len(ROOTS[n]),'root_cells':root_tiles}
(OUT/'roots-water-report.json').write_text(json.dumps(records,indent=2),encoding='utf-8')
print({n:{'grass_replacements':r['water_cells_replaced'],'root_groups':r['root_groups']} for n,r in records.items()})
