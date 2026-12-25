import sys,glob,cv2,numpy as np
# sheet.py dir a b step cols out
d,a,b,st,c,o=sys.argv[1],int(sys.argv[2]),int(sys.argv[3]),int(sys.argv[4]),int(sys.argv[5]),sys.argv[6]
L=[]
for i in range(a,b,st):
    im=cv2.imread(d+'/f%04d.jpg'%i)
    if im is None:continue
    cv2.putText(im,'%d %.1fs'%(i,i/30),(4,18),cv2.FONT_HERSHEY_SIMPLEX,.5,(0,0,0),3);cv2.putText(im,'%d %.1fs'%(i,i/30),(4,18),cv2.FONT_HERSHEY_SIMPLEX,.5,(255,255,255),1);L.append(im)
while len(L)%c:L.append(L[0]*0)
cv2.imwrite(o,np.vstack([np.hstack(L[k:k+c]) for k in range(0,len(L),c)]),[1,85])
