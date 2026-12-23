"""« COUNT THE KUNAI. » (fight 2): words, blows and sound laid on the film. edit_m.py takes.txt still [t,t..]|none|out.mp4"""
from edkit import *
import film as FI
OUT=sys.argv[2];RD=(255,92,64);GO=(255,150,40)
from film import *
from fight import *
CUTS=[];F_=lambda t:ft(t)[0]
F_=lambda t:ft(t)[0]
KY=dict(throw=F_(THROW[0]),up=F_(UPW[0]+.02),pas=F_(PASS),down=F_(DNW),k1=F_(K1),t2=F_(T2),k2=F_(K2),c1=F_(C0+.34),tr=F_(TR),spk=F_(SPK),fire6=F_(FIRE6),j1=F_(J1),j2=F_(J2),j3=F_(J3),j4=F_(J4),rel=F_(REL),hg=F_(HG),fell=F_(G0+.18),rise=F_(H0+.02),slam=F_(SLAM),ona=F_(ONA),clap=F_(CLAP),aura=F_(AURA),sig=F_(SIG),fire0=F_(FIRE0),off=F_(OFF+.02),upf=F_(UPF+.01),crash=F_(CRASH),burn=F_(BURN[0]),hear=F_(HEAR),turn=F_(TURN),boom=F_(BOOM),brk=F_(BRKW),r1=F_(R1),s1=F_(S1),ground=F_(DOWN),lnd=F_(LND),got=F_(GOT),wait=F_(WAITT));STP_=[F_(x) for x in STOP]
F0={n:min(a for a,_,_,_,m,_ in FI.MAP if m==n) for n,_,_ in FI.SH};F1={n:max(b for _,b,_,_,m,_ in FI.MAP if m==n) for n,_,_ in FI.SH}
CUTS=sorted(F0.values())+[99]                                                    # after the choreography, which has times of that name
BEST={}
TAKES=[(f,float(o),float(k),float(a),float(b)) for f,o,k,a,b in (l.split() for l in open(sys.argv[1]) if l.strip())]
for n in F0:                                                                 # one steady take for a shot: the one that holds it whole
    for f_,o_,k_,a_,b_ in TAKES:
        if a_<=F0[n]+.02 and b_>=F1[n]-.06:BEST.setdefault(n,f_)
print(BEST)
def clock(f,org,k,a,b):
    """film time of every image of a take: each change of shot is seen in the recording, between two of them the clock runs straight"""
    import pickle;pk='/tmp/clk_'+f+'.pkl'
    if os.path.exists(pk):T,D=pickle.load(open(pk,'rb'))
    c=cv2.VideoCapture(f if not os.path.exists(pk) else '');P=None
    if not os.path.exists(pk):T=[];D=[]
    while True:
        ok,i=c.read()
        if not ok:break
        i=cv2.resize(i,(152,276),interpolation=cv2.INTER_AREA);T.append(c.get(0)/1000);D.append(0 if P is None else cv2.absdiff(i,P).mean());P=i
    if not os.path.exists(pk):pickle.dump((list(T),list(D)),open(pk,'wb'))
    T,D=np.array(T),np.array(D);nm=[x for x in F0.values() if org+.05<x<b-.02];best=(-1,0)
    for o in np.arange(.4,9,.01):
        v=sum(D[(T>=o+(x-org)/k-.01)&(T<=o+(x-org)/k+.05)].max(initial=0) for x in nm)
        if v>best[0]:best=(v,o)
    X,S=[],[]
    for x in nm:
        e=best[1]+(x-org)/k;w=(T>e-.14)&(T<e+.2)
        if not w.any():continue
        j=int(np.argmax(np.where(w,D,0)));g=T[j]-T[j-1]
        if D[j]>40 and g<.09:X.append(e);S.append(T[j]-g/2-(x-org)/k)
    st=np.interp(T,X,S);print(f,'starts',np.round(S,3));return org+(T-st)*k
