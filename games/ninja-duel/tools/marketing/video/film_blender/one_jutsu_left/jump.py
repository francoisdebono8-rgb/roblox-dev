# every picture against the one before: what stands still, what jumps inside a shot
import cv2,json,numpy as np
J=json.load(open('film.json'));Z=np.load('film.npz');s=Z['shot'];p=None;D=[]
for i in range(J['NF']):
    q=cv2.resize(cv2.imread('F/f%04d.jpg'%i),(270,480),interpolation=cv2.INTER_AREA);D.append(0 if p is None else cv2.absdiff(q,p).mean());p=q
D=np.array(D);print('still',[i for i in range(1,len(D)) if D[i]<.12]);cut=[i for i in range(1,len(D)) if s[i]!=s[i-1]]
print('jumps',[(i,J['shots'][s[i]],round(float(D[i]),1),round(float(np.median(D[max(0,i-4):i+5])),1)) for i in range(2,len(D)-1) if i not in cut and D[i]>14 and D[i]>2.2*np.median(D[max(0,i-4):i+5])])
