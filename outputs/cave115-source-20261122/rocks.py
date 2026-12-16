from convert import *
from render_map_objects import read_script,OBJECT_LOAD,sprite_command
from scipy.ndimage import label,find_objects,gaussian_filter
from scipy.signal import fftconvolve
import re,math
mask=(s[:,:,3]>90)&~np.all(s[:,:,:3]==[43,103,113],2)
cc,_=label(mask,structure=np.ones((3,3)))
parts={}
for i,box in enumerate(find_objects(cc),1):
    if box[0].start<140*32 or (cc[box]==i).sum()<1000:continue
    top=box[0].start//32;bottom=(box[0].stop+31)//32
    # Limit rows to the component to avoid pulling neighboring stamps through.
    whole=(slice(top*32,bottom*32),slice(0,256))
    ids=[]
    for y in range(top,bottom):
        for x in range(8):
            k=384+y*8+x
            if k in tiles and (cc[y*32:y*32+32,x*32:x*32+32]==i).sum()>16:ids.append(k)
    parts[top]=(s[whole],cc[whole]==i,ids)

def events_for(n):
    map_path=ASSETS/'game/map'/f'{n}.MAP'
    w,h,*_=read_map(map_path)
    code,events=read_script(map_path.with_suffix('.srb'),w,h)
    for e in events:
        for i in e.scripts:
            if not 0<=i<len(code):continue
            m=OBJECT_LOAD.search(code[i])
            if not m:continue
            try:cmd,item=sprite_command(e,m,code[i][m.end():])
            except (OSError,ValueError):continue
            name=Path(item['source']).stem
            # The cave's numbered rock objects. All other sprites are effects or props.
            if re.fullmatch(r'OB[^0-9]+00[1-9]|OB[^0-9]+010',name):
                yield name,cmd,item
            break

def match_sprite(im):
    image=np.asarray(im).astype(np.float32)
    v=image[:,:,:3].mean(2)*image[:,:,3]/255
    v=v-gaussian_filter(v,2)
    options=[]
    for top,(art,mask,ids) in parts.items():
        a=art[:,:,:3].astype(np.float32).mean(2)*art[:,:,3]/255
        a=a-gaussian_filter(a,2)
        mask=mask & (art[:,:,3]>240) & (np.abs(a)>.35)
        kernel=a*mask
        cross=fftconvolve(v,kernel[::-1,::-1],mode='full')
        power=fftconvolve(v*v,mask[::-1,::-1].astype(np.float32),mode='full')
        norm=cross/np.sqrt(np.maximum(1,power)*np.sum(kernel**2))
        iy,ix=np.unravel_index(norm.argmax(),norm.shape)
        y,x=iy-(len(kernel)-1),ix-(kernel.shape[1]-1)
        options.append((float(norm[iy,ix]),top,int(x),int(y),ids))
    return sorted(options,reverse=True,key=lambda a:a[0])

if __name__=='__main__':
    seen=set()
    for n in (4098,4099):
        for name,cmd,item in events_for(n):
            src=(name,tuple(item['frame_size']))
            if src in seen:continue
            seen.add(src)
            print(src,[(round(c,3),t,x,y) for c,t,x,y,_ in match_sprite(cmd[3])[:5]])
