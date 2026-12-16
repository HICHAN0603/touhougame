from work import *
import rebuild
from scipy.signal import fftconvolve
import numpy as np
for n,mid in zip(nums,range(608,612)):
 w,h,g=groups(n)
 by=[[] for _ in range(w*h)]
 for z,group in enumerate(g):
  for l,plane in enumerate(group):
   for i,(c,t,p) in enumerate(plane):
    if c!=65535 and t!=255 and rebuild.decode(c,t,p)[0]:by[i].append((rebuild.order(c,t,z,l,i//w),z,l,c,t,p))
 original=np.array([rebuild.layers(tuple(x[1:] for x in sorted(v,key=lambda x:-x[0]))) for v in by],'<i2').T.reshape(3,h,w)
 m=load(Path(f'Data/Map{mid:03}.rxdata'))
 a=np.frombuffer(m.attrs['@data'].data[20:],'<i2').reshape(3,m.attrs['@height'],m.attrs['@width'])
 av=(original[1]>=384).astype(float);bv=(a[1]>=384).astype(float)
 from scipy.signal import correlate2d
 scores=fftconvolve(av,bv[::-1,::-1],mode='full')+fftconvolve(1-av,(1-bv)[::-1,::-1],mode='full')
 y,x=np.unravel_index(scores.argmax(),scores.shape);y-=bv.shape[0]-1;x-=bv.shape[1]-1
 print(n,mid,a.shape,(y,x),scores.max()/bv.size)
 if y>=0 and x>=0 and y+a.shape[1]<=h and x+a.shape[2]<=w:print('equal',np.mean(a==original[:,y:y+a.shape[1],x:x+a.shape[2]]))
