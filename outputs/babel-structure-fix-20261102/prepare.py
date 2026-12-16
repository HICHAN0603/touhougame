from pathlib import Path
import sys,json,hashlib
from collections import Counter
import numpy as np
from PIL import Image,ImageDraw
from scipy.spatial import cKDTree
sys.path.insert(0,str(Path('outputs/babel-correction-20261102').resolve()))
from inspect_structures import tiles,over,load
OUT=Path(__file__).parent

def render(a):
    z,h,w=a.shape;combos,inv=np.unique(a.transpose(1,2,0).reshape(-1,z),axis=0,return_inverse=True);cells=[]
    for ids in combos:
        r=np.zeros((32,32,3),np.uint8)
        for k in ids:
            if k:r=over(r,tiles[int(k)])
        cells.append(r)
    return np.array(cells)[inv].reshape(h,w,32,32,3).transpose(0,2,1,3,4).reshape(h*32,w*32,3)
def cell(ids):return render(np.array(ids,dtype='<i2').reshape(-1,1,1))
def feature(a):return a.reshape(-1,4,8,4,8,3).mean((2,4)).reshape(-1,48)
def geometry(a):
    r,g,b=a.astype(float).transpose(2,0,1)
    return np.stack(((r<17)&(g<17)&(b<17),(r>g*1.16+1)&(b>r*1.12)&(r>8)))
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()

