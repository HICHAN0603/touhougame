from common import *
import copy,os

backup=OUT/'backup';backup.mkdir(exist_ok=True);ready=OUT/'import-ready';ready.mkdir(exist_ok=True)
assert not (backup/'MapInfos.rxdata').exists(),'Do not overwrite an existing installation'
infos_path=Path('Data/MapInfos.rxdata');infos_raw=infos_path.read_bytes();infos=load(infos_path);oldinfos=copy.deepcopy(infos)
assert infos[237].attrs['@name'].decode('utf8')=='新·巴别塔'
tilesets_path=Path('Data/Tilesets.rxdata');tilesets_raw=tilesets_path.read_bytes();tilesets=load(tilesets_path);oldts=copy.deepcopy(tilesets)
system_raw=Path('Data/System.rxdata').read_bytes()
original_data={str(p):sha(p) for p in Path('Data').glob('*.rxdata')}
protected_paths=json.loads(Path('outputs/babel-restore-20261102/tileset-before.json').read_text(encoding='utf8'))
protected={p:sha(p) for p in protected_paths if Path(p)!=tilesets_path}
first=max(max(infos),max(int(p.stem[3:]) for p in Path('Data').glob('Map[0-9]*.rxdata')))+1
order=max(i.attrs['@order'] for i in infos.values());pending=[];records=[];test_points=[]
for offset,n in enumerate(NAMES):
    mid=first+offset;path=Path(f'Data/Map{mid:03}.rxdata');assert not path.exists()
    a=np.load(OUT/f'{n}-map.npy').astype('<i2');_,h,w=a.shape;ref,blood,lines=prepare_ref(n)
    assert Image.open(f'MapSnapshots/{n}.png').size==(w*32,h*32)
    assert all(int(k) in TILES for k in np.unique(a))
    for y,x in zip(*np.where(blood)):
        assert 464 in a[:,y,x],(n,x,y,'blood must use specified tile')
        assert all(not passable(a[:,y,x],d) for d in [2,4,6,8]),(n,x,y,'blood must block all directions')
    floor_images={TILES[k][:,:,:3].tobytes() for k in TILES if 384<=k<464 and PA[k]==0 and PR[k]==0 and np.all(TILES[k][:,:,3]==255)}
    ground=np.zeros((h,w),bool);blocked_ground=[]
    for y in range(h):
        for x in range(w):
            if ref[y*32:y*32+32,x*32:x*32+32].tobytes() in floor_images:
                ground[y,x]=True
                if not all(passable(a[:,y,x],d) for d in [2,4,6,8]):blocked_ground.append((x,y))
    assert not blocked_ground,(n,'clear ground unexpectedly blocked',blocked_ground[:10])
    candidates=[]
    for y,x in zip(*np.where(ground)):
        if not (1<x<w-2 and 1<y<h-2):continue
        for dx,dy,d in [(0,1,2),(-1,0,4),(1,0,6),(0,-1,8)]:
            if blood[y+dy,x+dx]:candidates.append((int(x),int(y),d))
    if candidates:
        cx,cy=w/2,h/2;x,y,d=min(candidates,key=lambda p:abs(p[0]-cx)+abs(p[1]-cy));point=dict(reference=n,map_id=mid,x=x,y=y,blood_direction=d)
    else:
        ps=[(int(x),int(y)) for y,x in zip(*np.where(ground)) if 2<x<w-3 and 2<y<h-3]
        assert ps,n
        x,y=min(ps,key=lambda p:abs(p[0]-w/2)+abs(p[1]-h/2));point=dict(reference=n,map_id=mid,x=x,y=y,blood_direction=None)
    moves=[]
    for dx,dy,d in [(0,1,2),(-1,0,4),(1,0,6),(0,-1,8)]:
        if ground[y+dy,x+dx] and passable(a[:,y,x],d) and passable(a[:,y+dy,x+dx],10-d):moves.append(d)
    point['ground_directions']=moves;test_points.append(point)
    audio=lambda volume:Obj('RPG::AudioFile',{'@name':b'','@volume':volume,'@pitch':100})
    m=Obj('RPG::Map',{'@tileset_id':113,'@width':w,'@height':h,'@autoplay_bgm':False,'@bgm':audio(100),'@autoplay_bgs':False,'@bgs':audio(80),
        '@encounter_list':[],'@encounter_step':30,'@data':User('Table',struct.pack('<5I',3,w,h,3,w*h*3)+a.tobytes()),'@events':{}})
    raw=dump(m);check=Reader(raw).read();assert check.attrs==m.attrs
    name=f'巴别塔2-{n}（还原）';infos[mid]=Obj('RPG::MapInfo',{'@name':name.encode('utf8'),'@parent_id':237,'@order':order+offset+1,'@expanded':False,'@scroll_x':0,'@scroll_y':0})
    records.append(dict(reference=n,map_id=mid,name=name,width=w,height=h,blood_cells=int(blood.sum()),ignored_line_cells=int(lines.sum()),clear_ground_cells=int(ground.sum()),events=0,sha256=hashlib.sha256(raw).hexdigest()))
    pending.append((path,raw,a))

