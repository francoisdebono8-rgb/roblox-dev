"""Shared edit kit of the staged clips: time map, picture, words, bubbles, hits, export."""
import sys,os,math,subprocess,numpy as np,cv2
K_='/home/claude/roblox-dev/games/ninja-duel/tools/marketing/video';sys.path.insert(0,K_)
import nd_kit as K, series_sound as V
from PIL import Image,ImageDraw,ImageFilter
W,H,FPS=1080,1920,30
GOLD,CREAM,INK=(255,196,64),K.CREAM,K.INK
class Edit:
    """seg: (scene from, to, speed) | ('hold', scene, seconds). src: file, start of the scene in the file."""
    def __init__(s,src,start,seg):
        s.map=[];t=0
        for g in seg:
            d=g[2] if g[0]=='hold' else (g[1]-g[0])/g[2];s.map.append((t,t+d,g));t+=d
        s.end=t;s.start=start;s.caps=[];s.bubs=[];s.hits=[];s.cuts=[];s.extra=None;s.look=None;s.cta=None;s.src=src;s.f=None
    def load(s):
        s.f=[]                                                         # src: file, or [(file, start, from scene time)]
        for file,start,frm in (s.src if isinstance(s.src,list) else [(s.src,s.start,-1)]):
            v=cv2.VideoCapture(file);T,F=[],[];R=[]                    # only the pictures the edit uses are kept
            for x0,x1,g in s.map:
                p,q_=(g[1],g[1]) if g[0]=='hold' else (g[0],g[1])
                if p>=frm and p-frm<100:R.append((start+p-.12,start+q_+.12))
            for p in getattr(s,'more',[]):
                if p>=frm and p-frm<100:R.append((start+p-.12,start+p+.12))
            end=max([r[1] for r in R],default=0)
            while True:
                ok=v.grab()
                if not ok:break
                t=v.get(cv2.CAP_PROP_POS_MSEC)/1000
                if t>end+.2:break
                if any(x<=t<=y for x,y in R):ok,q=v.retrieve();T.append(t);F.append(q)
            s.f.append((np.array(T),F,start,frm))
    def scene(s,t):
        for a,b,g in s.map:
            if a<=t<b or (b==s.end and t>=a):return g[1] if g[0]=='hold' else g[0]+(t-a)*g[2]
    def out(s,sc):
        for a,b,g in s.map:
            if g[0]!='hold' and g[0]<=sc<g[1]:return a+(sc-g[0])/g[2]
        return s.end
    def grab(s,sc):
        if s.f is None:s.load()
        T,F,start,_=[x for x in s.f if sc>=x[3]][-1];i=int(np.clip(np.searchsorted(T,start+sc+.002)-1,0,len(F)-1));q=F[i];h=int(q.shape[1]*H/W);y=(q.shape[0]-h)//2
        return cv2.resize(q[y:y+h],(W,H),interpolation=cv2.INTER_CUBIC)
    def cap(s,rows,a,b,cy,**k):s.caps.append(dict(im=words(rows,**k),a=a,b=b,cy=cy,id=str(rows)))
    def bub(s,text,a,b,x,y,size=74,flip=False):s.bubs.append((bubble(text,size,flip),a,b,x,y))
    def frame(s,i):
        t=i/FPS;sc=s.scene(t);f=s.grab(sc);f=s.look(f,sc,t) if s.look else vig(grade(f),.7)
        for h,amp in s.hits:
            u=t-h
            if -1/60<=u<.42:e=math.exp(-u*8);f=zoom(f,1+.09*e*amp,16*amp*e*math.sin(u*90),12*amp*e*math.cos(u*80),1.1*e*math.sin(u*70))
            if 0<=u+1/60<2.2/FPS:f=cv2.addWeighted(f,.42,np.full_like(f,255),.58,0)
        for c in s.cuts:
            u=t-c
            if 0<=u<.16:f=zoom(f,1.06-.06*u/.16)
        if s.extra:f=s.extra(f,sc,t)
        for c in s.caps:
            if c['a']<=t<c['b']:u=t-c['a'];k=1 if c['a']==0 else back(.35+u/.16) if u<.11 else 1;q=scaled(c['id'],c['im'],k);over(f,q,(W-q.width)//2,c['cy']-q.height//2,min(1,.4+u/.08) if c['a'] else 1)
        for im,a,b,x,y in s.bubs:
            if a<=t<b:u=t-a;q=scaled(id(im),im,back(.3+u/.17) if u<.13 else 1);over(f,q,x-q.width//2,y-q.height//2)
        u=t-(s.end-1.35)
        if s.cta and u>0:over(f,K.cta3(u,'Earth',s.cta,y=1520),0,0)
        return f
    def stills(s,ts,name,cols=8):
        o=[]
        for t in ts:
            q=cv2.resize(s.frame(int(round(t*FPS))),(236,420),interpolation=cv2.INTER_AREA);cv2.putText(q,'%.2f'%t,(6,414),0,.5,(255,255,255),2,cv2.LINE_AA);cv2.putText(q,'%.2f'%t,(6,414),0,.5,(0,0,200),1,cv2.LINE_AA);o.append(q)
        while len(o)%cols:o.append(o[0]*0)
        cv2.imwrite(name,np.vstack([np.hstack(o[i:i+cols]) for i in range(0,len(o),cols)]),[1,90])
    def export(s,wav,name):
        p=subprocess.Popen(['ffmpeg','-v','error','-y','-f','rawvideo','-pix_fmt','bgr24','-s',f'{W}x{H}','-r',str(FPS),'-i','-','-i',wav,'-c:v','libx264','-preset','medium','-crf','17','-pix_fmt','yuv420p','-af','loudnorm=I=-14:TP=-1.5:LRA=9,aresample=192000,alimiter=limit=0.84:level=false','-ar','48000','-c:a','aac','-b:a','192k','-shortest','-movflags','+faststart',name],stdin=subprocess.PIPE)
        for i in range(int(s.end*FPS)):p.stdin.write(s.frame(i).tobytes())
        p.stdin.close();return p.wait()
def grade(f,c=1.10,s=1.10,b=0):
    f=cv2.convertScaleAbs(f,alpha=c,beta=-128*(c-1)+b);h=cv2.cvtColor(f,cv2.COLOR_BGR2HSV);h[...,1]=cv2.convertScaleAbs(h[...,1],alpha=s);return cv2.cvtColor(h,cv2.COLOR_HSV2BGR)
yy,xx=np.mgrid[0:H,0:W].astype(np.float32);VIG=np.clip(1.10-.62*(((xx-W/2)/W)**2*1.5+((yy-H*.48)/H)**2*1.3),0,1);VC={}
def vig(f,k=1.):
    if k not in VC:VC[k]=cv2.merge([1-(1-VIG)*k]*3)
    return cv2.multiply(f,VC[k],dtype=cv2.CV_8U)
def zoom(f,z,dx=0,dy=0,r=0):M=cv2.getRotationMatrix2D((W/2,H/2),r,z);M[0,2]+=dx;M[1,2]+=dy;return cv2.warpAffine(f,M,(W,H),flags=cv2.INTER_LINEAR,borderMode=cv2.BORDER_REFLECT)
def over(f,im,x,y,a=1.):
    q=np.asarray(im);h,w=q.shape[:2];x,y=int(x),int(y);x0,y0=max(0,x),max(0,y);x1,y1=min(W,x+w),min(H,y+h)
    if x1<=x0 or y1<=y0:return
    q=q[y0-y:y1-y,x0-x:x1-x];A=cv2.merge([q[...,3]]*3).astype(np.uint16);A=(A*a).astype(np.uint16) if a<1 else A
    r=f[y0:y1,x0:x1].astype(np.uint16);c=q[...,2::-1].astype(np.uint16);f[y0:y1,x0:x1]=((c*A+r*(255-A)+127)//255).astype(np.uint8)
def back(u):u=min(1,max(0,u));c=1.9;return 1+(c+1)*(u-1)**3+c*(u-1)**2
CACHE={}
def scaled(key,im,k):
    k=round(max(.05,k),2);q=(key,k)
    if q not in CACHE:CACHE[q]=im if k==1 else im.resize((max(1,int(im.width*k)),max(1,int(im.height*k))),Image.BILINEAR)
    return CACHE[q]
def words(rows,size=150,big=None,col=None):
    im=[]
    for r in rows:
        r=[(x.strip('*'),'*' in x) for x in r.split()] if isinstance(r,str) else r
        ps=[K.blade_inked(w,big if h and big else size,fill=(col or GOLD) if h else CREAM,slit=CREAM if h else GOLD,stroke=13) for w,h in r];ps=[p.crop(p.getbbox()) for p in ps];gap=int(size*.16)
        w=sum(p.width for p in ps)+gap*(len(ps)-1);h=max(p.height for p in ps);L=Image.new('RGBA',(w,h),(0,0,0,0));x=0
        for p in ps:L.alpha_composite(p,(x,h-p.height));x+=p.width+gap
        im.append(L)
    ov=-int(size*.03);w=max(i.width for i in im);h=sum(i.height for i in im)-ov*(len(im)-1);L=Image.new('RGBA',(w,h),(0,0,0,0));y=0
    for i in im:L.alpha_composite(i,((w-i.width)//2,y));y+=i.height-ov
    L=K.shadowed(L,radius=12,alpha=.6);m=1010
    return L.resize((m,int(L.height*m/L.width)),Image.LANCZOS) if L.width>m else L
def bubble(text,size=74,flip=False,dx=0):
    f=K.font('body_bold',size);d=ImageDraw.Draw(Image.new('RGBA',(1,1)));tw=int(d.textlength(text,font=f));w_,h_=tw+92,150;L=Image.new('RGBA',(w_+24,h_+92),(0,0,0,0));d=ImageDraw.Draw(L);cx=w_//2+12
    for g,c in((11,INK),(0,CREAM)):
        d.rounded_rectangle((12-g,12-g,w_+12+g,h_+12+g),40+g//2,fill=c+(255,));d.polygon([(cx-34-g,h_+6),(cx+34+g,h_+6),(cx,h_+70+g*1.6)],fill=c+(255,))
    if flip:L=L.transpose(Image.FLIP_TOP_BOTTOM);d=ImageDraw.Draw(L)
    d.text((58,(12 if not flip else 80)+(150-size*1.25)/2),text,font=f,fill=INK+(255,));return K.shadowed(L,radius=10,alpha=.45)
def pluck(f,dur=.5,b=.996):
    n=int(V.SR*dur);p=max(2,int(V.SR/f));r=np.random.RandomState(int(f));buf=r.uniform(-1,1,p);o=np.zeros(n)
    for k in range(0,n,p):m_=min(p,n-k);o[k:k+m_]=buf[:m_];buf=b*.5*(buf+np.roll(buf,1))
    return o*np.minimum(1,np.arange(n)[::-1]/(V.SR*.03))
def tone(f0,f1,dur,g=1.,vib=0):
    n=int(V.SR*dur);q=np.arange(n)/V.SR;f=f0+(f1-f0)*q/dur;ph=2*np.pi*np.cumsum(f*(1+vib*np.sin(2*np.pi*6*q)))/V.SR;e=np.minimum(1,q/.01)*np.minimum(1,(dur-q)/.05);return g*e*(np.sin(ph)+.3*np.sin(2*ph)+.12*np.sin(3*ph))
def poof(dur=.5,seed=1):
    n=int(V.SR*dur);r=np.random.RandomState(seed).randn(n);r=np.convolve(r,np.ones(14)/14,'same');q=np.arange(n)/V.SR;return r*np.minimum(1,q/.008)*np.exp(-q*8)*2.6
def knock(f=420,dur=.16):
    n=int(V.SR*dur);q=np.arange(n)/V.SR;return (np.sin(2*np.pi*f*q)+.6*np.sin(2*np.pi*f*2.76*q)+.3*np.sin(2*np.pi*f*5.4*q))*np.exp(-q*34)
class Track:
    def __init__(s,end,seed=2):s.n=int(V.SR*(end+.05));s.b=np.zeros(s.n);s.q=np.arange(s.n)/V.SR;s.end=end;np.random.seed(seed)
    def __call__(s,x,t,g=1.):V.add(s.b,x*g,max(0,int(t*V.SR)))
    def beat(s,bpm,g,quiet=()):
        bt=V.beat_track(s.end+.05,bpm=bpm,stop=s.end)[:s.n]*g
        for a,c in quiet:bt[(s.q>a-.02)&(s.q<c)]=0
        s.b[:len(bt)]+=bt
    def save(s,path):b=np.tanh(s.b*.75)/.75;f=int(.06*V.SR);b[-f:]*=np.linspace(1,0,f);V.write_wav(path,b)
