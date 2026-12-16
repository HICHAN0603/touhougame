from pathlib import Path
import json,hashlib
p=Path(__file__).resolve().parent
old=p.parent/'forest-restore-20261026'
src=(old/'restore_forest.py').read_text(encoding='utf-8').replace('[101]','[112]')
src=src.replace('    return tiles', '''    # Cyan cells and Japanese lettering are authoring notes, never map tiles.
    return {k:v for k,v in tiles.items() if not np.any(np.all(v[:,:,:3]==[34,138,156],axis=2)&(v[:,:,3]>0))}''')
(p/'restore_forest.py').write_text(src,encoding='utf-8')
names=[x.stem for x in sorted(Path('MapSnapshots').glob('*.png')) if x.stem.isdigit() and 7002<=int(x.stem)<=7057]
s=(old/'refine_forest.py').read_text(encoding='utf-8')
s=s.replace("['5151','5152','5154','5156','5158','5159','5162']",repr(names))
s=s.replace("z=np.load(OUT/'matches.npz');matches={bytes(k).ljust(3072,b'\\x00'):v.tolist() for k,v in zip(z['keys'],z['values'])}","matches={v.tobytes():[k,0,0] for k,v in opaque.items() if v.tobytes() in unique}")
s=s.replace("comps=np.array(comps);combos=np.array(combos)","""comps=np.array(comps);combos=np.array(combos)
    # placeholder""").replace('    # placeholder','')
# Exact two-layer matches precede the nearest-candidate pass.
s=s.replace("print('pending',", "print('pending',")
s=s.replace("pending=[(k,v) for k,v in unique.items() if k not in matches]", """for ci,rr in enumerate(comps):
    key=rr.tobytes()
    if key in unique and key not in matches:matches[key]=combos[ci].tolist()
pending=[(k,v) for k,v in unique.items() if k not in matches]""")
(p/'build_babel.py').write_text(s,encoding='utf-8')
paths=[Path('Data/Tilesets.rxdata')]+list(Path('Graphics/Tilesets').glob('*'))+list(Path('Graphics/Autotiles').glob('*'))
(p/'tileset-before.json').write_text(json.dumps({str(x):hashlib.sha256(x.read_bytes()).hexdigest() for x in paths if x.is_file()},ensure_ascii=False,indent=2),encoding='utf-8')
(p/'names.json').write_text(json.dumps(names))
print('prepared',len(names),'maps',flush=True)
