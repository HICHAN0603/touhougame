from pathlib import Path
import sys,json
import numpy as np
from PIL import Image
from scipy.ndimage import label,find_objects,binary_dilation
sys.path.insert(0,str(Path(__file__).parent.resolve()))
sys.path.insert(0,str(Path('outputs/babel-stairs-layers-20261102').resolve()))
from inspect_stairs import cell,render
OUT=Path(__file__).parent
def purple(a):
    r,g,b=a.astype(float).transpose(2,0,1)
    return (r>g*1.16+1)&(b>r*1.12)&(r>8)

# finish.py is idempotent over its saved proposals; now remove isolated cursor-like fragments in water.
options=[[k,s,0] for k in [1537,1538,1545,1546] for s in [0,608]]
rr=np.array([cell(ids) for ids in options]);results=[]
for path in sorted(OUT.glob('Map*-map.npy')):
    mid=int(path.name[3:6]);a=np.load(path);image=render(a);pm=purple(image);components,num=label(~pm);slices=find_objects(components);fixes=[];changed=set()
    for k,sl in enumerate(slices,1):
        if sl is None:continue
        ys,xs=sl;hh,ww=ys.stop-ys.start,xs.stop-xs.start
        if hh>20 or ww>20 or hh<2 or ww<2:continue
        component=components[sl]==k;area=int(component.sum())
        if not 2<=area<=100:continue
        y0=max(0,ys.start-4);y1=min(pm.shape[0],ys.stop+4);x0=max(0,xs.start-4);x1=min(pm.shape[1],xs.stop+4)
        local=(components[y0:y1,x0:x1]==k);ring=binary_dilation(local,iterations=3)&~local
        if not np.all(pm[y0:y1,x0:x1][ring]):continue
        for y in range(ys.start//32,(ys.stop-1)//32+1):
            for x in range(xs.start//32,(xs.stop-1)//32+1):
                if (x,y) in changed:continue
                target=image[y*32:y*32+32,x*32:x*32+32];mask=purple(target)
                if mask.mean()<.90:continue
                ds=np.abs(rr.astype(float)-target)[:,mask].mean((1,2));best=int(ds.argmin())
                # Preserve the native shore gradient; its tiny transparent corner needs water below it.
                if 1399 in a[:,y,x]:a[:,y,x]=[options[best][0],1399,608]
                else:a[:,y,x]=options[best]
                changed.add((x,y));fixes.append(dict(x=x,y=y,isolated_pixels=area))
    np.save(path,a);Image.fromarray(render(a)).save(OUT/f'Map{mid:03}-proposed.png')
    results.append(dict(map_id=mid,fixes=fixes))
    if fixes:print(mid,len(fixes),'water artifact cells',flush=True)
(OUT/'water-cleanup.json').write_text(json.dumps(results,indent=2))
