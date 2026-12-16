import sys,re,copy
from pathlib import Path
sys.path.insert(0,'outputs/map-restore-20261026')
from rxmarshal import *
path=Path('Data/Map250.rxdata')
ev=load(path).attrs['@events']
pages=ev[4].attrs['@pages']
a,b,*rest=[p.attrs['@list'] for p in pages]
if __name__=='__main__':
 for j,e in ev.items():
  d=e.attrs;print(j,d['@name'].decode(),d['@x'],d['@y'],[(p.attrs['@condition'].attrs['@variable_value'],plain(p.attrs['@graphic'].attrs['@character_name'])) for p in d['@pages']])
 for l in [a,b]:
  for i,x in enumerate(plain(l)):
   c=x['@code'];v=x['@parameters']
   if c in [401,509]:continue
   if c==209:v=[v[0],[(m['@code'],*m['@parameters']) for m in v[1]['@list']]]
   if c==101:v=v[0].split('name')[-1]+' '+l[i+1].attrs['@parameters'][0].decode()[:6]
   print(i,c,v)

