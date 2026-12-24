"""cover of « I GOT ROBBED. »: him and the thief, two pictures of the game, one cut between them"""
import sys;sys.argv=['x','none0']
from edkit import *
def fr(f,t):
    v=cv2.VideoCapture('/home/claude/cm/real/raw/'+f+'.mp4');v.set(cv2.CAP_PROP_POS_MSEC,t*1000);_,q=v.read();return q
a=fr('A5',12.02);b=fr('A5',12.62);h_=int(1104*0+1968)
def place(q,scale,cx,cy,ox,oy):                                   # picture scaled, its point (cx,cy) put at (ox,oy)
    M=np.float32([[scale,0,ox-cx*scale],[0,scale,oy-cy*scale]]);return cv2.warpAffine(q,M,(W,H),flags=cv2.INTER_CUBIC,borderMode=cv2.BORDER_REPLICATE)
top=place(b,1.72,516,850,560,500);bot=place(a,1.12,521,655,540,1195)
top,bot=[cv2.addWeighted(grade(x,1.06,1.12),1.18,cv2.GaussianBlur(x,(0,0),1.6),-.18,0) for x in (top,bot)]
m=np.zeros((H,W),np.uint8);cv2.fillPoly(m,[np.array([[0,0],[W,0],[W,800],[0,1010]])],255,cv2.LINE_AA);m3=cv2.merge([m]*3).astype(np.uint16)
f=((top.astype(np.uint16)*m3+bot.astype(np.uint16)*(255-m3))//255).astype(np.uint8)
cv2.line(f,(-10,1012),(W+10,798),(20,16,14),34,cv2.LINE_AA);cv2.line(f,(-10,1012),(W+10,798),(48,40,226),14,cv2.LINE_AA)
f=vig(f,.6)
t=words(['I GOT','*ROBBED.*'],size=130,big=235,col=(255,92,64));over(f,t,(W-t.width)//2,1700-t.height)
from PIL import Image,ImageDraw
def pill(text,size=52):
    q=K.font('body_bold',size);w=int(ImageDraw.Draw(Image.new('RGBA',(1,1))).textlength(text,font=q))+70;L=Image.new('RGBA',(w,size+40),(0,0,0,0));d=ImageDraw.Draw(L);d.rounded_rectangle((0,0,w-1,size+39),(size+40)//2,fill=INK+(240,));d.text((35,(size+40-size*1.25)/2),text,font=q,fill=CREAM+(255,));return L
p=pill('NARUTO FAN GAME  •  ROBLOX');over(f,p,(W-p.width)//2,1712)
cv2.imwrite('cover_r.jpg',f,[1,94]);cv2.imwrite('cover_s.jpg',cv2.resize(f,(540,960),interpolation=cv2.INTER_AREA))
