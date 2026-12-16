from work import *
i=load(Path('Data/MapInfos.rxdata'));print(plain(i[197]), max(i))
print([(k,int(pr[k])) for k in range(96,144) if k in tiles][:6]);print([(k,int(pr[k])) for k in tiles if k>=384 and np.all(tiles[k][:,:,3]==255)][:25])
