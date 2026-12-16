from work import *
f=out/'before-logic-transfer'
old=load(f/'Tilesets.rxdata')[108]
live=load(Path('Data/Tilesets.rxdata'))[108]
diff=set()
for field in ('@passages','@priorities'):
 a,b=(np.frombuffer(x.attrs[field].data[20:],'<i2') for x in (old,live))
 diff.update(np.where(a!=b)[0])
for mid in (387,388,608,609,610,611):
 p=Path(f'Data/Map{mid:03}.rxdata'); m=load(p)
 a=np.frombuffer(m.attrs['@data'].data[20:],'<i2')
 if mid<600:
  print(mid,'changed property references',int(np.isin(a,list(diff)).sum()))
  continue
 before=load(f/p.name)
 assert all(v==m.attrs[k] for k,v in before.attrs.items() if k!='@data')
 b=np.frombuffer(before.attrs['@data'].data[20:],'<i2')
 assert len(a)==len(b)
 assert all(key(tiles[int(i)])==key(tiles[int(j)]) for i,j in zip(a[a!=b],b[a!=b]))
 print(mid,'same-image substitutions',int((a!=b).sum()))
