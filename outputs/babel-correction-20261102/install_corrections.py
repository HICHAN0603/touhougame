from inspect_structures import *
from rxmarshal import dump,Reader,User
import hashlib,os

def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def render(a):
    _,h,w=a.shape;out=np.zeros((h*32,w*32,3),np.uint8)
    for y in range(h):
        for x in range(w):
            rr=np.zeros((32,32,3),np.uint8)
            for k in a[:,y,x]:
                if k:rr=over(rr,tiles[int(k)])
            out[y*32:y*32+32,x*32:x*32+32]=rr
    return out

protected_paths=list(json.loads(Path('outputs/babel-restore-20261102/tileset-before.json').read_text(encoding='utf8')))
protected={p:sha(Path(p)) for p in protected_paths}
original_maps={p.name:sha(p) for p in Path('Data').glob('Map[0-9]*.rxdata')}
infos_sha=sha(Path('Data/MapInfos.rxdata'));infos=load(Path('Data/MapInfos.rxdata'))
locations=json.loads((OUT/'pillar-locations.json').read_text())
changed_ids=set();pending=[];report=[]
for r in records:
    n,mid=r['reference'],r['map_id'];path=Path(f'Data/Map{mid:03}.rxdata')
    assert path.read_bytes()==(OUT/'backup'/path.name).read_bytes(),f'{path} changed during correction; merge required'
    m=load(path);h,w=m.attrs['@height'],m.attrs['@width'];old=np.frombuffer(m.attrs['@data'].data[20:],dtype='<i2').reshape(3,h,w)
    new=np.load(OUT/f'{n}-map.npy').astype('<i2');assert old.shape==new.shape
    assert m.attrs['@tileset_id']==112 and not m.attrs['@events'] and infos[mid].attrs['@parent_id']==237
    assert all(int(k) in tiles for k in np.unique(new))
    for p in locations[n]:
        native=np.array([[1376+dy*8+dx for dx in range(4)] for dy in range(7)])
        assert np.array_equal(new[2,p['y']:p['y']+7,p['x']:p['x']+4],native)
    changed=np.any(old!=new,axis=0);count=int(changed.sum())
    oldattrs=dict(m.attrs)
    if count:
        m.attrs['@data']=User('Table',m.attrs['@data'].data[:20]+new.tobytes())
        raw=dump(m);check=Reader(raw).read()
        for k,v in oldattrs.items():
            if k!='@data':assert check.attrs[k]==v,k
        assert check.attrs['@data'].data==m.attrs['@data'].data
        changed_ids.add(mid);pending.append((path,raw))
    else:raw=path.read_bytes()
    report.append(dict(reference=n,map_id=mid,changed_cells=count,full_pillars=len(locations[n]),sha256=hashlib.sha256(raw).hexdigest()))

# Validate the entire prepared batch before the first write.
assert sha(Path('Data/MapInfos.rxdata'))==infos_sha
for path,raw in pending:
    assert sha(path)==original_maps[path.name]
for path,raw in pending:
    tmp=path.with_suffix('.correction.tmp');tmp.write_bytes(raw);os.replace(tmp,path)

ready=OUT/'import-ready';ready.mkdir(exist_ok=True)
for r in report:
    p=Path(f"Data/Map{r['map_id']:03}.rxdata");assert sha(p)==r['sha256']
    (ready/p.name).write_bytes(p.read_bytes())
    m=load(p);w,h=m.attrs['@width'],m.attrs['@height'];a=np.frombuffer(m.attrs['@data'].data[20:],dtype='<i2').reshape(3,h,w)
    assert np.array_equal(a,np.load(OUT/f"{r['reference']}-map.npy"))
    image=render(a);Image.fromarray(image).save(OUT/f"{r['reference']}-corrected.png")
    ref=np.array(Image.open(f"MapSnapshots/{r['reference']}.png").convert('RGB'))
    r['mean_rgb_difference']=float(np.abs(image.astype(float)-ref).mean())
    print(r['reference'],r['map_id'],'readback verified',r['changed_cells'],flush=True)

assert sha(Path('Data/MapInfos.rxdata'))==infos_sha
for p,v in protected.items():assert sha(Path(p))==v,p
for name,v in original_maps.items():
    if int(Path(name).stem[3:]) not in changed_ids:assert sha(Path('Data')/name)==v,name

overview=Image.new('RGB',(1800,1800),(5,7,13));draw=ImageDraw.Draw(overview)
for i,r in enumerate(report):
    im=Image.open(OUT/f"{r['reference']}-corrected.png");im.thumbnail((290,320))
    x=i%6*300+(300-im.width)//2;y=i//6*360+25;overview.paste(im,(x,y))
    draw.text((i%6*300+8,i//6*360+5),f"Map {r['map_id']} / {r['reference']}",fill='white')
overview.save(OUT/'overview.png')
final=dict(maps=report,checked_maps=len(report),changed_maps=len(changed_ids),changed_cells=sum(r['changed_cells'] for r in report),full_pillars=sum(r['full_pillars'] for r in report),
           protected_files=len(protected),tilesets_unchanged=True,map_infos_unchanged=True,unrelated_maps_unchanged=True,events_unchanged=True,added_graphics=0,
           note='完整柱子使用原生4x7格1376–1427（每行4格）；岸边用112号原生完整斜边和转角。阴影不再覆盖柱身结构。墙边半柱保留已有遮挡。未修改图块集或新增事件。')
(OUT/'report.json').write_text(json.dumps(final,ensure_ascii=False,indent=2),encoding='utf8')
print('COMPLETE',final['changed_maps'],'maps',final['changed_cells'],'cells',flush=True)
