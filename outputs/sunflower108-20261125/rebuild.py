from work import *
import functools,itertools,struct,json,os

# Green palette-guide cells are not map artwork.
tiles={k:v for k,v in tiles.items() if not np.any(np.all(v==[25,123,48,255],2))}
grass=[k for k in tiles if 96<=k<144]
empty=np.zeros((32,32,4),np.uint8)
tiles[0]=empty
def scale(v):
 return v[...,3:4].astype(np.float32)/255
def over(lhs,a):
 f=scale(a)
 return lhs*(1-f)+a[...,:3]*f
@functools.lru_cache(None)
def decode(c,t,p):
 im=src.tile(c,t,p)
 if im is None or not im.getchannel('A').getbbox():
  return (),None
 v=np.asarray(im)
 exact=tuple(k for k in lookup.get(key(v),[]) if k in tiles)
 if exact:
  return exact,v
 if c==29 and t==1:
  candidates=[*grass,384]
  best=min(candidates,key=lambda k:np.mean((v[:,:,:3].astype(float)-tiles[k][:,:,:3])**2))
  return (best,),v
 return (),v

def order(c,t,z,plane,y):
 m=src.chip(c)[1][t]
 mode=m[0]
 if mode==0:return (588-z*40-plane)*100
 if mode==1:return (563-z*40-plane)*100
 if mode==2:return 57368-(z*125+m[1])*32-y*32
 return 10000

@functools.lru_cache(None)
def cell(chosen):
 out=np.zeros((32,32,3),np.float32)
 for z,k in sorted(enumerate(chosen),key=lambda q:(int(pr[q[1]]),q[0])):
  if k:out=over(out,tiles[k])
 return np.rint(out).clip(0,255).astype(np.uint8)

@functools.lru_cache(None)
def layers(entries):
 seq=[]
 for z,l,c,t,p in entries:
  opt,img=decode(c,t,p)
  if not opt:continue
  # Opaque layers naturally cover all earlier terrain.
  if np.all(img[:,:,3]==255) and c!=70:
   seq=[]
  seq.append((l,c,opt,img))
 if not seq:return (0,0,0)
 foundation=next((i for i,e in enumerate(seq) if e[1] in (29,62) and np.all(e[3][:,:,3]==255)),None)
 base=seq[foundation][2][0] if foundation is not None else 0
 rest=[e for i,e in enumerate(seq) if i!=foundation]
 target=np.zeros((32,32,3),np.float32)
 for l,c,opt,img in seq:
  target=over(target,tiles[opt[0]])
 def options(e):
  result={}
  for k in e[2]:result.setdefault(int(pr[k]),k)
  return list(result.values())
 if not rest:return (base,0,0)
 if len(rest)==1:
  l,c,_,_=rest[0]
  k=options(rest[0])[0]
  return (base,0,k) if l==2 else (base,k,0)
 candidates=[]
 for a,b in itertools.combinations(rest,2):
  for k,j in itertools.product(options(a),options(b)):
   candidates.extend([(base,k,j),(base,j,k)])
 return min(candidates,key=lambda c:np.mean((cell(c).astype(np.float32)-target)**2))

