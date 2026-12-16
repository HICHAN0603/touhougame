from common import *
from scipy.ndimage import uniform_filter

ids=[k for k,v in TILES.items() if k>=1056 and np.all(v[:,:,3]>=254)]
images=np.array([TILES[k][:,:,:3] for k in ids])
def hp(a):
    a=a.astype(float)
    return a-uniform_filter(a,size=(1,9,9,1),mode='reflect')
features=hp(images).reshape(len(ids),-1);norms=np.linalg.norm(features,axis=1)
results=[];samples=[]
for n in NAMES:
    a=np.load(OUT/f'{n}-map.npy');ref,blood,_=prepare_ref(n);h,w=blood.shape;cells=ref.reshape(h,32,w,32,3).transpose(0,2,1,3,4).reshape(-1,32,32,3)
    targetfeat=hp(cells).reshape(h*w,-1);tn=np.linalg.norm(targetfeat,axis=1)
    corr=targetfeat@features.T/np.maximum(tn[:,None]*norms[None,:],.001)
    best=corr.argmax(1);confidence=corr[np.arange(h*w),best];changes=[]
    for index in np.flatnonzero(confidence>.94):
        y,x=divmod(int(index),w);target=cells[index];tid=ids[best[index]]
        if blood[y,x] or bloodmask(target).mean()>.001:continue
        old=a[:,y,x].copy();oldimage=cell(old,True);error=float(np.abs(oldimage.astype(float)-target).mean())
        if error<3:continue
        # A complete native opaque roof remains a complete roof; effects cannot replace its body with wall fragments.
        if PR[tid]==0:new=[tid,0,0]
        else:new=[913,tid,0]
        a[:,y,x]=new;changes.append(dict(x=x,y=y,source=tid,correlation=float(confidence[index]),old=old.tolist(),new=new))
        if len(samples)<100:samples.append((n,x,y,Image.fromarray(target),Image.fromarray(oldimage),Image.fromarray(cell(new,True))))
    np.save(OUT/f'{n}-map.npy',a);Image.fromarray(render(a)).save(OUT/f'{n}-draft.png');results.append(dict(reference=n,changes=changes))
    print(n,'roof structure restored',len(changes),flush=True)
(OUT/'roof-structure.json').write_text(json.dumps(results,indent=2))
if samples:
    im=Image.new('RGB',(960,100*((len(samples)+9)//10)),(40,50,60));d=ImageDraw.Draw(im)
    for i,(n,x,y,target,old,new) in enumerate(samples):
        xx=i%10*96;yy=i//10*100;im.paste(target,(xx,yy+20));im.paste(old,(xx+32,yy+20));im.paste(new,(xx+64,yy+20));d.text((xx,yy),f'{n} {x},{y}',fill='white');d.text((xx,yy+55),'REF / OLD / NEW',fill='white')
    im.save(OUT/'roof-structure-review.png')
