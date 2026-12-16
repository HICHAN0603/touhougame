from inspect_structures import *
locations=json.loads((OUT/'pillar-locations.json').read_text());found=[]
for r in records:
    n=r['reference'];m=load(OUT/'backup'/f"Map{r['map_id']:03}.rxdata")
    h,w=m.attrs['@height'],m.attrs['@width'];a=np.frombuffer(m.attrs['@data'].data[20:],dtype='<i2').reshape(3,h,w)
    top=set();bottom=set()
    for dx in range(4):
        for y,x in zip(*np.where(np.any(a==1376+dx,axis=0))):top.add((int(x)-dx,int(y)))
        for y,x in zip(*np.where(np.any(a==1424+dx,axis=0))):bottom.add((int(x)-dx,int(y)-6))
    for x,y in sorted(top&bottom):
        if x<0 or y<0 or x+4>w or y+7>h:continue
        if any(abs(x-p['x'])<3 and abs(y-p['y'])<6 for p in locations[n]):continue
        found.append((n,x,y))
    print(n,[p[1:] for p in found if p[0]==n],flush=True)
(OUT/'clipped-pillar-locations.json').write_text(json.dumps(found))
out=Image.new('RGB',(1280,250*((len(found)+9)//10)),(30,30,30));d=ImageDraw.Draw(out)
for i,(n,x,y) in enumerate(found):
    a=Image.open(f'MapSnapshots/{n}.png').crop((x*32,y*32,(x+4)*32,(y+7)*32));xx=i%10*128;yy=i//10*250
    out.paste(a,(xx,yy+25));d.text((xx,yy),f'{n} {x},{y}',fill='white')
out.save(OUT/'clipped-pillars.jpg')
