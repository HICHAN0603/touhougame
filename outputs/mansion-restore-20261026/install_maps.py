from restore_mansion import *
import shutil

tiles=atlas();refs,unique=inputs()
z=np.load(OUT/'matches.npz')
matches={bytes(k).ljust(3072,b'\0'):v.tolist() for k,v in zip(z['keys'],z['values'])}
infos_path=Path('Data/MapInfos.rxdata');db_path=Path('Data/Tilesets.rxdata')
infos_bytes=infos_path.read_bytes();db_bytes=db_path.read_bytes()
infos=load(infos_path);db=load(db_path);original_infos=copy.deepcopy(infos);original_db=copy.deepcopy(db)
old_maps={p.name:hashlib.sha256(p.read_bytes()).hexdigest() for p in Path('Data').glob('Map[0-9]*.rxdata')}
ts=db[103];original_sheet=Path('Graphics/Tilesets')/(ts.attrs['@tileset_name'].decode()+'.png')
sheet=Image.open(original_sheet).convert('RGBA');original_pixels=np.array(sheet)
assert sheet.height%32==0
start_id=384+sheet.height//32*8
supp=[];supp_keys=[]
for key,target in unique.items():
    rr=np.zeros((32,32,3),np.uint8)
    for tid in matches[key]:
        if tid:rr=over(rr,tiles[tid])
    if np.max(np.abs(rr.astype(np.int16)-target.astype(np.int16)))>1:
        tid=start_id+len(supp);supp.append(target);supp_keys.append(key)
        matches[key]=[tid,0,0]
        tiles[tid]=np.concatenate([target,np.full((32,32,1),255,np.uint8)],axis=2)
