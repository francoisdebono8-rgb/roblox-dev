# colours that live for one picture only: a drawing fault of the card. Compared with both neighbours, the picture moved to fit them
import cv2,json,sys,numpy as np
NF=json.load(open('film.json'))['NF'];s=np.load('film.npz')['shot'];A=[];P=[]
for i in range(NF):
    q=cv2.resize(cv2.imread('F/f%04d.jpg'%i),(90,160),interpolation=cv2.INTER_AREA);A.append(cv2.cvtColor(q.astype(np.float32)/255,cv2.COLOR_BGR2Lab))
def hist(L):h=np.histogram2d(L[...,1].ravel(),L[...,2].ravel(),bins=(np.arange(-110,111,14),np.arange(-110,111,14)))[0]/L[...,0].size;return cv2.GaussianBlur(h.astype(np.float32),(3,3),0)
H=[hist(a) for a in A];bad=[]
for i in range(NF):
    r=[j for j in(i-2,i-1,i+1,i+2) if 0<=j<NF and s[j]==s[i]]
    if len(r)<2:continue
    m=np.max([H[j] for j in r],0);e=np.clip(H[i]-m*1.3-.002,0,None).sum()
    if e>.012:bad.append((i,round(float(e),3)))
print(bad)