class Film(Edit):
    def __init__(s):
        seg=[(0,LEN-.04,1.)];s.map=[];t=0
        for g in seg:d=(g[1]-g[0])/g[2];s.map.append((t,t+d,g));t+=d
        s.end=t;s.caps=[];s.bubs=[];s.hits=[];s.cuts=[];s.extra=None;s.look=None;s.cta=None;s.f=None
        s.need=np.array([s.scene(i/FPS) for i in range(int(s.end*FPS))]);s.pick=None
    def choose(s):
        C=[]
        for k,(f,o,sp,a,b) in enumerate(TAKES):
            q=clock(f,o,sp,a,b)
            for i,x in enumerate(q):
                if a<=x<=b:C.append((x,k,i))
        C=np.array(C);C=C[np.argsort(C[:,0])];s.pick=[];gap=[];last=None
        for sc in s.need:
            lo=max(c for c in CUTS if c<=sc+1e-6);hi=min(c for c in CUTS if c>sc+1e-6);d=abs(C[:,0]-(sc+.004))+((C[:,0]<lo+.012)|(C[:,0]>hi-.010))*9
            sh=[n for n in F0 if F0[n]<=sc+1e-6][-1];best=BEST.get(sh);d=d+.004*(C[:,1]!=(last if last is not None else -1))                # fire and sparks differ from one take to the next: each shot keeps its own take
            if best is not None:d=d+.030*np.array([TAKES[int(k)][0]!=best for k in C[:,1]])
            j=int(np.argmin(d));last=C[j,1];s.pick.append((int(C[j,1]),int(C[j,2])));gap.append((abs(C[j,0]-sc),sc))
        rep=[round(float(s.need[i]),2) for i in range(1,len(s.pick)) if s.pick[i]==s.pick[i-1]];sw=[(round(float(s.need[i]),2),TAKES[s.pick[i][0]][0]) for i in range(1,len(s.pick)) if s.pick[i][0]!=s.pick[i-1][0]]
        print('pictures',len(s.pick),'far (>1/40 s):',[(round(float(b),2),round(float(a),3)) for a,b in gap if a>.025],'\nrepeated:',rep,'\nchanges of take:',sw)
    def load(s):
        s.choose();want={}
        for k,i in s.pick:want.setdefault(k,set()).add(i)
        s.f={}
        for k,w in want.items():
            v=cv2.VideoCapture(TAKES[k][0]);i=0;m=max(w)
            while i<=m and v.grab():
                if i in w:_,im=v.retrieve();s.f[k,i]=cv2.imencode('.jpg',im,[1,97])[1]
                i+=1
    def grab(s,sc):
        if s.f is None:s.load()
        q=cv2.imdecode(s.f[s.pick[int(np.argmin(abs(s.need-sc)))]],1);h=int(q.shape[1]*H/W);y=max(0,(q.shape[0]-h)//2);return cv2.resize(q[y:y+h],(W,H),interpolation=cv2.INTER_LANCZOS4)
E=Film();Q=E.out;S0={n:E.out(v) for n,v in F0.items()};S1={n:E.out(v-1e-6) for n,v in F1.items()};Z={k:Q(v) for k,v in KY.items()};ST=[Q(x) for x in STP_]
POPS=[Q(ft(T)[0]) for T,p,s_ in BURST if ft(T)]
E.hits=[(Z['hg'],1.4),(Z['slam'],2.0),(Z['crash'],1.4),(Z['boom'],2.0),(Z['r1'],1.6),(Z['s1'],1.8),(Z['ground'],2.2)];SOFT=[(t,.35) for t in ST]+[(Z['k1'],.7),(Z['k2'],1.1),(Z['tr'],.7),(Z['spk'],1.2),(Z['j1'],.8),(Z['j2'],.8),(Z['j3'],1.1),(Z['j4'],1.0),(Z['fell'],1.1),(Z['clap'],1.4),(Z['aura'],1.6),(Z['sig'],.8),(Z['fire0'],1.0),(Z['brk'],1.0),(Z['lnd'],.9),(Z['got'],.8)]
E.cuts=[S0[n] for n in('brawl','palm','dodge','melee','catch','land','giant','slam','run','leap','far','breath','hold','tenth','kick','sky','crater')]
def sharp(f):b=cv2.GaussianBlur(f,(0,0),1.6);return cv2.addWeighted(f,1.22,b,-.22,0)
def look(f,sc,t):
    f=sharp(grade(f,1.05,1.06))
    if S0['hold']<=t<S1['tenth']:u=(t-S0['hold'])/(S1['tenth']-S0['hold']);f=zoom(f,1+.05*u*u)
    if S0['end']<=t<Z['wait']:u=(t-S0['end'])/(Z['wait']-S0['end']);f=zoom(f,1+.03*u)
    if Z['pas']-.02<=t<Z['pas']+.5:u=(t-Z['pas']+.02)/.5;f=zoom(f,1+.035*math.sin(math.pi*u))
    for h_,a_ in SOFT:
        u=t-h_
        if 0<=u<.42:e=math.exp(-u*8);f=zoom(f,1+.05*e*a_,15*a_*e*math.sin(u*90),13*a_*e*math.cos(u*80),.9*e*math.sin(u*70))
    return vig(f,.55)
E.look=look
E.cap(['COUNT','*THE* *KUNAI.*'],0,S1['volley'],1490,size=190,big=236,col=GO)
E.cap(['HE BLOCKED','*9.*'],S0['hold']+.10,S1['hold'],1500,size=150,big=330,col=GO)
E.cap(['I THREW','*10.*'],S0['tenth']+.16,S1['tenth'],1500,size=150,big=330,col=(255,96,60))
RK=S0['end']+.86;E.cap(['NEW RANK','*JONIN*'],RK,Z['wait']-.02,1500,size=150,big=320,col=(236,240,250))
E.cap(["ONE",'*LEFT.*'],Z['wait']+.22,E.end-1.30,1540,size=170,big=250,col=GO)
E.cta='SOON ON ROBLOX'
IRON,BRONZE,SILVER,GOLDR=(176,190,206),(214,140,74),(226,232,240),(255,204,64)
def tag(text,col,size=54):
    """the rank over a head, as the game shows it: a stone of its metal and its name"""
    f=K.font('body_bold',size);d=ImageDraw.Draw(Image.new('RGBA',(1,1)));w=int(d.textlength(text,font=f));L=Image.new('RGBA',(w+size+76,size+40),(0,0,0,0));d=ImageDraw.Draw(L);h=L.height
    d.rounded_rectangle((0,0,L.width-1,h-1),h//2,fill=INK+(235,));r=h//2-9;d.ellipse((9,9,9+2*r,9+2*r),fill=col+(255,));q=r*.52;c=9+r;d.polygon([(c,c-q*1.3),(c+q,c),(c,c+q*1.3),(c-q,c)],fill=INK+(255,));d.text((2*r+30,h/2),text,font=f,fill=CREAM+(255,),anchor='lm');return K.shadowed(L,radius=8,alpha=.5)
def pill(text,size=46):f=K.font('body_bold',size);w=int(ImageDraw.Draw(Image.new('RGBA',(1,1))).textlength(text,font=f))+60;L=Image.new('RGBA',(w,size+38),(0,0,0,0));d=ImageDraw.Draw(L);d.rounded_rectangle((0,0,w-1,size+37),24,fill=INK+(235,));d.text((w/2,(size+36)/2),text,font=f,fill=CREAM+(255,),anchor='mm');return L
STAKE=pill('WINNER TAKES THE RANK');TG={k:tag(*v) for k,v in dict(chu=('CHUNIN',BRONZE),jon=('JONIN',SILVER),jon2=('JONIN',SILVER),anb=('ANBU',GOLDR,46)).items()}
def over_head(P,sc):
    a,n,c=when(sc);V=View(camera(*c(a)),W,H);p,z=V.pr(np.array(P,float));return p[0],z[0],V.k/max(z[0],.1)
def headof(who,sc,up):a,n,c=when(sc);return over_head(who.parts(a)[2][1]+np.array([0,up,0]),sc)
def put(f,key,p,lo=150,hi=1700,k=1.):
    im=scaled('tg_'+key,TG[key],k);x=int(np.clip(p[0],im.width/2+18,W-im.width/2-18));y=int(np.clip(p[1],lo,hi));over(f,im,x-im.width//2,y-im.height)
LEAD=CL_[0]
def num(n,size=380,col=CREAM):
    from PIL import ImageFont as IF
    f=K.font('title',size) if hasattr(K,'font') else None;d=ImageDraw.Draw(Image.new('RGBA',(1,1)));w=int(d.textlength(n,font=f))+90;L=Image.new('RGBA',(w,size+110),(0,0,0,0));d=ImageDraw.Draw(L);d.text((w/2,(size+110)/2),n,font=f,fill=col+(255,),anchor='mm',stroke_width=20,stroke_fill=INK+(255,));return K.shadowed(L,radius=14,alpha=.55)
NUM=[num(str(i+1),col=GO if i==8 else CREAM) for i in range(9)]
def extra(f,sc,t):
    sh=[n for n in F0 if F0[n]<=sc+1e-6][-1];a=when(sc)[0]
    if sh=='volley':
        over(f,STAKE,(W-STAKE.width)//2,1716);p,_,_=over_head(LEAD.parts(a)[2][1]+np.array([0,1.35,0]),sc)
        if p[1]>60:put(f,'chu',p,120)
    if sh=='wall':
        p,_,_=headof(foe,sc,1.35);put(f,'jon',p);k=[i for i,x in enumerate(ST) if t>=x-.005]
        if k and t<Z['down']+.22:i=k[-1];u=t-ST[i];im=scaled('n%d'%i,NUM[i],1.35-.35*min(1,(u+.01)/.07) if u<.07 else 1);over(f,im,W//2-im.width//2,1500-im.height//2)
    if sh=='melee' and sc<KY['j1']+.1:
        for w_,k in((me,'chu'),(foe,'jon')):p,_,_=headof(w_,sc,1.35);put(f,k,p) if -40<p[0]<W+40 else None
    if sh=='giant':p,_,_=headof(foe,sc,1.4);put(f,'jon',p)
    if sh=='land' and sc>KY['fell']+.05:p,_,_=headof(me,sc,1.35);put(f,'chu',p)
    if sh=='far':p,_,_=headof(me,sc,1.35);put(f,'chu',p)
    if sh=='end':
        p,_,_=headof(me,sc,1.35);u=t-RK
        if u<0:put(f,'chu',p,120)
        else:put(f,'jon2',p,120,k=back(.4+u/.2) if u<.14 else 1)
        if sc>KY['wait']+.14:
            u=t-Z['wait']-.14
            for (_,x,z,_f),k in zip(WAIT,('anb',)):p,_,_=over_head((x,6.9,z*.84),sc);put(f,k,p,k=back(.4+u/.2) if u<.14 else 1)
    return f
E.extra=extra
def noise(dur,w,seed):n=int(V.SR*dur);r=np.random.RandomState(seed).randn(n);return np.convolve(r,np.ones(w)/w,'same')*math.sqrt(w)
def hiss(dur,seed=3):n=int(V.SR*dur);r=np.random.RandomState(seed).randn(n);r=r-np.convolve(r,np.ones(6)/6,'same');q=np.arange(n)/V.SR;return r*(.55+.45*np.sin(q*70+np.sin(q*13)*3))*(q/dur)**.8*np.minimum(1,(dur-q)/.02)
def fire(dur,seed,a=.05,d=.2):
    n=int(V.SR*dur);q=np.arange(n)/V.SR;r=noise(dur,60,seed)*.8+noise(dur,14,seed+1)*.25;c=np.random.RandomState(seed+2);k=np.zeros(n)
    for i in c.randint(0,n,int(dur*26)):m=min(n-i,400);k[i:i+m]+=c.uniform(.3,1)*np.exp(-np.arange(m)/70)*c.choice([-1,1])
    return (r+k*.5)*np.minimum(1,q/a)*np.minimum(1,(dur-q)/d)*(.8+.2*np.sin(q*37))
def clang(f=1450,dur=1.0):
    n=int(V.SR*dur);q=np.arange(n)/V.SR;return sum(g*np.sin(2*np.pi*f*m*q)*np.exp(-q*d) for m,g,d in((1,1,5),(1.51,.7,6),(2.27,.6,8),(3.13,.45,11),(4.9,.3,18)))*.5
def grind(dur):n=int(V.SR*dur);q=np.arange(n)/V.SR;r=np.random.RandomState(7).randn(n);r=r-np.convolve(r,np.ones(5)/5,'same');return (r*.55*(.6+.4*np.sin(q*57)*np.sin(q*23))+.35*np.sin(2*np.pi*(2300+260*np.sin(q*31))*q)*(.5+.5*np.sin(q*83)))*np.minimum(1,q/.03)*np.minimum(1,(dur-q)/.05)
def creak(dur,f0,f1):n=int(V.SR*dur);q=np.arange(n)/V.SR;f=f0+(f1-f0)*q/dur;ph=np.cumsum(f)/V.SR;return ((ph%1)*2-1)*(.6+.4*np.sin(q*190))*np.minimum(1,q/.02)*np.minimum(1,(dur-q)/.04)
def hum(dur):n=int(V.SR*dur);q=np.arange(n)/V.SR;return sum(g*np.sin(2*np.pi*f*q+1.5*np.sin(2*np.pi*r*q)) for f,g,r in((73.4,1.,5.1),(110,.7,6.3),(146.8,.5,7.7),(293.7,.22,9.1),(587.3,.10,11.3)))*(.75+.25*np.sin(q*37))*np.minimum(1,q/.02)*np.minimum(1,(dur-q)/.08)
def sand(dur,seed,a=.02,d=.2,hi=5):
    """grains: a dry hiss whose colour moves"""
    n=int(V.SR*dur);q=np.arange(n)/V.SR;r=noise(dur,hi,seed);r=r-np.convolve(r,np.ones(40)/40,'same');g=np.random.RandomState(seed+3).rand(n)**14;return (r*.7+r*g*3)*(.75+.25*np.sin(q*23+seed))*np.minimum(1,q/a)*np.minimum(1,(dur-q)/d)
def rumble(dur,f=34):n=int(V.SR*dur);q=np.arange(n)/V.SR;return (np.sin(2*np.pi*f*q+2*np.sin(q*9))+.5*np.sin(2*np.pi*f*1.5*q))*(.7+.3*np.sin(q*41))*np.minimum(1,q/.1)*np.minimum(1,(dur-q)/.15)+noise(dur,160,8)*.5*np.minimum(1,q/.1)*np.minimum(1,(dur-q)/.15)
def sound(path):
    A=Track(E.end,11);R=np.random.RandomState(5)
    def air(t,g=.8,d=.24):A(V.whoosh(d),max(0,t-.10),g)
    def step(t,g=.5):A(V.taiko(.14,95),t,g);A(poof(.10,int(t*100)),t,.10*g)
    def pop(t,g=1.,k=0):A(V.impact(.6),t,.75*g);A(knock(230-10*k,.10),t,.6*g);A(V.taiko(.4,62),t,.8*g);A(poof(.5,40+k),t+.03,.62*g);A(tone(300,900,.07,.22*g),t+.03)
    def dec(d,w,seed,k):return noise(d,w,seed)*np.exp(-np.arange(int(V.SR*d))/V.SR*k)
    def thud(t,g=1.,f=60):A(dec(.35,22,int(t*90),11),t,.75*g);A(V.taiko(.5,f),t,1.3*g);A(knock(118,.14),t,.9*g);A(sand(.32,int(t*70),.005,.25),t,.35*g)
    bpm=156;st=60/bpm/4;talk=[(0,S0['brawl']-.02),(Z['tr']-.02,Z['spk']-.02),(Z['j4']-.02,S0['toss']),(Z['fell'],S0['slam']+.1),(Z['clap'],S0['breath']),(S0['crash'],S0['kick']),(S0['sky'],E.end+1)]
    A.beat(bpm,.62,talk);D=[146.8,174.6,196.,220.,261.6,293.7,349.2,392.];M=[0,0,3,2,-1,4,3,2,0,0,5,4,-1,3,2,-1]
    for i in range(int(E.end/st)):
        t=i*st
        if any(a-.03<=t<z for a,z in talk):continue
        n=M[i%16]
        if n>=0:A(pluck(D[n],.28),t,.34)
        if i%4==0:A(V.taiko(.3,56 if i%8==0 else 76),t,.62)
        if i%16==0:A(pluck(D[(0,2,3,1)[(i//16)%4]]/2,.8,.998),t,.4)
    # ten of him, ten kunai
    A(V.taiko(.9,42),0,1.5);A(V.taiko(.6,60),.03,.8);A(tone(73,98,S1['volley'],.16,.01),0);A(V.whoosh(1.0),.1,1.0)
    for i,x in enumerate(THROW):t=Q(F_(x));A(V.whoosh(.16),t-.05,.75);A(V.ting(.3,2500+120*i),t,.20)
    for k in range(4):A(V.taiko(.25,70+8*k),S1['volley']-.34+k*.085,.5+.12*k)
    # the sand gets up; it counts them
    u_=Z['up'];A(sand(.55,21,.02,.2),u_-.03,1.0);A(rumble(.45,46),u_-.03,.5);A(V.taiko(.8,40),u_+.10,1.5)
    SC=[146.8,164.8,174.6,196.,220.,233.1,261.6,293.7,349.2]
    for i,t in enumerate(ST):A(knock(330,.07),t,1.0);A(dec(.12,12,200+i,24),t,.7);A(V.taiko(.22,84),t,.9);A(pluck(SC[i],.8,.999),t,.75);A(V.ting(.25,2200),t,.12)
    p=Z['pas'];A(V.whoosh(.5),p-.28,1.6);A(V.ting(1.1,2350),p-.06,.55);A(knock(420,.10),p+.17/.38 if False else Q(F_(PASS+.17)),.55);A(V.heartbeat(),Q(F_(PASS+.17))+.12,.6)
    d=Z['down'];A(sand(.7,23,.05,.5),d-.04,.9);A(V.taiko(.8,44),d+.16,1.1)
    # his arms stay crossed
    b=S0['brawl'];[step(b+.06*k,.7) for k in range(5)];thud(Z['c1'],1.0);A(sand(.3,31),Z['k1']-.04,.9);A(V.impact(.8),Z['k1']+.04,1.3)
    air(Z['t2']-.1,1.0,.3);thud(Z['t2'],.9);A(V.whoosh(.25),Z['k2']-.18,1.3);A(V.impact(1.1),Z['k2'],1.8);A(V.taiko(1.,36),Z['k2'],1.8);A(sand(.5,33),Z['k2'],.8)
    for k in range(5):step(Z['tr']-.42+.07*k,.6)
    thud(Z['tr'],1.2,52);thud(Z['tr']+.03,1.0,64);A(V.heartbeat(),Z['tr']+.16,.9);A(sand(.4,35,.01,.2),Z['spk']-.06,1.2);A(V.impact(1.2),Z['spk'],1.9);A(V.taiko(1.,38),Z['spk'],1.8)
    for k,t in enumerate(POPS[:-1]):pop(t,.9,k)
    # one hand opens
    m=S0['palm'];A(sand(Z['fire6']-m,37,.1,.05),m,.55);A(tone(110,220,Z['fire6']-m,.16,.012),m)
    for i in range(6):A(V.ting(.35,1500+130*i),m+.10+.03*i,.22);t=Q(F_(min(FIRE6+.03*i,D0+.84)));A(V.whoosh(.18),t,.9)
    dg=S0['dodge'];[step(dg+.075*k,.75) for k in range(8)]
    for T,_,_ in MISS:t=Q(F_(T));A(V.whoosh(.2),t-.10,1.4);A(V.ting(.22,2900),t,.16)
    step(Q(F_(E0+.98)),1.0);air(Q(F_(E0+1.2)),.8,.4)
    # hand to hand
    [step(S0['melee']+.06*k,.8) for k in range(4)];[air(Z[k]-.05,1.1,.18) for k in('j1','j2','j3','j4')];thud(Z['j1'],1.2);thud(Z['j2'],1.2,54);thud(Z['j3'],1.5,46);A(V.impact(1.0),Z['j3'],1.5);[A(knock(R.uniform(200,420),.09),Z['j3']+.05+R.uniform(0,.5),.22) for _ in range(9)]
    j=Z['j4'];A(knock(210,.14),j,1.5);A(V.impact(.8),j,1.4);A(V.taiko(1.,38),j,1.7);A(tone(98,185,Z['rel']-j,.20,.01),j);A(V.heartbeat(),j+.28,.9);A(creak(.4,60,96),j+.25,.12)
    h=Z['hg'];A(sand(.3,41,.01,.15),h-.10,1.2);A(V.impact(1.6),h,2.4);A(V.taiko(1.2,32),h,2.2);A(dec(.6,30,42,6),h,.8);air(h+.2,1.1,.6)
    l=Z['fell'];A(V.impact(.9),l,1.4);A(V.taiko(.8,42),l,1.6);A(dec(.62,10,12,3.2),l,.42)
    # higher than the houses
    g=S0['giant'];z=S1['giant']-g;A(rumble(z+.2,31),g,1.05);A(sand(z,43,.2,.2),g,.9);A(tone(49,98,z,.32,.012),g);[A(pluck(f,1.6,.9992),g+.06*i,.5) for i,f in enumerate((73.4,110.,116.5))];[A(V.taiko(.5,34+2*k),g+.12+.19*k,1.0+.12*k) for k in range(6)]
    s_=Z['slam'];A(V.whoosh(.7),s_-.42,2.2);A(V.impact(1.9),s_,2.8);A(V.taiko(1.6,26),s_,2.8);A(dec(1.3,46,44,2.6),s_,1.0);A(sand(.9,45,.01,.6),s_,.9);[A(knock(R.uniform(140,380),.12),s_+.1+R.uniform(0,.6),.2) for _ in range(9)];step(Z['ona'],1.1)
    r=S0['run'];[(step(r+.085*k,.9),A(sand(.12,50+k,.005,.08),r+.085*k,.4)) for k in range(12)];A(sand(S1['run']-r,47,.05,.05),r,.35)
    c=S0['leap'];air(c+.15,1.2,.5);k=Z['clap'];A(sand(.55,49,.3,.05),k-.5,1.0);A(V.impact(1.5),k,2.4);A(V.taiko(1.2,34),k,2.3);A(dec(.5,26,52,8),k,.9);pop(POPS[-1]+.03,.8,3);A(tone(260,900,.08,.3),k+.05)
    # far away
    a=Z['aura'];m=S0['far'];A(V.impact(1.2),a,1.7);A(V.taiko(1.2,34),a,2.0);A(dec(.8,30,15,4),a,.7);A(V.whoosh(.8),a,1.2);z=Z['fire0'];A(hum(z-a),a,.17);A(noise(z-a,24,31),a,.12);A(knock(530,.12),Z['sig'],1.3);A(V.taiko(.35,84),Z['sig'],1.3);A(pluck(587.3,.7,.999),Z['sig'],.7)
    w=dec(.30,7,41,.1)[::-1]*np.linspace(0,1,int(V.SR*.30))**2;A(w,z-.32,.55);A(V.impact(.8),z,1.3);A(V.taiko(.9,42),z,1.6);A(V.whoosh(.5),z-.05,1.6);A(fire(Z['crash']-z+.1,33,.06,.1),z,1.1);step(Z['off'],1.0);air(Z['off']+.1,1.1,.4)
    # all his sand in front of him
    u=Z['upf'];A(sand(.4,53,.01,.1),u,1.3);A(rumble(.4,40),u,.8);c=Z['crash'];A(V.impact(1.6),c,2.4);A(V.taiko(1.4,30),c,2.3);A(dec(1.0,40,46,3),c,.9);A(fire(S1['hold']-c,51,.03,.3),c,.95)
    h=S0['hold'];A(rumble(S1['hold']-h,36),h,.35);A(V.heartbeat(),h+.10,1.0);A(V.heartbeat(),h+.62,1.1);A(knock(300,.12),h+.10,.9)
    b=Z['burn'];x=Z['boom'];A(hiss(x-b),b,.26);A(tone(180,820,x-b,.085,.01),b);t=S0['tenth']+.16;A(knock(420,.14),t,1.0);A(V.taiko(.8,44),t,1.3);A(pluck(155.6,1.4,.999),t,.7);A(pluck(207.7,1.4,.999),t+.02,.5)
    for i in range(12):A(V.taiko(.12,92+5*i),Z['turn']+(x-Z['turn'])*(1-(1-i/12)**1.6),.35+.05*i)
    A(V.impact(1.9),x,2.8);A(V.taiko(1.6,28),x,2.8);A(V.taiko(.8,52),x+.02,1.5);A(dec(1.9,46,6,1.7),x,.95);A(dec(1.0,8,9,5),x,.5);k=Z['brk'];A(V.impact(1.2),k,1.8);A(sand(.9,57,.01,.7),k,1.3);A(knock(120,.2),k,1.2)
    # his foot, his heel, the street
    r=S0['kick'];[step(r+.06*k,.8) for k in range(5)];air(Z['r1']-.12,1.4,.24);A(V.impact(1.6),Z['r1'],2.5);A(V.taiko(1.2,34),Z['r1'],2.3);A(knock(150,.2),Z['r1'],1.3);A(tone(200,900,.5,.16),Z['r1']+.05);air(Z['r1']+.3,1.0,.5)
    y=S0['sky'];A(noise(Z['s1']-y,90,58)*.5,y,.25);A(tone(392,220,Z['s1']-y,.09,.01),y);A(V.ting(1.0,2700),y+.08,.35);A(hum(Z['s1']-y-.18),y+.18,.15);air(Z['s1']-.12,1.6,.3);A(V.impact(1.8),Z['s1'],2.6);A(V.taiko(1.4,30),Z['s1'],2.5);A(knock(135,.2),Z['s1'],1.3)
    g=Z['ground'];A(V.whoosh(.4),g-.30,1.8);A(V.impact(2.0),g,3.0);A(V.taiko(1.8,25),g,3.0);A(dec(1.6,60,61,2.2),g,1.1);[A(knock(R.uniform(110,330),.14),g+.05+R.uniform(0,.8),.28) for _ in range(14)];A(V.taiko(.6,50),Z['lnd'],1.3);A(sand(1.4,63,.3,.8),g+.3,.35)
    # the tenth comes home; one rank up; one left
    e=S0['end'];A(sand(E.end-e,65,.05,.6),e,.16);A(V.whoosh(.45),Z['got']-.42,1.2);A(clang(2300,1.0),Z['got'],.75);A(V.ting(1.0,3300),Z['got'],.5);A(knock(300,.08),Z['got'],.9)
    [A(pluck(f,1.2,.999),RK+.055*i,.62) for i,f in enumerate((293.7,349.2,440.,587.3,880.))];A(V.taiko(1.0,40),RK,1.7);A(V.impact(.8),RK,.9);A(V.ting(1.0,2350),RK+.05,.5);A(V.ting(1.0,3520),RK+.22,.35)
    w=Z['wait'];A(poof(.5,70),w,.9);A(V.impact(.6),w,.9);A(V.taiko(.8,40),w,1.6);A(V.taiko(.5,56),w+.42,1.2);A(V.taiko(.5,56),w+.60,1.2);A(tone(98,92,.8,.2,.012),w+.1)
    y=E.end-1.28;A(V.whoosh(.3),y-.12,.7);A(V.taiko(1.0,38),y+.04,1.9);A(V.impact(1.0),y+.04,.9);A(tone(73.4,73.4,E.end-y-.1,.24,.004),y+.05);[A(pluck(f_,1.3,.999),y+.06+.05*i,.55) for i,f_ in enumerate((146.8,174.6,220.,293.7))]
    A.save(path)
if __name__=='__main__':
    print('length %.2f'%E.end,{k:round(v,2) for k,v in S0.items()},'pops',np.round(POPS,2))
    if OUT=='still':E.stills([float(x) for x in sys.argv[3].split(',')] if len(sys.argv)>3 else list(np.arange(.05,E.end,.45)),'ed_m.jpg',10)
    elif OUT!='none':sound('s.wav');sys.exit(E.export('s.wav',OUT))
