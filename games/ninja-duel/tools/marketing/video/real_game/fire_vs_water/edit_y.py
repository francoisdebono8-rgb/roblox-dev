"""« FIRE VS WATER. » v4 : no effect between the scenes; the missing scenes are there and each shot is longer. edit_y.py still [t,..] | check | out.mp4"""
from edkit import *
import subprocess as sp
RAW='/home/claude/cm/real/raw/';OUT=sys.argv[1];RD=(255,92,64);GO=(255,196,64);BL=(96,200,255)
# name, take, in, out, gain of its own sound. A hitch of Studio (a gap in the take) is closed: the picture goes on from the next one.
CUT=[('perch','F1',2.72,4.02,3.0),('hit','F1',7.42,9.34,3.0),('wall','F1',11.62,13.16,3.0),('edge','F1',15.46,16.72,3.0),('roofs','F1',19.35,22.05,3.0),('dive','A4',14.46,15.05,1.5),('water','F1',23.78,25.15,3.0),
     ('found','A5',9.42,10.40,1.2),('you','A5',11.32,11.98,.8),('him','A5',12.23,12.66,.8),('stance','H1',10.42,10.88,1.0),
     ('weave','H1',4.36,4.855,1.0),('rush','H1',4.87,5.26,1.0),('down','H1',5.30,6.20,1.0),('after','H1',13.02,13.62,1.0),
     ('foe','H6',10.50,10.935,1.0),('breath','H4',4.72,5.09,1.0),('come','H6',5.40,5.46,1.0),('meet','H6',11.455,12.20,1.0),('guard','H6',4.32,4.84,1.0),
     ('trap','H2',10.42,13.62,.8),('charge','H5',10.12,10.72,1.0),('ball','H2',14.24,14.725,1.1),('blast','H2',14.74,15.86,1.1),('face','I1',10.65,12.32,.8)]
FAST={'foe':.72,'face':.62}
RAMP={'trap':[(11.02,12.02,1.9),(13.10,13.62,1.25)],'ball':[(14.46,14.64,.55),(14.64,14.74,.35)],'blast':[(14.74,15.10,.62)]}   # inside a shot, where nothing happens: faster; the ball, the blast: slower
FLOW={'charge','face','breath','foe','ball','blast'}                                    # quiet pictures of a slow take: the missing ones made from their neighbours, at the real speed
CROP={'foe':(1.12,.45,.40)}
HOLD=[('H1',5.081,9),('H1',5.845,7),('H1',5.965,3),('H6',5.440,5),('H6',11.460,14)]   # the hit-stops: the dragon under his feet, the ball above the foe, fire on water
P={}
def pts(f):
    if f not in P:P[f]=np.array([float(x) for x in sp.run(['ffprobe','-v','error','-select_streams','v','-show_entries','frame=pts_time','-of','csv=p=0',RAW+f+'.mp4'],capture_output=True,text=True).stdout.replace(',','').split()])
    return P[f]
PLAN=[];S0,S1={},{}
for n,f,a,b,g in CUT:
    p=pts(f);k=np.where((p>=a-.004)&(p<=b+.004))[0];S0[n]=len(PLAN)/FPS;v_=FAST.get(n,1.)
    if n in FLOW:
        t=p[k[0]]
        while t<p[k[-1]]-1e-6:i=int(np.searchsorted(p,t+1e-6)-1);PLAN.append((f,i,float((t-p[i])/(p[i+1]-p[i])),float(t)));t+=([r[2] for r in RAMP.get(n,[]) if r[0]<=t<r[1]]+[v_])[0]/FPS
        for x in HOLD:
            if 0:PLAN+=[(f,int(np.argmin(abs(p-x[1]))),0.,float(x[1]))]*x[2]
    else:
        w_=np.array([([r[2] for r in RAMP.get(n,[]) if r[0]<=x<r[1]]+[v_])[0] for x in p[k][:-1]]);c=np.concatenate([[0],np.cumsum(np.minimum(np.diff(p[k]),1/FPS)/w_)]);hd={int(np.argmin(abs(p-x[1]))):x[2] for x in HOLD if x[0]==f};j=0
        while j/FPS<=c[-1]+1e-6:
            i=int(k[min(len(k)-1,np.searchsorted(c,j/FPS-1e-6))]);PLAN.append((f,i,0.,float(p[i])))
            for q in [q for q in hd if q<=i and q>=k[0]]:PLAN+=[(f,q,0.,float(p[q]))]*hd.pop(q)
            j+=1
    S1[n]=len(PLAN)/FPS;print('%-6s %.2f-%.2f'%(n,S0[n],S1[n]),f,'%.2f-%.2f'%(a,b),'real %.2f shown %.2f'%(b-a,S1[n]-S0[n]))