# The sole authorized database edit: tileset 113, tile 464, all four passage bits blocked.
table=tilesets[113].attrs['@passages'];values=np.frombuffer(table.data[20:],dtype='<i2').copy();before_passage=int(values[464]);values[464]=(values[464]&~15)|15
tilesets[113].attrs['@passages']=User('Table',table.data[:20]+values.tobytes())
newts=dump(tilesets);decoded=Reader(newts).read()
for i,t in enumerate(oldts):
    if i!=113:assert decoded[i]==t,(i,'unrelated tileset changed')
    else:
        for k,v in t.attrs.items():
            if k!='@passages':assert decoded[i].attrs[k]==v,k
        oldpa=np.frombuffer(t.attrs['@passages'].data[20:],dtype='<i2');newpa=np.frombuffer(decoded[i].attrs['@passages'].data[20:],dtype='<i2')
        assert np.array_equal(np.delete(oldpa,464),np.delete(newpa,464)) and newpa[464]==15
newinfos=dump(infos);checkinfos=Reader(newinfos).read()
for k,v in oldinfos.items():assert checkinfos[k]==v,k
assert infos_path.read_bytes()==infos_raw and tilesets_path.read_bytes()==tilesets_raw
(backup/'MapInfos.rxdata').write_bytes(infos_raw);(backup/'Tilesets.rxdata').write_bytes(tilesets_raw);(backup/'System.rxdata').write_bytes(system_raw)
(OUT/'original-data-hashes.json').write_text(json.dumps(original_data,indent=2),encoding='utf8')
(OUT/'protected-hashes.json').write_text(json.dumps(protected,indent=2),encoding='utf8')
for path,raw,a in pending:path.write_bytes(raw)
tilesets_path.write_bytes(newts);infos_path.write_bytes(newinfos)
for path,raw,a in pending:
    check=load(path);readback=np.frombuffer(check.attrs['@data'].data[20:],dtype='<i2').reshape(a.shape)
    assert np.array_equal(readback,a) and path.read_bytes()==raw and not check.attrs['@events']
    (ready/path.name).write_bytes(raw)
    n=records[int(path.stem[3:])-first]['reference'];Image.fromarray(render(readback)).save(OUT/f'{n}-restored.png')
for p,v in original_data.items():
    if Path(p) not in [infos_path,tilesets_path]:assert sha(p)==v,p
for p,v in protected.items():assert sha(p)==v,p
(OUT/'test-points.json').write_text(json.dumps(test_points,indent=2))
(ready/'MapInfos.snapshot.rxdata').write_bytes(newinfos)
report=dict(maps=records,added_maps=len(records),parent_map_id=237,tileset_id=113,passage_edit=dict(tile_id=464,before=before_passage,after=15),
            priorities_unchanged=True,other_tilesets_unchanged=True,graphics_unchanged=True,events_added=0,existing_maps_unchanged=True,scripts_unchanged=True,
            start_position_restored=True,engine_tests_pending=True)
(OUT/'report.json').write_text(json.dumps(report,ensure_ascii=False,indent=2),encoding='utf8')
print(json.dumps(report,ensure_ascii=True,indent=2),flush=True)
