from inspect_stairs import *
from rxmarshal import dump,Reader,User
import hashlib,os

def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
backup=OUT/'backup';backup.mkdir(exist_ok=True)
ready=OUT/'import-ready';ready.mkdir(exist_ok=True)
assert not (backup/'MapInfos.rxdata').exists(),'Do not overwrite a prior backup'
infos_path=Path('Data/MapInfos.rxdata');infos_raw=infos_path.read_bytes()
protected_paths=json.loads(Path('outputs/babel-restore-20261102/tileset-before.json').read_text(encoding='utf8'))
protected={p:sha(Path(p)) for p in protected_paths}
old_maps={p.name:sha(p) for p in Path('Data').glob('Map[0-9]*.rxdata')}
floors={480+y*8+x for y in range(4) for x in range(4)}
prepared=[];report=[];contacts=[]
for mid,path,m,old,ps in maps():
    ps=[p for p in ps if p['votes']>=8] # Isolated shared arch tiles are walk-through tunnels, not staircases.
    new=old.copy();oldraw=path.read_bytes();details=[]
    for p in ps:
        x,y=p['x'],p['y'];before=old[:,y:y+5,x:x+4];direction=p['direction']
        native=np.array([[872+(4 if direction=='down' else 0)+dy*8+dx for dx in range(4)] for dy in range(5)],dtype='<i2')
        # Infer the surrounding 4x4 stone-floor phase from the current map, including edited maps.
        phases=Counter()
        for yy in range(max(0,y-3),min(old.shape[1],y+9)):
            for xx in range(max(0,x-4),min(old.shape[2],x+8)):
                tid=int(old[0,yy,xx])
                if tid in floors:phases[((tid-480)%8-xx)%4,((tid-480)//8-yy)%4]+=1
        px,py=phases.most_common(1)[0][0] if phases else (0,0)
        block=np.zeros((3,5,4),dtype='<i2')
        for dy in range(5):
            for dx in range(4):
                if dy<3:block[0,dy,dx]=native[dy,dx]
                else:
                    floor=int(before[0,dy,dx])
                    block[0,dy,dx]=floor if floor in floors else 480+((y+dy+py)%4)*8+((x+dx+px)%4)
                    block[1,dy,dx]=native[dy,dx]
        original_image=render(before)
        # Keep a single consistent existing floor-shadow tile instead of mismatched fragment overlays.
        shaded=block.copy();shaded[2]=608
        shade_errors=[float(np.abs(render(b)[:96].astype(float)-original_image[:96]).mean()) for b in [block,shaded]]
        use_shade=int(np.argmin(shade_errors))
        if use_shade:block=shaded
        new[:,y:y+5,x:x+4]=block
        assert np.array_equal(block[0,:3],native[:3]) and np.array_equal(block[1,3:],native[3:])
        assert not np.any(block[1,:3]) and not np.any((block[2]>=872)&(block[2]<=911))
        assert not np.any(block==761)
        details.append(dict(**p,width=4,height=5,upper_rows_on_layer1=3,lower_rows_on_layer2=2,shadow=608 if use_shade else 0,changed_cells=int(np.any(before!=block,axis=0).sum())))
        contacts.append((mid,p,original_image,render(block)))
    changed=np.any(new!=old,axis=0)
    expected=np.zeros(changed.shape,bool)
    for p in ps:expected[p['y']:p['y']+5,p['x']:p['x']+4]=True
    assert not np.any(changed&~expected)
    attrs=dict(m.attrs)
    if changed.any():
        m.attrs['@data']=User('Table',m.attrs['@data'].data[:20]+new.tobytes());raw=dump(m);check=Reader(raw).read()
        for k,v in attrs.items():
            if k!='@data':assert check.attrs[k]==v,k
        assert check.attrs['@data'].data==m.attrs['@data'].data
    else:raw=oldraw
    prepared.append((path,oldraw,raw,new))
    report.append(dict(map_id=mid,stairs=len(details),changed_cells=int(changed.sum()),details=details,sha256=hashlib.sha256(raw).hexdigest()))

assert sum(r['stairs'] for r in report)==26
for path,oldraw,raw,new in prepared:assert path.read_bytes()==oldraw,path
assert infos_path.read_bytes()==infos_raw
(backup/'MapInfos.rxdata').write_bytes(infos_raw)
for path,oldraw,raw,new in prepared:(backup/path.name).write_bytes(oldraw)
for path,oldraw,raw,new in prepared:
    if raw!=oldraw:
        temporary=path.with_suffix('.stairs.tmp');temporary.write_bytes(raw);os.replace(temporary,path)
    check=load(path);a=np.frombuffer(check.attrs['@data'].data[20:],dtype='<i2').reshape(new.shape)
    assert np.array_equal(a,new) and path.read_bytes()==raw
    (ready/path.name).write_bytes(raw)
changed_ids={r['map_id'] for r in report if r['changed_cells']}
for name,v in old_maps.items():
    if int(Path(name).stem[3:]) not in changed_ids:assert sha(Path('Data')/name)==v,name
for p,v in protected.items():assert sha(Path(p))==v,p
assert infos_path.read_bytes()==infos_raw

out=Image.new('RGB',(256*4,184*((len(contacts)+3)//4)),(40,50,60));d=ImageDraw.Draw(out)
for i,(mid,p,before,after) in enumerate(contacts):
    x=i%4*256;y=i//4*184;out.paste(Image.fromarray(before),(x,y+24));out.paste(Image.fromarray(after),(x+128,y+24))
    d.text((x,y),f"{mid} {p['direction']} BEFORE / AFTER",fill='white')
out.save(OUT/'stairs-before-after.png')
summary=dict(checked_maps=len(report),changed_maps=len(changed_ids),stairs=sum(r['stairs'] for r in report),changed_cells=sum(r['changed_cells'] for r in report),
             layer_rule='Native 4x5 staircase: upper 3 rows on layer 1; lower 2 rows on layer 2; one consistent shadow on layer 3 where needed',
             tilesets_unchanged=True,events_unchanged=True,map_infos_unchanged=True,unrelated_maps_unchanged=True,protected_files=len(protected),maps=report)
(OUT/'report.json').write_text(json.dumps(summary,ensure_ascii=False,indent=2),encoding='utf8')
print(json.dumps({k:v for k,v in summary.items() if k!='maps'},indent=2))
