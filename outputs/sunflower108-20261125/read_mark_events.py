from work import *
from collections import Counter
import importlib.util
root=Path(r'E:\Google Download\dfhxml\dfhxml')
spec=importlib.util.spec_from_file_location('srb_reader',root/'render_map_objects.py')
module=importlib.util.module_from_spec(spec);sys.modules[spec.name]=module
# Reuse the compatible reader and its import dependencies from the source renderer.
sys.path.insert(0,str(root));sys.modules.pop('render_maps',None)
spec.loader.exec_module(module)
for n in nums:
 w,h,g=groups(n)
 blocks,events=module.read_script(R/'asset/Data/map'/f'{n}.srb',w,h)
 mark=np.frombuffer((R/'asset/Data/map'/f'{n}.MAP').read_bytes(),np.uint8,count=w*h,offset=12).reshape(h,w)
 print(n, 'marked coords',[(int(x),int(y)) for y,x in zip(*np.where(mark==128))], 'event count',len(events),'on marks',[(e.x,e.y,e.height_group) for e in events if mark[e.y,e.x]==128])
