"""cover of « WATCH THE ROOF. »: fire against water, one picture of the game cut in two (the avatar and his fireball / the dragon)"""
import sys;sys.argv=['x','none0']
from edkit import *
v=cv2.VideoCapture('/home/claude/cm/real/raw/G7.mp4');q=None
while v.grab():
    if v.get(cv2.CAP_PROP_POS_MSEC)/1000>5.02:_,q=v.retrieve();break
def place(q,s,cx,cy,ox,oy):M=np.float32([[s,0,ox-cx*s],[0,s,oy-cy*s]]);return cv2.warpAffine(q,M,(W,H),flags=cv2.INTER_CUBIC,borderMode=cv2.BORDER_REPLICATE)
def pop(f,c=1.12,k=1.25):
    g=f.astype(np.float32)/255;g=np.clip((g-.5)*c+.48,0,1);l=g.mean(2,keepdims=True);g=np.clip(l+(g-l)*k,0,1);f=(g*255).astype(np.uint8);return cv2.addWeighted(f,1.4,cv2.GaussianBlur(f,(0,0),2.4),-.4,0)
top=pop(place(q,2.30,236,985,540,520),1.03,1.12);bot=pop(place(q,1.90,806,868,540,1215))
m=np.zeros((H,W),np.uint8);cv2.fillPoly(m,[np.array([[0,0],[W,0],[W,860],[0,1010]])],255,cv2.LINE_AA);m3=cv2.merge([m]*3).astype(np.uint16)
f=((top.astype(np.uint16)*m3+bot.astype(np.uint16)*(255-m3))//255).astype(np.uint8)
cv2.line(f,(-10,1012),(W+10,858),(20,16,14),36,cv2.LINE_AA);cv2.line(f,(-10,1012),(W+10,858),(240,240,240),12,cv2.LINE_AA)
f=vig(f,.6)
def row(ps,gap=26):
    ps=[p.crop(p.getbbox()) for p in ps];h=max(p.height for p in ps);L=Image.new('RGBA',(sum(p.width for p in ps)+gap*(len(ps)-1),h),(0,0,0,0));x=0
    for p in ps:L.alpha_composite(p,(x,(h-p.height)//2));x+=p.width+gap
    return L
blade=lambda w,z,c:K.blade_inked(w,z,fill=c,slit=CREAM,stroke=14)
L=Image.new('RGBA',(1500,420),(0,0,0,0));R_=row([blade('FIRE',215,(255,92,64)),K.blade_inked('VS',105,fill=CREAM,slit=GOLD,stroke=12),blade('WATER.',215,(96,200,255))],20);L.alpha_composite(R_,(40,40));L=K.shadowed(L,radius=14,alpha=.7);L=L.crop(L.getbbox());L=L.resize((1020,int(L.height*1020/L.width)),Image.LANCZOS);over(f,L,30,1664-L.height)
def pill(text,size=52):
    z=K.font('body_bold',size);w=int(ImageDraw.Draw(Image.new('RGBA',(1,1))).textlength(text,font=z))+70;P=Image.new('RGBA',(w,size+40),(0,0,0,0));d=ImageDraw.Draw(P);d.rounded_rectangle((0,0,w-1,size+39),(size+40)//2,fill=INK+(240,));d.text((35,(size+40-size*1.25)/2),text,font=z,fill=CREAM+(255,));return P
p=pill('NARUTO FAN GAME  •  ROBLOX');over(f,p,(W-p.width)//2,1692)
cv2.imwrite('cover_v.jpg',f,[1,94]);cv2.imwrite('cover_s.jpg',cv2.resize(f,(540,960),interpolation=cv2.INTER_AREA))
