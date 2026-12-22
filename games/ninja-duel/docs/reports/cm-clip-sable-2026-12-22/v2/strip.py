"""strip.py file out [t0 t1 n cols w]: a contact sheet and the jumps"""
import cv2,sys,numpy as np
f,out=sys.argv[1:3];v=cv2.VideoCapture(f);T,S=[],[];w=int(sys.argv[7]) if len(sys.argv)>7 else 200
while 1:
    ok,q=v.read()
    if not ok:break
    T.append(v.get(cv2.CAP_PROP_POS_MSEC)/1000);S.append(cv2.resize(q,(w,int(w*q.shape[0]/q.shape[1])),interpolation=cv2.INTER_AREA))
T=np.array(T);d=np.array([np.abs(a.astype(int)-b).mean() for a,b in zip(S,S[1:])]);g=[]
for i in np.where(d>14)[0]:
    if not g or T[i]-g[-1]>.3:g.append(round(float(T[i]),2))
gap=[(round(float(a),2),round(float(b-a),2)) for a,b in zip(T,T[1:]) if b-a>.06]
print(len(T),'%.2f s'%T[-1],'jumps',g,'gaps',gap[:20])
a,b,n,c=(float(sys.argv[3]),float(sys.argv[4]),int(sys.argv[5]),int(sys.argv[6])) if len(sys.argv)>6 else (0,T[-1],48,12);o=[]
for t in np.linspace(a,b,n):
    q=S[int(np.argmin(np.abs(T-t)))].copy();cv2.putText(q,'%.2f'%t,(4,q.shape[0]-8),0,.55,(255,255,255),2);o.append(q)
while len(o)%c:o.append(o[0]*0)
cv2.imwrite(out,np.vstack([np.hstack(o[i:i+c]) for i in range(0,len(o),c)]),[1,86])