floors=[480+y*8+x for y in range(4) for x in range(4)]
floorcombos=np.array([[f,0,0] for f in floors]+[[f,608,0] for f in floors])
floorrenders=np.array([cell(ids) for ids in floorcombos])
stairs=json.loads(Path('outputs/babel-stairs-layers-20261102/report.json').read_text(encoding='utf8'))['maps'];stairs={r['map_id']:r['details'] for r in stairs}
pillars=json.loads(Path('outputs/babel-correction-20261102/changes.json').read_text(encoding='utf8'));pillars={r['map_id']:r['pillar_locations'] for r in pillars}
clipped=json.loads(Path('outputs/babel-correction-20261102/clipped-pillar-locations.json').read_text())
audit=json.loads(Path('outputs/babel-audit-20261102/audit-data.json').read_text(encoding='utf8'))['maps'];audit={r['map_id']:r for r in audit}
floorissues=json.loads(Path('outputs/babel-audit-20261102/repeated-floor-fragments.json').read_text());floorissues={r['map_id']:r['cells'] for r in floorissues}
refs=json.loads(Path('outputs/babel-restore-20261102/report.json').read_text(encoding='utf8'))['maps'];refs={r['map_id']:r['reference'] for r in refs}
infos=load(Path('Data/MapInfos.rxdata'));backup=OUT/'backup';backup.mkdir(exist_ok=True)
assert not (backup/'MapInfos.rxdata').exists() or (backup/'MapInfos.rxdata').read_bytes()==Path('Data/MapInfos.rxdata').read_bytes(),'Live directory changed'
(backup/'MapInfos.rxdata').write_bytes(Path('Data/MapInfos.rxdata').read_bytes())
states=[];group_contacts=[];records=[]
for mid,info in sorted(infos.items()):
    if info.attrs['@parent_id']!=237:continue
    path=Path(f'Data/Map{mid:03}.rxdata');raw=path.read_bytes()
    assert not (backup/path.name).exists() or (backup/path.name).read_bytes()==raw,'Live map changed'
    if not (backup/path.name).exists():(backup/path.name).write_bytes(raw)
    m=load(path);h,w=m.attrs['@height'],m.attrs['@width'];a=np.frombuffer(m.attrs['@data'].data[20:],dtype='<i2').reshape(3,h,w).copy();old=a.copy();before=render(a)
    target=np.array(Image.open(f'MapSnapshots/{refs[mid]}.png').convert('RGB'))
    refparts=[]
    if mid==548:
        target=before.copy()
        for ox,oy in [(0,0),(40,0),(79,0),(0,35),(40,35),(79,35)]:
            current=before[oy*32:(oy+25)*32,ox*32:(ox+32)*32]
            options=[np.array(Image.open(f'MapSnapshots/{n}.png').convert('RGB')) for n in range(7005,7011)]
            errors=[np.abs(r.astype(float)-current).mean() for r in options];best=int(np.argmin(errors))
            target[oy*32:(oy+25)*32,ox*32:(ox+32)*32]=options[best]
            refparts.append(dict(x=ox,y=oy,reference=7005+best,error=float(errors[best])))
    assert target.shape==before.shape
    protect=np.zeros((h,w),bool);changes=[]
    for p in stairs.get(mid,[]):protect[p['y']:p['y']+5,p['x']:p['x']+4]=True
    for p in pillars.get(mid,[]):protect[p['y']:p['y']+7,p['x']:p['x']+4]=True
    for n,x,y in clipped:
        if refs[mid]==n:protect[y:y+7,x:x+4]=True
    # Remove only the five specifically audited residual black tiles. Keep upper layers and surrounding voids.
    for issue in audit[mid]['issues']:
        if issue['kind']=='priority_black_under_upper':
            x,y=issue['x'],issue['y'];a[0,y,x]=0;changes.append(dict(kind='residual_black',x=x,y=y))
    # Rebuild complete walk-through tunnel frames, retaining the surrounding stone-floor phase.
    votes=Counter()
    for z,y,x in zip(*np.where((a>=824)&(a<=871))):
        row,col=divmod(int(a[z,y,x])-384,8)
        if col<4:votes[(int(x)-col,int(y)-(row-55))]+=1
    arches=[]
    for (x,y),v in votes.most_common():
        if v<6 or x<0 or y<0 or x+4>w or y+6>h:continue
        if protect[y:y+6,x:x+4].any() or any(abs(x-q[0])<4 and abs(y-q[1])<6 for q in arches):continue
        arches.append((x,y))
        phases=Counter()
        for yy in range(max(0,y-3),min(h,y+9)):
            for xx in range(max(0,x-4),min(w,x+8)):
                tid=int(a[0,yy,xx])
                if tid in floors:phases[((tid-480)%8-xx)%4,((tid-480)//8-yy)%4]+=1
        px,py=phases.most_common(1)[0][0] if phases else (0,0)
        block=np.zeros((3,6,4),dtype='<i2')
        for dy in range(6):
            for dx in range(4):
                tid=824+dy*8+dx
                if dy==0:block[0,dy,dx]=tid
                else:block[0,dy,dx]=480+((y+dy+py)%4)*8+((x+dx+px)%4);block[1,dy,dx]=tid
        shaded=block.copy();shaded[2]=608
        wanted=target[y*32:(y+6)*32,x*32:(x+4)*32]
        if np.abs(render(shaded).astype(float)-wanted).mean()<np.abs(render(block).astype(float)-wanted).mean():block=shaded
        group_contacts.append((mid,x,y,Image.fromarray(render(a[:,y:y+6,x:x+4])),Image.fromarray(render(block))))
        a[:,y:y+6,x:x+4]=block;protect[y:y+6,x:x+4]=True;changes.append(dict(kind='complete_tunnel',x=x,y=y))
    # Fix each repeated wall/pillar-foot combination as continuous floor, without touching protected structures.
    for p in floorissues.get(mid,[]):
        x,y=p['x'],p['y']
        if protect[y,x]:continue
        if int(a[0,y,x])==729 and 819 in a[1:,y,x]:
            wanted=target[y*32:y*32+32,x*32:x*32+32]
            scores=np.abs(floorrenders.astype(float)-wanted).mean((1,2,3));best=int(scores.argmin());a[:,y,x]=floorcombos[best]
            changes.append(dict(kind='floor_fragment',x=x,y=y,error=float(scores[best])))
    states.append(dict(mid=mid,m=m,old=old,a=a,target=target,protect=protect,before=before,changes=changes,refparts=refparts))

# Use complete native tiles and a single uniform shade. Exact shapes outweigh brightness.
print('Building native structural candidates',flush=True)
renders=[];combos=[];seen=set();bases=floors+[1537,1538,1545,1546,0]
pr=np.frombuffer(load(Path('Data/Tilesets.rxdata'))[112].attrs['@priorities'].data[20:],dtype='<i2')
for tid,tile in tiles.items():
    if not tid or not np.any(tile[:,:,3]):continue
    # Avoid creating any new high-priority black underlays.
    if pr[tid]>0 and (cell([tid]).max(2)<=16).mean()>.98:continue
    if np.all(tile[:,:,3]==255):options=[[tid,0,0],[tid,608,0]]
    else:options=[[b,tid,s] for b in bases for s in [0,608]]+[[b,608,tid] for b in bases]
    for ids in options:
        rr=cell(ids);key=rr.tobytes()
        if key in seen:continue
        seen.add(key);combos.append(ids);renders.append(rr)
renders=np.array(renders);combos=np.array(combos,dtype='<i2');geoms=np.array([geometry(r) for r in renders]);tree=cKDTree(feature(renders));cache={}
print('Candidates',len(combos),flush=True)
for s in states:
    a,target=s['a'],s['target'];_,h,w=a.shape;mid=s['mid'];current=render(a);fixed=0;unresolved=[]
    for y in range(h):
        for x in range(w):
            if s['protect'][y,x]:continue
            wanted=target[y*32:y*32+32,x*32:x*32+32];existing=current[y*32:y*32+32,x*32:x*32+32]
            error=float(np.abs(existing.astype(float)-wanted).mean())
            if error<3:continue
            key=wanted.tobytes()
            if key not in cache:
                _,cs=tree.query(feature(wanted)[0],k=96)
                diffs=np.abs(renders[cs].astype(np.int16)-wanted).mean((1,2,3));geomdiff=(geoms[cs]!=geometry(wanted)).mean((1,2,3))
                scores=diffs+30*geomdiff;best=int(scores.argmin());ci=cs[best]
                cache[key]=(combos[ci],float(diffs[best]),float(geomdiff[best]))
            ids,e,g=cache[key]
            if e<3.2 and g<.025 and e+1<error:
                a[:,y,x]=ids;fixed+=1;s['changes'].append(dict(kind='native_structure_match',x=x,y=y,before_error=error,after_error=e,geometry_difference=g))
            elif error>10:unresolved.append(dict(x=x,y=y,error=error,candidate_error=e,geometry_difference=g,candidate=ids.tolist()))
    np.save(OUT/f"Map{mid:03}-map.npy",a)
    Image.fromarray(render(a)).save(OUT/f"Map{mid:03}-proposed.png")
    records.append(dict(map_id=mid,changed_cells=int(np.any(a!=s['old'],axis=0).sum()),changes=s['changes'],unresolved=unresolved,reference_parts=s['refparts']))
    print(mid,'native fixes',fixed,'remaining review',len(unresolved),flush=True)
(OUT/'proposals.json').write_text(json.dumps(records,ensure_ascii=False,indent=2),encoding='utf8')
if group_contacts:
    image=Image.new('RGB',(256*4,216*((len(group_contacts)+3)//4)),(40,50,60));d=ImageDraw.Draw(image)
    for i,(mid,x,y,before,after) in enumerate(group_contacts):
        xx=i%4*256;yy=i//4*216;image.paste(before,(xx,yy+24));image.paste(after,(xx+128,yy+24));d.text((xx,yy),f'{mid} {x},{y} BEFORE / AFTER',fill='white')
    image.save(OUT/'tunnel-before-after.png')
print('Prepared only; Data not modified',flush=True)
