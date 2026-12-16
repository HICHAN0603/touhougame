from work import *
import csv
from PIL import Image,ImageDraw
w,h,g=groups(5502)
source=(R/'asset/Data/map/5502.MAP').read_bytes()
mark=np.frombuffer(source,np.uint8,count=w*h,offset=12).reshape(h,w)
m=load(Path('Data/Map609.rxdata'))
a=m.attrs
W,H=a['@width'],a['@height']
assert (W,H)==(100,51)
grid=np.frombuffer(a['@data'].data[20:],'<i2').reshape(3,H,W)
pa=np.frombuffer(ts.attrs['@passages'].data[20:],'<i2')
pending=np.ones((H,W),bool)
blocked=np.zeros_like(pending)
for layer in grid[::-1]:
 b=(pa[layer]&15)==15
 blocked|=pending&b
 pending&=~b&(pr[layer]!=0)
outlines=Image.open('MapSnapshots/5502.png').convert('RGB').crop((0,19*32,W*32,(19+H)*32)).resize((1200,612))
marks=Image.new('RGBA',outlines.size)
d=ImageDraw.Draw(marks)
stats=collections.Counter()
with (out/'5502-source-passage-audit.csv').open('w',newline='',encoding='utf-8-sig') as stream:
 writer=csv.writer(stream);writer.writerow(['xp_x','xp_y','source_x','source_y','MAP_height0_mark','CHIP_height0_field4_values','XP_blocked'])
 for y in range(H):
  for x in range(W):
   sy=y+19
   hits=[]
   for l in g[0]:
    ci,tid,p=l[sy*w+x]
    if ci!=65535 and tid!=255 and ci!=1:
     v=src.tile(ci,tid,p)
     if v is not None and v.getchannel('A').getbbox():hits.append(f'{ci}:{tid}:{src.chip(ci)[1][tid][4]}')
   bit15=any(v.endswith(':15') for v in hits)
   f=int(mark[sy,x])
   xp=bool(blocked[y,x])
   writer.writerow([x,y,x,sy,f,';'.join(hits),int(xp)])
   stats['map_marker_128']+=f==128
   stats['chip_field15']+=bit15
   stats['xp_blocked']+=xp
   if f==128: color=(246,184,56,210)
   elif bit15 and not xp: color=(224,74,94,135)
   elif xp and not bit15: color=(43,154,255,105)
   else: continue
   d.rectangle((12*x,12*y,12*x+11,12*y+11),fill=color)
viz=Image.alpha_composite(outlines.convert('RGBA'),marks).convert('RGB')
viz.save(out/'5502-source-passage-audit.jpg',quality=92)
print(stats)
