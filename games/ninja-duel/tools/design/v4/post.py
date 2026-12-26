# the layers of the screens, cut from the renders: room with the village out of focus, ten strips, garments, figures
import cv2,numpy as np,os,sys,glob
os.makedirs("w",exist_ok=True)
rd=lambda p:cv2.imread(p,-1)
def jpg(p,a,q=88): cv2.imwrite("w/"+p,a[...,:3],[1,q])
def png(p,a): cv2.imwrite("w/"+p,a)
def crop(a,pad=2):
    ys,xs=np.where(a[...,3]>10);y0,y1,x0,x1=max(ys.min()-pad,0),ys.max()+pad,max(xs.min()-pad,0),xs.max()+pad;return a[y0:y1,x0:x1],(x0,y0,x1-x0,y1-y0)
def comp(bg,fg,x=0,y=0):
    h,w=fg.shape[:2];r=bg[y:y+h,x:x+w].astype(np.float32);q=fg[:h,:w,3:].astype(np.float32)/255;bg[y:y+h,x:x+w]=(r*(1-q)+fg[...,:3]*q).astype(np.uint8);return bg
def haze(a,poly,keep,s,f=.10):
    m=np.zeros(a.shape[:2],np.uint8);cv2.fillPoly(m,[np.array(poly)],255)
    for x0,y0,x1,y1 in keep: m[y0:y1,x0:x1]=0
    # what is near must not bleed in the blur
    b=cv2.GaussianBlur(a,(0,0),s);w=cv2.GaussianBlur(m,(0,0),s).astype(np.float32)[...,None]/255;src=cv2.GaussianBlur((a*(m[...,None]>0)).astype(np.float32),(0,0),s)/np.maximum(w,.02)
    src=src*(1-f)+np.array([226,238,246],np.float32)*f;k=(cv2.GaussianBlur(m,(0,0),1.2).astype(np.float32)/255)[...,None];return np.clip(a*(1-k)+src*k,0,255).astype(np.uint8)
def lift(a,poly,k=.40,y1=620):
    """the plaster takes the light of the door: the wall itself is paler, no veil laid over the screen"""
    m=np.zeros(a.shape[:2],np.uint8);cv2.fillPoly(m,[np.array(poly)],255);h=a.astype(np.float32);sat=h.max(2)-h.min(2);ok=((sat<62)&(h.min(2)>118)).astype(np.uint8)*255
    m=cv2.GaussianBlur(cv2.min(m,cv2.morphologyEx(ok,cv2.MORPH_OPEN,np.ones((5,5),np.uint8))),(0,0),1.6).astype(np.float32)/255;yy=np.arange(a.shape[0])[:,None];g=np.clip(1.25-yy/y1,.35,1)
    q=(m*g*k)[...,None];return np.clip(h*(1-q)+np.array([238,246,251],np.float32)*q,0,255).astype(np.uint8)
def room():
    a=rd("r/room.png")[...,:3];a=lift(a,[(1180,14),(1920,14),(1920,700),(1236,700)],.46);a=haze(a,[(92,30),(500,46),(1104,34),(1112,130),(1142,606),(70,606)],[(80,84,1106,128)],5,.12)
    # the little hole at the foot of the left post
    a[790:842,44:66]=cv2.resize(a[730:782,44:66],(22,52))
    jpg("room.jpg",a);jpg("room_far.jpg",cv2.GaussianBlur(a,(0,0),9));return a
def wall():
    a=rd("r/wall.png")[...,:3]
    a=lift(a,[(782,36),(1920,36),(1920,700),(824,700)],.62);a=haze(a,[(0,24),(400,34),(702,34),(716,140),(740,604),(0,604)],[(0,104,704,146)],6,.18);a[0:16,770:880]=a[0:16,900:1010];jpg("wall.jpg",a)
