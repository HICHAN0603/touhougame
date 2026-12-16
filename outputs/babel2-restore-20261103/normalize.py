from common import *
stats=[];patches=[]
for n in NAMES:
    a=np.load(OUT/f'{n}-map.npy');ref,blood,lines=prepare_ref(n);h,w=blood.shape;filled=0;void=0
    for y in range(h):
        for x in range(w):
            target=ref[y*32:y*32+32,x*32:x*32+32]
            if np.all(target==[128,0,0]):
                if not np.array_equal(a[:,y,x],[464,0,0]):filled+=1
                a[:,y,x]=[464,0,0]
            elif np.max(target)<55 and np.std(target.astype(float),axis=(0,1)).max()<.1:
                a[:,y,x]=[913,0,0];void+=1
    np.save(OUT/f'{n}-blood.npy',blood);np.save(OUT/f'{n}-line-removal.npy',lines);np.save(OUT/f'{n}-map.npy',a)
    Image.fromarray(render(a)).save(OUT/f'{n}-draft.png')
    current=render(a,True);ds=np.abs(current.astype(float)-ref).reshape(h,32,w,32,3).mean((1,3,4))
    # Outside background uses the existing uniform blocked native tile, never textured substitutes.
    for y in range(h):
        for x in range(w):
            if np.all(a[:,y,x]==[913,0,0]) or blood[y,x]:ds[y,x]=0
    selected=[]
    for ix in np.argsort(ds.ravel())[::-1]:
        y,x=np.unravel_index(ix,ds.shape);e=float(ds[y,x])
        if e<5 or len(selected)>=5:break
        if any(abs(x-p[0])<5 and abs(y-p[1])<5 for p in selected):continue
        selected.append((int(x),int(y)))
        box=(max(0,x-2)*32,max(0,y-2)*32,min(w,x+4)*32,min(h,y+4)*32)
        patches.append((n,int(x),int(y),e,Image.fromarray(ref).crop(box),Image.fromarray(render(a)).crop(box)))
    stats.append(dict(reference=n,blood=int(blood.sum()),line_cells=int(lines.sum()),newly_filled=filled,void_cells=void,review=[dict(x=x,y=y,error=float(ds[y,x])) for x,y in selected]))
    print(n,'blood',blood.sum(),'line cells',lines.sum(),'normalized',filled,'void',void,flush=True)
canvas=Image.new('RGB',(1536,220*((len(patches)+3)//4)),(40,50,60));d=ImageDraw.Draw(canvas)
for i,(n,x,y,e,ref,cur) in enumerate(patches):
    xx=i%4*384;yy=i//4*220;canvas.paste(ref,(xx,yy+24));canvas.paste(cur,(xx+192,yy+24));d.text((xx,yy),f'{n} {x},{y} {e:.1f} REF / DRAFT',fill='white')
canvas.save(OUT/'review.png')
for i,y in enumerate(range(0,canvas.height,1320)):canvas.crop((0,y,canvas.width,min(y+1320,canvas.height))).save(OUT/f'review-{i}.png')
(OUT/'normalization.json').write_text(json.dumps(stats,indent=2))
