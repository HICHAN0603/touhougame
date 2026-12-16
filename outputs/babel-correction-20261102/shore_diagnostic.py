from inspect_structures import *

def purple(rgb):
    r,g,b=rgb.astype(float).transpose(2,0,1)
    return (r>g*1.16+1)&(b>r*1.12)&(r>8)

shoreids=[];masks=[]
for k,v in tiles.items():
    if k<1382:continue
    if k<1432 and (k-384)%8<4:continue
    m=purple(v[:,:,:3])&(v[:,:,3]>127)
    if 10<m.sum()<1010:
        shoreids.append(k);masks.append(m)
masks=np.array(masks)

if __name__=='__main__':
    print('candidates',len(shoreids),shoreids,flush=True)
    matches=[]
    for record in records:
        n=record['reference'];im=np.array(Image.open(f'MapSnapshots/{n}.png').convert('RGB'))
        h,w=im.shape[0]//32,im.shape[1]//32
        local=[]
        for y in range(h):
            for x in range(w):
                target=im[y*32:y*32+32,x*32:x*32+32]
                m=purple(target)
                if not 20<m.sum()<1000:continue
                ds=(masks!=m).mean((1,2));best=ds.min()
                if best<.06:local.append((n,x,y,float(best),shoreids[ds.argmin()]))
        matches+=local;print(n,len(local),flush=True)
    (OUT/'shore-locations.json').write_text(json.dumps(matches))
    sample=matches[::max(1,len(matches)//200)]
    out=Image.new('RGB',(800,80*((len(sample)+9)//10)),(50,60,70));d=ImageDraw.Draw(out)
    for i,(n,x,y,e,k) in enumerate(sample):
        source=Image.open(f'MapSnapshots/{n}.png').crop((x*32,y*32,x*32+32,y*32+32))
        xx=i%10*80;yy=i//10*80
        out.paste(source,(xx,yy+16));out.paste(Image.fromarray(tiles[k]),(xx+40,yy+16),Image.fromarray(tiles[k]))
        d.text((xx,yy),f'{n} {x},{y}',fill='white');d.text((xx,yy+50),f'{k} {e:.3f}',fill='yellow')
    out.save(OUT/'shore-mask-match.png')
