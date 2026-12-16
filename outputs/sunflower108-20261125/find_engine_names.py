from work import *
import re
p=R/'Engine_debug.dll'
b=p.read_bytes()
items=set(re.findall(rb'[ -~]{5,}',b))
for x in sorted(items):
 if len(x)<180 and re.search(rb'(CMap|MapChip|CheckMove|Collision|Passage|CanMove|HitCheck|MoveCheck)',x,re.I):
  print(x.decode())
