import sys;sys.argv=['x','none']
from edit_r import *
D='/mnt/user-data/outputs/serie/ramen/'
def poster(sc,z,dx,dy,g=.86):
    f=E.grab(sc);f=zoom(f,z,dx,dy);f=cv2.LUT(f,LUT(g));f=grade(f,1.12,1.14);b=cv2.GaussianBlur(f,(0,0),2.2);return vig(cv2.addWeighted(f,1.6,b,-.6,0),.6)
f=poster(12.52,1.0,0,200);t=words(['1V1 FOR THE','LAST *RAMEN.*'],size=140,big=236,col=GO)
a=f.copy();over(a,t,(W-t.width)//2,36);cv2.imwrite(D+'LAST_RAMEN_miniature_youtube.jpg',a,[1,94])
g=poster(12.52,1.0,0,0);c=g[215:1655].copy();t2=words(['LAST *RAMEN.*'],size=130,big=218,col=GO);over(c,t2,(W-t2.width)//2,8);cv2.imwrite(D+'LAST_RAMEN_couverture_tiktok.jpg',c,[1,94])
h=lambda x:cv2.resize(x,(int(x.shape[1]*900/x.shape[0]),900),interpolation=cv2.INTER_AREA);cv2.imwrite('th_r.jpg',np.hstack([h(a),h(c)]),[1,90])
