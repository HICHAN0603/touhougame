from pathlib import Path
import sys,json,struct,hashlib
import numpy as np
from PIL import Image,ImageDraw
sys.path.insert(0,str(Path('outputs/map-restore-20261026').resolve()))
from rxmarshal import load,dump,Reader,Obj,User
OUT=Path(__file__).parent
NAMES=[str(n) for n in range(7202,7272) if Path(f'MapSnapshots/{n}.png').exists()]
TS=load(Path('Data/Tilesets.rxdata'))[113]
SHEET=np.array(Image.open(Path('Graphics/Tilesets')/(TS.attrs['@tileset_name'].decode('utf8')+'.png')).convert('RGBA'))
PR=np.frombuffer(TS.attrs['@priorities'].data[20:],dtype='<i2').copy()
PA=np.frombuffer(TS.attrs['@passages'].data[20:],dtype='<i2').copy();PA[464]=15
TILES={0:np.zeros((32,32,4),np.uint8)}
for y in range(SHEET.shape[0]//32):
    for x in range(8):
        k=384+y*8+x;v=SHEET[y*32:y*32+32,x*32:x*32+32]
        if np.any(np.all(v[:,:,:3]==[97,142,132],axis=2)&(v[:,:,3]>0)):continue
        TILES[k]=v
PROXY=dict(TILES);PROXY[464]=np.full((32,32,4),[128,0,0,255],np.uint8)
def sha(p):return hashlib.sha256(Path(p).read_bytes()).hexdigest()
def over(base,top):
    a=top[...,3:4].astype(np.int32)
    return ((base.astype(np.int32)*(255-a)+top[...,:3].astype(np.int32)*a+127)//255).astype(np.uint8)
def cell(ids,proxy=False):
    ts=PROXY if proxy else TILES;r=np.zeros((32,32,3),np.uint8)
    # XP draws tiles of greater priority above lower-priority tiles, regardless of editor layer.
    for _,k in sorted(enumerate(ids),key=lambda pair:(int(PR[int(pair[1])]),pair[0])):
        if k:r=over(r,ts[int(k)])
    return r
def render(a,proxy=False):
    z,h,w=a.shape;cs,inv=np.unique(a.transpose(1,2,0).reshape(-1,z),axis=0,return_inverse=True)
    return np.array([cell(ids,proxy) for ids in cs])[inv].reshape(h,w,32,32,3).transpose(0,2,1,3,4).reshape(h*32,w*32,3)
def feat(a):return a.reshape(-1,4,8,4,8,3).mean((2,4)).reshape(-1,48)
def passable(ids,d):
    bit=(1<<(d//2-1))&15
    for k in reversed(ids):
        k=int(k)
        if PA[k]&bit or PA[k]&15==15:return False
        if PR[k]==0:return True
    return True
def bloodmask(a):
    r,g,b=a.astype(np.int16).transpose(2,0,1)
    return (r>=65)&(g<20)&(b<20)&(r>g*3+20)
def prepare_ref(n):
    image=np.array(Image.open(f'MapSnapshots/{n}.png').convert('RGB'));h,w=image.shape[0]//32,image.shape[1]//32
    ref=image.copy();blood=np.zeros((h,w),bool);linefix=np.zeros((h,w),bool)
    dark_cells=np.zeros((h,w),bool)
    for y in range(h):
        for x in range(w):
            v=image[y*32:y*32+32,x*32:x*32+32];red=bloodmask(v);colored=((v[:,:,1]>50)|(v[:,:,2]>50))&~red
            if red.mean()>.65 and colored.mean()<.012:
                ref[y*32:y*32+32,x*32:x*32+32]=[128,0,0];blood[y,x]=True
                linefix[y,x]=red.mean()<.999
            elif red.mean()>.4 and bool(red[16,16]):blood[y,x]=True
            bright_structure=((v[:,:,1]>90)|(v[:,:,2]>110))&~red
            dark_cells[y,x]=(red.mean()>.25 and ((v.max(2)<85)&~red).mean()>.15 and bright_structure.mean()<.03)
    # Narrow vertical dark remnants surrounded by blood are not structural walls.
    initial=blood.copy()
    for y,x in zip(*np.where(dark_cells)):
        left=any(initial[y,xx] for xx in range(max(0,x-2),x))
        right=any(initial[y,xx] for xx in range(x+1,min(w,x+3)))
        if left and right:
            ref[y*32:y*32+32,x*32:x*32+32]=[128,0,0];blood[y,x]=True;linefix[y,x]=True
    return ref,blood,linefix

if __name__=='__main__':
    print('names',NAMES,'tiles',len(TILES),'opaque',sum(np.all(v[:,:,3]==255) for v in TILES.values()),'partial',sum(np.any(v[:,:,3]) and not np.all(v[:,:,3]==255) for v in TILES.values()))
    (OUT/'names.json').write_text(json.dumps(NAMES))
