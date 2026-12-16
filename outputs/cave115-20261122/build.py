from pathlib import Path
import os
os.environ['OPENBLAS_NUM_THREADS']='3'
import sys
import numpy as np
from PIL import Image, ImageDraw
from scipy.ndimage import label, median_filter
from collections import Counter
sys.path.insert(0,'outputs/map-restore-20261026')
from rxmarshal import load

out=Path(__file__).parent
ts=load(Path('Data/Tilesets.rxdata'))[115]
sheet=np.array(Image.open(Path('Graphics/Tilesets')/(ts.attrs['@tileset_name'].decode()+'.png')).convert('RGBA'))
tiles={0:np.zeros((32,32,4),np.uint8)}
for y in range(sheet.shape[0]//32):
    for x in range(8):
        tile=sheet[y*32:y*32+32,x*32:x*32+32]
        if tile[:,:,3].max() and not np.any(np.all(tile==[43,103,113,255],2)):
            tiles[384+y*8+x]=tile
black=next(k for k,v in tiles.items() if np.all(v==[11,10,11,255]))
floors=np.array([[384+y*8+x for y in range(3) for x in range(level,level+3)] for level in [0,3]])
stone=np.array([k for k in tiles if (3<=(k-384)//8<=93 or 123<=(k-384)//8<=224) and k!=black and np.count_nonzero(tiles[k][:,:,3]>60)>=22])
objects=np.r_[0,stone]
rgb=np.zeros((max(tiles)+1,32,32,3),np.float32)
alpha=np.zeros((len(rgb),32,32,1),np.float32)
for k,v in tiles.items():
    rgb[k]=v[:,:,:3]
    alpha[k]=v[:,:,3:]/255
compose=lambda b,k:rgb[b]*(1-alpha[k])+rgb[k]*alpha[k]

def feature(v):
    return v.reshape(-1,8,4,8,4,3).mean((2,4)).reshape(-1,192)

def distances(a,b):
    return np.sum(a*a,axis=1)[:,None]+np.sum(b*b,axis=1)-2*(a@b.T)

def render(layers):
    result=np.zeros((*layers.shape[1:],32,32,3),np.float32)
    for ids in layers:
        result=result*(1-alpha[ids])+rgb[ids]*alpha[ids]
    h,w=layers.shape[1:]
    return Image.fromarray(np.rint(result).astype('uint8').transpose(0,2,1,3,4).reshape(h*32,w*32,3))

def fit(target):
    # Use the ground texture to account for the green and ochre reference palettes.
    gray=target.mean(3).reshape(-1,1024)
    samples=rgb[floors.ravel()].mean(3).reshape(-1,1024)
    gz=gray-gray.mean(1,keepdims=True)
    sz=samples-samples.mean(1,keepdims=True)
    corr=(gz@sz.T)/np.maximum(1,np.linalg.norm(gz,axis=1)[:,None]*np.linalg.norm(sz,axis=1))
    best=corr.argmax(1)
    good=corr.max(1)>.8
    if good.sum()<16:
        return np.ones(3),np.zeros(3),best,good
    src=rgb[floors.ravel()[best[good]]].reshape(-1,3)[::17]
    dst=target[good].reshape(-1,3)[::17]
    # Keep cave black fixed while fitting the reference tint.
    slope=np.clip(np.median((dst-11)/np.maximum(src-11,1),axis=0),.5,1.5)
    return slope,(1-slope)*11,best,good

def rebuild(path):
    im=Image.open(path).convert('RGB')
    w,h=im.width//32,im.height//32
    target=np.array(im,dtype=np.float32).reshape(h,32,w,32,3).transpose(0,2,1,3,4).reshape(-1,32,32,3)
    gain,bias,matched,good=fit(target)
    yy,xx=np.indices((h,w));yy=yy.ravel();xx=xx.ravel()
    offsets=[np.sum(good & (((yy+dy)%3*3+(xx+dx)%3)==matched%9)) for dy in range(3) for dx in range(3)]
    dy,dx=divmod(int(np.argmax(offsets)),3)
    phase=(yy+dy)%3*3+(xx+dx)%3
    clipped=np.clip((target-bias)/gain,0,255).astype(np.float32)
    # Remove abnormally bright lines and marker pixels before matching terrain.
    bright=(clipped.max(3)>151)
    rows=clipped.reshape(h,w,32,32,3).transpose(0,2,1,3,4).reshape(h*32,w*32,3)
    local=median_filter(rows,size=(1,11,1)).reshape(h,32,w,32,3).transpose(0,2,1,3,4).reshape(-1,32,32,3)
    clipped[bright]=local[bright]
    tf=feature(clipped)
    middle=target[:, :, 9:23].reshape(h,w,32,14,3)
    similar=(np.abs(middle[1:]-middle[:-1]).mean((2,3,4))<13)
    bright_mid=middle.mean((2,3,4))>80
    similar &= bright_mid[1:] & bright_mid[:-1]
    waterfall=np.zeros((h,w),bool)
    continuous=similar[1:] & similar[:-1]
    waterfall[:-2]|=continuous
    waterfall[1:-1]|=continuous
    waterfall[2:]|=continuous
    waterfall=waterfall.ravel()
    side=np.tile(np.repeat([True,True,False,False,False,False,True,True],3),8)
    candidates=np.empty((h*w,9),np.int16)
    bases=candidates.copy()
    costs=np.empty((h*w,9),np.float32)
    original=target.mean((1,2))
    for j in range(9):
        sel=np.flatnonzero(phase==j)
        opts=np.repeat([floors[1,j],floors[0,j],black],len(objects))
        overlay=np.tile(objects,3)
        bank=feature(compose(opts,overlay))
        score=np.maximum(distances(tf[sel],bank),0)/192
        mask=waterfall[sel]
        if mask.any():
            score[mask]=np.maximum(distances(tf[sel[mask]][:,side],bank[:,side]),0)/side.sum()
        score+=np.where(overlay>0,18,0)
        # One best backing for each overlay, then keep a short list of structural alternatives.
        backing=score.reshape(len(sel),3,-1).argmin(1)
        slim=score.reshape(len(sel),3,-1).min(1)
        best=np.argpartition(slim,8,axis=1)[:,:9]
        rr=np.arange(len(sel))[:,None]
        candidates[sel]=objects[best]
        bases[sel]=opts[backing[rr,best]*len(objects)+best]
        costs[sel]=slim[rr,best]
    # Prefer adjacent pieces of the same native rock assembly.
    cand=candidates.reshape(h,w,-1);cost=costs.reshape(h,w,-1)
    choice=cost.argmin(2)
    ygrid,xgrid=np.indices((h,w))
    for step in range(8):
        chosen=cand[ygrid,xgrid,choice]
        ranked=cost.copy()
        ranked[1:]-=((cand[1:]>0)&(cand[1:]==chosen[:-1,:,None]+8))*42
        ranked[:-1]-=((cand[:-1]>0)&(cand[:-1]==chosen[1:,:,None]-8))*42
        ranked[:,1:]-=((cand[:,1:]>0)&(cand[:,1:]==chosen[:,:-1,None]+1)&((cand[:,1:]-384)%8!=0))*42
        ranked[:,:-1]-=((cand[:,:-1]>0)&(cand[:,:-1]==chosen[:,1:,None]-1)&((cand[:,:-1]-384)%8!=7))*42
        mask=(ygrid+xgrid)%2==step%2
        choice[mask]=ranked.argmin(2)[mask]
    ix=np.arange(h*w)
    base=bases[ix,choice.ravel()]
    overlay=candidates[ix,choice.ravel()]
    # Recover contiguous native multi-tile objects using the translations
    # supported by distinctive matching pieces. Do not replace good terrain.
    groups=[(0,7,8,16),(0,84,8,94),(0,123,4,128),(4,123,8,127),(0,128,3,132),
            (0,141,8,153),(0,153,8,169),(0,169,8,179),(0,179,8,187),
            (0,188,8,196),(0,196,5,205),(0,205,5,216),(0,216,4,225)]
    proposals=[]
    for left,top,right,bottom in groups:
        group=[384+v*8+u for v in range(top,bottom) for u in range(left,right)
               if 384+v*8+u in tiles and np.mean(alpha[384+v*8+u])>.025]
        hits=np.flatnonzero(np.isin(overlay,group))
        oy,ox=np.divmod(overlay[hits]-384,8)
        votes=Counter(zip((yy[hits]-oy).tolist(),(xx[hits]-ox).tolist()))
        for (dy0,dx0),count in votes.items():
            if count<max(3,len(group)*.085):
                continue
            atlas=np.asarray(group)
            sy,sx=np.divmod(atlas-384,8)
            sy,sx=sy+dy0,sx+dx0
            valid=(sy>=0)&(sy<h)&(sx>=0)&(sx<w)
            pos=sy[valid]*w+sx[valid]
            atlas=atlas[valid]
            foreground=alpha[atlas,...,0]>.94
            foreground[waterfall[pos],:,8:24]=False
            weight=foreground.sum((1,2))
            err=np.sqrt(((np.mean((clipped[pos]-rgb[atlas])**2,3)*foreground).sum((1,2)))/np.maximum(weight,1))
            distinctive=(rgb[atlas].max(3)>30)&foreground
            support=(err<18)&(distinctive.sum((1,2))>45)
            if support.sum()<max(3,len(group)*.08):
                continue
            proposals.append((int(support.sum()),pos,atlas,err,weight))
    locked=np.zeros(h*w,bool)
    for support,pos,atlas,err,weight in sorted(proposals,key=lambda item:-item[0]):
        current=compose(base[pos],overlay[pos])
        olderr=np.mean((feature(current)-tf[pos])**2,1)
        rendered=feature(compose(base[pos],atlas))
        newerr=np.mean((rendered-tf[pos])**2,1)
        use=(~locked[pos])&(~good[pos])&((newerr<=olderr+240)|((err<30)&(weight>100)&(newerr<=olderr+700)))
        use &= ~(waterfall[pos] & (err>26) & (weight>150))
        overlay[pos[use]]=atlas[use]
        locked[pos[use]]=True
    # A plain ground match stands on its own, including when an effect was omitted.
    overlay[good]=0
    base[good]=floors.ravel()[matched[good]]
    # Map the contiguous blue pool areas to the existing darker ground pattern.
    mean=original
    water=((mean[:,2]-mean[:,1]>7)&(mean[:,2]-mean[:,0]>16)&(mean[:,0]<46)&(mean[:,2]<85)&~good).reshape(h,w)
    components,_=label(water)
    sizes=np.bincount(components.ravel())
    water=(water&(sizes[components]>=9)).ravel()
    pool=water.reshape(h,w)
    for _ in range(3):
        pool[:,1:-1]|=pool[:,:-2]&pool[:,2:]&waterfall.reshape(h,w)[:,1:-1]
    if path.stem=='5107':
        pool[:8,31:58]=True
    water=pool.ravel()
    base[water]=floors[0,phase[water]]
    overlay[water]=0
    # Fill the exterior smoothly and keep cap pieces separate for editing.
    dark=(target.max(3)<19).mean((1,2))>.96
    base[dark]=black
    overlay[dark]=0
    upper=(overlay>0)&(((overlay-384)//8>=100)|(((overlay-384)//8>=43)&((overlay-384)//8<=55)))&(np.mean(rgb[overlay].max(3)<23,axis=(1,2))>.60)
    layers=np.stack([base,np.where(upper,0,overlay),np.where(upper,overlay,0)]).reshape(3,h,w).astype('<i2')
    np.save(out/f'{path.stem}.npy',layers)
    render(layers).save(out/f'{path.stem}-preview.png')
    print(path.stem, layers.shape, 'tint',gain.round(2), 'matched floor',good.sum(),'pool',water.sum(),'layers',np.count_nonzero(layers,axis=(1,2)),flush=True)

refs=sorted(p for p in Path('MapSnapshots').glob('*.png') if p.stem.isascii() and p.stem.isdigit() and 4098<=int(p.stem)<=5204)
assert len(refs)==16
for p in refs:
    if len(sys.argv)==1 or p.stem in sys.argv[1:]:
        rebuild(p)
sheet=Image.new('RGB',(1200,1040))
d=ImageDraw.Draw(sheet)
for i,p in enumerate(refs):
    im=Image.open(out/f'{p.stem}-preview.png')
    im.thumbnail((296,233))
    x,y=i%4*300,i//4*260
    sheet.paste(im,(x,y+22))
    d.text((x,y),p.stem,fill='white')
sheet.save(out/'overview.jpg')
