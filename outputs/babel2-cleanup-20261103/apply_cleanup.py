import sys,json,copy
from pathlib import Path
sys.path.insert(0,str(Path('outputs/babel2-restore-20261103').resolve()))
from common import *
D=Path('outputs/babel2-cleanup-20261103');rows=json.loads((D/'draft-report.json').read_text(encoding='utf8'));backup=D/'backup';backup.mkdir(exist_ok=True);ready=D/'import-ready';ready.mkdir(exist_ok=True)
assert len(rows)==17
infos=load(Path('Data/MapInfos.rxdata'));protected={str(p):sha(p) for p in Path('Data').glob('*.rxdata')};assets={str(p):sha(p) for folder in ['Graphics/Tilesets','Graphics/Autotiles'] for p in Path(folder).glob('*') if p.is_file()};pending=[];checkedfloor=0;checkedblood=0
for r in rows:
 mid=r['id'];p=Path(f'Data/Map{mid:03}.rxdata');assert sha(p)==r['before_sha'];assert infos[mid].attrs['@parent_id']==237 and infos[mid].attrs['@name'].decode('utf8')==r['name'];m=load(p);orig=copy.deepcopy(m)
 a=np.load(D/f"{r['n']}-clean.npy").astype('<i2');assert a.shape==tuple(r['shape']) and m.attrs['@tileset_id']==113;assert not np.isin(a,[878,886,894,902]).any();assert not np.isin(a,list(range(616,637))+list(range(1120,1128))+list(range(1264,1268))).any()
 assert all(int(k) in TILES for k in np.unique(a));ref,blood,_=prepare_ref(r['n']);h,w=blood.shape
 for y,x in zip(*np.where(blood)):
  assert 464 in a[:,y,x] and all(not passable(a[:,y,x],d) for d in [2,4,6,8]),(r['n'],x,y,'blood');checkedblood+=1
 floor={v[:,:,:3].tobytes() for k,v in TILES.items() if 384<=k<464 and PA[k]==0 and PR[k]==0 and np.all(v[:,:,3]==255)}
 for y in range(h):
  for x in range(w):
   v=ref[y*32:y*32+32,x*32:x*32+32]
   if v.tobytes() in floor:
    assert all(passable(a[:,y,x],d) for d in [2,4,6,8]),(r['n'],x,y,'ground collision');assert np.array_equal(cell(a[:,y,x],True),v),(r['n'],x,y,'ground picture');checkedfloor+=1
 m.attrs['@data']=User('Table',m.attrs['@data'].data[:20]+a.tobytes());raw=dump(m);check=Reader(raw).read()
 for k,v in orig.attrs.items():
  if k!='@data':assert check.attrs[k]==v
 assert np.array_equal(np.frombuffer(check.attrs['@data'].data[20:],dtype='<i2').reshape(a.shape),a)
 assert not (backup/p.name).exists(),'Backup already exists; do not overwrite'
 pending.append((p,p.read_bytes(),raw,r,a))
# All checks complete before mutation. Preserve the exact current maps.
for p,old,new,r,a in pending:(backup/p.name).write_bytes(old);(ready/p.name).write_bytes(new)
(D/'protected-data-before.json').write_text(json.dumps(protected,indent=2),encoding='utf8');(D/'protected-graphics-before.json').write_text(json.dumps(assets,indent=2),encoding='utf8')
for p,old,new,r,a in pending:
 assert p.read_bytes()==old;p.write_bytes(new)
changed={str(p) for p,*_ in pending}
for p,v in protected.items():
 if p not in changed:assert sha(p)==v,p
for p,v in assets.items():assert sha(p)==v,p
for p,old,new,r,a in pending:
 assert p.read_bytes()==new
 current=load(p);b=np.frombuffer(current.attrs['@data'].data[20:],dtype='<i2').reshape(a.shape);assert np.array_equal(a,b);assert np.array_equal(render(b),np.array(Image.open(D/f"{r['n']}-after.png")))
 r['after_sha']=sha(p)
report=dict(maps=rows,maps_checked=17,maps_modified=len(pending),changed_cells=sum(r['changed_cells'] for r in rows),black_pillar_tiles_removed=sum(r['removed_pillar_tiles'] for r in rows),detached_artifact_cells_removed=sum(len(r['detached_cells']) for r in rows),clear_floor_cells_verified=checkedfloor,blood_cells_blocked_verified=checkedblood,other_data_unchanged=True,graphics_unchanged=True,tileset_settings_unchanged=True,events_unchanged=True,map_dimensions_unchanged=True,engine_testing_performed=False)
(D/'report.json').write_text(json.dumps(report,ensure_ascii=False,indent=2),encoding='utf8')
print(json.dumps({k:v for k,v in report.items() if k!='maps'},indent=2))
