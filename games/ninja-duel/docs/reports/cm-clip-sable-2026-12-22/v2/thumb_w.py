import sys;sys.argv=['x','none']
from edit_w import *
D='/mnt/user-data/outputs/serie/sable_v2/';E.more=[P(.62)]
def poster(n,z,dx,dy,g=.90):
    f=E.grab(n);f=zoom(f,z,dx,dy);f=cv2.LUT(f,LUT(g));f=grade(f,1.12,1.14);b=cv2.GaussianBlur(f,(0,0),2.2);return vig(cv2.addWeighted(f,1.6,b,-.6,0),.6)
f=poster(P(.62),1.10,-20,40);t=words(['A SAND NINJA','*BEAT ME.*'],size=150,big=262,col=RD)
a=f.copy();over(a,t,(W-t.width)//2,90);cv2.imwrite(D+'SAND_NINJA_miniature_youtube.jpg',a,[1,94])
g=poster(P(.62),1.04,-20,20);c_=g[330:1770].copy();t2=words(['A SAND NINJA','*BEAT ME.*'],size=120,big=200,col=RD);over(c_,t2,(W-t2.width)//2,1440-t2.height-26);cv2.imwrite(D+'SAND_NINJA_couverture_tiktok.jpg',c_,[1,94])
h=lambda x:cv2.resize(x,(int(x.shape[1]*900/x.shape[0]),900),interpolation=cv2.INTER_AREA);cv2.imwrite('th_w.jpg',np.hstack([h(a),h(c_)]),[1,90])
