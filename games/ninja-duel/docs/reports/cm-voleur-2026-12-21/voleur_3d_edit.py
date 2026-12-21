"""The thief's clip, edited: the staged take, the wanted poster, the words, the sound."""
import sys,os,math,subprocess,numpy as np,cv2
K_='/home/claude/roblox-dev/games/ninja-duel/tools/marketing/video';sys.path.insert(0,K_)
import nd_kit as K, series_sound as V
from PIL import Image,ImageDraw,ImageFilter
W,H,FPS=1080,1920,30;S1,S2=float(sys.argv[1]),float(sys.argv[2]);OUT=sys.argv[3]
# ---- time: (scene from, to, speed) | ('hold', scene, seconds) | ('poster', seconds)
SEG=[(.04,1.7,1),(1.7,3.05,1),('hold',3.05,.10),(3.05,4.0,1),(4.0,4.80,.80),(4.80,5.1,1),(5.1,6.7,1),('poster',1.55),(8.0,10.1,1),(10.1,11.75,1),(11.75,12.45,.80),(12.45,13.05,.95),(13.05,13.79,.72),(13.79,14.14,1),('hold',14.14,.15),(14.14,14.60,.85),(14.64,16.38,1),(16.44,19.2,1)]
MAP=[];t=0
for s in SEG:
    d=s[2] if s[0]=='hold' else s[1] if s[0]=='poster' else (s[1]-s[0])/s[2];MAP.append((t,t+d,s));t+=d
END=t
def scene(t):
    for a,b,s in MAP:
        if a<=t<b or b==END and t>=a: return ('hold',s[1]) if s[0]=='hold' else ('poster',t-a) if s[0]=='poster' else ('go',s[0]+(t-a)*s[2])
def out(sc):                                                          # scene time -> clip time
    for a,b,s in MAP:
        if s[0] in('hold','poster'):continue
        if s[0]<=sc<s[1]: return a+(sc-s[0])/s[2]
    return END
PO=[a for a,b,s in MAP if s[0]=='poster'][0]
# ---- pictures
def load(f):
    v=cv2.VideoCapture(f);T=[];F=[]
    while True:
        ok,q=v.read()
        if not ok:break
        T.append(v.get(cv2.CAP_PROP_POS_MSEC)/1000);F.append(q)
    return np.array(T),F
T1,F1=load('h8.mp4')
def grab(sc):
    T,F,x=T1,F1,S1+sc;i=int(np.clip(np.searchsorted(T,x+.002)-1,0,len(F)-1));q=F[i]
    h=int(q.shape[1]*H/W);y=(q.shape[0]-h)//2;return cv2.resize(q[y:y+h],(W,H),interpolation=cv2.INTER_CUBIC)
def grade(f,c=1.10,s=1.10,b=0):
    f=cv2.convertScaleAbs(f,alpha=c,beta=-128*(c-1)+b);h=cv2.cvtColor(f,cv2.COLOR_BGR2HSV);h[...,1]=cv2.convertScaleAbs(h[...,1],alpha=s);return cv2.cvtColor(h,cv2.COLOR_HSV2BGR)
