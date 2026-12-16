from pathlib import Path
import hashlib,json
p=Path(__file__).resolve().parent;old=p.parent/'forest-restore-20261026'
(p/'restore_forest.py').write_text((old/'restore_forest.py').read_text(encoding='utf-8'),encoding='utf-8')
s=(old/'refine_forest.py').read_text(encoding='utf-8')
s=s.replace('tiles=atlas();refs={};unique={}', 'tiles={k:v for k,v in atlas().items() if k<784};refs={};unique={}')
s=s.replace("['5151','5152','5154','5156','5158','5159','5162']","['5160','5161','5153']")
s=s.replace("np.load(OUT/'matches.npz')", "np.load(OUT.parent/'forest-restore-20261026'/'polished.npz')")
s=s.replace("im=np.array(Image.open(f'MapSnapshots/{n}.png').convert('RGB'));h,w=im.shape[0]//32,im.shape[1]//32", """im=np.array(Image.open(f'MapSnapshots/{n}.png').convert('RGB'));h,w=im.shape[0]//32,im.shape[1]//32
    from scipy.ndimage import label,binary_dilation
    r,g,b=im.astype(np.int16).transpose(2,0,1)
    water=(b>r+35)&(g>r+25)&(g>90)&(b>120)&(b-g<70)
    lab,num=label(water);sizes=np.bincount(lab.ravel());large=np.flatnonzero(sizes>500);large=large[large!=0]
    water=binary_dilation(np.isin(lab,large),iterations=2)
    np.save(OUT/f'{n}-water-mask.npy',water)
    grass=np.tile(tiles[48][:,:,:3],(h,w,1));im[water]=grass[water]
    print(n,'water pixels replaced',int(water.sum()),flush=True)""")
(p/'build_three.py').write_text(s,encoding='utf-8')
paths=[Path('Data/Tilesets.rxdata')]+list(Path('Graphics/Tilesets').glob('*'))+list(Path('Graphics/Autotiles').glob('*'))
(p/'tileset-before.json').write_text(json.dumps({str(x):hashlib.sha256(x.read_bytes()).hexdigest() for x in paths if x.is_file()},ensure_ascii=False,indent=2),encoding='utf-8')
