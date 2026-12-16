from pathlib import Path
import sys,json,hashlib,os
import numpy as np
from PIL import Image,ImageDraw
sys.path.insert(0,str(Path('outputs/babel-correction-20261102').resolve()))
from inspect_structures import tiles,over,load
from rxmarshal import dump,Reader,User
OUT=Path(__file__).parent
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def render(a):
    z,h,w=a.shape;cs,inv=np.unique(a.transpose(1,2,0).reshape(-1,z),axis=0,return_inverse=True);rr=[]
    for ids in cs:
        r=np.zeros((32,32,3),np.uint8)
        for k in ids:
            if k:r=over(r,tiles[int(k)])
        rr.append(r)
    return np.array(rr)[inv].reshape(h,w,32,32,3).transpose(0,2,1,3,4).reshape(h*32,w*32,3)

infos_path=Path('Data/MapInfos.rxdata');infos_raw=infos_path.read_bytes();assert infos_raw==(OUT/'backup/MapInfos.rxdata').read_bytes()
infos=load(infos_path);targets={mid for mid,v in infos.items() if v.attrs['@parent_id']==237};assert len(targets)==25
old_maps={p.name:sha(p) for p in Path('Data').glob('Map[0-9]*.rxdata')}
protected_paths=json.loads(Path('outputs/babel-restore-20261102/tileset-before.json').read_text(encoding='utf8'))
protected={p:sha(Path(p)) for p in protected_paths}
stairs=json.loads(Path('outputs/babel-stairs-layers-20261102/report.json').read_text(encoding='utf8'))['maps'];stairs={r['map_id']:r['details'] for r in stairs}
pillars=json.loads(Path('outputs/babel-correction-20261102/changes.json').read_text(encoding='utf8'));pillars={r['map_id']:r['pillar_locations'] for r in pillars}
floorissues=json.loads(Path('outputs/babel-audit-20261102/repeated-floor-fragments.json').read_text())
floorissues={r['map_id']:r['cells'] for r in floorissues}
proposals=json.loads((OUT/'proposals.json').read_text(encoding='utf8'))
ready=OUT/'import-ready';ready.mkdir(exist_ok=True);pending=[];records=[];stairs_count=0;pillars_count=0;floor_checked=0
for mid in sorted(targets):
    path=Path(f'Data/Map{mid:03}.rxdata');raw=path.read_bytes();assert raw==(OUT/'backup'/path.name).read_bytes(),f'{path} changed during preparation'
    m=Reader(raw).read();h,w=m.attrs['@height'],m.attrs['@width'];old=np.frombuffer(m.attrs['@data'].data[20:],dtype='<i2').reshape(3,h,w)
    a=np.load(OUT/f'Map{mid:03}-map.npy').astype('<i2');assert a.shape==old.shape and m.attrs['@tileset_id']==112
    assert all(int(k) in tiles for k in np.unique(a))
    assert not np.any(np.isin(a[0],[761,762,763])&np.any(a[1:]!=0,axis=0))
    for p in stairs.get(mid,[]):
        x,y=p['x'],p['y'];base=872+(4 if p['direction']=='down' else 0);native=np.array([[base+dy*8+dx for dx in range(4)] for dy in range(5)])
        assert np.array_equal(a[0,y:y+3,x:x+4],native[:3]) and np.array_equal(a[1,y+3:y+5,x:x+4],native[3:]);stairs_count+=1
    for p in pillars.get(mid,[]):
        x,y=p['x'],p['y'];native=np.array([[1376+dy*8+dx for dx in range(4)] for dy in range(7)])
        assert np.array_equal(a[2,y:y+7,x:x+4],native);pillars_count+=1
    for p in floorissues.get(mid,[]):
        x,y=p['x'],p['y'];assert not (a[0,y,x]==729 and 819 in a[1:,y,x]);floor_checked+=1
    changed=np.any(a!=old,axis=0);attrs=dict(m.attrs)
    m.attrs['@data']=User('Table',m.attrs['@data'].data[:20]+a.tobytes());newraw=dump(m);check=Reader(newraw).read()
    for k,v in attrs.items():
        if k!='@data':assert check.attrs[k]==v,k
    assert check.attrs['@data'].data==m.attrs['@data'].data
    pending.append((path,raw,newraw,a))
    records.append(dict(map_id=mid,name=infos[mid].attrs['@name'].decode('utf8'),width=w,height=h,changed_cells=int(changed.sum()),sha256=hashlib.sha256(newraw).hexdigest()))
