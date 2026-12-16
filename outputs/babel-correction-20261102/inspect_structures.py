from pathlib import Path
import sys,json
import numpy as np
from PIL import Image,ImageDraw
sys.path.insert(0,str(Path('outputs/babel-restore-20261102').resolve()))
from restore_forest import atlas,over,load
OUT=Path(__file__).parent
sheet=np.array(Image.open('outputs/babel-preflight-20261102/tileset112.png').convert('RGBA'))
tiles=atlas()
records=json.loads(Path('outputs/babel-restore-20261102/report.json').read_text(encoding='utf8'))['maps']

def pillar_find(im):
    template=sheet[3968:4192,:128]
    mask=(template[:,:,3]>245)&(template[:,:,:3].mean(2)>13);mask[96:]=False
    yy,xx=np.where(mask)
    ix=np.linspace(0,len(xx)-1,240).astype(int);yy,xx=yy[ix],xx[ix]
    source=template[yy,xx,:3].astype(float)-[5,7,13]
    h,w=im.shape[:2];gh,gw=h//32-6,w//32-3
    target=np.stack([im[y:y+gh*32:32,x:x+gw*32:32] for y,x in zip(yy,xx)]).astype(float)-np.array([5,7,13])
    denom=(source**2).sum();scale=(target*source[:,None,None,:]).sum(axis=(0,3))/denom
    error=np.sqrt(((target-source[:,None,None,:]*scale[None,:,:,None])**2).mean(axis=(0,3)))
    error[(scale<.35)|(scale>1.15)]=100
    points=[]
    for idx in np.argsort(error.ravel()):
        y,x=np.unravel_index(idx,error.shape);e=error[y,x]
        if e>6.0:break
        if any(abs(x-p['x'])<3 and abs(y-p['y'])<6 for p in points):continue
        points.append(dict(x=int(x),y=int(y),error=float(e),scale=float(scale[y,x])))
    return points,float(error.min()),np.unravel_index(error.argmin(),error.shape)

if __name__=='__main__':
    result={};thumbs=[]
    for r in records:
        n=r['reference'];im=np.array(Image.open(f'MapSnapshots/{n}.png').convert('RGB'))
        points,minimum,loc=pillar_find(im);result[n]=points
        print(n,len(points),round(minimum,2),loc,flush=True)
        for p in points:
            x,y=p['x']*32,p['y']*32
            a=Image.fromarray(im[y:y+224,x:x+128]);thumbs.append((n,p,a))
    (OUT/'pillar-locations.json').write_text(json.dumps(result,indent=2))
    out=Image.new('RGB',(128*10,250*((len(thumbs)+9)//10)),(30,30,30));d=ImageDraw.Draw(out)
    for i,(n,p,a) in enumerate(thumbs):
        x=i%10*128;y=i//10*250;out.paste(a,(x,y+25));d.text((x,y),f"{n} {p['x']},{p['y']} {p['error']:.1f}")
    out.save(OUT/'pillar-detection.jpg')
