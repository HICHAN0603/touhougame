import sys,json,collections
from pathlib import Path
sys.path.insert(0,str(Path('outputs/babel2-restore-20261103').resolve()))
from common import *
D=Path('outputs/babel2-cleanup-20261103');rows=json.loads((D/'maps.json').read_text(encoding='utf8'));c=collections.Counter();samples={}
shadow=set(range(616,637))|set(range(1120,1128))|set(range(1264,1268))|{878,886,894}
for r in rows:
 m=load(Path(f"Data/Map{r['id']:03}.rxdata"));a=np.frombuffer(m.attrs['@data'].data[20:],dtype='<i2').reshape(r['shape'])
 for y in range(a.shape[1]):
  for x in range(a.shape[2]):
   ids=tuple(map(int,a[:,y,x]));s=shadow&set(ids)
   if s:c[ids]+=1;samples.setdefault(ids,(r['n'],x,y))
items=c.most_common();(D/'shadow-combos.json').write_text(json.dumps([dict(ids=k,count=v,sample=samples[k]) for k,v in items],indent=2));print('shadow cells',sum(c.values()),'combos',len(items))
print(json.dumps([dict(ids=k,count=v,sample=samples[k]) for k,v in items if {878,886,894}&set(k)],indent=2))
im=Image.new('RGB',(1200,90*((len(items)+9)//10)),(55,45,55));d=ImageDraw.Draw(im)
for i,(ids,cnt) in enumerate(items):
 x=i%10*120;y=i//10*90;d.text((x,y),','.join(map(str,ids)),fill='white');d.text((x,y+13),str(cnt),fill='white');im.paste(Image.fromarray(cell(ids)),(x,y+30))
im.save(D/'shadow-combos.png')
