"""« FIRE VS WATER. » v3 : one scene leads to the next (who, where, why; the camera travels instead of jumping). edit_x.py still [t,..] | check | out.mp4"""
from edkit import *
import subprocess as sp
RAW='/home/claude/cm/real/raw/';OUT=sys.argv[1];RD=(255,92,64);GO=(255,196,64);BL=(96,200,255)
# name, take, in, out, gain of its own sound. A hitch of Studio (a gap in the take) is closed: the picture goes on from the next one.
CUT=[('perch','F1',3.12,4.22,3.0),('hit','F1',7.44,9.14,3.0),('wall','F1',11.70,13.05,3.0),('edge','F1',15.50,16.60,3.0),('roofs','F1',20.95,22.35,3.0),('water','F1',23.42,25.05,3.0),
     ('vs','A1a',4.63,5.535,1.0),('say','A1a',6.70,7.205,1.0),
     ('weave','H1',4.36,4.855,1.0),('rush','H1',4.87,5.26,1.0),('down','H1',5.30,6.24,1.0),
     ('foe','H6',10.69,10.935,1.0),('leave','H6',11.40,11.45,1.0),('breath','H4',4.72,5.09,1.0),('come','H6',5.40,5.46,1.0),('meet','H6',11.455,12.10,1.0),
     ('trap','H3',4.28,5.16,.9),('close','H3',5.16,6.06,.5),('kick','H3',6.07,7.32,.8),
     ('charge','H5',10.12,10.72,1.0),('ball','H2',14.445,14.712,1.1),('touch','H5',10.97,11.21,1.1),('blast','H2',14.905,15.185,1.1),('face','I1',10.65,12.32,.8)]
FAST={'say':.55,'close':2.6,'blast':.5,'foe':.65,'ball':.5,'face':.62}                  # he comes back at him: played faster; the line, the blast, his face: slower
FLOW={'vs','say','charge','face','breath','foe','blast','ball'}                         # quiet pictures of a slow take: the missing ones made from their neighbours, at the real speed
CROP={'ball':(1.07,.54,.30),'blast':(1.8,.92,.44),'foe':(1.12,.45,.40),'leave':(1.12,.45,.40)}
HOLD=[('A1a',5.53,11),('H1',5.081,9),('H1',5.845,7),('H1',5.965,3),('H6',11.428,4),('H6',5.440,5),('H6',11.460,14),('H5',10.985,7),('H5',11.140,3)]   # BEGIN!, then the hit-stops: the dragon under his feet, the ball above the foe, the dragon's mouth, fire on water, the last ball between them
# from one scene to the next: (from, to): kind, pictures before and after the cut, ...
#   go   the camera travels, blurred, in a direction (dx, dy: where the PICTURE goes, in widths and heights)
#   to   the camera goes from the one to the other without losing the body it follows: where he is in the first (x, y), in the second, how much bigger
#   melt the fire or the steam of the first stays over the second and thins out (what is bright goes last); z: pushed into, round (x, y)
#   slash the game's own black slash (Client/UI) over the cut
TR={('perch','hit'):('go',3,3,0,-.9),('hit','wall'):('go',4,4,1.0,.25),('wall','edge'):('to',4,4,(.47,.52),(.53,.52),1.5),('edge','roofs'):('go',3,4,-1.0,0),('roofs','water'):('go',4,4,0,-1.0),('water','vs'):('slash',6,6),
    ('vs','say'):('to',5,5,(.82,.47),(.42,.64),2.6),('say','weave'):('to',4,4,(.40,.63),(.45,.53),1.04),('weave','rush'):('go',2,2,.8,0),('rush','down'):('to',4,4,(.49,.33),(.17,.25),.95),
    ('down','foe'):('melt',5,10,.67,.53,1.9,'fire',.20),('leave','breath'):('go',3,3,1.0,0),('breath','come'):('to',4,4,(.40,.46),(.10,.57),.38),('meet','trap'):('melt',6,11,.5,.44,2.3,'steam',.42),
    ('kick','charge'):('to',5,5,(.55,.66),(.45,.46),3.3),('charge','ball'):('to',4,4,(.42,.46),(.15,.49),.27),('ball','touch'):('to',2,2,(.67,.40),(.57,.40),1.4),('blast','face'):('melt',5,12,.62,.42,1.8,'fire',.62)}
