from convert import *
a=np.load(O/'4098.npy')
for y in range(0,13):
 print(y,a[:,y,10].tolist(),a[:,y,11].tolist())