assert stairs_count==26 and pillars_count==78 and floor_checked==39
assert infos_path.read_bytes()==infos_raw
for path,raw,newraw,a in pending:assert path.read_bytes()==raw,path
for path,raw,newraw,a in pending:
    temporary=path.with_suffix('.structure.tmp');temporary.write_bytes(newraw);os.replace(temporary,path)
for path,raw,newraw,a in pending:
    check=load(path);readback=np.frombuffer(check.attrs['@data'].data[20:],dtype='<i2').reshape(a.shape)
    assert path.read_bytes()==newraw and np.array_equal(readback,a)
    (ready/path.name).write_bytes(newraw)
    mid=int(path.stem[3:]);Image.fromarray(render(readback)).save(OUT/f'Map{mid:03}-corrected.png')
    print(mid,'written and read back',flush=True)
for name,v in old_maps.items():
    if int(Path(name).stem[3:]) not in targets:assert sha(Path('Data')/name)==v,name
for p,v in protected.items():assert sha(Path(p))==v,p
assert infos_path.read_bytes()==infos_raw

overview=Image.new('RGB',(2000,2000),(5,7,13));d=ImageDraw.Draw(overview)
for i,r in enumerate(records):
    im=Image.open(OUT/f"Map{r['map_id']:03}-corrected.png");im.thumbnail((390,370));x=i%5*400+(400-im.width)//2;y=i//5*400+25;overview.paste(im,(x,y))
    d.text((i%5*400+8,i//5*400+5),f"Map {r['map_id']} / {r['changed_cells']} cells",fill='white')
overview.save(OUT/'overview.png')
examples=[(554,8,11),(556,9,11),(557,65,32),(562,9,8),(565,3,14),(569,30,12),(570,31,11),(571,9,24),(545,48,32),(574,26,9)]
comparison=Image.new('RGB',(768,1100),(40,50,60));d=ImageDraw.Draw(comparison)
for i,(mid,x,y) in enumerate(examples):
    before=Image.open(f'outputs/babel-audit-20261102/Map{mid:03}-composite.png');after=Image.open(OUT/f'Map{mid:03}-corrected.png')
    box=(max(0,x-2)*32,max(0,y-2)*32,min(before.width,(x+4)*32),min(before.height,(y+4)*32));xx=i%2*384;yy=i//2*220
    comparison.paste(before.crop(box),(xx,yy+24));comparison.paste(after.crop(box),(xx+192,yy+24));d.text((xx,yy),f'{mid} {x},{y} BEFORE / AFTER',fill='white')
comparison.save(OUT/'structure-before-after.png')
water=json.loads((OUT/'water-cleanup.json').read_text())
summary=dict(checked_maps=len(records),changed_maps=sum(bool(r['changed_cells']) for r in records),changed_cells=sum(r['changed_cells'] for r in records),
             residual_black_tiles_removed=5,repeated_floor_combinations_fixed=floor_checked,
             complete_tunnels_rebuilt=sum(c['kind']=='complete_tunnel' for r in proposals for c in r['changes']),water_underlay_cells_fixed=sum(len(r['fixes']) for r in water),
             stairs_verified=stairs_count,pillars_verified=pillars_count,protected_files=len(protected),tilesets_unchanged=True,priorities_unchanged=True,
             events_unchanged=True,map_infos_unchanged=True,unrelated_maps_unchanged=True,graphics_added=0,maps=records,
             note='结构优先，光影最低：使用现有112号图块修复斜岸、地面和通道，不改图块集及优先度；未在游戏内实测。')
(OUT/'report.json').write_text(json.dumps(summary,ensure_ascii=False,indent=2),encoding='utf8')
print(json.dumps({k:v for k,v in summary.items() if k not in ['maps','note']},indent=2),flush=True)
