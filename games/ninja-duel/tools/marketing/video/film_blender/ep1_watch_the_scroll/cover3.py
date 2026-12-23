from edkit import *
c=cv2.VideoCapture('cov.mp4');n=0;f=None
while True:
    ok,i=c.read()
    if not ok:break
    n+=1;f=i if n<=40 else f
h=int(f.shape[1]*H/W);y=max(0,(f.shape[0]-h)//2);f=cv2.resize(f[y:y+h],(W,H),interpolation=cv2.INTER_LANCZOS4)
b=cv2.GaussianBlur(f,(0,0),1.6);f=cv2.addWeighted(f,1.3,b,-.3,0);f=grade(f,1.05,1.10)
# the light on the three things to look at: his grin, the scroll, the eyes under it
yy_,xx_=np.mgrid[0:H,0:W].astype(np.float32);g=np.exp(-(((xx_-520)/470)**2+((yy_-760)/640)**2));f=np.clip(f*(.66+.46*g[...,None]),0,255).astype(np.uint8)
im=words(['WATCH','*THE SCROLL.*'],size=190,big=236,col=(255,214,40));im=im.resize((980,int(im.height*980/im.width)),Image.LANCZOS);over(f,im,(W-im.width)//2,1650-im.height)
cv2.imwrite('cover.jpg',f,[1,95]);q=f.copy();cv2.rectangle(q,(0,240),(1079,1680),(0,0,255),5);s=cv2.resize(f,(150,267),interpolation=cv2.INTER_AREA);q=cv2.resize(np.hstack([f,q]),(1080,960),interpolation=cv2.INTER_AREA);q[680:680+267,920:1070]=s;cv2.imwrite('cover_p.jpg',q);print(im.size,n)
