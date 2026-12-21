import cv2, numpy as np
im=cv2.imread('p_12.1.png'); h,w=im.shape[:2]; print(w,h)
s=w/260
m=np.full((h,w),cv2.GC_BGD,np.uint8)
x0,y0,x1,y1=[int(v*s) for v in (78,226,196,470)]
m[y0:y1,x0:x1]=cv2.GC_PR_BGD
hsv=cv2.cvtColor(im,cv2.COLOR_BGR2HSV); H,S,V=cv2.split(hsv)
fg=((S>95)&(V>60))|((V<62)&(S>40))|((V>205)&(S<60))
box=np.zeros((h,w),bool); box[y0:y1,x0:x1]=True
m[box&fg]=cv2.GC_PR_FGD
# the sure core: head, torso, legs
for a,b,c,d in ((112,246,150,280),(98,300,160,375),(98,385,150,430),(106,283,147,299)):
    m[int(b*s):int(d*s),int(a*s):int(c*s)]=cv2.GC_FGD
bg=np.zeros((1,65));f=np.zeros((1,65)); cv2.grabCut(im,m,None,bg,f,8,cv2.GC_INIT_WITH_MASK)
a=np.where((m==1)|(m==3),255,0).astype(np.uint8)
n,l,st,_=cv2.connectedComponentsWithStats(a); k=1+np.argmax(st[1:,4]); a=np.where(l==k,255,0).astype(np.uint8)
a=cv2.morphologyEx(a,cv2.MORPH_CLOSE,np.ones((7,7),np.uint8)); a=cv2.GaussianBlur(a,(3,3),0)
ys,xs=np.where(a>40); print(xs.min(),xs.max(),ys.min(),ys.max())
c=np.dstack([im,a])[ys.min():ys.max()+1,xs.min():xs.max()+1]
c=cv2.resize(c,None,fx=3,fy=3,interpolation=cv2.INTER_CUBIC); cv2.imwrite('avatar_cut.png',c); print(c.shape)
bgc=np.full((c.shape[0],c.shape[1],3),(80,40,220),np.uint8); al=c[...,3:]/255.
cv2.imwrite('avatar_check.jpg',cv2.resize((c[...,:3]*al+bgc*(1-al)).astype(np.uint8),None,fx=.6,fy=.6))

# sticker: lit up (the still is in the shade), an ink edge and a cream ring
hsv=cv2.cvtColor(c[...,:3],cv2.COLOR_BGR2HSV).astype(np.float32); hsv[...,2]=255*(hsv[...,2]/255)**.72; hsv[...,1]=np.clip(hsv[...,1]*1.12,0,255)
col=cv2.cvtColor(np.clip(hsv,0,255).astype(np.uint8),cv2.COLOR_HSV2BGR); P=40
col=cv2.copyMakeBorder(col,P,P,P,P,cv2.BORDER_REPLICATE); al=cv2.copyMakeBorder(c[...,3],P,P,P,P,cv2.BORDER_CONSTANT,value=0)
E=lambda r:cv2.GaussianBlur(cv2.dilate(al,cv2.getStructuringElement(cv2.MORPH_ELLIPSE,(2*r+1,2*r+1))),(5,5),0)
ink,ring=E(9),E(26); out=np.zeros((*al.shape,4),np.float32)
for mask,cc in ((ring,(214,236,246)),(ink,(20,15,18))):
    k=mask[...,None]/255.; out[...,:3]=out[...,:3]*(1-k)+np.array(cc)*k; out[...,3:]=np.maximum(out[...,3:],k*255)
k=al[...,None]/255.; out[...,:3]=out[...,:3]*(1-k)+col*k; cv2.imwrite('avatar_sticker.png',out.clip(0,255).astype(np.uint8)); print(out.shape)
pl=cv2.imread('q_14.75.png'); pl=cv2.resize(pl,(1080,1961),interpolation=cv2.INTER_CUBIC)[20:1940]; cv2.imwrite('street.png',pl)
