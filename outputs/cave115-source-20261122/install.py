from convert import *
import copy,json,os,struct,hashlib
from PIL import ImageDraw
numbers=(4098,4099,4201,4202,4203,4204,4205,4206,5102,5104,5107,5108,5201,5202,5203,5204)
data=Path('Data')
infos_path=data/'MapInfos.rxdata'
tiles_path=data/'Tilesets.rxdata'
old_infos=infos_path.read_bytes()
old_tiles=tiles_path.read_bytes()
infos=Reader(old_infos).read()
sets=Reader(old_tiles).read()
cave='\u6697\u9ed1\u98ce\u7a74'
assert infos[287].attrs['@name'].decode()==cave
assert sets[115].attrs['@name'].decode()==cave
max_tile=384+8*(s.shape[0]//32)
table_sizes={}
for field in ('@priorities','@passages','@terrain_tags'):
    tab=sets[115].attrs[field]
    d,x,y,z,n=struct.unpack('<5I',tab.data[:20])
    assert d==y==z==1 and x==n and len(tab.data)==20+2*n
    if n<max_tile:
        sets[115].attrs[field]=User('Table',struct.pack('<5I',1,max_tile,1,1,max_tile)+tab.data[20:]+bytes((max_tile-n)*2))
    table_sizes[field]=[n,max(n,max_tile)]
set_bytes=dump(sets)
assert Reader(set_bytes).read()==sets
before=Reader(old_tiles).read()
for i,t in enumerate(sets):
    if i!=115:
        assert before[i]==t
    else:
        for field,obj in t.attrs.items():
            if field not in table_sizes:assert obj==before[i].attrs[field]
            else:assert obj.data[20:].startswith(before[i].attrs[field].data[20:])
start=max(max(infos),max(int(p.stem[3:]) for p in data.glob('Map[0-9]*.rxdata')))+1
order=max(o.attrs['@order'] for o in infos.values())
pending={}
report=[]
canvas=Image.new('RGB',(1200,1040),(23,25,27))
draw=ImageDraw.Draw(canvas)
for idx,n in enumerate(numbers):
    mid=start+idx
    name=f'{cave}-{n}'
    assert all(o.attrs['@name'].decode(errors='replace')!=name for o in infos.values())
    path=data/f'Map{mid:03}.rxdata'
    assert not path.exists()
    rawmap=(O/f'{n}.rxdata').read_bytes()
    m=Reader(rawmap).read()
    a=m.attrs
    w,h=a['@width'],a['@height']
    sw,sh,*_=read_map(ASSETS/'game/map'/f'{n}.MAP')
    assert (w,h)==(sw,sh) and a['@tileset_id']==115 and a['@events']=={}
    layer=np.frombuffer(a['@data'].data[20:],'<i2').reshape(3,h,w)
    assert layer.min()>=0 and layer.max()<max_tile
    assert set(np.unique(layer))<=(set(tiles)|{0})
    assert np.array_equal(layer,np.load(O/f'{n}.npy'))
    assert not ((layer[1:]>=48)&(layer[1:]<384)).any()
    assert np.count_nonzero(layer,axis=(1,2)).min()>0
    pending[path]=rawmap
    order+=1
    infos[mid]=Obj('RPG::MapInfo',{'@name':name.encode(),'@parent_id':287,'@order':order,'@expanded':False,'@scroll_x':0,'@scroll_y':0})
    report.append(dict(reference=n,map_id=mid,width=w,height=h,water_cells=int(((layer[0]>=48)&(layer[0]<384)).sum()),new_rock_cells=int((layer>=table_sizes['@passages'][0]).sum())))
    p=Image.open(O/f'{n}-preview.png')
    p.thumbnail((292,232))
    x,y=idx%4*300,idx//4*260
    draw.text((x+4,y+5),f'{n}  /  MAP {mid}',fill='white')
    canvas.paste(p,(x,y+23))
info_bytes=dump(infos)
assert Reader(info_bytes).read()==infos
assert all(infos[k]==v for k,v in Reader(old_infos).read().items())
backup=O/'before-import'
backup.mkdir(exist_ok=False)
(backup/infos_path.name).write_bytes(old_infos)
(backup/tiles_path.name).write_bytes(old_tiles)
staged=[(tiles_path,old_tiles,set_bytes),(infos_path,old_infos,info_bytes)]
for path,old,new in staged:
    assert path.read_bytes()==old
    (O/(path.stem+'.pending')).write_bytes(new)
created=[]
replaced=[]
try:
    for p,payload in pending.items():
        with p.open('xb') as f:
            created.append(p)
            f.write(payload)
        assert p.read_bytes()==payload
    for p,old,new in staged:
        assert p.read_bytes()==old
        if old!=new:
            os.replace(O/(p.stem+'.pending'),p)
            replaced.append((p,old))
            assert p.read_bytes()==new
    assert load(infos_path)==infos and load(tiles_path)==sets
except Exception:
    for p,old in reversed(replaced):
        p.write_bytes(old)
    for p in created:
        p.unlink()
    raise
canvas.save(O/'overview.jpg',quality=94)
(O/'installed.json').write_text(json.dumps(dict(maps=report,tileset_tables=table_sizes),indent=2),encoding='utf8')
print(json.dumps(report,indent=2))
