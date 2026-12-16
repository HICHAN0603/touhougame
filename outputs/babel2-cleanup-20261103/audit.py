import sys,json
from pathlib import Path
sys.path.insert(0,str(Path('outputs/babel2-restore-20261103').resolve()))
from common import *
D=Path('outputs/babel2-cleanup-20261103')
infos=load(Path('Data/MapInfos.rxdata'))
records=[]
for mid,info in infos.items():
 name=info.attrs['@name'].decode('utf8')
 if info.attrs['@parent_id']==237 and '巴别塔2-' in name:
  n=name.split('-')[1].split('（')[0];m=load(Path(f'Data/Map{mid:03}.rxdata'));a=np.frombuffer(m.attrs['@data'].data[20:],dtype='<i2').reshape(3,m.attrs['@height'],m.attrs['@width'])
  records.append(dict(id=mid,name=name,n=n,shape=a.shape))
  Image.fromarray(render(a)).save(D/f'{n}-before.png')
(D/'maps.json').write_text(json.dumps(records,ensure_ascii=False,indent=2),encoding='utf8')
cs=Image.new('RGB',(1500,400*((len(records)+3)//4)),(45,45,45));draw=ImageDraw.Draw(cs)
for i,r in enumerate(records):
 im=Image.open(D/f"{r['n']}-before.png");im.thumbnail((370,370));x=i%4*375;y=i//4*400;cs.paste(im,(x,y+22));draw.text((x,y),f"{r['id']} / {r['n']}",fill='white')
cs.save(D/'overview-before.jpg')
# Native tile atlas with IDs, priority, passage.
cs=Image.new('RGB',(8*80,112*64),(60,40,60));draw=ImageDraw.Draw(cs)
for k,v in TILES.items():
 if k<384:continue
 x=(k-384)%8*80;y=(k-384)//8*64;cs.paste(Image.fromarray(over(np.full((32,32,3),[130,0,0],np.uint8),v)),(x,y+18));draw.text((x,y),str(k),fill='white');draw.text((x+33,y+20),f'{PR[k]}/{PA[k]}',fill='white')
cs.save(D/'atlas.png')
print(json.dumps(records,ensure_ascii=True))
