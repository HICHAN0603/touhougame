from pathlib import Path
from datetime import datetime
import sys,copy,json,hashlib
sys.path.insert(0,str(Path(__file__).resolve().parent.parent/'map-restore-20261026'))
from rxmarshal import load,dump,Reader

out=Path(__file__).resolve().parent
path=Path('Data/Animations.rxdata');original_bytes=path.read_bytes();animations=load(path)
a,b=animations[1886],animations[1887]
assert a.attrs['@frame_max']==24 and b.attrs['@frame_max']==16
for field in ['@animation_name','@animation_hue','@position']:assert a.attrs[field]==b.attrs[field]
merged=copy.deepcopy(a)
merged.attrs['@id']=1888
merged.attrs['@name']='1886+1887（无音效）'.encode('utf-8')
merged.attrs['@frame_max']=40
merged.attrs['@frames']=copy.deepcopy(a.attrs['@frames'][:24]+b.attrs['@frames'][:16])
timings=[]
for source,offset,count in [(a,0,24),(b,24,16)]:
    for timing in source.attrs['@timings']:
        if timing.attrs['@frame']>=count or timing.attrs['@flash_scope']==0:continue
        t=copy.deepcopy(timing);t.attrs['@frame']+=offset
        t.attrs['@se'].attrs['@name']=b''
        t.attrs['@se'].attrs['@volume']=0
        timings.append(t)
merged.attrs['@timings']=timings
before=[dump(x) for x in animations]
animations[1888]=merged
new=dump(animations);check=Reader(new).read()
assert len(check)==len(animations)
for i,item in enumerate(check):
    if i!=1888:assert dump(item)==before[i],f'Unrelated animation changed: {i}'
assert check[1888].attrs['@frame_max']==40
assert dump(check[1888].attrs['@frames'][:24])==dump(a.attrs['@frames'])
assert dump(check[1888].attrs['@frames'][24:])==dump(b.attrs['@frames'])
assert all(not t.attrs['@se'].attrs['@name'] for t in check[1888].attrs['@timings'])
backup=out/('Animations.before-'+datetime.now().strftime('%Y%m%d-%H%M%S-%f')+'.rxdata')
backup.write_bytes(original_bytes)
assert path.read_bytes()==original_bytes,'Animation database changed during preparation'
path.write_bytes(new)
assert path.read_bytes()==new
report={'target':1888,'frame_count':40,'first_segment':[1886,24],'second_segment':[1887,16],
        'sound_effects':0,'retained_flash_timings':len(timings),'other_animations_unchanged':True,
        'backup':str(backup),'sha256':hashlib.sha256(new).hexdigest()}
(out/'report.json').write_text(json.dumps(report,ensure_ascii=False,indent=2),encoding='utf-8')
print(json.dumps(report,ensure_ascii=False,indent=2))
