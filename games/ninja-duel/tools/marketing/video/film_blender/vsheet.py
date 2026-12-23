import cv2,sys,numpy as np
f,out,t0,t1,n,k,w=sys.argv[1],sys.argv[2],*map(float,sys.argv[3:5]),int(sys.argv[5]),int(sys.argv[6]),int(sys.argv[7]);c=cv2.VideoCapture(f);W=list(np.linspace(t0,t1,n));ims=[]
while W:
    if not c.grab():break
    t=c.get(0)/1000
    if t>=W[0]-1e-3:
        _,i=c.retrieve();h=int(i.shape[1]*16/9);i=i[(i.shape[0]-h)//2:][:h];i=cv2.resize(i,(w,w*16//9),interpolation=cv2.INTER_AREA);cv2.putText(i,'%.2f'%t,(5,16),0,.5,(0,0,255),1,cv2.LINE_AA);ims.append(i)
        while W and W[0]<=t+1e-3:W.pop(0)
ims+=[ims[0]*0]*(-len(ims)%k);cv2.imwrite(out,np.vstack([np.hstack(ims[i:i+k]) for i in range(0,len(ims),k)]),[1,88])