print('supplementary tiles',len(supp),'start ID',start_id,flush=True)
rows=(len(supp)+7)//8
expanded=Image.new('RGBA',(256,sheet.height+rows*32),(0,0,0,0));expanded.paste(sheet,(0,0))
for i,target in enumerate(supp):expanded.paste(Image.fromarray(target).convert('RGBA'),(i%8*32,sheet.height+i//8*32))
assert np.array_equal(np.array(expanded)[:sheet.height],original_pixels)
new_name='苍神缘起-红魔馆-地图还原补充20261026'
new_sheet=Path('Graphics/Tilesets')/(new_name+'.png')
assert not new_sheet.exists(), 'Do not overwrite an existing augmented tileset.'

# Derive collision from the closest original opaque tile. Keep original tile
# collision, priorities, and terrain entries byte-for-byte unchanged.
opaque={k:v[:,:,:3] for k,v in tiles.items() if k<start_id and np.all(v[:,:,3]==255)}
ids=list(opaque);rgba=np.stack(list(opaque.values())).astype(np.float32)
sourceids=[]
for target in supp:
    dist=np.mean((rgba-target.astype(np.float32))**2,axis=(1,2,3))
    sourceids.append(ids[int(np.argmin(dist))])
new_length=384+expanded.height//32*8
for attr in ['@passages','@priorities','@terrain_tags']:
    blob=ts.attrs[attr].data
    old_vals=np.frombuffer(blob[20:],dtype='<i2')
    vals=np.zeros(new_length,dtype='<i2');vals[:len(old_vals)]=old_vals
    for i,source in enumerate(sourceids):
        vals[start_id+i]=old_vals[source] if attr!='@priorities' else 0
    ts.attrs[attr]=User('Table',struct.pack('<5I',1,new_length,1,1,new_length)+vals.tobytes())
    assert np.array_equal(vals[:len(old_vals)],old_vals)
ts.attrs['@tileset_name']=new_name.encode('utf-8')

first=max(max(infos),max(int(p.stem[3:]) for p in Path('Data').glob('Map[0-9]*.rxdata')))+1
order=max(i.attrs['@order'] for i in infos.values())
records=[];pending=[]
for offset,n in enumerate(NAMES):
    ref=refs[n];h,w=ref.shape[:2];mid=first+offset;path=Path(f'Data/Map{mid:03}.rxdata')
    assert not path.exists()
    data=np.zeros((3,h,w),dtype='<i2')
    for y in range(h):
        for x in range(w):data[:,y,x]=matches[ref[y,x].tobytes()]
    audio=lambda vol:Obj('RPG::AudioFile',{'@name':b'','@volume':vol,'@pitch':100})
    m=Obj('RPG::Map',{'@tileset_id':103,'@width':w,'@height':h,'@autoplay_bgm':False,'@bgm':audio(100),
        '@autoplay_bgs':False,'@bgs':audio(80),'@encounter_list':[],'@encounter_step':30,
        '@data':User('Table',struct.pack('<5I',3,w,h,3,w*h*3)+data.tobytes()),'@events':{}})
    raw=dump(m);check=Reader(raw).read()
    assert check.attrs['@data'].data==m.attrs['@data'].data and plain(check)==plain(m)
    pending.append((path,raw))
    infos[mid]=Obj('RPG::MapInfo',{'@name':f'红魔馆-{n}（还原）'.encode(),'@parent_id':0,'@order':order+offset+1,
        '@expanded':False,'@scroll_x':0,'@scroll_y':0})
    canvas=np.zeros((h*32,w*32,3),np.uint8)
    redata=np.frombuffer(check.attrs['@data'].data[20:],dtype='<i2').reshape(3,h,w)
    for y in range(h):
        for x in range(w):
            rr=np.zeros((32,32,3),np.uint8)
            for tid in redata[:,y,x]:
                assert 0<=tid<new_length
                if tid:rr=over(rr,tiles[int(tid)])
            canvas[y*32:y*32+32,x*32:x*32+32]=rr
    original=np.array(Image.open(f'MapSnapshots/{n}.png').convert('RGB'))
    diff=np.abs(canvas.astype(np.int16)-original.astype(np.int16))
    assert diff.max()<=1
    Image.fromarray(canvas).save(OUT/f'{n}-restored.png')
    np.save(OUT/f'{n}-map.npy',data)
    records.append({'reference':n,'map_id':mid,'width':w,'height':h,'tileset_id':103,'events':0,
        'autotile_cells':int(np.count_nonzero((data>=48)&(data<384))),
        'supplementary_cells':int(np.count_nonzero(data>=start_id)),
        'max_rgb_difference':int(diff.max()),'mean_rgb_difference':float(diff.mean())})

info_new=dump(infos);db_new=dump(db)
check_infos=Reader(info_new).read();check_db=Reader(db_new).read()
for k,v in original_infos.items():assert plain(check_infos[k])==plain(v)
for i in range(len(db)):
    if i!=103:assert plain(check_db[i])==plain(original_db[i])
for attr,v in original_db[103].attrs.items():
    if attr not in ['@tileset_name','@passages','@priorities','@terrain_tags']:assert plain(check_db[103].attrs[attr])==plain(v)
backup=OUT/'backup';backup.mkdir(exist_ok=True)
assert not (backup/'MapInfos.rxdata').exists() and not (backup/'Tilesets.rxdata').exists()
(backup/'MapInfos.rxdata').write_bytes(infos_bytes);(backup/'Tilesets.rxdata').write_bytes(db_bytes)
expanded.save(new_sheet)
for path,raw in pending:path.write_bytes(raw)
db_path.write_bytes(db_new);infos_path.write_bytes(info_new)
for name,sha in old_maps.items():assert hashlib.sha256((Path('Data')/name).read_bytes()).hexdigest()==sha
assert np.array_equal(np.array(Image.open(new_sheet))[:sheet.height],original_pixels)
for r,(path,raw) in zip(records,pending):
    mm=load(path);assert not mm.attrs['@events'] and mm.attrs['@tileset_id']==103
    r['sha256']=hashlib.sha256(path.read_bytes()).hexdigest()
report={'maps':records,'supplementary_tiles':len(supp),'supplementary_tiles_start':start_id,
    'tileset_image':str(new_sheet),'original_tileset_image_unchanged':True,
    'original_tile_pixels_and_attributes_unchanged':True,'existing_maps_unchanged':True,
    'other_tilesets_unchanged':True,'old_map_count':len(old_maps),
    'note':'补充图块取自参考图，包含静态家具、灯光和渐隐；碰撞采用最近原图块的设置，未在游戏内实测。'}
(OUT/'report.json').write_text(json.dumps(report,ensure_ascii=False,indent=2),encoding='utf-8')
overview=Image.new('RGB',(1500,1080),(49,23,14));draw=ImageDraw.Draw(overview)
for i,r in enumerate(records):
    im=Image.open(OUT/f"{r['reference']}-restored.png");im.thumbnail((480,500))
    x=i%3*500+(500-im.width)//2;y=i//3*540+30;overview.paste(im,(x,y))
    draw.text((i%3*500+15,i//3*540+10),f"Map {r['map_id']} / {r['reference']} / {r['width']} x {r['height']}",fill='white')
overview.save(OUT/'overview.png')
print(json.dumps(report,ensure_ascii=False,indent=2),flush=True)
