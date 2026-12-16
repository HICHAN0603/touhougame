from restore_forest import *
import hashlib,copy
from PIL import ImageDraw
from rxmarshal import Reader,plain

NAMES=json.loads((OUT/'names.json').read_text())
protected=json.loads((OUT/'tileset-before.json').read_text(encoding='utf-8'))
def verify_protected():
    for p,sha in protected.items():assert hashlib.sha256(Path(p).read_bytes()).hexdigest()==sha,p
verify_protected()
infos_path=Path('Data/MapInfos.rxdata');original=infos_path.read_bytes()
infos=load(infos_path);old_infos=copy.deepcopy(infos)
old_maps={p.name:hashlib.sha256(p.read_bytes()).hexdigest() for p in Path('Data').glob('Map[0-9]*.rxdata')}
first=max(max(infos),max(int(p.stem[3:]) for p in Path('Data').glob('Map[0-9]*.rxdata')))+1
order=max(i.attrs['@order'] for i in infos.values())
tiles=atlas();records=[];pending=[]
for offset,n in enumerate(NAMES):
    mid=first+offset;path=Path(f'Data/Map{mid:03}.rxdata');assert not path.exists()
    data=np.load(OUT/f'{n}-map.npy').astype('<i2');layers,h,w=data.shape
    expected=Image.open(f'MapSnapshots/{n}.png').size
    assert (w*32,h*32)==expected and layers==3
    audio=lambda v:Obj('RPG::AudioFile',{'@name':b'','@volume':v,'@pitch':100})
    m=Obj('RPG::Map',{'@tileset_id':112,'@width':w,'@height':h,'@autoplay_bgm':False,'@bgm':audio(100),
        '@autoplay_bgs':False,'@bgs':audio(80),'@encounter_list':[],'@encounter_step':30,
        '@data':User('Table',struct.pack('<5I',3,w,h,3,w*h*3)+data.tobytes()),'@events':{}})
    raw=dump(m);decoded=Reader(raw).read()
    assert decoded.attrs['@data'].data==m.attrs['@data'].data and plain(decoded)==plain(m)
    reread=np.frombuffer(decoded.attrs['@data'].data[20:],dtype='<i2').reshape(3,h,w)
    canvas=np.zeros((h*32,w*32,3),np.uint8)
    for y in range(h):
        for x in range(w):
            rr=np.zeros((32,32,3),np.uint8)
            for tid in reread[:,y,x]:
                assert int(tid) in tiles
                if tid:rr=over(rr,tiles[int(tid)])
            canvas[y*32:y*32+32,x*32:x*32+32]=rr
    Image.fromarray(canvas).save(OUT/f'{n}-restored.png')
    ref=np.array(Image.open(f'MapSnapshots/{n}.png').convert('RGB'))
    diff=np.abs(canvas.astype(np.int16)-ref.astype(np.int16))
    records.append({'reference':n,'map_id':mid,'width':w,'height':h,'tileset_id':112,'events':0,
        'autotile_cells':int(np.count_nonzero((data>=48)&(data<384))),
        'mean_rgb_difference':float(diff.mean()),'pixels_within_1':float(np.mean(np.max(diff,axis=2)<=1)),
        'sha256':hashlib.sha256(raw).hexdigest()})
    infos[mid]=Obj('RPG::MapInfo',{'@name':f'巴别塔-{n}（还原）'.encode(),'@parent_id':237,'@order':order+offset+1,
        '@expanded':False,'@scroll_x':0,'@scroll_y':0})
    pending.append((path,raw))
raw_infos=dump(infos);check=Reader(raw_infos).read()
for k,v in old_infos.items():assert plain(check[k])==plain(v)
backup=OUT/'backup';backup.mkdir(exist_ok=True);assert not (backup/'MapInfos.rxdata').exists()
(backup/'MapInfos.rxdata').write_bytes(original)
for p,raw in pending:p.write_bytes(raw)
infos_path.write_bytes(raw_infos)
recovery=OUT/'import-ready';recovery.mkdir(exist_ok=True)
for fp,content in pending:(recovery/fp.name).write_bytes(content)
(recovery/'MapInfos.snapshot.rxdata').write_bytes(raw_infos)
for p,sha in old_maps.items():assert hashlib.sha256((Path('Data')/p).read_bytes()).hexdigest()==sha
verify_protected()
for p,raw in pending:
    m=load(p);assert m.attrs['@tileset_id']==112 and not m.attrs['@events'];assert p.read_bytes()==raw
report={'maps':records,'protected_tileset_files':len(protected),'tilesets_unchanged':True,'existing_maps_unchanged':True,
    'old_map_count':len(old_maps),'added_graphics':0,'note':'使用现有112号锁妖塔，父地图237新·巴别塔，无事件，不含说明文字，图块集未修改。'}
(OUT/'report.json').write_text(json.dumps(report,ensure_ascii=False,indent=2),encoding='utf-8')
overview=Image.new('RGB',(1800,1800),(5,7,13));draw=ImageDraw.Draw(overview)
for i,r in enumerate(records):
    im=Image.open(OUT/f"{r['reference']}-restored.png");im.thumbnail((290,320))
    x=i%6*300+(300-im.width)//2;y=i//6*360+25;overview.paste(im,(x,y))
    draw.text((i%6*300+8,i//6*360+5),f"Map {r['map_id']} / {r['reference']} / {r['width']}x{r['height']}",fill='white')
overview.save(OUT/'overview.png')
print(json.dumps(report,ensure_ascii=False,indent=2),flush=True)
