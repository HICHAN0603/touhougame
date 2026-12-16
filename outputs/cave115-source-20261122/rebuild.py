from convert import *
from rocks import events_for,parts
from functools import lru_cache
import json, struct
from PIL import ImageDraw
from render_maps import compose as source_compose

alpha=lambda x:x[:,:,3:].astype(np.float32)/255
def over(base,t):
    f=alpha(t)
    return base*(1-f)+t[:,:,:3]*f

offset={95:353,96:577,97:801,98:1025,99:1249}
canonical={95:95,96:96,97:97,98:98,99:99,112:95,113:96,114:97,115:98,
           124:95,125:96,126:97,128:99,129:98}
numbers=(4098,4099,4201,4202,4203,4204,4205,4206,5102,5104,5107,5108,5201,5202,5203,5204)
priorities=np.frombuffer(ts.attrs['@priorities'].data[20:],'<i2')
configured=len(priorities)
priorities=np.pad(priorities,(0,max(tiles)+1-configured))
passages=np.frombuffer(ts.attrs['@passages'].data[20:],'<i2')
black=next(k for k,a in tiles.items() if np.all(a==[11,10,11,255]))
floor=set([384+y*8+x for y in range(3) for x in range(6)])
@lru_cache(None)
def conventional(c,t,code):
    a=raw(c,t,code)
    if a is None or not a[:,:,3].any():return None
    direct=t+offset[c]
    if direct in tiles and key(a)==key(tiles[direct]):
        return direct
    return lookup.get(key(a))

