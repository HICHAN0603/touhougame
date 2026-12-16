from pathlib import Path
import sys,json,hashlib,os
import numpy as np
sys.path.insert(0,str(Path('outputs/map-restore-20261026').resolve()))
from rxmarshal import load,dump,Reader,User

OUT=Path(__file__).parent
backup=OUT/'backup';backup.mkdir(exist_ok=True)
ready=OUT/'import-ready';ready.mkdir(exist_ok=True)
assert not (backup/'MapInfos.rxdata').exists(),'Do not overwrite an existing backup'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
infos_path=Path('Data/MapInfos.rxdata');infos_raw=infos_path.read_bytes();infos=load(infos_path)
assert infos[237].attrs['@name'].decode('utf8')=='新·巴别塔'
targets={k:v for k,v in infos.items() if v.attrs['@parent_id']==237 and '巴别塔' in v.attrs['@name'].decode('utf8')}
assert len(targets)==25
all_maps={p.name:sha(p) for p in Path('Data').glob('Map[0-9]*.rxdata')}
protected_paths=json.loads(Path('outputs/babel-restore-20261102/tileset-before.json').read_text(encoding='utf8'))
protected={p:sha(Path(p)) for p in protected_paths}
pending=[];records=[]
for mid,info in sorted(targets.items()):
    path=Path(f'Data/Map{mid:03}.rxdata');oldraw=path.read_bytes();m=Reader(oldraw).read()
    assert m.attrs['@tileset_id']==112
    h,w=m.attrs['@height'],m.attrs['@width'];old=np.frombuffer(m.attrs['@data'].data[20:],dtype='<i2').reshape(3,h,w)
    mask=(old[0]==761)&(old[1]!=0);new=old.copy();new[0,mask]=0
    assert np.array_equal(old[1:],new[1:])
    assert np.array_equal(old[0,~mask],new[0,~mask])
    assert not np.any((new[0]==761)&(new[1]!=0))
    assert np.array_equal(old==772,new==772)
    oldattrs=dict(m.attrs)
    if mask.any():
        m.attrs['@data']=User('Table',m.attrs['@data'].data[:20]+new.tobytes())
        raw=dump(m);check=Reader(raw).read()
        for k,v in oldattrs.items():
            if k!='@data':assert check.attrs[k]==v,k
        assert check.attrs['@data'].data==m.attrs['@data'].data
    else:raw=oldraw
    cells=[dict(x=int(x),y=int(y)) for y,x in zip(*np.where(mask))]
    records.append(dict(map_id=mid,name=info.attrs['@name'].decode('utf8'),removed_cells=len(cells),cells=cells,sha256=hashlib.sha256(raw).hexdigest()))
    pending.append((path,oldraw,raw,new))

# Check the live state once more before committing the prepared batch.
assert infos_path.read_bytes()==infos_raw
for path,oldraw,raw,new in pending:assert path.read_bytes()==oldraw,path
(backup/'MapInfos.rxdata').write_bytes(infos_raw)
for path,oldraw,raw,new in pending:(backup/path.name).write_bytes(oldraw)
for path,oldraw,raw,new in pending:
    if raw!=oldraw:
        temporary=path.with_suffix('.remove761.tmp');temporary.write_bytes(raw);os.replace(temporary,path)
    check=load(path);a=np.frombuffer(check.attrs['@data'].data[20:],dtype='<i2').reshape(new.shape)
    assert np.array_equal(a,new) and path.read_bytes()==raw
    (ready/path.name).write_bytes(raw)
assert infos_path.read_bytes()==infos_raw
for p,v in protected.items():assert sha(Path(p))==v,p
for name,v in all_maps.items():
    if int(Path(name).stem[3:]) not in targets:assert sha(Path('Data')/name)==v,name
report=dict(checked_maps=len(records),changed_maps=sum(bool(r['removed_cells']) for r in records),removed_cells=sum(r['removed_cells'] for r in records),
            rule='layer1 == 761 and layer2 != 0 => layer1 = 0',only_layer1_modified=True,upper_layers_unchanged=True,tile772_unchanged=True,
            outer_black_tiles_unchanged=True,tilesets_unchanged=True,events_unchanged=True,map_infos_unchanged=True,unrelated_maps_unchanged=True,
            protected_files=len(protected),maps=records)
(OUT/'report.json').write_text(json.dumps(report,ensure_ascii=False,indent=2),encoding='utf8')
print(json.dumps({k:v for k,v in report.items() if k!='maps'},ensure_ascii=True,indent=2))