def rebuild(n):
 w,h,groups_=groups(n)
 ref=Image.open(f'MapSnapshots/{n}.png')
 assert ref.size==(w*32,h*32)
 by=[[] for _ in range(w*h)]
 omissions=collections.Counter()
 for z,group in enumerate(groups_):
  for l,plane in enumerate(group):
   for i,(c,t,p) in enumerate(plane):
    if c==65535 or t==255:continue
    opt,img=decode(c,t,p)
    if img is None:continue
    if not opt:
     omissions[c,t]+=1
     continue
    by[i].append((order(c,t,z,l,i//w),z,l,c,t,p))
 result=np.array([layers(tuple(x[1:] for x in sorted(v,key=lambda x:-x[0]))) for v in by],'<i2').T.reshape(3,h,w)
 outpx=np.array([cell(tuple(map(int,result[:,y,x]))) for y in range(h) for x in range(w)]).reshape(h,w,32,32,3).transpose(0,2,1,3,4).reshape(h*32,w*32,3)
 im=Image.fromarray(outpx)
 im.save(out/f'{n}.png')
 assert set(np.unique(result))<=set(tiles)
 assert not np.any(result>=len(pr))
 assert np.count_nonzero(result[0])>0
 return w,h,result,sum(omissions.values()),im

def main():
 builds={n:rebuild(n) for n in nums}
 preview=Image.new('RGB',(1420,720),(24,26,28));d=ImageDraw.Draw(preview)
 for i,(n,b) in enumerate(builds.items()):
  for side,p in enumerate([Image.open(f'MapSnapshots/{n}.png').convert('RGB'),b[-1].copy()]):
   p.thumbnail((325,325))
   x=(i%2)*710+side*351;y=(i//2)*360
   d.text((x+5,y+12),f'{n} '+('REFERENCE' if not side else 'TILESET 108'),fill='white')
   preview.paste(p,(x,y+34))
 preview.save(out/'comparison.jpg',quality=94)
 print([(n,b[0],b[1],b[3],np.count_nonzero(b[2],axis=(1,2)).tolist()) for n,b in builds.items()],flush=True)
 if '--install' not in sys.argv:return
 data=Path('Data')
 ip=data/'MapInfos.rxdata'
 raw=ip.read_bytes()
 infos=Reader(raw).read()
 ts_before=(data/'Tilesets.rxdata').read_bytes()
 mid=max(max(infos),max(int(p.stem[3:]) for p in data.glob('Map[0-9]*.rxdata')))+1
 pos=max(i.attrs['@order'] for i in infos.values())
 pending={}
 records=[]
 for n,(w,h,a,omitted,_) in builds.items():
  name=ts.attrs['@name'].decode()+f'-{n}'
  assert all(i.attrs['@name'].decode(errors='replace')!=name for i in infos.values())
  pos+=1
  infos[mid]=Obj('RPG::MapInfo',{'@name':name.encode(),'@parent_id':197,'@order':pos,'@expanded':False,'@scroll_x':0,'@scroll_y':0})
  audio=lambda volume:Obj('RPG::AudioFile',{'@name':b'','@volume':volume,'@pitch':100})
  m=Obj('RPG::Map',{'@tileset_id':108,'@width':w,'@height':h,'@autoplay_bgm':False,'@bgm':audio(100),'@autoplay_bgs':False,'@bgs':audio(80),'@encounter_list':[],'@encounter_step':30,'@data':User('Table',struct.pack('<5I',3,w,h,3,w*h*3)+a.tobytes()),'@events':{}})
  r=dump(m)
  assert Reader(r).read()==m
  pending[data/f'Map{mid:03}.rxdata']=r
  records.append(dict(reference=n,map_id=mid,width=w,height=h,omitted_references=omitted))
  mid+=1
 encoded=dump(infos)
 assert Reader(encoded).read()==infos and all(infos[i]==v for i,v in Reader(raw).read().items())
 with (out/'MapInfos.before.rxdata').open('xb') as f:f.write(raw)
 tmp=out/'MapInfos.pending'
 tmp.write_bytes(encoded)
 created=[]
 try:
  for p,r in pending.items():
   with p.open('xb') as f:
    created.append(p)
    f.write(r)
   assert p.read_bytes()==r
  assert ip.read_bytes()==raw and (data/'Tilesets.rxdata').read_bytes()==ts_before
  os.replace(tmp,ip)
  assert load(ip)==infos
 except Exception:
  if ip.read_bytes()==encoded:ip.write_bytes(raw)
  for p in created:p.unlink()
  raise
 (out/'report.json').write_text(json.dumps(records,indent=2),encoding='utf8')
 print(records)
if __name__=='__main__':main()

