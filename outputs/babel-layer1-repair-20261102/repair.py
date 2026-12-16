from pathlib import Path
import sys,json,hashlib,os
import numpy as np
from PIL import Image,ImageDraw
sys.path.insert(0,str(Path('outputs/babel-correction-20261102').resolve()))
from inspect_structures import tiles,over,records,load
from rxmarshal import dump,Reader,User

OUT=Path(__file__).parent
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def render(a):
    layers,h,w=a.shape
    combos,inv=np.unique(a.transpose(1,2,0).reshape(-1,layers),axis=0,return_inverse=True)
    cells=[]
    for ids in combos:
        rr=np.zeros((32,32,3),np.uint8)
        for k in ids:
            if k:rr=over(rr,tiles[int(k)])
        cells.append(rr)
    return np.array(cells)[inv].reshape(h,w,32,32,3).transpose(0,2,1,3,4).reshape(h*32,w*32,3)

pillar={1376+8*y+x for y in range(7) for x in range(4)}
dark={k for k,v in tiles.items() if (over(np.zeros((32,32,3),np.uint8),v).max(2)<=16).mean()>.98}
shore={k for k,v in tiles.items() if k>=1382 and k not in pillar and (v[:,:,3]>=250).mean()>=.98}
backup=OUT/'backup';backup.mkdir(exist_ok=True)
ready=OUT/'import-ready';ready.mkdir(exist_ok=True)
assert not (backup/'MapInfos.rxdata').exists(),'Already run; do not overwrite backups'
protected_paths=json.loads(Path('outputs/babel-restore-20261102/tileset-before.json').read_text(encoding='utf8'))
protected={p:sha(Path(p)) for p in protected_paths}
other_maps={p.name:sha(p) for p in Path('Data').glob('Map[0-9]*.rxdata')}
infos=Path('Data/MapInfos.rxdata').read_bytes();pending=[];result=[]
for r in records:
    n,mid=r['reference'],r['map_id'];path=Path(f'Data/Map{mid:03}.rxdata');raw=path.read_bytes()
    m=load(path);h,w=m.attrs['@height'],m.attrs['@width'];old=np.frombuffer(m.attrs['@data'].data[20:],dtype='<i2').reshape(3,h,w)
    a=old.copy();changes=[]
    for y,x in zip(*np.where(np.isin(old[0],list(dark)))):
        candidates=[int(k) for k in old[1:,y,x] if int(k) in shore]
        if not candidates:continue
        # Copy the complete native shoreline tile into the empty first-layer cell.
        # Upper layers, including all shadows, remain byte-for-byte unchanged.
        tid=candidates[0];a[0,y,x]=tid
        changes.append(dict(x=int(x),y=int(y),old=int(old[0,y,x]),new=tid))
    assert np.array_equal(a[1:],old[1:])
    preview=render(a[:1]);Image.fromarray(preview).save(OUT/f'{n}-layer1.png')
    if changes:
        before=render(old);after=render(a);diff=np.abs(before.astype(np.int16)-after.astype(np.int16))
        # Native art includes antialiased fringe pixels; check that backing changes remain local and slight.
        assert int(diff.max())<=32 and float(diff.mean())<.1,(n,int(diff.max()),float(diff.mean()))
        Image.fromarray(after).save(OUT/f'{n}-composite.png')
        if n in ['7002','7005']:
            Image.fromarray(render(old[:1])).save(OUT/f'{n}-layer1-before.png')
        m.attrs['@data']=User('Table',m.attrs['@data'].data[:20]+a.tobytes());newraw=dump(m);check=Reader(newraw).read()
        for k,v in load(path).attrs.items():
            if k!='@data':assert check.attrs[k]==v
        assert check.attrs['@data'].data==m.attrs['@data'].data
    else:newraw=raw;diff=np.zeros(1,dtype=np.int16)
    pending.append((path,raw,newraw,a))
    result.append(dict(reference=n,map_id=mid,changed_cells=len(changes),changes=changes,
                       composite_max_channel_difference=int(diff.max()),composite_mean_channel_difference=float(diff.mean()),sha256=hashlib.sha256(newraw).hexdigest()))
    print(n,len(changes),'prepared; upper layers unchanged; max composite difference',int(diff.max()),flush=True)

for path,raw,newraw,a in pending:assert path.read_bytes()==raw,f'{path} changed during preparation'
assert Path('Data/MapInfos.rxdata').read_bytes()==infos
(backup/'MapInfos.rxdata').write_bytes(infos)
for path,raw,newraw,a in pending:(backup/path.name).write_bytes(raw)
for path,raw,newraw,a in pending:
    if newraw!=raw:
        temp=path.with_suffix('.layer1.tmp');temp.write_bytes(newraw);os.replace(temp,path)
    m=load(path);readback=np.frombuffer(m.attrs['@data'].data[20:],dtype='<i2').reshape(a.shape)
    assert np.array_equal(readback,a) and path.read_bytes()==newraw
    (ready/path.name).write_bytes(newraw)
changed_ids={r['map_id'] for r in result if r['changed_cells']}
for p,v in protected.items():assert sha(Path(p))==v,p
for name,v in other_maps.items():
    if int(Path(name).stem[3:]) not in changed_ids:assert sha(Path('Data')/name)==v,name
assert Path('Data/MapInfos.rxdata').read_bytes()==infos
overview=Image.new('RGB',(1800,1800),(5,7,13));d=ImageDraw.Draw(overview)
for i,r in enumerate(result):
    im=Image.open(OUT/f"{r['reference']}-layer1.png");im.thumbnail((290,320));x=i%6*300+(300-im.width)//2;y=i//6*360+25
    overview.paste(im,(x,y));d.text((i%6*300+8,i//6*360+5),f"Map {r['map_id']} / {r['reference']} / {r['changed_cells']} repaired",fill='white')
overview.save(OUT/'layer1-overview.png')
report=dict(maps=result,checked_maps=len(result),changed_maps=len(changed_ids),changed_cells=sum(r['changed_cells'] for r in result),
            only_layer1_modified=True,upper_layers_unchanged=True,tilesets_unchanged=True,events_unchanged=True,map_infos_unchanged=True,
            protected_files=len(protected),unrelated_maps_unchanged=True,max_composite_channel_difference=max(r['composite_max_channel_difference'] for r in result))
(OUT/'report.json').write_text(json.dumps(report,ensure_ascii=False,indent=2),encoding='utf8')
print('COMPLETE',report['changed_maps'],'maps',report['changed_cells'],'cells',flush=True)