yy,xx=np.mgrid[0:H,0:W].astype(np.float32);VIG=np.clip(1.10-.62*(((xx-W/2)/W)**2*1.5+((yy-H*.48)/H)**2*1.3),0,1)
def vig(f,k=1.): return cv2.multiply(f,cv2.merge([1-(1-VIG)*k]*3),dtype=cv2.CV_8U)
def zoom(f,z,dx=0,dy=0,r=0): M=cv2.getRotationMatrix2D((W/2,H/2),r,z);M[0,2]+=dx;M[1,2]+=dy;return cv2.warpAffine(f,M,(W,H),flags=cv2.INTER_LINEAR,borderMode=cv2.BORDER_REFLECT)
def over(f,im,x,y,a=1.):
    q=np.asarray(im);h,w=q.shape[:2];x0,y0=max(0,x),max(0,y);x1,y1=min(W,x+w),min(H,y+h)
    if x1<=x0 or y1<=y0:return
    q=q[y0-y:y1-y,x0-x:x1-x];A=cv2.merge([q[...,3]]*3).astype(np.uint16)
    A=(A*a).astype(np.uint16) if a<1 else A;r=f[y0:y1,x0:x1].astype(np.uint16);c=q[...,2::-1].astype(np.uint16);f[y0:y1,x0:x1]=((c*A+r*(255-A)+127)//255).astype(np.uint8)
def back(u): u=min(1,max(0,u));c=1.9;return 1+(c+1)*(u-1)**3+c*(u-1)**2
CACHE={}
def scaled(key,im,k):
    k=round(max(.05,k),2);q=(key,k)
    if q not in CACHE: CACHE[q]=im if k==1 else im.resize((max(1,int(im.width*k)),max(1,int(im.height*k))),Image.BILINEAR)
    return CACHE[q]
GOLD,CREAM,INK=(255,196,64),K.CREAM,K.INK
def words(rows,size=150,big=None):
    """rows of (word, hot): the blade-cut letters, cream or gold"""
    im=[]
    for r in rows:
        ps=[K.blade_inked(w,big if h and big else size,fill=GOLD if h else CREAM,slit=CREAM if h else GOLD,stroke=13) for w,h in r];ps=[p.crop(p.getbbox()) for p in ps];gap=int(size*.13)
        w=sum(p.width for p in ps)+gap*(len(ps)-1);h=max(p.height for p in ps);L=Image.new('RGBA',(w,h),(0,0,0,0));x=0
        for p in ps:L.alpha_composite(p,(x,h-p.height));x+=p.width+gap
        im.append(L)
    ov=-int(size*.03);w=max(i.width for i in im);h=sum(i.height for i in im)-ov*(len(im)-1);L=Image.new('RGBA',(w,h),(0,0,0,0));y=0
    for i in im:L.alpha_composite(i,((w-i.width)//2,y));y+=i.height-ov
    L=K.shadowed(L,radius=12,alpha=.6);m=1010
    return L.resize((m,int(L.height*m/L.width)),Image.LANCZOS) if L.width>m else L
def cap(rows,a,b,cy,**k): return dict(im=words(rows,**k),a=a,b=b,cy=cy,id=str(rows))
w=lambda s:[(x.strip('*'),'*' in x) for x in s.split()]
CAPS=[cap([w('THIS GUY JUST'),w('*STOLE* YOUR'),w('*MONEY.*')],0,out(1.699),1290,size=158),
 cap([w('5 SECONDS EARLIER')],out(1.72),out(2.75),1470,size=92),
 cap([w("NORMALLY YOU'D"),w('BE *BROKE.*')],out(5.16),PO,410,size=138,big=190),
 cap([w('HERE YOU'),w('*HUNT* HIM.')],PO+.05,out(8.0),330,size=142,big=170),
 cap([w("HE'S *FAST.*")],out(8.1),out(9.95),1430,size=170),
 cap([w('SO YOU RUN')],out(10.12),out(10.949),1560,size=170),cap([w('*UP* *WALLS.*')],out(10.97),out(11.74),400,size=200),
 cap([w('*FOUND* HIM.')],out(12.62),out(13.049),1480,size=176),
 cap([w('YOU GET IT'),w('*ALL* *BACK.*')],out(14.68),out(15.55),1440,size=138,big=176),
 cap([w('PLUS A'),w('*BOUNTY.*')],out(15.56),out(16.37),1440,size=138,big=196),
 cap([w('WHAT HAPPENS'),w('TO HIM *NEXT?*')],out(16.5),END+1,350,size=142,big=170)]
def bubble(text,size=74):
    f=K.font('body_bold',size);d=ImageDraw.Draw(Image.new('RGBA',(1,1)));tw=int(d.textlength(text,font=f));w_,h_=tw+92,150;L=Image.new('RGBA',(w_+24,h_+92),(0,0,0,0));d=ImageDraw.Draw(L)
    cx=w_//2+12
    for g,c in((11,INK),(0,CREAM)):
        d.rounded_rectangle((12-g+0,12-g,w_+12+g,h_+12+g),40+g//2,fill=c+(255,));d.polygon([(cx-34-g,h_+6),(cx+34+g,h_+6),(cx+(g*0),h_+70+g*1.6)],fill=c+(255,))
    d.text((12+46,12+28),text,font=f,fill=INK+(255,));return K.shadowed(L,radius=10,alpha=.45)
BUB=[(bubble('Thanks for the Ryō!'),out(4.06),out(4.84),540,470),(bubble('Okay, okay! Not the face!',68),out(13.08),out(13.80),540,360)]
# ---- the purse's counter
def disc(r):
    k=4;L=Image.new('RGBA',(2*r*k,2*r*k),(0,0,0,0));d=ImageDraw.Draw(L);n=2*r*k-1;d.ellipse((0,0,n,n),fill=INK+(255,));d.ellipse((k*6,k*6,n-k*6,n-k*6),fill=(255,190,48,255));d.ellipse((k*13,k*13,n-k*13,n-k*13),fill=(255,216,104,255));q=int(r*k*.28);c=r*k;d.rectangle((c-q-k*4,c-q-k*4,c+q+k*4,c+q+k*4),fill=(196,128,20,255));d.rectangle((c-q,c-q,c+q,c+q),fill=INK+(255,));return L.resize((2*r,2*r),Image.LANCZOS)
DISC=disc(48)
def counter(n,col):
    key=('n',n,col)
    if key not in CACHE:
        f=K.font('title',112);s=f'{n} RYŌ';d=ImageDraw.Draw(Image.new('RGBA',(1,1)));tw=int(d.textlength(s,font=f));L=Image.new('RGBA',(tw+214,150),(0,0,0,0));d=ImageDraw.Draw(L);d.rounded_rectangle((0,0,tw+213,149),46,fill=INK+(222,));L.alpha_composite(DISC,(30,27));d.text((150,6),s,font=f,fill=col+(255,));CACHE[key]=L
    return CACHE[key]
def count(t):
    sc=scene(t)
    if sc[0]=='poster':return None
    s=sc[1]
    if 1.74<=s<3.05:return 300,CREAM,0
    if 3.05<=s<4.0:u=(t-out(3.06));return 300-int(60*min(1,max(0,u-.25)/.35)),CREAM if u<.25 else (255,112,92),max(0,1-abs(u-.55)*4)
    if 14.64<=s<16.40:
        u=t-out(14.65);v=out(15.56)-out(14.65);return (240+int(60*min(1,max(0,u-.1)/.55)),(255,216,104),max(0,1-abs(u-.65)*4)) if u<v else (300+int(30*min(1,(u-v)/.28)),(255,216,104),max(0,1-abs(u-v-.28)*4))
# ---- the poster: paper on the lane's end, the thief as Blender renders him
def poster():
    r=np.random.RandomState(4);w_,h_=800,1060;n=cv2.resize(r.rand(40,30).astype(np.float32),(w_,h_),interpolation=cv2.INTER_CUBIC)*.6+r.rand(h_,w_).astype(np.float32)*.4;base=np.array([226,203,160],np.float32)*(.90+.16*n)[...,None]
    e=np.minimum.reduce([*np.meshgrid(np.minimum(np.arange(w_),np.arange(w_)[::-1]),np.minimum(np.arange(h_),np.arange(h_)[::-1]))]).astype(np.float32);base*=(.72+.28*np.clip(e/90,0,1))[...,None]
    edge=(e>5+9*cv2.resize(r.rand(60,46).astype(np.float32),(w_,h_)));L=Image.fromarray(np.dstack([base.clip(0,255).astype('u1'),(edge*255).astype('u1')]),'RGBA');d=ImageDraw.Draw(L)
    f=K.font('title',250);s='WANTED';tw=d.textlength(s,font=f);d.text(((w_-tw)/2,-2),s,font=f,fill=(150,26,26,255))
    d.rectangle((78,262,w_-78,812),fill=(58,48,56,255));d.rectangle((88,272,w_-88,802),fill=(196,120,44,255));win=Image.new('RGBA',(w_,h_),(0,0,0,0));wd=ImageDraw.Draw(win)
    for k in range(18):a=k*math.pi/9;wd.polygon([(w_/2,560),(w_/2+900*math.cos(a),560+900*math.sin(a)),(w_/2+900*math.cos(a+.17),560+900*math.sin(a+.17))],fill=(224,150,60,255))
    b=Image.open('/home/claude/cm/serie/j10/t_bust.png').convert('RGBA').resize((720,720),Image.LANCZOS);al=b.getchannel('A');ol=al
    for _ in range(2):ol=ol.filter(ImageFilter.MaxFilter(7))
    ink=Image.new('RGBA',b.size,INK+(0,));ink.putalpha(ol);ink.alpha_composite(b);win.alpha_composite(ink,(40,250));m=Image.new('L',(w_,h_),0);ImageDraw.Draw(m).rectangle((88,272,w_-88,802),fill=255);win.putalpha(Image.composite(win.getchannel('A'),Image.new('L',(w_,h_),0),m));L.alpha_composite(win)
    f=K.font('title',104);s='HE HAS YOUR RYŌ';tw=d.textlength(s,font=f);d.text(((w_-tw)/2,812),s,font=f,fill=(44,32,36,255));f=K.font('title',112);s='BOUNTY: 30';tw=d.textlength(s,font=f);d.text(((w_-tw)/2,918),s,font=f,fill=(150,26,26,255))
    for x in(40,w_-40):
        for y in(40,h_-40):d.ellipse((x-15,y-15,x+15,y+15),fill=(60,56,64,255));d.ellipse((x-9,y-11,x+3,y+1),fill=(150,150,160,255))
    return L
POST=poster();PB=None
def rain(f,t):
    L=np.zeros((H//2,W//2),np.uint8);r=np.random.RandomState(9)
    for k in range(120):
        x,y,v,l=r.randint(-60,W//2+60),r.rand()*1100,r.uniform(1500,2300),r.randint(26,60);Y=int((y+t*v)%1100)-80;cv2.line(L,(x,Y),(x-5,Y+l),int(r.randint(70,170)),1,cv2.LINE_AA)
    L=cv2.resize(L,(W,H),interpolation=cv2.INTER_LINEAR);return cv2.add(f,cv2.merge([L,L,(L*.88).astype('u1')]))
HITS=[out(3.055),out(14.145)];CUT=[out(1.7),out(5.1),PO,out(8.0),out(14.645)]
def frame(i):
    global PB
    t=i/FPS;m,s=scene(t)
    if m=='poster':
        if PB is None:PB=cv2.GaussianBlur(cv2.resize(grab(7.2),(W//4,H//4)),(0,0),7);PB=vig(grade(cv2.resize(PB,(W,H),interpolation=cv2.INTER_CUBIC),1.05,1.1,-46),1.3)
        k=min(1,s/.15);z=2.1-1.1*k**2+.035*max(0,s-.15);j=14*math.exp(-max(0,s-.15)*11)*math.sin(s*88) if s>.15 else 0;f=zoom(PB,1.06+.02*s,j*.5,j)
        P=POST.rotate(-5+(1-k)*16,expand=True,resample=Image.BICUBIC);q=scaled('p%.1f'%k if k<1 else 'P',P,z*.94);sh=Image.new('RGBA',q.size,(0,0,0,0));sh.putalpha(q.getchannel('A').point(lambda v:v*.45));over(f,sh,(W-q.width)//2+26+int(j),1130-q.height//2+34);over(f,q,(W-q.width)//2+int(j),1130-q.height//2+int(j*.6),min(1,s/.06))
    else:
        f=grab(s)
        if 5.1<=s<6.7:f=vig(cv2.convertScaleAbs(cv2.addWeighted(grade(f,.98,.42,-34),.86,np.full_like(f,(96,58,34)),.16,0)),1.35);f=rain(f,t)
        elif 14.64<=s<16.42:f=grade(f,1.10,1.18,6)
        else:f=vig(grade(f),.7)
        for h,amp in zip(HITS,(1.,1.5)):
            u=t-h
            if -1/60<=u<.42:e=math.exp(-u*8);f=zoom(f,1+.09*e*amp,16*amp*e*math.sin(u*90),12*amp*e*math.cos(u*80),1.1*e*math.sin(u*70))
            if 0<=u+1/60<2.2/FPS:f=cv2.addWeighted(f,.42,np.full_like(f,255),.58,0)
    for c in CUT:
        u=t-c
        if 0<=u<.09:f=cv2.addWeighted(f,.45+.55*u/.09,np.full_like(f,255),.55-.55*u/.09,0)
        if 0<=u<.16:f=zoom(f,1.07-.07*u/.16)
    n=count(t)
    if n: q=scaled(('c',n[0],n[1]),counter(n[0],n[1]),1+.16*n[2]);over(f,q,(W-q.width)//2,330-q.height//2)
    for c in CAPS:
        if c['a']<=t<c['b']: u=t-c['a'];k=1 if c['a']==0 else back(.35+u/.16) if u<.11 else 1;q=scaled(c['id'],c['im'],k);over(f,q,(W-q.width)//2,c['cy']-q.height//2,min(1,.4+u/.08) if c['a'] else 1)
    for im,a,b,x,y in BUB:
        if a<=t<b:u=t-a;q=scaled(id(im),im,back(.3+u/.17) if u<.13 else 1);over(f,q,x-q.width//2,y-q.height//2)
    u=t-(END-1.35)
    if u>0:over(f,K.cta3(u,'Earth','SOON ON ROBLOX',y=1520),0,0)
    return f
# ---- sound
def pluck(f,dur=.5,b=.996):
    n=int(V.SR*dur);p=max(2,int(V.SR/f));r=np.random.RandomState(int(f));buf=r.uniform(-1,1,p);o=np.zeros(n)
    for k in range(0,n,p):
        m_=min(p,n-k);o[k:k+m_]=buf[:m_];buf=b*.5*(buf+np.roll(buf,1))
    return o*np.minimum(1,np.arange(n)[::-1]/(V.SR*.03))
def sound(path):
    n=int(V.SR*(END+.05));b=np.zeros(n);A=lambda s,t,g=1.:V.add(b,s*g,max(0,int(t*V.SR)));np.random.seed(2);bpm=132;st=60/bpm/2
    D=[146.8,174.6,196.,220.,261.6,293.7,349.2,392.,440.];quiet=[(out(5.1),PO),(out(11.76),out(12.5)),(out(13.05),out(13.8))]
    bt=V.beat_track(END+.05,bpm=bpm,stop=END)[:n]*.40;q=np.arange(n)/V.SR
    for a,c in quiet:bt[(q>a-.02)&(q<c)]=0
    b+=bt;M=[5,5,3,5,7,5,3,2, 5,5,7,8,7,5,3,5];M2=[0,3,5,3,0,3,6,5]
    for k in range(int(END/st)):
        t=k*st
        if any(a-.05<=t<c for a,c in quiet) or PO<=t<PO+.5:continue
        ch=out(8.0)<=t<out(11.75);g=.30 if ch else .20
        if ch or k%2==0:A(pluck(D[M[k%16]]*(2 if ch else 1),.42),t,g)
        if k%8==0:A(pluck(D[M2[(k//8)%8]]/2,1.1,.998),t,.34)
    for k,f in enumerate((293.7,277.2,261.6,220.)):A(pluck(f,.9,.998),out(5.25)+k*.34,.30)                       # the sad line in the rain
    for k,f in enumerate((293.7,349.2,440.,587.3)):A(pluck(f,.5),out(14.66)+k*.09,.34)
    rn=np.random.randn(n);rn=np.convolve(rn,np.ones(6)/6,'same');g=np.clip((q-out(5.1))/.12,0,1)*np.clip((PO-q)/.10,0,1);b+=rn*g*.10
    for t in(.05,.22,.42,.66,.9,1.12,1.36):A(V.ting(.32,2700+200*math.sin(t*20)),t,.26)
    A(V.impact(.7),.0,.5);A(V.whoosh(.5),out(2.45),.7);A(V.whoosh(.35,False),out(2.78),.6);A(V.impact(1.2),HITS[0],1.25)
    for k in range(6):A(V.ting(.3,2300+k*170),HITS[0]+.10+k*.06,.24)
    A(V.whoosh(.3),out(3.5),.4);A(V.whoosh(.55),out(4.80),.8);A(V.ting(.5,3100),out(5.02),.3);A(V.ting(.8,2100),out(5.75),.22)
    A(V.whoosh(.18),PO,.8);A(V.impact(1.),PO+.14,1.15);A(V.taiko(.5,60),PO+.14,.8)
    for k in range(9):A(V.taiko(.13,170),out(8.05)+k*.225,.34);A(V.taiko(.11,210),out(8.05)+k*.225+.11,.24)
    for k in range(8):A(V.taiko(.13,240),out(10.15)+k*.20,.36)
    for t in(8.3,8.9,9.4,9.9,10.5,11.2):A(V.ting(.25,2900),out(t),.16)
    A(V.whoosh(.4),out(9.0),.4);A(V.whoosh(.5),out(10.02),.6);A(V.whoosh(.35),out(10.9),.45)
    for t in(11.80,11.92,12.04):A(V.ting(.3,2600),out(t),.26)
    A(V.heartbeat(),out(12.14),1.1);A(V.whoosh(.45),out(12.42),.8);A(V.impact(.7),out(12.81),.8)
    for t in(13.12,13.40,13.66):A(V.heartbeat(.13),out(t),.7)
    A(V.whoosh(.3),out(13.98),.9);A(V.impact(1.3),HITS[1],1.5);A(V.taiko(.7,52),HITS[1],1.1);A(V.whoosh(.6,False),HITS[1]+.1,.7)
    for k in range(9):A(V.ting(.3,2200+k*110),out(14.72)+k*.07,.24)
    for k in range(6):A(V.ting(.45,3000+k*180),out(15.58)+k*.055,.30)
    A(V.taiko(.6,60),out(16.46),.8);A(V.whoosh(.3),END-1.4,.4);A(V.impact(.8),END-1.32,.7)
    cr=np.sin(2*np.pi*(430+50*np.sin(2*np.pi*.8*q))*q)*(np.sin(2*np.pi*.8*q)>.72)*.03;b+=cr*(q>out(16.5))                 # the rope creaks
    b=np.tanh(b*.75)/.75;f=int(.06*V.SR);b[-f:]*=np.linspace(1,0,f);V.write_wav(path,b)
if __name__=='__main__':
    print('length %.2f'%END,'hits',[round(h,2) for h in HITS],'poster %.2f'%PO)
    if OUT=='still':
        ts=[float(x) for x in sys.argv[4].split(',')];o=[cv2.resize(frame(int(t*FPS)),(270,480),interpolation=cv2.INTER_AREA) for t in ts]
        while len(o)%7:o.append(o[0]*0)
        cv2.imwrite('ed.jpg',np.vstack([np.hstack(o[i:i+7]) for i in range(0,len(o),7)]),[1,90])
    else:
        sound('hunt.wav');p=subprocess.Popen(['ffmpeg','-v','error','-y','-f','rawvideo','-pix_fmt','bgr24','-s',f'{W}x{H}','-r',str(FPS),'-i','-','-i','hunt.wav','-c:v','libx264','-preset','medium','-crf','17','-pix_fmt','yuv420p','-af','loudnorm=I=-14:TP=-1.5:LRA=9','-ar','48000','-c:a','aac','-b:a','192k','-shortest','-movflags','+faststart',OUT],stdin=subprocess.PIPE)
        for i in range(int(END*FPS)):p.stdin.write(frame(i).tobytes())
        p.stdin.close();sys.exit(p.wait())
