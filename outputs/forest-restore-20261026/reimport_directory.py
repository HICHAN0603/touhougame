from pathlib import Path
from datetime import datetime,timezone,timedelta
import sys,json,hashlib,copy
sys.path.insert(0,str(Path(__file__).resolve().parent.parent/'map-restore-20261026'))
from rxmarshal import load,dump,Obj,Reader,plain

out=Path(__file__).resolve().parent
report=json.loads((out/'report.json').read_text(encoding='utf-8'))
path=Path('Data/MapInfos.rxdata');raw=path.read_bytes();infos=load(path);original=copy.deepcopy(infos)
files=[Path('Data/Tilesets.rxdata')]+list(Path('Data').glob('Map[0-9]*.rxdata'))
hashes={p:hashlib.sha256(p.read_bytes()).hexdigest() for p in files}
order=max(i.attrs['@order'] for i in infos.values())
added=[]
for record in report['maps']:
    mid=record['map_id'];ref=record['reference'];mp=Path(f'Data/Map{mid:03}.rxdata')
    assert mp.exists() and hashes[mp]==record['sha256'],f'Map {mid} differs from the saved version'
    m=load(mp)
    assert m.attrs['@tileset_id']==101 and not m.attrs['@events']
    if mid in infos:
        assert infos[mid].attrs['@name']==f'魔法森林-{ref}（还原）'.encode(),f'Map {mid} belongs to another map'
        continue
    order+=1
    infos[mid]=Obj('RPG::MapInfo',{'@name':f'魔法森林-{ref}（还原）'.encode(),'@parent_id':0,
        '@order':order,'@expanded':False,'@scroll_x':0,'@scroll_y':0})
    added.append(mid)
new=dump(infos);check=Reader(new).read()
for mid,entry in original.items():assert plain(check[mid])==plain(entry)
stamp=datetime.now(timezone(timedelta(hours=8))).strftime('%Y%m%d-%H%M%S-%f')
backup=out/'backup'/f'MapInfos.before-reimport-{stamp}.rxdata'
backup.write_bytes(raw)
path.write_bytes(new)
assert plain(load(path))==plain(infos)
for p,h in hashes.items():assert hashlib.sha256(p.read_bytes()).hexdigest()==h,p
result={'restored_directory_entries':added,'map_files_unchanged':True,'tilesets_unchanged':True,'backup':str(backup)}
(out/f'reimport-{stamp}.json').write_text(json.dumps(result,ensure_ascii=False,indent=2),encoding='utf-8')
print(json.dumps(result,ensure_ascii=False,indent=2))
