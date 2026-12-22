import cv2,numpy as np,sys,glob,time,shutil,subprocess
name,out=sys.argv[1:3]
for _ in range(10):
    g=glob.glob('/mnt/user-data/uploads/**/'+name,recursive=True)
    if g:break
    time.sleep(1.5)
time.sleep(2.5);shutil.copy(g[0],out+'.mp4')
v=cv2.VideoCapture(out+'.mp4');pr=None;D=[];T=[]
while True:
    ok,q=v.read()
    if not ok:break
    s=cv2.resize(q,(76,138)).astype(int);T.append(v.get(cv2.CAP_PROP_POS_MSEC)/1000);D.append(0 if pr is None else abs(s-pr).mean());pr=s
T=np.array(T);cuts=T[np.array(D)>14]
C=[float(x) for x in sys.argv[3].split(',')];b=max(((sum(min(abs(s+c-cuts))<.06 for c in C),-sum(min(abs(s+c-cuts)) for c in C),s) for s in np.arange(*(( -12,4) if len(sys.argv)>5 else (0,4)),.01)));s0=b[2];print('scene0 %.2f'%s0,b[:2],len(C),'fps %.1f'%(len(T)/T[-1]))
ts=[float(x) for x in sys.argv[4].split(',')];o=[]
for t in ts:
    v.set(cv2.CAP_PROP_POS_MSEC,(s0+t)*1000);ok,q=v.read()
    if not ok:q=np.zeros((1104,608,3),'u1')
    q=cv2.resize(q,(248,450));cv2.putText(q,'%.2f'%t,(6,24),0,.7,(0,0,255),2);o.append(q)
while len(o)%8:o.append(o[0]*0)
cv2.imwrite(out+'.jpg',np.vstack([np.hstack(o[i:i+8]) for i in range(0,len(o),8)]),[1,88])
