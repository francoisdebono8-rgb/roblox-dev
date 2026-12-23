"""our own paper bomb: cream paper, a red border, one big brushed 爆, and flames of ink that grow out of it (our drawing). Font: Yuji Boku, SIL OFL 1.1."""
import numpy as np,cv2,math
from PIL import Image,ImageDraw,ImageFont
W,H=768,1536;S=2
def stroke(im,pts,w,rs):                                                  # a brush: heavy where it starts, thin where it leaves
    p=np.array(pts,float)*S;n=90;t=np.linspace(0,1,n);k=len(p)-1;o=np.zeros((n,2))
    for i in range(k+1):o+=(math.comb(k,i)*t**i*(1-t)**(k-i))[:,None]*p[i]
    ww=w*S*(np.sin(np.pi*np.clip(t*.86+.12,0,1))**.7)*(1+.16*np.interp(t,np.linspace(0,1,9),rs.normal(size=9)));ww[-12:]*=np.linspace(1,.05,12)
    for (x,y),r in zip(o,ww):cv2.circle(im,(int(x*8),int(y*8)),int(max(1,r)*8),255,-1,cv2.LINE_AA,3)
def art(seed=7):
    rs=np.random.RandomState(seed);ink=np.zeros((H*S,W*S),np.uint8);f=ImageFont.truetype('font/boku.ttf',int(470*S));pil=Image.new('L',(W*S,H*S),0);d=ImageDraw.Draw(pil);b=d.textbbox((0,0),'爆',font=f);cx,cy=W*S/2,H*S*.47;d.text((cx-(b[0]+b[2])/2,cy-(b[1]+b[3])/2),'爆',fill=255,font=f,stroke_width=int(5*S),stroke_fill=255);ink=np.maximum(ink,np.array(pil))
    # tongues of flame, up from the sign and down from it, one side the echo of the other but never the same
    for sg in(-1,1):
        for (x0,y0),(x1,y1),(x2,y2),(x3,y3),w in(((40,420),(150,330),(20,250),(130,150),20),((150,440),(250,390),(150,300),(255,235),17),((255,400),(300,350),(262,300),(300,262),11),((70,250),(110,200),(60,170),(92,120),11),((215,215),(270,170),(205,140),(262,96),13),
            ((60,1010),(170,1080),(30,1160),(150,1270),20),((170,1000),(262,1070),(160,1150),(268,1220),17),((262,1040),(302,1090),(262,1140),(304,1185),11),((92,1200),(130,1250),(70,1290),(112,1350),11),((225,1240),(276,1290),(210,1330),(262,1392),13),((288,700),(318,640),(280,600),(312,540),11),((288,760),(320,820),(282,860),(314,925),11)):
            j=lambda v:v+rs.uniform(-9,9);X=lambda x:W/2+sg*(x if True else 0);stroke(ink,[(X(j(x0)),j(y0)),(X(j(x1)),j(y1)),(X(j(x2)),j(y2)),(X(j(x3)),j(y3))],w*rs.uniform(.85,1.15),rs)
        for y in(330,1130,560,880):x=W/2+sg*rs.uniform(200,318);cv2.circle(ink,(int(x*S),int((y+rs.uniform(-20,20))*S)),int(rs.uniform(8,14)*S),255,-1,cv2.LINE_AA)
    n=cv2.resize(rs.normal(size=(H//5,W//5)).astype(np.float32),(W*S,H*S),interpolation=cv2.INTER_CUBIC);e=cv2.GaussianBlur(ink,(0,0),2.2*S).astype(np.float32)/255+n*.045;ink=np.clip((e-.47)*14+.5,0,1)   # the ink bleeds a little in the paper
    ink=cv2.resize(ink,(W,H),interpolation=cv2.INTER_AREA)[...,None]
    fib=cv2.GaussianBlur(rs.normal(size=(H,W)).astype(np.float32),(0,0),1.2)*4+cv2.resize(rs.normal(size=(H//60,W//60)).astype(np.float32),(W,H),interpolation=cv2.INTER_CUBIC)*3.4
    pap=np.array([176,226,243],np.float32)+fib[...,None];red=np.array([38,40,196],np.float32)+fib[...,None]*1.4;m=np.zeros((H,W),np.float32);cv2.rectangle(m,(46,46),(W-47,H-47),1,-1);m=cv2.GaussianBlur(m,(0,0),.9)[...,None]
    im=red*(1-m)+pap*m;im=im*(1-ink)+np.array([22,20,22],np.float32)*ink;return np.clip(im,0,255).astype(np.uint8)
if __name__=='__main__':im=art();cv2.imwrite('tag.png',im);cv2.imwrite('/tmp/tag_s.jpg',cv2.resize(im,(384,768),interpolation=cv2.INTER_AREA))
