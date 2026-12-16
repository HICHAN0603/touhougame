from work import *
import re,struct
p=src.pe; data=p.__data__;base=p.OPTIONAL_HEADER.ImageBase
for m in re.finditer(rb'(?i)chip|CMapChara|CMapData',data):
 x=m.start()
 if 0x100000<x<0x125000:
  limit=data[x-24:x+25]
  if all(b==0 or 32<=b<=127 for b in limit[22:35]):
   va=base+p.get_rva_from_offset(x)
   print(hex(va),repr(limit))
