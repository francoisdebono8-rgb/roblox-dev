"""the miniature: he walks out of the blast, the last papers still in the air"""
from edkit import *
import sys
T=float(sys.argv[1]) if len(sys.argv)>1 else 11.75
SRC={'boom':('q11.mp4',9.9,.16,1.29),'chakra':('q8.mp4',17.4,.2,1.14),'lock':('q14.mp4',13.2,.17,1.17)}[sys.argv[2] if len(sys.argv)>2 else 'boom']
c=cv2.VideoCapture(SRC[0]);t0=SRC[3]+(T-SRC[1])/SRC[2];best=None
while True:
    ok=c.grab()
    if not ok:break
    if c.get(0)/1000>=t0:_,best=c.retrieve();break
f=best;h=int(f.shape[1]*H/W);y=max(0,(f.shape[0]-h)//2);f=cv2.resize(f[y:y+h],(W,H),interpolation=cv2.INTER_LANCZOS4)
b=cv2.GaussianBlur(f,(0,0),1.6);f=cv2.addWeighted(f,1.3,b,-.3,0);f=grade(f,1.06,1.10);f=zoom(f,1.25,130,190)
tag=cv2.imread('tag.png');th,tw=tag.shape[:2]
def paper(cx,cy,hh,rz,rx,ry,lit,blur=0):
    """one sheet, turned in space, its edge glowing when it burns"""
    global f
    w,h_=hh*tw/th/2,hh/2;P=np.array([[-w,-h_,0],[w,-h_,0],[w,h_,0],[-w,h_,0]],float);a,b,g=[math.radians(v) for v in(rx,ry,rz)]
    Rx=np.array([[1,0,0],[0,math.cos(a),-math.sin(a)],[0,math.sin(a),math.cos(a)]]);Ry=np.array([[math.cos(b),0,math.sin(b)],[0,1,0],[-math.sin(b),0,math.cos(b)]]);Rz=np.array([[math.cos(g),-math.sin(g),0],[math.sin(g),math.cos(g),0],[0,0,1]])
    Q=P@(Rz@Rx@Ry).T;z=1400/(1400+Q[:,2]);D=np.float32(np.c_[cx+Q[:,0]*z,cy+Q[:,1]*z]);M=cv2.getPerspectiveTransform(np.float32([[0,0],[tw,0],[tw,th],[0,th]]),D)
    im=cv2.warpPerspective(tag,M,(W,H),flags=cv2.INTER_AREA);m=cv2.warpPerspective(np.full((th,tw),255,np.uint8),M,(W,H),flags=cv2.INTER_LINEAR)
    tint=np.array([90,170,255])/255 if lit else np.array([205,232,255])/255;im=np.uint8(im*(tint*.95))
    if blur:im=cv2.GaussianBlur(im,(0,0),blur);m=cv2.GaussianBlur(m,(0,0),blur)
    if lit:
        gl=cv2.resize(cv2.GaussianBlur(cv2.resize(m,(W//4,H//4)),(0,0),9),(W,H));f=cv2.add(f,cv2.merge([gl//14,gl//4,gl//2]))
    A=m[...,None].astype(np.float32)/255;f=np.uint8(f*(1-A)+im*A)
for p in((92,640,270,-20,30,24,1),(905,470,250,22,-24,-30,1),(120,1010,230,24,20,-40,1),(960,960,330,-14,18,34,1),(690,250,150,40,30,20,1),(330,230,170,-34,-30,30,1)):paper(*p)
paper(960,150,420,30,10,-20,0,5);paper(70,1420,460,-24,-12,26,0,6)
exec(open('tags.py').read())
if (sys.argv[2:] or ['boom'])[0]=='boom':
    g_=tag('GENIN',IRON,66);over(f,g_,(W-g_.width)//2+int(sys.argv[3]) if len(sys.argv)>3 else 200,int(sys.argv[4]) if len(sys.argv)>4 else 250)
im=words(['WATCH','*THE* *SMOKE.*'],size=190,big=236,col=(255,150,40));im=im.resize((980,int(im.height*980/im.width)),Image.LANCZOS);over(f,im,(W-im.width)//2,1650-im.height)
cv2.imwrite('cover.jpg',f,[1,95]);q=f.copy();cv2.rectangle(q,(0,240),(1079,1680),(0,0,255),5);s=cv2.resize(f,(150,267),interpolation=cv2.INTER_AREA);q=cv2.resize(np.hstack([f,q]),(1080,960),interpolation=cv2.INTER_AREA);q[680:680+267,920:1070]=s;cv2.imwrite('cover_p.jpg',q)
