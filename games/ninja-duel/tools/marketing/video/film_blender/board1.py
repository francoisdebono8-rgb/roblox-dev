from pz import *
import sys
L=sys.argv[2].split();ims=[];N=9
for n in L:
    row=[]
    for i in range(N):
        t=CL[n]['len']*i/(N-1)*(.999);im=np.zeros((190,200,3),np.uint8);V=View(camera((3.5,3.6,15),(0,2.8,0),30),200,190);ground(V,im)
        q,p=samp(n,t);body(V,fk(yawR(-90),np.array([-.3,3,0]),q,p),'me');V.draw(im);cv2.putText(im,(n+' ' if i==0 else '')+f'{t:.2f}',(4,12),0,.38,(0,0,160),1,cv2.LINE_AA);row.append(im)
    ims.append(np.hstack(row))
cv2.imwrite(sys.argv[1],np.vstack(ims))
