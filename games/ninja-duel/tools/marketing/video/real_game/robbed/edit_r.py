"""« I GOT ROBBED. » : the real game, cut from its own takes. edit_r.py still [t,..] | check | out.mp4"""
from edkit import *
import wave,subprocess as sp
RAW='/home/claude/cm/real/raw/';OUT=sys.argv[1];RD=(255,92,64);GO=(255,196,64)
# name, file, in, out, gain of its own sound
CUT=[('rob','A3',2.40,4.32,3.0),('wall','A5',2.00,3.08,3.0),('roof','A3',11.43,12.47,3.0),('roofs','A6',2.12,5.34,3.0),('water','A3',19.20,20.55,3.0),
     ('found','A5',9.32,10.58,2.0),('vs','A5',11.36,12.66,1.2),('fight','B1',2.17,4.80,.62),('fire','C1',2.35,5.44,1.35),('win','C1',6.02,8.82,1.2)]
S0,S1={},{};t=0
for n,f,a,b,g in CUT:k=int(round((b-a)*FPS));S0[n]=t;t+=k/FPS;S1[n]=t
END=t
IN={n:a for n,f,a,b,g in CUT}
def at(n,src):return S0[n]+src-IN[n]                       # time in the edit of an instant of a take
class Real(Edit):
    def __init__(s):
        s.map=[(0,END,(0,END,1.))];s.end=END;s.caps=[];s.bubs=[];s.hits=[];s.cuts=[];s.extra=None;s.look=None;s.cta=None;s.f=None;s.plan=[]
        P={}
        for n,f,a,b,g in CUT:
            if f not in P:P[f]=np.array([float(x) for x in sp.run(['ffprobe','-v','error','-select_streams','v','-show_entries','frame=pts_time','-of','csv=p=0',RAW+f+'.mp4'],capture_output=True,text=True).stdout.replace(',','').split()])
            i=int(np.argmin(abs(P[f]-a)));k=int(round((b-a)*FPS));s.plan+=[(f,i+j) for j in range(k)]
            print(n,'%.2f-%.2f'%(S0[n],S1[n]),f,'src',round(P[f][i],2),round(P[f][i+k-1],2),'drift %.3f'%(P[f][i+k-1]-P[f][i]-(k-1)/FPS))
    def load(s,only=None):
        want={}
        for j,(f,i) in enumerate(s.plan):
            if only is None or j in only:want.setdefault(f,set()).add(i)
        s.f=s.f or {}
        for f,w in want.items():
            w={i for i in w if (f,i) not in s.f}
            if not w:continue
            v=cv2.VideoCapture(RAW+f+'.mp4');i=0;m=max(w)
            while i<=m and v.grab():
                if i in w:_,im=v.retrieve();s.f[f,i]=cv2.imencode('.jpg',im,[1,97])[1]
                i+=1
    def grab(s,sc):
        if s.f is None:s.load()
        j=min(len(s.plan)-1,int(round(sc*FPS)));q=cv2.imdecode(s.f[s.plan[j]],1);h=int(q.shape[1]*H/W);y=max(0,(q.shape[0]-h)//2);return cv2.resize(q[y:y+h],(W,H),interpolation=cv2.INTER_AREA if q.shape[1]>W else cv2.INTER_CUBIC)
E=Real()
HIT=at('rob',3.12);LOG=at('fight',2.60);C=[at('fight',x) for x in (3.42,3.72,4.02,4.42)];BOOM=at('fire',3.20);STAMP=at('win',6.10)
E.hits=[(HIT,1.0),(BOOM,1.5)];SOFT=[(C[3],1.1),(LOG,.8),(C[0],.5),(C[1],.5),(C[2],.6),(S0['vs'],.8)]
def sharp(f):b=cv2.GaussianBlur(f,(0,0),1.4);return cv2.addWeighted(f,1.16,b,-.16,0)
def look(f,sc,t):
    f=sharp(grade(f,1.03,1.03))
    for h_,a_ in SOFT:
        u=t-h_
        if 0<=u<.42:e=math.exp(-u*8);f=zoom(f,1+.05*e*a_,13*a_*e*math.sin(u*90),11*a_*e*math.cos(u*80),.7*e*math.sin(u*70))
    return f
E.look=look
E.cap(['I GOT *ROBBED.*'],0,S1['rob'],1556,size=165,big=190,col=RD)
E.cap(['HE TOOK','THE *ROOFS.*'],S0['wall'],S1['roof'],1500,size=150,big=190,col=GO)
E.cap(['SO *DID* *I.*'],S0['roofs'],S0['roofs']+1.9,1560,size=190,big=230,col=GO)
E.cap(['WATER *TOO.*'],S0['water'],S1['water'],1590,size=170,big=210,col=GO)
E.cap(['NICE *TRY.*'],LOG+.12,C[0]-.06,1480,size=170,big=210,col=GO)
E.cap(['WITH *INTEREST.*'],S0['win']+.35,S1['win']-1.42,1500,size=140,big=170,col=GO)
E.cta='SOON ON ROBLOX'
def pill(text,size=44,bg=INK,fg=CREAM):
    f=K.font('body_bold',size);w=int(ImageDraw.Draw(Image.new('RGBA',(1,1))).textlength(text,font=f))+64;L=Image.new('RGBA',(w,size+36),(0,0,0,0));d=ImageDraw.Draw(L);d.rounded_rectangle((0,0,w-1,size+35),(size+36)//2,fill=bg+(235,));d.text((32,(size+36-size*1.25)/2),text,font=f,fill=fg+(255,));return L
TAG=pill('NARUTO FAN GAME  •  ALL IN-GAME')
def extra(f,sc,t):
    if t<S1['rob']:over(f,TAG,(W-TAG.width)//2,1672)
    return f
E.extra=extra
def noise(dur,w,seed):n=int(V.SR*dur);r=np.random.RandomState(seed).randn(n);return np.convolve(r,np.ones(w)/w,'same')*math.sqrt(w)
def splash(dur,seed,k=9):n=int(V.SR*dur);q=np.arange(n)/V.SR;r=noise(dur,5,seed);r=r-np.convolve(r,np.ones(60)/60,'same');return r*np.exp(-q*k)*np.minimum(1,q/.006)
def fire(dur,seed,a=.05,d=.2):
    n=int(V.SR*dur);q=np.arange(n)/V.SR;r=noise(dur,60,seed)*.8+noise(dur,14,seed+1)*.25;c=np.random.RandomState(seed+2);k=np.zeros(n)
    for i in c.randint(0,n,int(dur*26)):m=min(n-i,400);k[i:i+m]+=c.uniform(.3,1)*np.exp(-np.arange(m)/70)*c.choice([-1,1])
    return (r+k*.5)*np.minimum(1,q/a)*np.minimum(1,(dur-q)/d)*(.8+.2*np.sin(q*37))
def src(f):
    x=sp.run(['ffmpeg','-v','error','-i',RAW+f+'.mp4','-f','f32le','-ac','1','-ar',str(V.SR),'-'],capture_output=True).stdout;return np.frombuffer(x,np.float32).astype(np.float64)
def sound(path):
    A=Track(E.end,11);SR=V.SR
    def dec(d,w,seed,k):return noise(d,w,seed)*np.exp(-np.arange(int(SR*d))/SR*k)
    def step(t,g=.5,f=95):A(V.taiko(.14,f),t,g);A(poof(.10,int(t*100)),t,.10*g)
    # the game's own sound, cut with its pictures
    W_={f:src(f) for f in {c[1] for c in CUT}}
    for n,f,a,b,g in CUT:
        x=W_[f][int(a*SR):int((a+S1[n]-S0[n])*SR)].copy();m=int(.012*SR);x[:m]*=np.linspace(0,1,m);x[-m:]*=np.linspace(1,0,m);A(x,S0[n],g)
    # a quiet evening, then him
    bpm=152;st=60/bpm/4;D=[146.8,174.6,196.,220.,261.6,293.7,349.2,392.]
    for i,n in enumerate((3,2,3)):A(pluck(D[n],.5),.02+.2*i,.5)
    A(V.whoosh(.5),HIT-.55,1.3);A(tone(700,190,.42,.10),HIT-.50);A(V.impact(1.0),HIT,1.9);A(V.taiko(1.,40),HIT,1.8);A(dec(.3,20,3,12),HIT,.7)
    z=at('rob',3.52);A(V.whoosh(.35),z-.05,1.2)
    for k,f_ in enumerate((880,1175,1480)):A(V.ting(.4,f_*2),HIT+.22+.05*k,.30)
    # the chase: drums all the way to the lake
    a0,a1=S0['wall'],S1['water'];M=[0,0,3,2,-1,4,3,2,0,0,5,4,-1,3,2,-1]
    bt=V.beat_track(a1-a0+.05,bpm=bpm,stop=a1-a0);A(bt[:int((a1-a0)*SR)]*.62,a0)
    def riff(a,b,g=1.):
        for i in range(int((b-a)/st)):
            t=a+i*st;n=M[i%16]
            if n>=0:A(pluck(D[n],.28),t,.36*g)
            if i%4==0:A(V.taiko(.3,56 if i%8==0 else 76),t,.60*g)
            if i%16==0:A(pluck(D[(0,2,3,1)[(i//16)%4]]/2,.8,.998),t,.42*g)
    riff(a0,a1)
    for k in range(4):step(a0+.02+.11*k,.6)
    w=at('wall',2.46);[step(w+.085*k,.75,120) for k in range(7)];A(V.whoosh(.6),w,1.0)
    r=S0['roof'];A(V.whoosh(.4),r-.12,1.1);A(V.taiko(.4,60),at('roof',11.72),1.0);[step(at('roof',11.78)+.10*k,.6,110) for k in range(7)]
    for s_ in (2.62,3.62,4.90):A(V.whoosh(.45),at('roofs',s_),1.25)
    for s_ in (4.10,):A(V.taiko(.4,58),at('roofs',s_),1.1)
    [step(S0['roofs']+.10*k,.55,110) for k in range(4)];[step(at('roofs',4.14)+.10*k,.55,110) for k in range(6)]
    for k in range(int((S1['water']-S0['water'])/.105)):A(splash(.22,60+k,16),S0['water']+.105*k,.50);step(S0['water']+.105*k,.35,130)
    # you found me
    q=S0['found'];A(V.taiko(1.,38),q+.02,1.5);A(V.heartbeat(),q+.35,1.0);A(V.heartbeat(),q+.85,1.1)
    v=S0['vs'];A(V.impact(1.),v,1.4);A(V.taiko(1.,40),v,1.7);A(V.taiko(1.,46),at('vs',12.28),1.5);A(V.whoosh(.3),at('vs',12.28)-.12,1.0)
    # the fight
    f0=S0['fight'];f1=at('fire',2.42);bt=V.beat_track(f1-f0+.05,bpm=bpm,stop=f1-f0);A(bt[:int((f1-f0)*SR)]*.50,f0);riff(f0,f1,.8)
    A(V.whoosh(.4),LOG-.30,1.2);A(poof(.6,41),LOG+.05,1.0);A(knock(250,.12),LOG+.10,1.2);A(knock(190,.12),LOG+.42,.8)
    for c,g in zip(C,(1.,1.,1.1,1.7)):A(V.impact(.7),c,.75*g);A(V.taiko(.6,48),c,.9*g)
    # the fire
    i0=at('fire',2.45);A(tone(98,220,BOOM-i0,.16,.012),i0);A(V.whoosh(.7),BOOM-.62,1.3);A(V.impact(1.9),BOOM,2.6);A(V.taiko(1.6,27),BOOM,2.6);A(dec(1.6,46,6,1.9),BOOM,.95);A(fire(1.25,33,.02,.4),BOOM,1.1)
    h=at('fire',4.45);A(V.heartbeat(),h,1.0);A(pluck(D[0],1.4,.999),h,.6)
    # paid back
    w=S0['win'];A(V.taiko(1.0,38),STAMP,1.8);A(V.impact(.9),STAMP,1.2);[A(pluck(x,1.2,.999),w+.12+.075*i,.62) for i,x in enumerate((293.7,349.2,440.,587.3,880.))]
    for k in range(9):A(V.ting(.3,2600+90*k),w+.55+.055*k,.20)
    y=E.end-1.32;A(V.whoosh(.3),y-.12,.7);A(V.taiko(1.0,38),y+.04,1.9);A(V.impact(1.0),y+.04,.9);[A(pluck(x,1.3,.999),y+.06+.05*i,.5) for i,x in enumerate((146.8,220.,293.7))]
    A.save(path)
if __name__=='__main__':
    print('length %.2f'%END,'hit %.2f log %.2f boom %.2f'%(HIT,LOG,BOOM),'combo',np.round(C,2))
    if OUT=='still':
        ts=[float(x) for x in sys.argv[2].split(',')] if len(sys.argv)>2 else list(np.arange(.02,END,.4));E.load({int(round(x*FPS)) for x in ts});E.stills(ts,'ed.jpg',10)
    elif OUT=='check':
        E.load();p=None;r=[]
        for j in range(len(E.plan)):
            q=cv2.resize(cv2.imdecode(E.f[E.plan[j]],1),(276,492),interpolation=cv2.INTER_AREA)
            if p is not None and cv2.absdiff(q,p).mean()<.05:r.append(round(j/FPS,2))
            p=q
        print('repeated',r)
    else:sound('s.wav');sys.exit(E.export('s.wav',OUT))