def strips():
    n=rd("r/noren10.png");al=n[...,3];c=(al[150:280]>128).mean(0)>.5;e=np.where(np.diff(c.astype(int)))[0]
    seg=[(e[i],e[i+1]) for i in range(0,len(e)-1,2) if e[i+1]-e[i]>50];seg=[q for a,b in seg for q in ([(a,a+98),(b-98,b)] if b-a>150 else [(a,b)])];print(len(seg),seg)
    out=[]
    for i,(x0,x1) in enumerate(seg):
        k=i if i>1 else (5 if i==0 else 6);a0,a1=seg[k];s=n[96:312,a0-8:a1+10].copy();s[:,:5,3]=0;s[:,-6:,3]=0;m=s[...,3]
        ok=cv2.connectedComponentsWithStats((m>40).astype(np.uint8));j=1+np.argmax(ok[2][1:,4]);s[ok[1]!=j]=0
        png(f"strip_{i}.png",s);g=cv2.cvtColor(s[...,:3],cv2.COLOR_BGR2GRAY).astype(np.float32);g=g/max(1,np.median(g[m>200]));w=s.copy()
        for q,v in enumerate((226,238,243)): w[...,q]=np.clip(v*(.42+.58*np.clip(g,0,1.12)),0,255)
        png(f"linen_{i}.png",w);out.append((int(x0-8),96,s.shape[1],216))
    import json;json.dump([[int(v) for v in o] for o in out],open("strips.json","w"));print(out)
def garments():
    for f in glob.glob("t/*.png"):
        a=rd(f);b=os.path.basename(f)
        if b.startswith("face"): a,r=crop(a);print(b,r)
        png(b,a)