@lru_cache(None)
def water(c,t,code,b):
    a=raw(canonical[c],t,code)
    slot={0:3,1:4,3:1,4:2}[t]
    dst=over(tiles[b][:,:,:3],a)
    opts=[k for k in tiles if k//48==slot]
    return min(opts,key=lambda k:float(np.mean((over(np.zeros((32,32,3)),tiles[k])-dst)**2)))

def render(layers):
    _,h,w=layers.shape
    result=np.zeros((h,w,32,32,3),np.uint8)
    atlas=np.zeros((len(priorities),32,32,4),np.uint8)
    for k,t in tiles.items():
        if k<len(atlas):atlas[k]=t
    for priority in sorted(np.unique(priorities[layers])):
        for layer in layers:
            ids=np.where(priorities[layer]==priority,layer,0)
            t=atlas[ids]
            a=t[...,3:].astype(np.int32)
            result=((result*(255-a)+t[...,:3]*a+127)//255).astype(np.uint8)
    return Image.fromarray(result.transpose(0,2,1,3,4).reshape(h*32,w*32,3))

for n in (tuple(map(int,sys.argv[1:])) or numbers):
    w,h,_,_,_=read_map(ASSETS/'game/map'/f'{n}.MAP')
    cells=collections.defaultdict(list)
    unmatched=collections.Counter()
    skipped=collections.Counter()
    source=[]
    rock_count=0
    stamps={1:[(141,0,32)],2:[(227,27,-21),(241,256,51)],
            3:[(252,10,12),(265,256,23)],4:[(153,0,6)],5:[(169,0,14)],
            6:[(179,6,2)],7:[(188,2,-1)],8:[(196,12,-21)],
            9:[(205,2,-23)],10:[(216,-10,-11)]}
    for x,y,z,j,c,t,code in rows(n):
        meta=read_chip(c)[1][t]
        img=raw(c,t,code)
        if img is None or not img[:,:,3].any():continue
        if c not in canonical or (canonical[c]==95 and t==2):
            skipped[(c,t)]+=1
            continue
        order=draw_priority(meta,z,j,y*32)
        k=conventional(canonical[c],t,code) if t>=31 else None
        if k is None and t not in (0,1,3,4):
            unmatched[(c,t)]+=1
            continue
        if k is not None and 106<=(k-384)//8<=122:
            skipped[(c,t)]+=1
            continue
        source.append((order,x*32,y*32,Image.fromarray(img),0))
        cells[y,x].append((order,z,j,c,t,code,k))
    for name,command,item in events_for(n):
        priority,ox,oy,sprite,_=command
        specs=stamps[int(name[-3:])]
        obj_z=item['tile'][2]
        raw_alpha=np.asarray(sprite.getchannel('A'))
        source.append(command)
        rock_count+=1
        # Every segment uses one translation throughout. Clip against the SRB frame.
        for top,dx,dy in specs:
            _,_,ids=parts[top]
            sx=(ox+dx+16)//32
            sy=(oy+dy+16)//32
            for k in ids:
                ay,ax=divmod(k-384,8)
                rx,ry=ax*32+dx,(ay-top)*32+dy
                x,y=int(sx+ax),int(sy+ay-top)
                if not (0<=x<w and 0<=y<h):continue
                piece=np.zeros((32,32),bool)
                a,b=max(0,rx),min(sprite.width,rx+32)
                c,d=max(0,ry),min(sprite.height,ry+32)
                if a<b and c<d:piece[c-ry:d-ry,a-rx:b-rx]=raw_alpha[c:d,a:b]>30
                solid=tiles[k][:,:,3]>30
                if (piece&solid).sum()<max(5,solid.sum()*.26):continue
                cells[y,x].append((priority,obj_z,3,0,0,0,k))
    result=np.zeros((3,h,w),'<i2')
    overflow=0
    water_count=0
    for (y,x),entries in cells.items():
        entries.sort(key=lambda a:-a[0])
        b=black
        upper=[]
        target=np.zeros((32,32,3),np.float32)
        for order,z,j,c,t,code,k in entries:
            target=over(target,tiles[k] if c==0 else raw(canonical[c],t,code))
            if k is None:
                b=water(c,t,code,b)
                upper=[u for u in upper if not np.all(tiles[b][:,:,3]==255)]
            elif k in floor:
                b=k
                upper=[]
            elif np.all(tiles[k][:,:,3]==255):
                if z==j==0 or (k==black and j!=3):
                    b=k
                    upper=[]
                else:
                    upper=[(z,k)]
            else:
                upper.append((z,k))
        if len(upper)>2:
            overflow+=1
            # Compare each ordered pair against the exact original cell composite.
            import itertools
            def loss(pair):
                value=over(over(tiles[b][:,:,:3],tiles[pair[0][1]]),tiles[pair[1][1]])
                return np.mean((value-target)**2)
            upper=list(min(itertools.combinations(upper,2),key=loss))
        result[0,y,x]=b
        water_count+=int(0<b<384)
        if len(upper)==2:result[1:,y,x]=[k for z,k in upper]
        elif upper:
            z,k=upper[0]
            result[2 if z==2 else 1,y,x]=k
    assert not unmatched,unmatched
    assert not ((result[1:]>=48)&(result[1:]<384)).any()
    assert set(np.unique(result))<=(tiles.keys()|{0})
    assert all(k<len(priorities) for k in np.unique(result))
    np.save(O/f'{n}.npy',result)
    rendered=render(result)
    rendered.save(O/f'{n}-preview.png')
    baseline=source_compose(w,h,source,collections.Counter())
    err=np.abs(np.array(baseline,dtype=np.int16)-np.array(rendered,dtype=np.int16))
    print(n,'dimensions',w,h,'water',water_count,'layers',np.count_nonzero(result,axis=(1,2)), 'overflow',overflow,'MAE',err.mean(), 'different large', (err.max(2)>20).mean(), 'skipped',sum(skipped.values()),'SRB rocks',rock_count)
    comparison=Image.new('RGB',(1412,672),(26,28,31))
    draw=ImageDraw.Draw(comparison)
    for i,(label,im) in enumerate((('SOURCE TERRAIN',baseline),('RPG MAKER XP - TILESET 115',rendered))):
        im.thumbnail((700,642))
        draw.text((i*712+8,8),f'{n}  {label}',fill='white')
        comparison.paste(im,(i*712,27))
    comparison.save(O/f'{n}-comparison.jpg',quality=94)
    frames=[]
    for layer in range(3):
        view=np.zeros_like(result)
        view[layer]=result[layer]
        im=render(view);im.thumbnail((430,420))
        frames.append(im)
    sheet=Image.new('RGB',(1300,440),(29,30,34));draw=ImageDraw.Draw(sheet)
    for i,im in enumerate(frames):
        draw.text((i*433+8,7),f'{n}  LAYER {i+1}',fill='white')
        sheet.paste(im,(i*433,21))
    sheet.save(O/f'{n}-layers.jpg',quality=93)
    audio=lambda volume:Obj('RPG::AudioFile',{'@name':b'','@volume':volume,'@pitch':100})
    obj=Obj('RPG::Map',{'@tileset_id':115,'@width':w,'@height':h,'@autoplay_bgm':False,'@bgm':audio(100),'@autoplay_bgs':False,'@bgs':audio(80),'@encounter_list':[],'@encounter_step':30,'@data':User('Table',struct.pack('<5I',3,w,h,3,w*h*3)+result.tobytes()),'@events':{}})
    data=dump(obj)
    assert Reader(data).read()==obj
    (O/f'{n}.rxdata').write_bytes(data)
    print('new atlas tiles without database metadata',int((result>=configured).sum()))

