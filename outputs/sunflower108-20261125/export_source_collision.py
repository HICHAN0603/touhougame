from work import *
from scipy.signal import fftconvolve
import csv,json,struct
from PIL import ImageDraw

d=out/'source-collision'
d.mkdir(exist_ok=True)
passage=np.frombuffer(ts.attrs['@passages'].data[20:],'<i2')
offsets={5501:(8,7),5502:(19,0),5510:(20,5),5515:(8,12)}
summary=[]
for n,mid in zip(nums,range(608,612)):
 sw,sh,g=groups(n)
 binary=(R/'asset'/'Data'/'map'/f'{n}.MAP').read_bytes()
 flags=[];pos=11
 for group in g:
  flags.append(np.frombuffer(binary,np.uint8,count=sw*sh,offset=pos+1).reshape(sh,sw))
  pos+=1+sw*sh*(1+5*len(group))
 m=load(Path(f'Data/Map{mid:03}.rxdata'))
 w,h=m.attrs['@width'],m.attrs['@height']
 data=np.frombuffer(m.attrs['@data'].data[20:],'<i2').reshape(3,h,w)
 dy,dx=offsets[n]
 assert dx+w<=sw and dy+h<=sh
 xp=np.zeros((h,w),np.uint8)
 for bit in (1,2,4,8):
  pending=np.ones((h,w),bool)
  for layer in data[::-1]:
   deny=(passage[layer]&bit)!=0
   xp[pending&deny]|=bit
   pending&=~deny&(pr[layer]!=0)
 heads=[];seen=collections.Counter()
 reference=Image.open(f'MapSnapshots/{n}.png').convert('RGB').crop((dx*32,dy*32,(dx+w)*32,(dy+h)*32))
 reference=reference.resize((w*10,h*10))
 overlay=Image.new('RGBA',reference.size);draw=ImageDraw.Draw(overlay)
 with (d/f'{n}-map{mid}.csv').open('w',newline='',encoding='utf-8-sig') as f:
  writer=csv.writer(f)
  writer.writerow(['xp_x','xp_y','source_x','source_y','height_groups_marks','source_tiles_and_11_raw_attribute_bytes','xp_tiles','xp_blocked_directions_low_nibble'])
  for y in range(h):
   for x in range(w):
    sy,sx=y+dy,x+dx
    i=sy*sw+sx
    marks=[int(m[sy,sx]) for m in flags]
    items=[];chip4=0
    for z,group in enumerate(g):
     for l,plane in enumerate(group):
      cid,t,pattern=plane[i]
      if cid==65535 or t==255:continue
      prop=src.chip(cid)[1][t]
      items.append([z,l,cid,t,pattern,prop.hex()])
      if z==0 and cid!=1:
       v=src.tile(cid,t,pattern)
       if v is not None and v.getchannel('A').getbbox():
        chip4|=prop[4]&15
    writer.writerow([x,y,sx,sy,json.dumps(marks),json.dumps(items,separators=(',',':')),json.dumps([int(k) for k in data[:,y,x]]),int(xp[y,x])])
    seen['xp_all_blocked']+=int(xp[y,x]==15)
    seen['source_height0_field4_15']+=int(chip4==15)
    seen['source_any_map_marker']+=int(any(marks))
    if any(marks):
     color=(255,193,56,235)
    elif xp[y,x]==15 and chip4==0:
     color=(43,154,255,105)
    elif xp[y,x]==0 and chip4==15:
     color=(224,74,94,160)
    else:continue
    draw.rectangle((x*10,y*10,x*10+9,y*10+9),fill=color)
 Image.alpha_composite(reference.convert('RGBA'),overlay).convert('RGB').save(d/f'{n}-map{mid}.jpg',quality=93)
 summary.append(dict(reference=n,project_map=mid,width=w,height=h,source_offset_x=dx,source_offset_y=dy,**seen))
(d/'summary.json').write_text(json.dumps(summary,indent=2),encoding='utf8')
print(summary)
