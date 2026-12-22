import sys;sys.argv=['x','none']
from edit_s import *
D='/mnt/user-data/outputs/serie/sabre/'
def poster(sc,z,dx,dy,g=.84):
    f=E.grab(sc);f=zoom(f,z,dx,dy);f=cv2.LUT(f,np.clip(255*(np.arange(256)/255.)**g,0,255).astype(np.uint8));f=grade(f,1.12,1.14);b=cv2.GaussianBlur(f,(0,0),2.2);return vig(cv2.addWeighted(f,1.6,b,-.6,0),.7)
f=poster(100.95,1.06,0,30);t=words(['HE BROUGHT','A *SWORD.*'],size=158,big=262,col=GO)
a=f.copy();over(a,t,(W-t.width)//2,1300-t.height//2);cv2.imwrite(D+'HE_BROUGHT_A_SWORD_miniature_youtube.jpg',a,[1,94])
c=f[60:1500].copy();over(c,t,(W-t.width)//2,1170-t.height//2);cv2.imwrite(D+'HE_BROUGHT_A_SWORD_couverture_tiktok.jpg',c,[1,94])
h=lambda x:cv2.resize(x,(int(x.shape[1]*900/x.shape[0]),900),interpolation=cv2.INTER_AREA);cv2.imwrite('th_s.jpg',np.hstack([h(a),h(c)]),[1,90])