def figs():
    def edge(a):
        q=cv2.GaussianBlur(a[...,3],(0,0),1.1).astype(np.float32);a=a.copy();a[...,3]=np.clip((q-96)*1.75,0,255).astype(np.uint8)
        # colour bled outwards so that the edge keeps the cloth's own colour
        w=(rd_a:=(a[...,3]>250).astype(np.float32));b=cv2.GaussianBlur(a[...,:3].astype(np.float32)*w[...,None],(0,0),2)/np.maximum(cv2.GaussianBlur(w,(0,0),2),1e-3)[...,None];k=(a[...,3]<=250)&(cv2.GaussianBlur(w,(0,0),2)>.02);a[...,:3][k]=np.clip(b[k],0,255).astype(np.uint8);return a
    for f in glob.glob("f/*.png"): png("h_"+os.path.basename(f),edge(rd(f)))
    r=np.random.default_rng(3)
    for f in glob.glob("c/*.png"):
        a=rd(f)
        if "hero" not in f:
            # the drawing stops the way a brush does
            ys=np.where(a[...,3].max(1)>10)[0];y1=ys.max();H=a.shape[0]
            if y1>H-12:
                n=cv2.resize(cv2.GaussianBlur(r.random((1,a.shape[1]//5)).astype(np.float32),(0,0),.8),(a.shape[1],1),interpolation=cv2.INTER_CUBIC)[0];lim=y1-18-(n-n.min())/(n.max()-n.min())*H*.075;yy=np.arange(H)[:,None];a[...,3]=(a[...,3]*np.clip((lim[None]-yy)/2.2,0,1)).astype(np.uint8)
        if f.endswith("_ink.png"):
            b=a[...,:3].astype(np.int32);k=(b[...,2]-b[...,1]>70);t=(b[...,2:3]/232.);a[...,:3][k]=np.clip(np.array([132,74,52])*t[k]*1.1,0,255).astype(np.uint8)
        png("c_"+os.path.basename(f),a)
def slant(a,pts,S=2):
    m=np.zeros((a.shape[0]*S,a.shape[1]*S),np.uint8);cv2.fillPoly(m,[(np.array(pts,float)*S).astype(int)],255);m=cv2.resize(m,(a.shape[1],a.shape[0]),interpolation=cv2.INTER_AREA)
    al=a[...,3] if a.shape[2]==4 else np.full(a.shape[:2],255,np.uint8);return np.dstack([a[...,:3],(al.astype(int)*m//255).astype(np.uint8)])
def d2():
    # the slanted window on the village, and the drawn face
    a=cv2.resize(rd("r/room.png")[...,:3],(1600,900),interpolation=cv2.INTER_AREA);a=cv2.GaussianBlur(a,(0,0),4)[:,40:1000];a=np.clip(a.astype(np.float32)*.92+np.array([20,24,28]),0,255).astype(np.uint8)
    png("win_room.png",slant(a,[(0,0),(905,0),(716,900),(0,900)]))
    p="c/hero_col.png"
    if os.path.exists(p):
        c=rd(p);print(c.shape)
        K=2;H,W=304*K,470*K;f=np.zeros((H,W,3),np.uint8);f[:]=(51,138,240)
        yy,xx=np.mgrid[0:H,0:W];g=11*K
        for j in range(H//g*2):
            for i in range(W//g+1):
                x=i*g+(j%2)*g//2;y=int(j*g*.87);r=g*.55*max(0,(x/W)*.9+(1-y/H)*.5-.62)
                if r>1 and y<H+g: cv2.circle(f,(x*4,y*4),int(r*4),(26,98,201),-1,cv2.LINE_AA,2)
        fx0,fy0,fw=FACE;q=c[fy0:fy0+int(fw*H/W),fx0:fx0+fw];q=cv2.resize(q,(W,H),interpolation=cv2.INTER_AREA);f=comp(f,q)
        d=.21*H;pts=[(0,46*K),(W-4,0),(W-4-d,H),(0,H)];o=slant(f,pts)
        cv2.polylines(o,[np.array([(0,46*K),(W-6,2)],int)],False,(28,24,23,255),7*K//2,cv2.LINE_AA);cv2.polylines(o,[np.array([(W-6,2),(int(W-6-d),H)],int)],False,(28,24,23,255),7*K//2,cv2.LINE_AA);png("cut_face.png",o)
FACE=(455,222,440)
BAR={"seal":(1.75,.50,.40),"easy":(1.6,.5,.40),"sky":(1.5,.45,.40),"tired":(1.6,.5,.42),"hungry":(1.6,.5,.40)}
def bars():
    for k,(z,ax,ay) in BAR.items():
        if not os.path.exists(f"c/{k}.png"): continue
        c,_=crop(rd(f"c/{k}.png"));h,w=c.shape[:2];S=900/h*.92*z/1.6;c=cv2.resize(c,None,fx=S,fy=S,interpolation=cv2.INTER_AREA if S<1 else cv2.INTER_CUBIC);h,w=c.shape[:2]
        W,H=361,900;o=np.zeros((H,W,4),np.uint8);ox=int(W/2-w*ax);oy=int(H-h*1.0+30)
        for y in range(max(0,oy),min(H,oy+h)):
            x0,x1=max(0,ox),min(W,ox+w);o[y,x0:x1]=c[y-oy,x0-ox:x1-ox]
        png(f"bar_{k}.png",slant(o,[(189,0),(361,0),(172,900),(0,900)]))
def nice():
    a=cv2.resize(rd("w/c_hero_nice.png"),(1350,1350),interpolation=cv2.INTER_CUBIC);o=np.zeros((900,712,4),np.uint8);o[:]=a[112:1012,318:1030];png("d2_nice.png",slant(o,[(0,0),(701,0),(512,900),(0,900)]))
def banner():
    # a strip of linen, hung: the drawing is brushed on it
    n=rd("w/linen_4.png")
    for nm,w,h in (("banner.png",412,636),("banner_side.png",132,564)):
        a=cv2.resize(n[6:-4,4:-6],(w,h),interpolation=cv2.INTER_CUBIC);a[...,:3]=np.clip(a[...,:3].astype(np.float32)*1.05,0,255).astype(np.uint8);png(nm,a)
if __name__=="__main__":
    for k in sys.argv[1:]: globals()[k]()
