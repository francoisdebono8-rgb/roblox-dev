import sys;ARGV_=sys.argv[1:];sys.argv=['x']
from film import *
F={n:min(a for a,_,_,_,m,_ in MAP if m==n) for n,_,_ in SH};ims=[]
for q in ARGV_:
    n,x=q.split('+');f=F[n]+float(x);t,nm,cam=when(f);im=view(t,cam,200,356);cv2.putText(im,f'{f:.2f} {nm} {t:.2f}',(4,14),0,.36,(0,0,200),1,cv2.LINE_AA);ims.append(im)
ims+=[ims[0]*0]*(-len(ims)%9);cv2.imwrite('p3.png',np.vstack([np.hstack(ims[i:i+9]) for i in range(0,len(ims),9)]))