END=S1['face']
def at(n,src):
    a,b=int(round(S0[n]*FPS)),int(round(S1[n]*FPS));return (a+min(range(b-a),key=lambda j:abs(PLAN[a+j][3]-src)))/FPS
DIS=cv2.DISOpticalFlow_create(cv2.DISOPTICAL_FLOW_PRESET_MEDIUM);DIS.setFinestScale(1)
yy_,xx_=None,None
def between(a,b,m=.5):
    h,w=a.shape[:2];s=.5;ga,gb=[cv2.resize(cv2.cvtColor(q,cv2.COLOR_BGR2GRAY),None,fx=s,fy=s,interpolation=cv2.INTER_AREA) for q in (a,b)]
    f=cv2.resize(DIS.calc(ga,gb,None),(w,h))/s;r=cv2.resize(DIS.calc(gb,ga,None),(w,h))/s;y,x=np.mgrid[0:h,0:w].astype(np.float32)
    A=cv2.remap(a,x-f[...,0]*m,y-f[...,1]*m,cv2.INTER_LINEAR,borderMode=cv2.BORDER_REPLICATE);B=cv2.remap(b,x-r[...,0]*(1-m),y-r[...,1]*(1-m),cv2.INTER_LINEAR,borderMode=cv2.BORDER_REPLICATE);return cv2.addWeighted(A,1-m,B,m,0)
BAND=None
def panels(f,t,q):                                                                      # the quest line over the sky is taken off; on the duel screen: YOU instead of the account's name, no money line
    global BAND
    if f in('A4','A5') and t<10.95 or f=='A4':
        y0,y1,x1,e=122,346,845,55;a=cv2.blur(q[y0-10:y0].mean(0,keepdims=True).astype(np.float32),(61,1));b=cv2.blur(q[y1:y1+10].mean(0,keepdims=True).astype(np.float32),(61,1));u=np.linspace(0,1,y1-y0,dtype=np.float32)[:,None,None]
        g=a*(1-u)+b*u;m=np.clip((x1-np.arange(q.shape[1],dtype=np.float32))/e,0,1)[None,:,None];q=q.copy();q[y0:y1]=(q[y0:y1]*(1-m)+g*m).astype(np.uint8)
    if f=='A5' and t>11.25:
        if BAND is None:
            v=cv2.VideoCapture(RAW+'A1a.mp4');k=int(np.argmin(abs(pts('A1a')-5.20)))
            for _ in range(k+1):v.grab()
            BAND=v.retrieve()[1][-215:-20].astype(np.float32)
        q=q.copy();m=np.clip((372-np.arange(q.shape[1],dtype=np.float32))/18,0,1)[None,:,None];r=q[-215:-20];top=np.clip(np.arange(195,dtype=np.float32)/4-1,0,1)[:,None,None];m=m*top;r[:]=(r*(1-m)+BAND*m).astype(np.uint8)
        y0,y1,x0,x1=q.shape[0]-100,q.shape[0]-48,742,1032;a=q[y0-4:y0,x0:x1].mean(0,keepdims=True).astype(np.float32);b=q[y1:y1+4,x0:x1].mean(0,keepdims=True).astype(np.float32);u=np.linspace(0,1,y1-y0,dtype=np.float32)[:,None,None];q[y0:y1,x0:x1]=cv2.blur((a*(1-u)+b*u),(31,5)).astype(np.uint8)
    return q
