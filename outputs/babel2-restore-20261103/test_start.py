from common import *
import argparse
p=argparse.ArgumentParser();p.add_argument('reference',nargs='?');p.add_argument('--restore',action='store_true');args=p.parse_args()
path=Path('Data/System.rxdata');original=(OUT/'backup/System.rxdata').read_bytes();old=Reader(original).read();current=load(path)
for k,v in old.attrs.items():
    if k not in ['@start_map_id','@start_x','@start_y']:assert current.attrs[k]==v,k
if args.restore:
    path.write_bytes(original);assert path.read_bytes()==original;print('Original start restored',old.attrs['@start_map_id'],old.attrs['@start_x'],old.attrs['@start_y'])
else:
    point=next(x for x in json.loads((OUT/'test-points.json').read_text()) if x['reference']==args.reference)
    for key,val in [('@start_map_id',point['map_id']),('@start_x',point['x']),('@start_y',point['y'])]:old.attrs[key]=val
    path.write_bytes(dump(old));print(json.dumps(point))
