from pathlib import Path
import sys,json
from collections import Counter
import numpy as np
from PIL import Image,ImageDraw
sys.path.insert(0,str(Path('outputs/babel-correction-20261102').resolve()))
from inspect_structures import tiles,over,load
OUT=Path(__file__).parent

def cell(ids):
    rr=np.zeros((32,32,3),np.uint8)
    for k in ids:
        if k:rr=over(rr,tiles[int(k)])
    return rr

def render(a):
    _,h,w=a.shape
    return np.concatenate([np.concatenate([cell(a[:,y,x]) for x in range(w)],axis=1) for y in range(h)],axis=0)

def maps():
    infos=load(Path('Data/MapInfos.rxdata'));result=[]
    for mid,v in sorted(infos.items()):
        if v.attrs['@parent_id']!=237:continue
        path=Path(f'Data/Map{mid:03}.rxdata');m=load(path);h,w=m.attrs['@height'],m.attrs['@width']
        a=np.frombuffer(m.attrs['@data'].data[20:],dtype='<i2').reshape(3,h,w).copy();votes=Counter()
        for z,y,x in zip(*np.where((a>=872)&(a<=911))):
            row,col=divmod(int(a[z,y,x])-384,8)
            votes[(int(x)-col%4,int(y)-(row-61),'up' if col<4 else 'down')]+=1
        candidates=[]
        for (x,y,direction),count in votes.most_common():
            if count<4 or x<0 or y<0 or x+4>w or y+5>h:continue
            if any(abs(x-p['x'])<4 and abs(y-p['y'])<5 for p in candidates):continue
            candidates.append(dict(x=x,y=y,direction=direction,votes=count))
        result.append((mid,path,m,a,candidates))
    return result

if __name__=='__main__':
    found=[]
    for mid,path,m,a,ps in maps():
        for p in ps:
            x,y=p['x'],p['y'];found.append((mid,p,Image.fromarray(render(a[:,y:y+5,x:x+4]))))
    out=Image.new('RGB',(128*8,184*((len(found)+7)//8)),(40,50,60));d=ImageDraw.Draw(out)
    for i,(mid,p,im) in enumerate(found):
        x=i%8*128;y=i//8*184;out.paste(im,(x,y+24));d.text((x,y),f"{mid} {p['direction']} {p['votes']}",fill='white')
    out.save(OUT/'stairs-before-contact.png')
    (OUT/'stairs-locations.json').write_text(json.dumps([dict(map_id=mid,**p) for mid,p,_ in found],indent=2))
    print('candidates',len(found))
