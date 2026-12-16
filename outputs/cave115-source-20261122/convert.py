from pathlib import Path
import sys,collections
import numpy as np
from PIL import Image
sys.dont_write_bytecode=True
sys.path.insert(0,r'E:\Google Download\dfhxml\dfhxml')
sys.path.insert(0,'outputs/map-restore-20261026')
from render_maps import read_map,read_chip,load_image,ASSETS,AUTO,tile_image,draw_priority
from rxmarshal import *
from restore import PATTERNS
O=Path(__file__).parent
ts=load(Path('Data/Tilesets.rxdata'))[115]
asset=Path('Graphics/Tilesets')/(ts.attrs['@tileset_name'].decode()+'.png')
s=np.array(Image.open(asset).convert('RGBA'))
def key(a):
    a=a.copy()
    a[a[:,:,3]==0]=0
    return a.tobytes()
tiles={}
lookup={}
for r in range(len(s)//32):
    for c in range(8):
        a=s[r*32:r*32+32,c*32:c*32+32]
        if a[:,:,3].any() and not np.any(np.all(a==[43,103,113,255],2)):
            k=384+r*8+c
            tiles[k]=a
            lookup.setdefault(key(a),k)
for i,name in enumerate(ts.attrs['@autotile_names'],1):
    if not name:continue
    auto=np.array(Image.open(Path('Graphics/Autotiles')/(name.decode()+'.png')).convert('RGBA'))
    for j,parts in enumerate(PATTERNS):
        k=i*48+j
        for frame in range(auto.shape[1]//96):
            a=np.zeros((32,32,4),np.uint8)
            for q,n in enumerate(parts):
                y,x=divmod(n-1,6)
                dy,dx=divmod(q,2)
                a[dy*16:dy*16+16,dx*16:dx*16+16]=auto[y*16:y*16+16,frame*96+x*16:frame*96+x*16+16]
            lookup.setdefault(key(a),k)
            if frame==0:tiles[k]=a
def rows(number):
    w,h,_,planes,_=read_map(ASSETS/'game/map'/f'{number}.MAP')
    for z,plane,t in planes:
        for y,x in zip(*np.where((t[:,:,0]!=255)|(t[:,:,1]!=255))):
            a,b,tid,c,d=map(int,t[y,x])
            if tid!=255:yield (int(x),int(y),z,plane,a+256*b,tid,c+256*d)
def raw(chip,tid,code):
    banks,attr=read_chip(chip)
    name=banks[0][min(tid,31)]
    if not name or not attr[tid,3]:return None
    im=load_image(name)
    if tid<31:y,x=divmod(AUTO.get(code,0),8)
    else:y,x=divmod(tid-31,im.width//32)
    return np.asarray(im.crop((x*32,y*32,x*32+32,y*32+32)))
if __name__=='__main__':
    data=collections.Counter((c,t,code if t<31 else 0) for n in (4098,4099) for x,y,z,j,c,t,code in rows(n))
    for c in sorted(set(p[0] for p in data)):
        v=[(t,code,count,lookup.get(key(a))) for (chip,t,code),count in data.items() if chip==c and (a:=raw(c,t,code)) is not None]
        print(c,'matched',sum(cnt for t,co,cnt,k in v if k),'/',sum(cnt for t,co,cnt,k in v),'unmatched',[(t,co,cnt) for t,co,cnt,k in v if not k][:120])
        print('mapping',[(t,co,k) for t,co,ct,k in v if k][:15])
