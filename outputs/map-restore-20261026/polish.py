from restore import *
from rxmarshal import load,dump
import hashlib

report=json.loads((OUT/'report.json').read_text(encoding='utf-8'))
tiles=atlas()
for record in report['maps']:
    name=record['reference'];path=Path(record['file']);m=load(path)
    blob=m.attrs['@data'].data
    _,w,h,depth,size=struct.unpack('<5I',blob[:20])
    data=np.frombuffer(blob[20:],dtype='<i2').reshape(3,h,w).copy()
    if name=='5304':
        # Avoid substituting a lamp tip for the small grass/stone boundary in
        # reference corners that have no exact counterpart in the source sheet.
        corners=(data[0]==48)&np.isin(data[1],[710,711])&(data[2]==0)
        data[1,corners]=0
        # The omitted flame at this point covers grass, not a stone plaque.
        data[:,44,36]=[50,0,0]
    m.attrs['@data'].data=blob[:20]+data.astype('<i2').tobytes()
    path.write_bytes(dump(m))
    reread=load(path)
    assert not reread.attrs['@events']
    assert reread.attrs['@tileset_id']==105
    assert reread.attrs['@data'].data==m.attrs['@data'].data
    np.save(OUT/f'{name}-map.npy',data)
    canvas=np.zeros((h*32,w*32,3),np.uint8)
    for y in range(h):
        for x in range(w):
            rr=np.zeros((32,32,3),np.uint8)
            for ti in data[:,y,x]:
                if ti:rr=over(rr,tiles[int(ti)])
            canvas[y*32:y*32+32,x*32:x*32+32]=rr
    Image.fromarray(canvas).save(OUT/f'{name}-restored.png')
    original=np.array(Image.open(f'MapSnapshots/{name}.png').convert('RGB'))
    diff=np.abs(canvas.astype(np.int16)-original.astype(np.int16))
    record['sha256']=hashlib.sha256(path.read_bytes()).hexdigest()
    record['mean_rgb_difference_including_omitted_flames']=float(diff.mean())
    record['pixels_within_1']=float(np.mean(np.max(diff,axis=2)<=1))
(OUT/'report.json').write_text(json.dumps(report,ensure_ascii=False,indent=2),encoding='utf-8')
overview=Image.new('RGB',(1000,1100),(25,17,35))
from PIL import ImageDraw
draw=ImageDraw.Draw(overview)
for i,r in enumerate(report['maps']):
    im=Image.open(OUT/f"{r['reference']}-restored.png")
    im.thumbnail((480,510))
    x=i%2*500+(500-im.width)//2;y=i//2*550+30
    overview.paste(im,(x,y))
    draw.text((i%2*500+20,i//2*550+10),f"Map {r['map_id']} / {r['reference']} / {r['width']} x {r['height']}",fill='white')
overview.save(OUT/'overview.png')
print([(r['map_id'],r['reference'],r['events'],r['autotile_cells']) for r in report['maps']])