P={}
def pts(f):
    if f not in P:P[f]=np.array([float(x) for x in sp.run(['ffprobe','-v','error','-select_streams','v','-show_entries','frame=pts_time','-of','csv=p=0',RAW+f+'.mp4'],capture_output=True,text=True).stdout.replace(',','').split()])
    return P[f]
PLAN=[];S0,S1={},{}
for n,f,a,b,g in CUT:
    p=pts(f);k=np.where((p>=a-.004)&(p<=b+.004))[0];S0[n]=len(PLAN)/FPS;v_=FAST.get(n,1.)
    if n in FLOW:
        for t in np.arange(p[k[0]],p[k[-1]]-1e-6,v_/FPS):i=int(np.searchsorted(p,t+1e-6)-1);PLAN.append((f,i,float((t-p[i])/(p[i+1]-p[i])),float(t)))
        for x in HOLD:
            if x[0]==f and a<=x[1]<=b and n=='vs':PLAN+=[(f,int(np.argmin(abs(p-x[1]))),0.,float(x[1]))]*x[2]
    else:
        c=np.concatenate([[0],np.cumsum(np.minimum(np.diff(p[k]),1/FPS))])/v_;hd={int(np.argmin(abs(p-x[1]))):x[2] for x in HOLD if x[0]==f};j=0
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
class Real(Edit):
    def __init__(s):s.map=[(0,END,(0,END,1.))];s.end=END;s.caps=[];s.bubs=[];s.hits=[];s.cuts=[];s.extra=None;s.look=None;s.cta=None;s.f=None;s.plan=PLAN
    def load(s,only=None):
        want={}
        if only:
            for (n,m) in TR:J=int(round(S0[m]*FPS));only=set(only)|({J-1,J} if any(J-14<=j<J+14 for j in only) else set())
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
        if q.shape[0]*W<q.shape[1]*H:w_=int(q.shape[0]*W/H);q=q[:,(q.shape[1]-w_)//2:][:,:w_]
        h=int(q.shape[1]*H/W);y=max(0,(q.shape[0]-h)//2);q=cv2.resize(q[y:y+h],(W,H),interpolation=cv2.INTER_AREA if q.shape[1]>W else cv2.INTER_CUBIC)
        if f=='A1a' and PLAN[min(len(PLAN)-1,int(round(sc*FPS)))][3]<5.6:c_=q[int(.984*H),int(.55*W)].tolist();cv2.rectangle(q,(int(.60*W),int(.955*H)),(W,int(.990*H)),c_,-1)
        for n_,(z,cx,cy) in CROP.items():
            if S0[n_]-1e-6<=sc<S1[n_]-1e-6:q=cv2.warpAffine(q,np.float32([[z,0,cx*W*(1-z)],[0,z,cy*H*(1-z)]]),(W,H),flags=cv2.INTER_CUBIC,borderMode=cv2.BORDER_REPLICATE)
        return q
    def shot(s,j):                                                                      # one picture, the push of its cut done
        j=min(max(j,0),len(PLAN)-1);t=j/FPS;f=s.grab(t)
        for n,a,b,z,cx,cy in PUSH:
            if S0[n]-1e-6<=t<S1[n]-1e-6 and t>=a:u=min(1,(t-a)/(b-a));u=u*u*(3-2*u);f=sim(f,1+(z-1)*u,(cx,cy),(cx,cy))
        return f
def sim(f,k,a,b):                                                                       # scaled k, the point a of the picture put on b; the edges mirrored
    return cv2.warpAffine(f,np.float32([[k,0,b[0]*W-k*a[0]*W],[0,k,b[1]*H-k*a[1]*H]]),(W,H),flags=cv2.INTER_LINEAR if k<1.6 else cv2.INTER_CUBIC,borderMode=cv2.BORDER_REFLECT_101)
def streak(f,dx,dy):                                                                   # blurred along the way it goes
    L=math.hypot(dx,dy)
    if L<6:return f
    q=cv2.resize(f,None,fx=.5,fy=.5,interpolation=cv2.INTER_AREA);n=int(L/2)|1;c=n//2;K_=np.zeros((n,n),np.float32);cv2.line(K_,(int(round(c-dx/L*c)),int(round(c-dy/L*c))),(int(round(c+dx/L*c)),int(round(c+dy/L*c))),1.,1)
    if abs(dy)<1:K_=np.ones((1,n),np.float32)
    if abs(dx)<1:K_=np.ones((n,1),np.float32)
    return cv2.resize(cv2.filter2D(q,-1,K_/K_.sum(),borderType=cv2.BORDER_REFLECT_101),(W,H),interpolation=cv2.INTER_LINEAR)
def ease(u):u=min(1,max(0,u));return u*u*u*(u*(u*6-15)+10)
def mean(L):
    o=L[0].astype(np.uint16)
    for q in L[1:]:o+=q
    return (o//len(L)).astype(np.uint8)
SLOPE=.30                                                                               # the slash leans: its top ahead
def passage(s,j):
    for (n,m),T in TR.items():
        J=int(round(S0[m]*FPS));a,b=T[1],T[2]
        if not J-a<=j<J+b:continue
        N=a+b;i=j-(J-a);kind=T[0];A=j<J
        if kind=='go':
            def D(x):                                                                    # how far it has gone, x pictures into the passage
                return .55*(max(0,x)/a)**2.2 if A else -.55*(max(0,N-x)/b)**2.2
            f=s.shot(j);d=D(i+.5);e=D(i+.95)-D(i+.05);return streak(sim(f,1,(.5,.5),(.5+T[3]*d,.5+T[4]*d)),T[3]*e*W,T[4]*e*H)
        if kind=='to':
            pa,pb,r=T[3:];L=[]
            def one(c,first):                                                            # the virtual camera at u = c
                e=ease(c);k=r**e;p=(pa[0]+(pb[0]-pa[0])*e,pa[1]+(pb[1]-pa[1])*e);return sim(F[first],k if first else k/r,pa if first else pb,p)
            F={A:s.shot(j)};x=None
            if j in (J-1,J):F[not A]=s.shot(J if A else J-1);x=.33 if A else .67          # the two pictures meet over two images
            for k in range(11):
                c=(i+.5+(k-5)/11*.85)/N;g=one(c,A)
                if x is not None:h=one(c,not A);g=cv2.addWeighted(g,1-x if A else x,h,x if A else 1-x,0)
                L.append(g)
            return mean(L)
        if kind=='melt':
            x,y,z=T[3:6]
            if A:return sim(s.shot(j),1+(z-1)*.45*ease((i+1)/a)**1.5,(x,y),(x,y))
            u=(j-J+1)/(b+1);f=s.shot(j);k=1+(z-1)*(.45+.55*u);g=sim(s.shot(J-1),k,(x,y),(x,y));c=cv2.resize(g,(W//2,H//2),interpolation=cv2.INTER_AREA).astype(np.float32)/255
            hi,lo=c.max(2),c.min(2);S_=(hi-lo)/(hi+1e-3)                                  # only the fire (warm, full colour) or the steam (no colour, light), round its heart
            M=np.clip((S_-.42)/.14,0,1)*np.clip((c[...,2]-c[...,0]-.22)/.15,0,1)*np.clip((c[...,2]-.62)/.2,0,1) if T[6]=='fire' else np.clip((.24-S_)/.08,0,1)*np.clip((lo-.50)/.15,0,1)
            yy,xx=np.mgrid[0:H//2,0:W//2].astype(np.float32);R=np.hypot((xx/(W/2)-x),(yy/(H/2)-y)*H/W)/(T[7]*k);M*=np.clip((1.15-R)/.4,0,1)
            M=cv2.GaussianBlur(cv2.morphologyEx(M,cv2.MORPH_CLOSE,np.ones((9,9),np.uint8)),(0,0),4);al=np.clip((M*(.55+.45*(1-np.clip(R,0,1)))-(-.10+1.0*u))/.30,0,1)*np.clip((1-u)/.35,0,1)
            al=np.maximum(al,np.clip(1-(j-J+1)/3.,0,1));al=cv2.resize(al,(W,H),interpolation=cv2.INTER_LINEAR)
            al=np.repeat((al*256).astype(np.uint16)[...,None],3,2);return ((g.astype(np.uint16)*al+f.astype(np.uint16)*(256-al))>>8).astype(np.uint8)
        if kind=='slash':
            f=s.shot(j);u=(i+.5)/N;lead=1.35-u*2*1.55;w=1.55                              # the band, a width and a half wide, goes from the right to the left
            def X(v,k):return int(round((v+SLOPE*(k-.5))*W))
            p=np.array([[X(lead,0),0],[X(lead+w,0),0],[X(lead+w,1),H],[X(lead,1),H]],np.int32);cv2.fillConvexPoly(f,p,(14,10,9),cv2.LINE_AA)
            e=np.array([[X(lead+w,0),0],[X(lead+w+.035,0),0],[X(lead+w+.035,1),H],[X(lead+w,1),H]],np.int32);cv2.fillConvexPoly(f,e,(44,28,200),cv2.LINE_AA);return f
    return s.shot(j)
E=Real()
BEGIN=at('vs',5.53);LINE=S0['say'];DROP=at('perch',3.66);HIT=at('hit',8.17);DRAGON=at('rush',5.081);SPIT=at('down',5.655);LAND=at('down',5.93);LEAVE=at('leave',11.42);BREATH=at('breath',4.98);COME=at('come',5.44);MEET=at('meet',11.46);CRASH=at('meet',11.49)
STRIKE=at('trap',4.74);LOG=at('trap',4.87);C=[at('kick',6.12),at('kick',6.39),at('kick',6.86)];GROW=at('charge',10.31);SHOT=at('ball',14.47);TOUCH=S0['touch'];BOOM=at('touch',11.06)
E.hits=[(HIT,1.0),(LAND,1.0),(CRASH,1.1),(BOOM,1.7)];SOFT=[(BEGIN,.7),(STRIKE,.8),(LOG,.6),(C[0],.7),(C[1],.8),(C[2],1.3),(SPIT,.7),(MEET,.9),(SHOT+.03,.6),(TOUCH,.5)]
def sharp(f):b=cv2.GaussianBlur(f,(0,0),1.4);return cv2.addWeighted(f,1.16,b,-.16,0)
PUSH=[('vs',S0['vs'],S1['vs'],1.06,.5,.42),('say',S0['say'],S1['say'],1.05,.40,.45),('weave',S0['weave']+.1,S1['weave'],1.08,.42,.36),('rush',DRAGON-.02,DRAGON+.36,1.12,.52,.40),('down',LAND-.24,LAND-.02,1.06,.60,.45),('foe',S0['foe'],S1['foe'],1.10,.42,.36),('breath',S0['breath'],S1['breath'],1.10,.45,.34),('come',COME-.03,S1['come'],1.06,.30,.46),('meet',MEET,CRASH,1.13,.36,.46),
      ('kick',C[2]-.05,S1['kick'],1.08,.42,.45),('charge',S0['charge'],S1['charge'],1.14,.55,.33),('ball',SHOT,S1['ball'],1.03,.54,.40),('touch',TOUCH,BOOM,1.12,.62,.46)]
def look(f,sc,t):
    f=sharp(grade(passage(E,int(round(sc*FPS))),1.04,1.07))
    for h_,a_ in SOFT:
        u=t-h_
        if 0<=u<.42:e=math.exp(-u*8);f=zoom(f,1+.05*e*a_,13*a_*e*math.sin(u*90),11*a_*e*math.cos(u*80),.7*e*math.sin(u*70))
    return f
E.look=look
HOOK=words(['WATCH','THE','*ROOF.*'],size=118,big=212,col=RD)
CHASE=at('hit',8.62)
E.cap(['CHASE HIM'],CHASE,S0['vs']-.10,1462,size=112,big=140)
E.cap(['UP *WALLS.*'],S0['wall'],S0['edge']+.30,1618,size=122,big=172,col=GO)
E.cap(['OVER *ROOFS.*'],S0['edge']+.30,S0['water'],1618,size=122,big=172,col=GO)
E.cap(['ON *WATER.*'],S0['water'],S0['vs']-.10,1618,size=122,big=172,col=BL)
E.cap(['DODGE HIS','*DRAGON.*'],S0['weave']+.10,at('rush',4.95),1430,size=140,big=195,col=BL)
E.cap(['SPIT *FIRE.*'],SPIT-.10,S1['down'],1500,size=150,big=220,col=RD)
E.cap(['*FIRE* VS WATER.'],MEET-.03,S1['meet']-.10,1500,size=135,big=185,col=RD)
E.cap(['SWAP WITH','A *LOG.*'],LOG+.06,S1['close'],1440,size=140,big=220,col=GO)
E.cap(['FINISH *HIM.*'],S0['charge']+.12,SHOT,1500,size=135,big=185,col=RD)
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
    # after him
    a0,a1=S0['wall'],S0['vs']-.10;drums(a0-.15,a1,.62);riff(a0,a1);A(V.taiko(.5,60),CHASE,1.1);A(pluck(D[4],.5),CHASE,.6)
    for k in range(4):step(a0+.02+.10*k,.6)
    w=at('wall',12.16);[step(w+.085*k,.75,120) for k in range(7)];A(V.whoosh(.6),w,1.1)
    e=S0['edge'];A(V.whoosh(.45),e-.10,1.1);A(V.taiko(.4,60),at('edge',15.55),1.0);[step(at('edge',15.62)+.10*k,.6,110) for k in range(7)]
    r=S0['roofs'];A(V.whoosh(.4),r-.10,1.0);[step(r+.10*k,.6,110) for k in range(8)];A(V.whoosh(.5),at('roofs',21.80),1.3);A(V.whoosh(.4),at('roofs',22.12),1.1)
    for k in range(int((S1['water']-S0['water'])/.105)):A(splash(.22,60+k,16),S0['water']+.105*k,.55);step(S0['water']+.105*k,.35,130)
    # from one scene to the next: the camera's own breath
    for (n,m),T in TR.items():
        J=S0[m]
        if T[0]=='go':A(V.whoosh(.40),J-.17,1.15)
        elif T[0]=='to':A(V.whoosh(.34),J-.15,.85)
        elif T[0]=='melt':A(dec(.7,70,int(J*10),4.5)[::-1],J-.62,.45);A(dec(.6,50,int(J*10)+1,5),J+.02,.45)
    # the slash of the duel, the names, BEGIN!, his line
    v=S0['vs'];A(V.whoosh(.55),v-.24,2.0);A(V.impact(.9),v,1.3);A(V.taiko(1.6,30),v,2.0);A(pluck(D[0]/2,1.6,.999),v+.02,1.0);A(tone(55,58,S1['say']-v,.20,.10),v+.05);A(V.heartbeat(),v+.45,.9)
    A(V.taiko(1.2,42),BEGIN,2.0);A(V.impact(.9),BEGIN,1.2);A(V.ting(.6,1175),BEGIN,.45)
    A(poof(.18,77),LINE+.05,.9);A(pluck(D[3],.6),LINE+.05,.7);A(pluck(D[2],.8),LINE+.30,.6);A(V.heartbeat(),LINE+.10,1.1)
    # his dragon: woven, gone, under the avatar's feet; then the fire falls on him
    b=S0['weave'];A(V.taiko(1.,36),b,1.5);[A(tone(520+90*k,700+90*k,.07,.10),b+.06+.11*k) for k in range(4)];A(tone(60,150,S1['weave']-b,.24,.02),b)
    d=S0['rush'];A(splash(.9,91,3.2),d,1.5);A(V.whoosh(.8),d,1.6);A(dec(.9,90,17,3.2),d,1.0);A(V.impact(1.2),DRAGON,1.4);A(V.taiko(1.2,34),DRAGON,1.4);A(V.ting(.6,1760),DRAGON+.01,.5)
    A(V.whoosh(.35),S0['down']-.05,.8);A(tone(110,240,.24,.14),SPIT-.24);A(V.whoosh(.5),SPIT-.08,1.4);A(fire(LAND-SPIT+.55,33,.02,.35),SPIT,1.2);A(tone(700,190,LAND-SPIT,.14,.03),SPIT);A(V.impact(1.3),LAND,2.2);A(V.taiko(1.2,33),LAND,2.2);A(dec(.7,40,19,4),LAND,.8)
    # water, then fire, then both
    c=S0['foe'];A(V.taiko(1.,38),c,1.3);[A(tone(520+90*k,700+90*k,.07,.10),c+.10+.12*k) for k in range(4)];A(splash(.7,95,4),LEAVE,1.5);A(V.whoosh(.6),LEAVE-.06,1.6);A(dec(.6,90,18,4),LEAVE,.9)
    A(V.taiko(.8,50),S0['breath'],1.2);A(tone(110,260,S1['breath']-S0['breath'],.22,.04),S0['breath']);A(V.whoosh(.3),BREATH-.10,.9);A(V.whoosh(.35),COME-.05,1.2);A(fire(.5,51,.02,.2),COME,.9)
    A(V.impact(1.),MEET,1.5);A(V.ting(.6,1480),MEET,.6);A(tone(160,520,CRASH-MEET,.22,.03),MEET);A(V.whoosh(.45),CRASH-.32,1.4)
    A(V.impact(1.4),CRASH,2.1);A(V.taiko(1.2,32),CRASH,2.1);A(fire(.6,57,.01,.3),CRASH,1.0);x=noise(1.1,2,77);q=np.arange(len(x))/SR;A(x*np.minimum(1,q/.03)*np.exp(-q*2.6),CRASH+.10,.30)
    # out of the steam he strikes a log; three blows
    A(V.whoosh(.35),STRIKE-.20,1.2);A(V.impact(.7),STRIKE,1.3);A(V.taiko(.6,50),STRIKE,1.2);A(poof(.6,41),LOG,1.2);A(knock(250,.12),LOG+.06,1.3);A(knock(190,.12),LOG+.34,.9);A(V.whoosh(.4),S1['close']-.16,1.2)
    k0,k1=S0['close'],S1['kick'];drums(k0,k1,.55);riff(k0,k1,.85)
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
    print('length %.2f'%END,' '.join('%s %.2f'%(k,v) for k,v in dict(DROP=DROP,HIT=HIT,DRAGON=DRAGON,SPIT=SPIT,LAND=LAND,LEAVE=LEAVE,MEET=MEET,CRASH=CRASH,STRIKE=STRIKE,LOG=LOG,SHOT=SHOT,TOUCH=TOUCH,BOOM=BOOM,F0=F0).items()),'blows',np.round(C,2))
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
