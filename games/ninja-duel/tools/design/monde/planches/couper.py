"""cut.py <video> <name>,<name>... : one still per labelled shot -> /tmp/mon/s/<name>.jpg"""
import cv2,sys,numpy as np,subprocess,glob,os
v,names,pre=sys.argv[1],sys.argv[2].split(','),(sys.argv[3] if len(sys.argv)>3 else '')
os.makedirs('/tmp/mon/s',exist_ok=True)
for f in glob.glob('/tmp/mon/f/a_*'):os.remove(f)
subprocess.run(['ffmpeg','-v','error','-i',v,'-vf','fps=12','-q:v','2','/tmp/mon/f/a_%03d.jpg'])
im=[cv2.imread(x) for x in sorted(glob.glob('/tmp/mon/f/a_*.jpg'))]
W=im[0].shape[1];k=W/1464
seg=[];last=None
for i,a in enumerate(im):
    c=a[:int(24*k),:int(230*k)].astype(int)
    if last is None or abs(c-last).mean()>2.5:seg.append([i,i])
    seg[-1][1]=i;last=c
seg=[s for s in seg if s[1]-s[0]>=2]
print(len(im),'frames',len(seg),'shots for',len(names))
sk=int(sys.argv[4]) if len(sys.argv)>4 else 0
seg=seg[sk:]
T=[]
for s,n in zip(seg,names):
    a=im[s[1]-1];cv2.imwrite(f'/tmp/mon/s/{pre}{n}.jpg',a,[1,93]);b=cv2.resize(a,(488,int(a.shape[0]*488/a.shape[1])));cv2.putText(b,n,(8,208),0,.6,(0,0,255),2);T.append(b)
while len(T)%4:T.append(np.zeros_like(T[0]))
cv2.imwrite('/tmp/mon/sheet.jpg',np.vstack([np.hstack(T[i:i+4]) for i in range(0,len(T),4)]))
