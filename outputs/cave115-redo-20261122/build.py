from pathlib import Path
import os
os.environ['OPENBLAS_NUM_THREADS']='3'
import sys
import numpy as np
from PIL import Image, ImageDraw
from scipy.ndimage import label, median_filter, gaussian_filter, maximum_filter, binary_opening
from collections import Counter
from scipy.signal import fftconvolve
sys.path.insert(0,'outputs/map-restore-20261026')
from rxmarshal import load
from restore import PATTERNS

out=Path(__file__).parent
ts=load(Path('Data/Tilesets.rxdata'))[115]
sheet=np.array(Image.open(Path('Graphics/Tilesets')/(ts.attrs['@tileset_name'].decode()+'.png')).convert('RGBA'))
tiles={0:np.zeros((32,32,4),np.uint8)}
for y in range(sheet.shape[0]//32):
    for x in range(8):
        tile=sheet[y*32:y*32+32,x*32:x*32+32]
        if tile[:,:,3].max() and not np.any(np.all(tile==[43,103,113,255],2)):
            tiles[384+y*8+x]=tile
waterframes={}
for slot,name in enumerate(ts.attrs['@autotile_names'],1):
    if not name:
        continue
    asset=np.array(Image.open(Path('Graphics/Autotiles')/(name.decode()+'.png')).convert('RGBA'))
    for pat,parts in enumerate(PATTERNS):
        frames=[]
        for left in range(0,asset.shape[1],96):
            tile=np.empty((32,32,4),np.uint8)
            for q,part in enumerate(parts):
                y,x=divmod(part-1,6)
                dy,dx=divmod(q,2)
                tile[dy*16:dy*16+16,dx*16:dx*16+16]=asset[y*16:y*16+16,left+x*16:left+x*16+16]
            frames.append(tile)
        k=48*slot+pat
        waterframes[k]=frames
        tiles[k]=frames[0]
black=next(k for k,v in tiles.items() if np.all(v==[11,10,11,255]))
floors=np.array([[384+y*8+x for y in range(3) for x in range(level,level+3)] for level in [0,3]])
stone=np.array([k for k in tiles if (3<=(k-384)//8<=93 or 123<=(k-384)//8) and k!=black and np.count_nonzero(tiles[k][:,:,3]>60)>=22])
objects=np.r_[0,stone]
rgb=np.zeros((max(tiles)+1,32,32,3),np.float32)
alpha=np.zeros((len(rgb),32,32,1),np.float32)
for k,v in tiles.items():
    rgb[k]=v[:,:,:3]
    alpha[k]=v[:,:,3:]/255
compose=lambda b,k:rgb[b]*(1-alpha[k])+rgb[k]*alpha[k]

def feature(v):
    return v.reshape(-1,16,2,16,2,3).mean((2,4)).reshape(-1,768)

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
    side=np.tile(np.repeat([True]*4+[False]*8+[True]*4,3),16)
    candidates=np.empty((h*w,9),np.int16)
    bases=candidates.copy()
    costs=np.empty((h*w,9),np.float32)
    original=target.mean((1,2))
    for j in range(9):
        sel=np.flatnonzero(phase==j)
        opts=np.repeat([floors[1,j],floors[0,j],black],len(objects))
        overlay=np.tile(objects,3)
        bank=feature(compose(opts,overlay))
        score=np.maximum(distances(tf[sel],bank),0)/768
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
    # Suppress isolated mismatches around fresh color overlays or omitted icons.
    # Recover contiguous native multi-tile objects using the translations
    # supported by distinctive matching pieces. Do not replace good terrain.
    groups=[(0,7,8,16),(0,84,8,94),(0,123,4,128),(4,123,8,127),(0,128,3,132),
            (0,141,8,153),(0,153,8,169),(0,169,8,179),(0,179,8,187),
            (0,188,8,196),(0,196,5,205),(0,205,5,216),(0,216,4,225),(0,227,8,252),(0,252,8,281)]
    proposals=[]
    groups[-2:]=[(0,227,8,240),(0,241,4,252),(0,252,8,265),(0,265,4,278)]
    tilegroup=np.zeros(len(rgb),bool)
    photo=clipped.reshape(h,w,32,32,3).transpose(0,2,1,3,4).reshape(h*32,w*32,3)
    lum=photo.reshape(h*8,4,w*8,4,3).mean((1,3,4)).astype(np.float32)
    edges=lum-gaussian_filter(lum,1.35)
    def search(template,weight):
        weight=weight.astype(np.float32)
        energy=float(np.sum(template*template*weight))
        rev=lambda x:x[::-1,::-1]
        dot=fftconvolve(edges,rev(template*weight),'full')
        local=fftconvolve(edges*edges,rev(weight),'full')
        return dot/np.sqrt(np.maximum(local,1)*max(energy,1))
    for left,top,right,bottom in groups:
        group=[384+v*8+u for v in range(top,bottom) for u in range(left,right)
               if 384+v*8+u in tiles and np.mean(alpha[384+v*8+u])>.025]
        tilegroup[group]=True
        art=sheet[top*32:bottom*32,left*32:right*32]
        ah,aw=art.shape[:2]
        art_lum=art[:,:,:3].reshape(ah//4,4,aw//4,4,3).mean((1,3,4)).astype(np.float32)
        opacity=art[:,:,3].reshape(ah//4,4,aw//4,4).mean((1,3))
        art_weight=(opacity>247)&(gaussian_filter((opacity>247).astype(np.float32),1)>.9)
        template=art_lum-gaussian_filter(art_lum,1.35)
        mask=art_weight&(gaussian_filter((art_lum>24).astype(np.float32),1)>.32)
        # Match the wall body independently from its cap so overhanging rocks cannot obscure all votes.
        templates=[(0,0,template,mask)]
        if top>=141 and template.shape[0]>=65:
            half=template.shape[0]//2
            templates.extend([(half,0,template[half:],mask[half:]),(half//2,0,template[half//2:half+half//2],mask[half//2:half+half//2])])
        votes={}
        for sy,sx,kernel,weight in templates:
            if weight.sum()<50:
                continue
            sc=search(kernel,weight)
            peaks=(sc==maximum_filter(sc,size=13))&(sc>.48)
            for py,px in zip(*np.where(peaks)):
                y=(int(py)-kernel.shape[0]+1-sy)/8
                x=(int(px)-kernel.shape[1]+1-sx)/8
                by,bx=round(y),round(x)
                rawscore=float(sc[py,px])
                votes[(by,bx)]=max(votes.get((by,bx),0),rawscore)
        for (by,bx),corr in votes.items():
            atlas=np.asarray(group)
            sy,sx=np.divmod(atlas-384,8)
            sy,sx=sy-top+by,sx-left+bx
            valid=(sy>=0)&(sy<h)&(sx>=0)&(sx<w)
            if valid.sum()<len(group)*.34:
                continue
            pos=sy[valid]*w+sx[valid]
            atlas=atlas[valid]
            foreground=alpha[atlas,...,0]>.94
            foreground[waterfall[pos],:,8:24]=False
            weight=foreground.sum((1,2))
            err=np.sqrt(((np.mean((clipped[pos]-rgb[atlas])**2,3)*foreground).sum((1,2)))/np.maximum(weight,1))
            detail=(rgb[atlas].max(3)>33)&foreground
            support=(err<24)&(detail.sum((1,2))>48)
            open_floor=np.mean(good[pos]&(weight>170))
            if support.sum()<max(3,len(group)*(.06 if corr>.59 else .13)) or open_floor>.18:
                continue
            proposals.append((corr*10+support.sum()/len(group)*3,pos,atlas,err,weight))
    initial_overlay=overlay.copy()
    loose=tilegroup[overlay]
    locked=np.zeros(h*w,bool)
    structural=np.zeros(h*w,bool)
    for support,pos,atlas,err,weight in sorted(proposals,key=lambda item:-item[0]):
        own=np.mean(alpha[atlas,...,0],axis=(1,2))
        use=(~locked[pos])&(~(good[pos]&(own>.18)))&((err<49)|(weight<80))
        # Keep overlapping walls that visibly occlude this pillar.
        existing=overlay[pos]
        existing_error=np.mean((feature(compose(base[pos],existing))-tf[pos])**2,axis=1)
        use &= ~((existing>0)&(existing_error<53)&(err>28))
        goals=target[pos]
        mostly_black=(goals.max(3)<25).mean((1,2))>.55
        rock_bg=np.where(mostly_black,black,floors[1,phase[pos]])
        # Compare only the uncovered ground when selecting a backing for a complete piece.
        gap=1-alpha[atlas]
        options=np.stack([rock_bg,floors[0,phase[pos]],floors[1,phase[pos]],np.full(len(pos),black)])
        errors=np.mean(((rgb[options]-clipped[pos])*gap)**2,axis=(2,3,4))
        gapmask=gap[...,0]>.35
        dark_gap=((goals.max(3)<24)&gapmask).sum((1,2))/np.maximum(gapmask.sum((1,2)),1)
        errors[options==black]+=np.broadcast_to((dark_gap<.65)*250,errors.shape)[options==black]
        backing=options[errors.argmin(0),np.arange(len(pos))]
        base[pos[use]]=backing[use]
        overlay[pos[use]]=atlas[use]
        locked[pos[use]]=True
        structural[pos[use]]=True
    residual=loose&~locked
    native_residual=np.mean((feature(compose(base,overlay))-tf)**2,1)
    drop=residual&(native_residual>240)&((target.max(3)<25).mean((1,2))>.66)
    base[drop]=black
    overlay[drop]=0
    # A plain ground match stands on its own, including when an effect was omitted.
    overlay[good&~structural]=0
    base[good&~structural]=floors.ravel()[matched[good&~structural]]
    # Match all four water families and all phases against the untouched reference.
    # Bank tiles may be partly transparent, so test both native ground colors.
    wf=list(waterframes)
    frames=np.array([v for k in wf for v in waterframes[k]],dtype=np.float32)
    fa=frames[:,:,:,3:]/255
    wids=np.repeat(wf,4)
    water_selected=np.zeros(h*w,np.int16)
    water_error=np.full(h*w,np.inf,np.float32)
    unmodified=feature(target)
    for j in range(9):
        pool_cells=np.flatnonzero((phase==j)&~good)
        backing=[floors[1,j],floors[0,j],black]
        bank=np.concatenate([feature(rgb[b]*(1-fa)+frames[:,:,:,:3]*fa) for b in backing])
        ids=np.tile(wids,len(backing))
        if not len(pool_cells):
            continue
        score=distances(unmodified[pool_cells],bank)/768
        which=score.argmin(1)
        water_selected[pool_cells]=ids[which]
        water_error[pool_cells]=score[np.arange(len(which)),which]
    native_error=np.mean((feature(compose(base,overlay))-tf)**2,1)
    mean=original
    blue=(mean[:,2]-mean[:,1]>5)&(mean[:,2]-mean[:,0]>13)&(mean[:,0]<61)&(mean[:,2]<115)
    seed=((blue & (water_error<155))|(water_error<20))&~waterfall&~structural
    wide=binary_opening(seed.reshape(h,w),structure=np.ones((2,2)))
    labels,_=label(seed.reshape(h,w))
    supported=np.unique(labels[wide]);supported=supported[supported>0]
    seed=((water_error<38)&~waterfall&~structural)|np.isin(labels,supported).ravel()
    pool=seed.reshape(h,w)
    for _ in range(3):
        pool[:,1:-1]|=pool[:,:-2]&pool[:,2:]&waterfall.reshape(h,w)[:,1:-1]
    if path.stem=='5107':
        pool[:8,31:58]=True
    components,_=label(pool)
    sizes=np.bincount(components.ravel());sizes[0]=0
    pool &= sizes[components]>=3
    # Expand by one bank tile only when a water variant independently fits.
    near=pool.copy()
    near[1:]|=pool[:-1];near[:-1]|=pool[1:]
    near[:,1:]|=pool[:,:-1];near[:,:-1]|=pool[:,1:]
    pool |= near & (water_error<125).reshape(h,w) & (water_error+20<native_error).reshape(h,w)&~structural.reshape(h,w)&~waterfall.reshape(h,w)
    family=water_selected.reshape(h,w)//48
    pat=water_selected.reshape(h,w)%48
    components,_=label(pool)
    for component in range(1,int(components.max())+1):
        region=components==component
        local=family[region & (water_error.reshape(h,w)<380)]
        local=local[local>0]
        if not local.size:
            local=np.array([2 if path.stem.startswith('42') else 1])
        majority=np.bincount(local).argmax()
        fallback=(family!=majority)&region
        family[region]=majority
        pat[fallback]=0
        # When omitted waterfall covers the water, carry the surrounding family through.
        pat[region & waterfall.reshape(h,w)]=0
        if path.stem=='5107':
            pat[:8,31:58][region[:8,31:58]]=0
    water=pool.ravel()
    base[water]=floors[1,phase[water]]
    overlay[water]=(family*48+pat).ravel()[water]
    # Clear isolated tiny unmatched islands and avoid single-cell backing flips.
    floors_only=(overlay==0).reshape(h,w)
    empty=(base==black).reshape(h,w)
    yx=((target.max(3)<23).mean((1,2))>.5).reshape(h,w)
    smoothed=median_filter(empty.astype(np.uint8),size=3).astype(bool)
    fix=(floors_only & ~structural.reshape(h,w) & (smoothed!=empty) & (yx==smoothed)).ravel()
    base[fix]=np.where(yx.ravel()[fix],black,floors[1,phase[fix]])
    # Fill the exterior smoothly and keep cap pieces separate for editing.
    dark=((target.max(3)<19).mean((1,2))>.96)&~water&~structural
    base[dark]=black
    overlay[dark]=0
    upper=(overlay>=384)&(((overlay-384)//8>=100)|(((overlay-384)//8>=43)&((overlay-384)//8<=55)))&(np.mean(rgb[overlay].max(3)<23,axis=(1,2))>.60)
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
    if not (out/f'{p.stem}-preview.png').is_file(): continue
    im=Image.open(out/f'{p.stem}-preview.png')
    im.thumbnail((296,233))
    x,y=i%4*300,i//4*260
    sheet.paste(im,(x,y+22))
    d.text((x,y),p.stem,fill='white')
sheet.save(out/'overview.jpg')