class Real(Edit):
    def __init__(s):s.map=[(0,END,(0,END,1.))];s.end=END;s.caps=[];s.bubs=[];s.hits=[];s.cuts=[];s.extra=None;s.look=None;s.cta=None;s.f=None;s.plan=PLAN
    def load(s,only=None):
        want={}
        for j,(f,i,m,_) in enumerate(PLAN):
            if only is None or j in only:want.setdefault(f,set()).update({i,i+1} if m else {i})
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
        j=min(len(PLAN)-1,int(round(sc*FPS)));C_=s.__dict__.setdefault('mem',{})
        if j not in C_:
            if len(C_)>12:C_.pop(next(iter(C_)))
            C_[j]=s.grab_(sc)
        return C_[j].copy()
    def grab_(s,sc):
        f,i,m,_=PLAN[min(len(PLAN)-1,int(round(sc*FPS)))];q=cv2.imdecode(s.f[f,i],1)
        if m>.04:q=between(q,cv2.imdecode(s.f[f,i+1],1),m)
        q=panels(f,_,q)
        if q.shape[0]*W<q.shape[1]*H:w_=int(q.shape[0]*W/H);q=q[:,(q.shape[1]-w_)//2:][:,:w_]
        h=int(q.shape[1]*H/W);y=max(0,(q.shape[0]-h)//2);q=cv2.resize(q[y:y+h],(W,H),interpolation=cv2.INTER_AREA if q.shape[1]>W else cv2.INTER_CUBIC)
        for n_,(z,cx,cy) in CROP.items():
            if S0[n_]-1e-6<=sc<S1[n_]-1e-6:q=cv2.warpAffine(q,np.float32([[z,0,cx*W*(1-z)],[0,z,cy*H*(1-z)]]),(W,H),flags=cv2.INTER_CUBIC,borderMode=cv2.BORDER_REPLICATE)
        return q
    def shot(s,j):                                                                      # one picture, the push of its cut done
        j=min(max(j,0),len(PLAN)-1);t=j/FPS;f=s.grab(t)
        for n,a,b,z,cx,cy,*z0 in PUSH:
            if S0[n]-1e-6<=t<S1[n]-1e-6 and t>=a:u=min(1,(t-a)/(b-a));u=u*u*(3-2*u);z0=z0[0] if z0 else 1.;f=sim(f,z0+(z-z0)*u,(cx,cy),(cx,cy))
        return f
def sim(f,k,a,b):                                                                       # scaled k, the point a of the picture put on b; the edges mirrored
    return cv2.warpAffine(f,np.float32([[k,0,b[0]*W-k*a[0]*W],[0,k,b[1]*H-k*a[1]*H]]),(W,H),flags=cv2.INTER_LINEAR if k<1.6 else cv2.INTER_CUBIC,borderMode=cv2.BORDER_REFLECT_101)
E=Real()
DROP=at('perch',3.66);HIT=at('hit',8.17);BUB=at('found',9.43);NAME=S0['you'];DRAGON=at('rush',5.081);SPIT=at('down',5.655);LAND=at('down',5.93);BREATH=at('breath',4.98);COME=at('come',5.44);MEET=at('meet',11.46);CRASH=at('meet',11.49)
STRIKE=at('trap',10.67);LOG=at('trap',10.755);C=[at('trap',12.10),at('trap',12.42),at('trap',12.84)];GROW=at('charge',10.31);SHOT=at('ball',14.47);BOOM=S0['blast']
E.hits=[(HIT,1.0),(LAND,1.0),(CRASH,1.1),(BOOM,1.7)];SOFT=[(STRIKE,.8),(LOG,.6),(C[0],.7),(C[1],.8),(C[2],1.3),(SPIT,.7),(MEET,.9),(SHOT+.03,.6)]
def sharp(f):b=cv2.GaussianBlur(f,(0,0),1.4);return cv2.addWeighted(f,1.16,b,-.16,0)
PUSH=[('you',S0['you'],S1['you'],1.05,.5,.40),('him',S0['him'],S1['him'],1.05,.5,.40),('weave',S0['weave']+.1,S1['weave'],1.08,.42,.36),('rush',DRAGON-.02,DRAGON+.36,1.12,.52,.40),('down',LAND-.24,LAND-.02,1.06,.60,.45),('foe',S0['foe'],S1['foe'],1.10,.42,.36),('breath',S0['breath'],S1['breath'],1.10,.45,.34),
      ('come',COME-.03,S1['come'],1.06,.30,.46),('meet',MEET,CRASH,1.13,.36,.46),('charge',S0['charge'],S1['charge'],1.14,.55,.33),('guard',S0['guard'],S1['guard'],1.06,.45,.36),('ball',SHOT-.05,S1['ball'],1.20,1.,.42),('blast',S0['blast'],S0['blast']+.9,1.34,1.,.42,1.20)]
def look(f,sc,t):
    f=sharp(grade(E.shot(int(round(sc*FPS))),1.04,1.07))
    for h_,a_ in SOFT:
        u=t-h_
        if 0<=u<.42:e=math.exp(-u*8);f=zoom(f,1+.05*e*a_,13*a_*e*math.sin(u*90),11*a_*e*math.cos(u*80),.7*e*math.sin(u*70))
    return f
E.look=look
HOOK=words(['WATCH','THE','*ROOF.*'],size=118,big=212,col=RD)
CHASE=at('hit',8.62)
E.cap(['CHASE HIM'],CHASE,S1['hit'],1500,size=135,big=170)
E.cap(['UP *WALLS.*'],S0['wall'],S1['wall'],1618,size=122,big=172,col=GO)
E.cap(['OVER *ROOFS.*'],S0['edge']+.10,S1['dive'],1618,size=122,big=172,col=GO)
E.cap(['ON *WATER.*'],S0['water'],S1['water'],1618,size=122,big=172,col=BL)
E.cap(['DODGE HIS','*DRAGON.*'],S0['weave']+.10,at('rush',4.95),1430,size=140,big=195,col=BL)
E.cap(['SPIT *FIRE.*'],SPIT-.10,S1['after']-.15,1500,size=150,big=220,col=RD)
E.cap(['*FIRE* VS WATER.'],MEET-.03,S1['meet']-.10,1500,size=135,big=185,col=RD)
E.cap(['SWAP WITH','A *LOG.*'],LOG+.06,C[0]+.25,1440,size=140,big=220,col=GO)
E.cap(['FINISH *HIM.*'],S0['charge']+.06,SHOT,1500,size=135,big=185,col=RD)
F0=at('face',11.05)
E.cap(['YOUR *AVATAR.*'],F0,END,232,size=100,big=124,col=GO)
E.cap(['YOUR *JUTSU.*'],F0+.5,END,358,size=100,big=124,col=RD)
E.cta='SOON ON ROBLOX'
def pill(text,size=44,bg=INK,fg=CREAM):
    f=K.font('body_bold',size);w=int(ImageDraw.Draw(Image.new('RGBA',(1,1))).textlength(text,font=f))+64;L=Image.new('RGBA',(w,size+36),(0,0,0,0));d=ImageDraw.Draw(L);d.rounded_rectangle((0,0,w-1,size+35),(size+36)//2,fill=bg+(235,));d.text((32,(size+36-size*1.25)/2),text,font=f,fill=fg+(255,));return L
TAG=pill('NARUTO FAN GAME  •  ALL IN-GAME')
def extra(f,sc,t):
    if t<S1['perch']:over(f,HOOK,1052-HOOK.width,420)
    if t<CHASE:over(f,TAG,(W-TAG.width)//2,1672)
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
    # the game's own sound follows its pictures: a new piece where a hitch was closed
    W_={f:src(f) for f in {c[1] for c in CUT}}
    for n,f,a,b,g in CUT:
        j0,j1=int(round(S0[n]*FPS)),int(round(S1[n]*FPS));r0=j0
        for j in range(j0,j1+1):
            if j==j1 or abs(PLAN[j][3]-(PLAN[r0][3]+(j-r0)/FPS))>.07:
                m=int(.010*SR);i=int(PLAN[r0][3]*SR);x=W_[f][i:i+int((j-r0)/FPS*SR)+m].copy()
                if len(x)>2*m:x[:m]*=np.linspace(0,1,m);x[-m:]*=np.linspace(1,0,m);A(x,r0/FPS,g)
                r0=j
    bpm=160;st=60/bpm/4;D=[146.8,174.6,196.,220.,261.6,293.7,349.2,392.];M=[0,0,3,2,-1,4,3,2,0,0,5,4,-1,3,2,-1]
    def riff(a,b,g=1.,oct_=1):
        for i in range(int((b-a)/st)):
            t=a+i*st;n=M[i%16]
            if n>=0:A(pluck(D[n]*oct_,.28),t,.36*g)
            if i%4==0:A(V.taiko(.3,56 if i%8==0 else 76),t,.60*g)
            if i%16==0:A(pluck(D[(0,2,3,1)[(i//16)%4]]/2,.8,.998),t,.42*g)
    def drums(a,b,g):bt=V.beat_track(b-a+.05,bpm=bpm,stop=b-a);A(bt[:int((b-a)*SR)]*g,a)
    # he is up there
    A(V.taiko(1.,38),.0,1.2);A(pluck(D[0]/2,1.2,.999),.0,.9);A(V.heartbeat(),.30,.9);A(tone(720,180,.55,.10),DROP);A(V.whoosh(.6),DROP,1.3)
    A(V.whoosh(.5),HIT-.62,1.1);A(V.taiko(.5,60),at('hit',7.80),1.0);A(V.impact(1.0),HIT,2.0);A(V.taiko(1.,40),HIT,1.9);A(dec(.3,20,3,12),HIT,.7);A(V.whoosh(.35),at('hit',8.52),1.2)
    # after him: one run, from the street to the lake
    a0,a1=S0['wall'],S1['water'];drums(a0-.15,a1,.62);riff(a0,a1);A(V.taiko(.5,60),CHASE,1.1);A(pluck(D[4],.5),CHASE,.6)
    for k in range(4):step(a0+.02+.10*k,.6)
    w=at('wall',12.16);[step(w+.085*k,.75,120) for k in range(7)];A(V.whoosh(.6),w,1.1);A(V.whoosh(.45),at('wall',12.88),1.1)
    A(V.taiko(.4,60),at('edge',15.62),1.0);[step(at('edge',15.66)+.10*k,.6,110) for k in range(7)]
    [step(at('roofs',x),.7,110) for x in (19.36,20.43,20.52,20.62,21.33,21.43,21.53,21.63,21.73)];[A(V.whoosh(.5),at('roofs',x)-.05,1.1) for x in (19.66,20.80,21.80)]
    d=S0['dive'];A(V.whoosh(.7),d+.05,1.3);A(tone(620,240,S1['dive']-d,.08),d)
    A(splash(.5,59,8),S0['water'],1.1);A(V.taiko(.5,60),S0['water'],1.0)
    for k in range(int((S1['water']-S0['water'])/.105)):A(splash(.22,60+k,16),S0['water']+.105*k,.55);step(S0['water']+.105*k,.35,130)
    # he has him: the bubble, the two names
    A(V.taiko(1.,44),S0['found']+.18,1.1);A(poof(.18,77),BUB+.03,.9);A(pluck(D[3],.6),BUB+.04,.7);A(pluck(D[2],.8),BUB+.30,.6);A(V.heartbeat(),BUB+.45,.9)
    v=S0['you'];A(V.impact(.8),v,1.1);A(V.taiko(1.4,32),v,1.9);A(pluck(D[0]/2,1.6,.999),v+.02,1.0);A(tone(55,58,S1['him']-v,.20,.10),v+.05);v=S0['him'];A(V.taiko(1.,40),v,1.6);A(pluck(D[2]/2,1.2,.999),v+.02,.8)
    # his dragon: woven, gone, under the avatar's feet; then the fire falls on him
    b=S0['weave'];A(V.taiko(1.,36),b,1.5);[A(tone(520+90*k,700+90*k,.07,.10),b+.06+.11*k) for k in range(4)];A(tone(60,150,S1['weave']-b,.24,.02),b)
    d=S0['rush'];A(splash(.9,91,3.2),d,1.5);A(V.whoosh(.8),d,1.6);A(dec(.9,90,17,3.2),d,1.0);A(V.impact(1.2),DRAGON,1.4);A(V.taiko(1.2,34),DRAGON,1.4);A(V.ting(.6,1760),DRAGON+.01,.5)
    A(V.whoosh(.35),S0['down']-.05,.8);A(tone(110,240,.24,.14),SPIT-.24);A(V.whoosh(.5),SPIT-.08,1.4);A(fire(LAND-SPIT+.55,33,.02,.35),SPIT,1.2);A(tone(700,190,LAND-SPIT,.14,.03),SPIT);A(V.impact(1.3),LAND,2.2);A(V.taiko(1.2,33),LAND,2.2);A(dec(.7,40,19,4),LAND,.8)
    # water, then fire, then both
    c=S0['foe'];A(V.taiko(1.,38),c,1.3);[A(tone(520+90*k,700+90*k,.07,.10),c+.10+.12*k) for k in range(4)];A(splash(.7,95,4),S1['foe']-.12,1.3);A(V.whoosh(.6),S1['foe']-.16,1.4);A(dec(.6,90,18,4),S1['foe']-.12,.8)
    A(V.taiko(.8,50),S0['breath'],1.2);A(tone(110,260,S1['breath']-S0['breath'],.22,.04),S0['breath']);A(V.whoosh(.3),BREATH-.10,.9);A(V.whoosh(.35),COME-.05,1.2);A(fire(.5,51,.02,.2),COME,.9)
    A(V.impact(1.),MEET,1.5);A(V.ting(.6,1480),MEET,.6);A(tone(160,520,CRASH-MEET,.22,.03),MEET);A(V.whoosh(.45),CRASH-.32,1.4)
    A(V.impact(1.4),CRASH,2.1);A(V.taiko(1.2,32),CRASH,2.1);A(fire(.6,57,.01,.3),CRASH,1.0);x=noise(1.1,2,77);q=np.arange(len(x))/SR;A(x*np.minimum(1,q/.03)*np.exp(-q*2.6),CRASH+.10,.30)
    # out of the steam he strikes a log; three blows
    A(V.whoosh(.35),STRIKE-.20,1.2);A(V.impact(.7),STRIKE,1.3);A(V.taiko(.6,50),STRIKE,1.2);A(poof(.6,41),LOG,1.2);A(knock(250,.12),LOG+.06,1.3);A(knock(190,.12),LOG+.34,.9);A(V.whoosh(.4),C[0]-.16,1.2);A(V.heartbeat(),S0['guard']+.02,1.1);A(V.whoosh(.35),S1['guard']-.20,1.0)
    k0,k1=at('trap',11.02),S1['trap'];drums(k0,k1,.55);riff(k0,k1,.85)
    for c,g in zip(C,(1.1,1.15,1.9)):A(V.impact(.8),c,.85*g);A(V.taiko(.7,46),c,1.0*g)
    A(V.whoosh(.7),C[2]+.04,1.3)
    # the last ball, from his mouth to the foe
    i0=S0['charge'];A(V.taiko(1.,40),i0,1.3);A(tone(98,240,SHOT-i0,.20,.012),i0);A(V.heartbeat(),i0+.05,1.0);A(fire(SHOT-GROW,61,.12,.05),GROW,.75)
    A(V.whoosh(.5),SHOT-.06,1.5);A(fire(BOOM-SHOT+.1,63,.02,.05),SHOT,1.3);A(V.ting(.5,1320),SHOT+.02,.45);A(tone(150,560,BOOM-SHOT,.20,.03),SHOT)
    A(V.impact(1.9),BOOM,2.8);A(V.taiko(1.6,27),BOOM,2.8);A(dec(1.6,46,6,1.7),BOOM,1.0);A(fire(1.7,34,.02,.7),BOOM,1.15)
    for j,(x,t_) in enumerate(((D[0],F0),(D[2],F0+.5))):A(V.taiko(1.,40),t_,1.5);A(V.impact(.7),t_,.7);[A(pluck(x*m,1.3,.999),t_+.02*i,.5) for i,m in enumerate((1,1.5,2))]
    y=E.end-1.32;A(V.whoosh(.3),y-.12,.7);A(V.taiko(1.0,38),y+.04,1.9);A(V.impact(1.0),y+.04,.9);[A(pluck(x,1.3,.999),y+.06+.05*i,.5) for i,x in enumerate((146.8,220.,293.7))]
    A.save(path)
if __name__=='__main__':
    print('length %.2f'%END,' '.join('%s %.2f'%(k,v) for k,v in dict(DROP=DROP,HIT=HIT,DRAGON=DRAGON,SPIT=SPIT,LAND=LAND,MEET=MEET,CRASH=CRASH,STRIKE=STRIKE,LOG=LOG,SHOT=SHOT,BOOM=BOOM,F0=F0).items()),'blows',np.round(C,2))
    if OUT=='still':
        ts=[float(x) for x in sys.argv[2].split(',')] if len(sys.argv)>2 else list(np.arange(.02,END,.3));js={int(round(x*FPS)) for x in ts};E.load(js);E.stills(ts,'ed.jpg',12)
    elif OUT=='check':
        E.load();p=None;r=[]
        for j in range(len(PLAN)):
            q=cv2.resize(E.grab(j/FPS),(276,492),interpolation=cv2.INTER_AREA)
            if p is not None and cv2.absdiff(q,p).mean()<.05:r.append(round(j/FPS,2))
            p=q
        print('repeated',r)
    else:sound('s.wav');sys.exit(E.export('s.wav',OUT))
