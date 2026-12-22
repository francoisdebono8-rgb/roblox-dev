"""blast.py file...: every explosion of a take, its second and the pictures lost around it"""
import cv2,sys,numpy as np
for f in sys.argv[1:]:
    v=cv2.VideoCapture(f);T,S=[],[]
    while 1:
        ok,q=v.read()
        if not ok:break
        T.append(v.get(cv2.CAP_PROP_POS_MSEC)/1000);S.append(cv2.resize(q,(48,87),interpolation=cv2.INTER_AREA).astype(int))
    T=np.array(T);red=np.array([(s[...,2]-s[...,0]).mean() for s in S]);b=np.array([s.mean() for s in S]);last=-9
    for i in range(1,len(T)):
        if (red[i]>55 or b[i]-b[i-1]>45) and T[i]-last>3:
            last=T[i];m=(T>=T[i]-1.4)&(T<=T[i]+.9);print(f,'blast %.2f'%T[i],int(m.sum()),'images in 2.3 s, gaps',[(round(float(a),2),round(float(g),2)) for a,g in zip(T[m][:-1],np.diff(T[m])) if g>.075])
