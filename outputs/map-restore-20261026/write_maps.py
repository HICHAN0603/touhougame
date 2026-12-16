from pathlib import Path
import json,struct,hashlib,copy
import numpy as np
from PIL import Image
from rxmarshal import load,dump,Obj,User,plain
from restore import atlas,over

OUT=Path(__file__).parent
names=['5304','5305','5310','5311']
infos_path=Path('Data/MapInfos.rxdata')
original=infos_path.read_bytes()
infos=load(infos_path)
old=copy.deepcopy(infos)
old_maps={p.name:hashlib.sha256(p.read_bytes()).hexdigest() for p in Path('Data').glob('Map[0-9]*.rxdata')}
tileset_hash=hashlib.sha256(Path('Data/Tilesets.rxdata').read_bytes()).hexdigest()
first=max(max(infos),max(int(p.stem[3:]) for p in Path('Data').glob('Map[0-9]*.rxdata')))+1
order=max(i.attrs['@order'] for i in infos.values())
tiles=atlas()
records=[]
for offset,name in enumerate(names):
    mid=first+offset
    path=Path(f'Data/Map{mid:03}.rxdata')
    assert not path.exists()
    data=np.load(OUT/f'{name}-map.npy').astype('<i2')
    layers,h,w=data.shape
    assert layers==3 and (w,h)=={'5304':(100,100),'5305':(90,100),'5310':(100,100),'5311':(100,80)}[name]
    audio=lambda vol:Obj('RPG::AudioFile',{'@name':b'', '@volume':vol,'@pitch':100})
    m=Obj('RPG::Map',{
        '@tileset_id':105,'@width':w,'@height':h,
        '@autoplay_bgm':False,'@bgm':audio(100),
        '@autoplay_bgs':False,'@bgs':audio(80),
        '@encounter_list':[],'@encounter_step':30,
        '@data':User('Table',struct.pack('<5I',3,w,h,3,w*h*3)+data.tobytes()),
        '@events':{}})
    path.write_bytes(dump(m))
    decoded=load(path)
    assert plain(decoded)==plain(m)
    assert decoded.attrs['@data'].data==m.attrs['@data'].data
    infos[mid]=Obj('RPG::MapInfo',{'@name':f'冥界-{name}（还原）'.encode('utf-8'),
        '@parent_id':0,'@order':order+offset+1,'@expanded':False,'@scroll_x':0,'@scroll_y':0})
    # Render the serialized table rather than the in-memory inference result.
    blob=decoded.attrs['@data'].data
    reread=np.frombuffer(blob[20:],dtype='<i2').reshape(3,h,w)
    assert np.array_equal(data,reread)
    render=np.zeros((h*32,w*32,3),np.uint8)
    for y in range(h):
        for x in range(w):
            rr=np.zeros((32,32,3),np.uint8)
            for tid in reread[:,y,x]:
                assert int(tid) in tiles
                if tid:rr=over(rr,tiles[int(tid)])
            render[y*32:(y+1)*32,x*32:(x+1)*32]=rr
    Image.fromarray(render).save(OUT/f'{name}-restored.png')
    orig=np.array(Image.open(f'MapSnapshots/{name}.png').convert('RGB'))
    diff=np.abs(render.astype(np.int16)-orig.astype(np.int16))
    records.append({'reference':name,'map_id':mid,'file':str(path),'width':w,'height':h,'tileset_id':105,
        'events':0,'autotile_cells':int(np.count_nonzero((data>=48)&(data<384))),
        'mean_rgb_difference_including_omitted_flames':float(diff.mean()),
        'pixels_within_1':float(np.mean(np.max(diff,axis=2)<=1)),
        'sha256':hashlib.sha256(path.read_bytes()).hexdigest()})
backup=OUT/'backup';backup.mkdir(exist_ok=True)
assert not (backup/'MapInfos.rxdata').exists(), 'Backup already exists; do not overwrite it.'
(backup/'MapInfos.rxdata').write_bytes(original)
new_infos=dump(infos)
check=__import__('rxmarshal').Reader(new_infos).read()
assert len(check)==len(old)+4
for k,v in old.items():assert plain(check[k])==plain(v)
infos_path.write_bytes(new_infos)
assert plain(load(infos_path))==plain(infos)
for name,sha in old_maps.items():assert hashlib.sha256((Path('Data')/name).read_bytes()).hexdigest()==sha
assert hashlib.sha256(Path('Data/Tilesets.rxdata').read_bytes()).hexdigest()==tileset_hash
report={'maps':records,'existing_maps_unchanged':True,'tileset_database_unchanged':True,
    'mapinfos_backup':str(backup/'MapInfos.rxdata'),'existing_map_count':len(old_maps)}
(OUT/'report.json').write_text(json.dumps(report,ensure_ascii=False,indent=2),encoding='utf-8')
print(json.dumps(report,ensure_ascii=False,indent=2))
