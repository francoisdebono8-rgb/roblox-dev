"""the miniature of fight 2: he turns his back on the giant hand, the tenth kunai up, a paper bomb on it"""
from edkit import *
c=cv2.VideoCapture('cov.mp4');F=[]
while True:
    ok,i=c.read()
    if not ok:break
    F.append((c.get(0)/1000,i))
A_=[i for t,i in F if t<1.6][-1];B_=F[-3][1];cv2.imwrite('cv_ab.jpg',np.hstack([cv2.resize(A_,(552,984)),cv2.resize(B_,(552,984))]))
f=(A_ if sys.argv[1]=='a' else B_);h=int(f.shape[1]*H/W);y=max(0,(f.shape[0]-h)//2);f=cv2.resize(f[y:y+h],(W,H),interpolation=cv2.INTER_LANCZOS4)
b=cv2.GaussianBlur(f,(0,0),1.6);f=cv2.addWeighted(f,1.3,b,-.3,0);f=grade(f,1.06,1.12)
tag=cv2.imread('tag.png');th,tw=tag.shape[:2]
s=open('cover_k.py').read();exec(s[s.index('def paper('):s.index('for p in((92')])
for p in eval(sys.argv[2]):paper(*p)
f=vig(f,.5)
exec(open('tags.py').read())
if len(sys.argv)>3:
    for t_,col,x,yy in eval(sys.argv[3]):g_=tag(t_,globals()[col],60);over(f,g_,x-g_.width//2,yy)
im=words(['COUNT','*THE* *KUNAI.*'],size=190,big=236,col=GOLD if False else (255,150,40));im=im.resize((910,int(im.height*910/im.width)),Image.LANCZOS);over(f,im,(W-im.width)//2+30,1682-im.height)
cv2.imwrite('cover.jpg',f,[1,95]);q=f.copy();cv2.rectangle(q,(0,240),(1079,1680),(0,0,255),5);s=cv2.resize(f,(150,267),interpolation=cv2.INTER_AREA);q=cv2.resize(np.hstack([f,q]),(1080,960),interpolation=cv2.INTER_AREA);q[680:680+267,920:1070]=s;cv2.imwrite('cover_p.jpg',q)
