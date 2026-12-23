"""« WATCH THE SMOKE. » (fight 1): words, blows and sound laid on the film. edit_h.py takes.txt still [t,t..]|none|out.mp4"""
from edkit import *
import film as FI
OUT=sys.argv[2];RD=(255,92,64);GO=(255,150,40)
F0={n:min(a for a,_,_,_,m,_ in FI.MAP if m==n) for n,_,_ in FI.SH};F1={n:max(b for _,b,_,_,m,_ in FI.MAP if m==n) for n,_,_ in FI.SH}
from film import *
from fight import *
CUTS=sorted(F0.values())+[99]                                                    # after the imports: the choreography has a pose of that name
F_=lambda t:ft(t)[0]
KY=dict(draw=F_(E0+.62),lit=F_(LIT),sign=F_(G0+.54),boom=F_(BOOM+.001),land=F_(H0+.54),back=F0['back'],stab=F_(STAB),rush=F0['rush'],lock=F_(LOCK),brk=F_(BRK),ca=F_(CA),cb=F_(CB),thr=F_(THR),poof=F_(POOF+.001),log=F0['log'],slide=F0['slide'],down=F_(A1+.22),aura=F_(AURA),s1=F_(SG[0]),s2=F_(SG[1]),s3=F_(SG[2]),fire0=F_(FIRE0),off=F_(OFF+.02),cut=F_(CUT),sl=F_(SL),hit=F_(HIT),fall=F_(HIT+.61),end_=F0['end'],wait=F_(WAITT))
FALLC=KY['fall']+.22;BOOMC=F0['boom']+1.85;BACKC=F0['back']+.92                                                   # he is on the ground: cut on the sound of his sword
BEST={}
NOBLADE=set()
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
        seg=[(0,BOOMC,1.),(F0['back'],BACKC,1.),(F0['rush'],FALLC,1.),(F0['end'],LEN-.04,1.)];s.map=[];t=0
        for g in seg:d=(g[1]-g[0])/g[2];s.map.append((t,t+d,g));t+=d
        s.end=t;s.caps=[];s.bubs=[];s.hits=[];s.cuts=[];s.extra=None;s.look=None;s.cta=None;s.f=None
        s.need=np.array([s.scene(i/FPS) for i in range(int(s.end*FPS))]);s.pick=None
    def choose(s):
        C=[]
        for k,(f,o,sp,a,b) in enumerate(TAKES):
            q=clock(f,o,sp,a,b)
            for i,x in enumerate(q):
                if a<=x<=b and not(f in NOBLADE and F0['blade']-.01<x<F0['alone']+.01):C.append((x,k,i))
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
E=Film();Q=E.out;S0={n:E.out(v) for n,v in F0.items()};S1={n:E.out(v-1e-6) for n,v in F1.items()};S1['boom']=S0['back'];S1['back']=S0['rush'];S1['hit']=S0['end'];Z={k:Q(v) for k,v in KY.items()};Z['stick']=S0['end']+.02
POPS=[Q(ft(T)[0]) for T,p,s_,n in BURST if ft(T) and T<9];BOOM_,HIT_,CUT_=Z['boom'],Z['hit'],Z['cut']
E.hits=[(BOOM_,1.7),(Z['lock'],1.0),(HIT_,2.0),(CUT_,1.0)];SOFT=[(t,.7) for t in POPS]+[(Z['land'],1.6),(Z['ca'],.9),(Z['cb'],.9),(Z['thr'],1.1),(Z['down'],1.2),(Z['aura'],1.9),(Z['fire0'],1.0),(Z['fall'],1.1),(Z['stick'],.7),(Z['sign'],.6)]+[(Z[k],.8) for k in('s1','s2','s3')]
E.cuts=[S0[n] for n in('brawl','blade','stab','alone','sign','back','rush','log','slide','chakra','breath','cut','slip')]
def sharp(f):b=cv2.GaussianBlur(f,(0,0),1.6);return cv2.addWeighted(f,1.22,b,-.22,0)
def look(f,sc,t):
    f=sharp(grade(f,1.05,1.06))
    if t<S1['wave']:f=zoom(f,1+.05*(t/S1['wave'])**1.5)
    if KY['lit']<sc<KY['sign']-.5:u=(sc-KY['lit'])/.6;f=zoom(f,1+.05*u*u,5*u*math.sin(t*70),5*u*math.cos(t*61))
    if S0['sign']<=t<BOOM_ and sc>KY['sign']:u=(sc-KY['sign'])/.44;f=zoom(f,1+.10*u*u)
    if S0['end']<=t<Z['wait']:u=(t-S0['end'])/(Z['wait']-S0['end']);f=zoom(f,1+.035*u)
    if BOOM_<=t<BOOM_+1.5:u=t-BOOM_;e=math.exp(-u*2.4)*13;f=zoom(f,1.02,e*math.sin(u*62),e*math.cos(u*55),.3*e/13*math.sin(u*48))
    for h_,a_ in SOFT:
        u=t-h_
        if 0<=u<.42:e=math.exp(-u*8);f=zoom(f,1+.05*e*a_,15*a_*e*math.sin(u*90),13*a_*e*math.cos(u*80),.9*e*math.sin(u*70))
    return vig(f,.55)
E.look=look
E.cap(['WATCH','*THE* *SMOKE.*'],0,S1['wave'],1490,size=190,big=236,col=GO)
E.cap(['EVERY CLONE','*LEFT* *A* *BOMB.*'],Q(F0['papers']+.42),S1['papers'],1570,size=150,big=170,col=GO)
RK=S0['end']+.34;E.cap(['NEW RANK','*CHUNIN*'],RK,Z['wait']-.02,1500,size=150,big=300,col=(255,170,60))
E.cap(["WHO'S","*NEXT?*"],Z['wait']+.22,E.end-1.37,1540,size=170,big=236,col=GO)
E.cta='SOON ON ROBLOX'
IRON,BRONZE,SILVER,GOLDR=(176,190,206),(214,140,74),(226,232,240),(255,204,64)
def tag(text,col,size=54):
    """the rank over a head, as the game shows it: a stone of its metal and its name"""
    f=K.font('body_bold',size);d=ImageDraw.Draw(Image.new('RGBA',(1,1)));w=int(d.textlength(text,font=f));L=Image.new('RGBA',(w+size+76,size+40),(0,0,0,0));d=ImageDraw.Draw(L);h=L.height
    d.rounded_rectangle((0,0,L.width-1,h-1),h//2,fill=INK+(235,));r=h//2-9;d.ellipse((9,9,9+2*r,9+2*r),fill=col+(255,));q=r*.52;c=9+r;d.polygon([(c,c-q*1.3),(c+q,c),(c,c+q*1.3),(c-q,c)],fill=INK+(255,));d.text((2*r+30,h/2),text,font=f,fill=CREAM+(255,),anchor='lm');return K.shadowed(L,radius=8,alpha=.5)
def pill(text,size=46):f=K.font('body_bold',size);w=int(ImageDraw.Draw(Image.new('RGBA',(1,1))).textlength(text,font=f))+60;L=Image.new('RGBA',(w,size+38),(0,0,0,0));d=ImageDraw.Draw(L);d.rounded_rectangle((0,0,w-1,size+37),24,fill=INK+(235,));d.text((w/2,(size+36)/2),text,font=f,fill=CREAM+(255,),anchor='mm');return L
STAKE=pill('WINNER TAKES THE RANK');TG={k:tag(*v) for k,v in dict(gen=('GENIN',IRON),chu=('CHUNIN',BRONZE),chu2=('CHUNIN',BRONZE),jon=('JONIN',SILVER,46),anb=('ANBU',GOLDR,46)).items()}
def over_head(P,sc):
    a,n,c=when(sc);V=View(camera(*c(a)),W,H);p,z=V.pr(np.array(P,float));return p[0],z[0],V.k/max(z[0],.1)
def headof(who,sc,up):a,n,c=when(sc);return over_head(who.parts(a)[2][1]+np.array([0,up,0]),sc)
def put(f,key,p,lo=150,hi=1700,k=1.):
    im=scaled('tg_'+key,TG[key],k);x=int(np.clip(p[0],im.width/2+18,W-im.width/2-18));y=int(np.clip(p[1],lo,hi));over(f,im,x-im.width//2,y-im.height)
KJ=ImageFont=None
def brush(ch,word):
    from PIL import ImageFont as IF
    f=IF.truetype('font/boku_full.ttf',330);L=Image.new('RGBA',(420,470),(0,0,0,0));d=ImageDraw.Draw(L);d.text((210,200),ch,font=f,fill=(250,246,236,255),anchor='mm',stroke_width=16,stroke_fill=(14,16,34,255));g=K.font('body_bold',54);d.text((210,424),word,font=g,fill=(250,246,236,255),anchor='mm',stroke_width=9,stroke_fill=(14,16,34,255));return K.shadowed(L,radius=14,alpha=.55)
KAN=[(brush('\u5df3','SNAKE'),'s1',215,470),(brush('\u672a','RAM'),'s2',865,470),(brush('\u5bc5','TIGER'),'s3',540,1560)]
LEAD=CL_[0]
def extra(f,sc,t):
    sh=[n for n in F0 if F0[n]<=sc+1e-6][-1]
    if sh=='wave':
        over(f,STAKE,(W-STAKE.width)//2,1716);p,_,_=headof(foe,sc,1.25);put(f,'chu',p);a=when(sc)[0]
        if LEAD.on(a):p,_,_=over_head(LEAD.parts(a)[2][1]+np.array([0,1.35,0]),sc);(put(f,'gen',p,120) if p[1]>40 else None)
    if sh in('back',):p,_,_=headof(foe,sc,1.3);put(f,'chu',p)
    if sh=='boom' and sc>KY['land']+.25:p,_,_=headof(me,sc,1.35);put(f,'gen',p)
    if sh in('rush','clang') and sc<KY['thr']-.05:
        for w_,k in((me,'gen'),(foe,'chu')):p,_,_=headof(w_,sc,1.35);put(f,k,p) if -80<p[0]<W+80 else None
    if sh=='slide' and sc>KY['down']:p,_,_=headof(me,sc,1.35);put(f,'gen',p)
    if sh=='end':
        p,_,_=headof(me,sc,1.35);u=t-RK
        if u<0:put(f,'gen',p,120)
        else:put(f,'chu2',p,120,k=back(.4+u/.2) if u<.14 else 1)
        if sc>KY['wait']+.14:
            u=t-Z['wait']-.14
            for (_,x,z,_f),k in zip(WAIT,('jon','anb')):p,_,_=over_head((x,6.7,z*.84),sc);put(f,k,p,k=back(.4+u/.2) if u<.14 else 1)
    for im,k,x,y in KAN:
        if sh=='seals' and sc>=KY[k]-.01:u=t-Z[k];q=scaled(k,im,1.5-.5*min(1,(u+.02)/.09) if u<.08 else 1);over(f,q,x-q.width//2,y-q.height//2)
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
def sound(path):
    A=Track(E.end,11);R=np.random.RandomState(5)
    def air(t,g=.8,d=.24):A(V.whoosh(d),max(0,t-.10),g)
    def step(t,g=.5):A(V.taiko(.14,95),t,g);A(poof(.10,int(t*100)),t,.10*g)
    def pop(t,g=1.,k=0):A(V.impact(.6),t,.75*g);A(knock(230-10*k,.10),t,.6*g);A(V.taiko(.4,62),t,.8*g);A(poof(.5,40+k),t+.03,.62*g);A(tone(300,900,.07,.22*g),t+.03)
    def blade(t,g=1.):A(V.whoosh(.16),t-.10,1.1*g);A(V.ting(.35,3100),t-.02,.30*g)
    def dec(d,w,seed,k):return noise(d,w,seed)*np.exp(-np.arange(int(V.SR*d))/V.SR*k)
    bpm=156;st=60/bpm/4;talk=[(0,S0['brawl']-.02),(S0['alone'],S0['rush']-.02),(Z['lock']-.02,Z['lock']+.30),(Z['thr']-.03,S0['cut']-.02),(CUT_-.06,CUT_+.34),(Z['sl']-.10,E.end+1)]
    A.beat(bpm,.62,talk);D=[146.8,174.6,196.,220.,261.6,293.7,349.2,392.];M=[0,0,3,2,-1,4,3,2,0,0,5,4,-1,3,2,-1]
    for i in range(int(E.end/st)):
        t=i*st
        if any(a-.03<=t<z for a,z in talk):continue
        n=M[i%16]
        if n>=0:A(pluck(D[n],.28),t,.34)
        if i%4==0:A(V.taiko(.3,56 if i%8==0 else 76),t,.62)
        if i%16==0:A(pluck(D[(0,2,3,1)[(i//16)%4]]/2,.8,.998),t,.4)
    # the wave
    A(V.taiko(.9,42),.0,1.5);A(V.taiko(.6,60),.03,.8);A(tone(73,98,S1['wave'],.16,.01),0);A(V.whoosh(1.2),.35,1.2)
    for k in range(9):A(V.whoosh(.2),.55+k*.115,.30+.05*k);A(poof(.10,k+3),.6+k*.11,.10)
    for k in range(4):A(V.taiko(.25,70+8*k),S1['wave']-.44+k*.11,.5+.12*k)
    for k,t in enumerate(POPS):blade(t,.9+.03*k);pop(t,.95+.03*k,k)
    for t in(1.76,1.86,2.01,3.11,3.75):step(Q(t),.7)
    air(Q(3.0),1.0,.35);air(Q(3.55),1.0,.3);A(V.ting(.7,2600),S0['blade'],.35);A(knock(140,.14),Z['stab'],1.0);A(V.impact(.5),Z['stab'],.8)
    # alone: nothing but air and one sheet of paper
    a=S0['alone'];A(V.taiko(1.2,40),a,1.3);A(noise(S1['papers']-a,90,8)*.5*np.linspace(1,.7,len(noise(S1['papers']-a,90,8))),a,.16);A(V.heartbeat(),a+.30,.8);A(V.heartbeat(),a+1.0,.95)
    for k in range(5):A(poof(.09,60+k),Z['draw']+.05+k*.16,.16)
    A(V.ting(.9,1900),S0['papers']-.46,.35);A(pluck(98,1.4,.999),S0['papers']-.46,.6)
    p=S0['papers'];A(V.taiko(1.,38),p,1.6);[A(pluck(f,1.4,.999),p+.03*i,.5) for i,f in enumerate((146.8,155.6,207.7))];A(V.whoosh(.6),p,.8)
    a=Z['lit'];A(hiss(BOOM_-a),a,.20);A(tone(180,760,BOOM_-a,.075,.01),a)
    for i in range(12):A(V.taiko(.12,92+5*i),a+(BOOM_-a)*(1-(1-i/12)**1.6),.35+.05*i)
    for i in range(7):A(poof(.12,80+i),a+.07*i,.25);A(knock(640+50*i,.05),a+.07*i,.18)
    s=S0['sign'];air(s+.06,.9,.2);A(knock(520,.10),Z['sign']-.24,.6);A(knock(330,.22),Z['sign'],1.3);A(V.taiko(.6,48),Z['sign'],1.6);A(V.ting(.7,2200),Z['sign'],.5)
    # the street
    t=BOOM_;A(V.impact(1.8),t,2.6);A(V.taiko(1.6,28),t,2.6);A(V.taiko(.8,52),t+.02,1.5);A(dec(2.1,46,6,1.5),t,.85);A(dec(1.0,8,9,5),t,.5)
    for k in range(1,6):A(V.impact(.9),t+.09*k+R.uniform(0,.03),1.2-.15*k);A(V.taiko(.6,40+5*k),t+.09*k,1.0-.1*k)
    for k in range(9):A(knock(R.uniform(200,430),.12),t+.35+R.uniform(0,1.0),.14)
    A(fire(S1['back']-t-.3,21,.3,.4),t+.3,.34);l=Z['land'];A(V.impact(.9),l,1.5);A(V.taiko(.9,40),l,1.8);A(poof(.4,30),l,.5)
    for k,x in enumerate((.77,1.12)):step(l+x,.8);A(V.taiko(.5,50),l+x,.9);A(pluck((146.8,174.6)[k],.9,.999),l+x,.5)
    b=S0['back'];A(V.taiko(1.2,34),b,1.7);A(tone(98,92,.9,.22,.012),b);[A(pluck(f,1.0,.999),b+.04*i,.5) for i,f in enumerate((110.,116.5,164.8))]
    for x in(.25,.60):step(b+x,.9)
    A(V.ting(.9,2900),b+.50,.55)
    # steel
    r=S0['rush'];[step(r+.05*k,.8) for k in range(7)];air(r+.2,1.3,.45);L=Z['lock'];blade(L-.02,1.3);A(clang(1450,1.3),L,1.25);A(clang(2140,.9),L+.01,.6);A(V.impact(1.0),L,1.7);A(V.taiko(.9,44),L,1.6);A(dec(.3,3,4,14),L,.35)
    A(grind(Z['brk']-L-.05),L+.06,.17);A(tone(98,196,Z['brk']-L,.20,.01),L);[A(V.taiko(.2,64+4*k),L+.30+.115*k,.35+.10*k) for k in range(6)]
    b=Z['brk'];A(clang(1750,.5),b,.55);air(b+.08,1.2,.25)
    for t,f in((Z['ca'],1620),(Z['cb'],1880)):blade(t-.02,1.2);A(clang(f,.8),t,1.0);A(V.impact(.6),t,1.1);A(V.taiko(.5,58),t,1.1);A(dec(.2,3,6,18),t,.3)
    # through him... a log
    t=Z['thr'];A(V.whoosh(.2),t-.14,1.5);A(knock(120,.22),t,1.6);A(V.impact(.9),t,1.4);A(V.taiko(1.0,36),t,1.6);A(V.heartbeat(),t+.12,.9)
    p=Z['poof'];A(poof(.7,71),p,1.3);A(tone(260,900,.08,.3),p);A(knock(210,.10),p,.9);A(V.taiko(.4,66),p,.9);d=S0['log'];A(knock(96,.30),d+.24,1.7);A(knock(150,.2),d+.25,1.0);A(V.taiko(.5,60),d+.24,1.1)
    for x,(f0,f1) in((Q(F_(21.96)),(88,150)),(Q(F_(22.16)),(94,170))):A(creak(.15,f0,f1),x,.26);A(knock(230,.08),x+.12,.5)
    # far away from him
    s=S0['slide'];air(s+.10,1.1,.3);l=Z['down'];A(V.impact(.9),l,1.4);A(V.taiko(.8,42),l,1.6);A(dec(.62,10,12,3.2),l,.42)
    # chakra
    a=Z['aura'];c=S0['chakra'];A(tone(60,130,a-c+.02,.30,.01),c);A(V.impact(1.4),a,1.9);A(V.taiko(1.4,32),a,2.2);A(dec(.8,30,15,4),a,.8);A(V.whoosh(.8),a,1.4);z=Z['fire0'];A(hum(z-a),a,.17);A(noise(z-a,24,31)*np.minimum(1,np.arange(int(V.SR*(z-a)))/V.SR/.05),a,.13)
    for k in range(12):A(knock(R.uniform(260,520),.07),a+.10+R.uniform(0,.8),.16);A(V.ting(.4,R.uniform(2600,4200)),a+R.uniform(0,.9),.10)
    for k,(n,f) in enumerate((('s1',392.),('s2',466.2),('s3',587.3))):t=Z[n];A(knock(420+110*k,.12),t,1.3);A(V.taiko(.35,70+14*k),t,1.3);A(pluck(f,.7,.999),t,.7);A(V.whoosh(.12),t-.08,.8)
    # the breath, the fire, the step back
    b=S0['breath'];w=dec(.30,7,41,.1)[::-1]*np.linspace(0,1,int(V.SR*.30))**2;A(w,z-.32,.55);A(V.impact(.8),z,1.2);A(V.taiko(.9,42),z,1.5);A(V.whoosh(.5),z-.05,1.5);A(fire(S0['cut']-z+.2,33,.06,.2),z,1.0)
    o=Z['off'];step(o-.02,1.0);air(o+.10,1.2,.4);A(poof(.2,44),o,.4);step(Q(F_(OFF+.44)),1.1)
    c=S0['cut'];A(fire(CUT_-c+.06,37,.05,.05),c,1.35);A(tone(70,210,CUT_-c,.26,.01),c)
    blade(CUT_,1.7);A(clang(1800,.8),CUT_,.65);A(V.ting(1.0,3600),CUT_,.6);A(V.impact(.7),CUT_,1.0);x=CUT_+.42*1/.9
    A(V.impact(1.5),x,2.0);A(V.taiko(1.2,32),x,2.0);A(dec(1.0,40,46,3),x,.8);A(fire(S0['slip']-CUT_+.3,51,.05,.3),CUT_+.05,.7)
    # under the blade
    s=S0['slip'];[step(s+.06*k,.8) for k in range(5)];A(V.whoosh(.6),Z['sl']-.24,1.5);A(V.ting(.6,2500),Z['sl'],.35);A(V.heartbeat(),Z['sl']-.05,1.1);A(hum(HIT_-s),s,.12)
    air(HIT_-.14,1.4,.24);A(V.impact(1.8),HIT_,2.7);A(V.taiko(1.4,30),HIT_,2.5);A(V.taiko(.6,58),HIT_+.02,1.4);A(knock(150,.2),HIT_,1.2);A(dec(.8,30,14,5),HIT_+.01,.8);A(tone(900,120,.4,.18),HIT_)
    air(HIT_+.50,.8,.5);A(V.taiko(.7,44),Z['fall'],1.7);A(V.impact(.8),Z['fall'],1.3);A(poof(.5,51),Z['fall'],.6);[A(V.whoosh(.12),HIT_+.55+k*.15,.35) for k in range(4)]
    e=S0['end'];A(knock(190,.26),e+.02,1.1);A(clang(2300,.9),e+.02,.35);A(V.taiko(.4,72),e+.02,.9)
    # one rank up
    [A(pluck(f,1.2,.999),RK+.055*i,.62) for i,f in enumerate((293.7,349.2,440.,587.3,880.))];A(V.taiko(1.0,40),RK,1.7);A(V.impact(.8),RK,.9);A(V.ting(1.0,2350),RK+.05,.5);A(V.ting(1.0,3520),RK+.22,.35)
    w=Z['wait'];[(A(poof(.5,70+k),w+.09*k,.8),A(V.impact(.6),w+.09*k,.8),A(V.taiko(.8,42-3*k),w+.09*k,1.5)) for k in range(2)];A(V.taiko(.5,56),w+.42,1.2);A(V.taiko(.5,56),w+.60,1.2);A(tone(98,92,.8,.2,.012),w+.1)
    y=E.end-1.35;A(V.whoosh(.3),y-.12,.7);A(V.taiko(1.0,38),y+.04,1.9);A(V.impact(1.0),y+.04,.9);A(tone(73.4,73.4,E.end-y-.1,.24,.004),y+.05);[A(pluck(f_,1.3,.999),y+.06+.05*i,.55) for i,f_ in enumerate((146.8,174.6,220.,293.7))]
    A.save(path)
if __name__=='__main__':
    print('length %.2f'%E.end,{k:round(v,2) for k,v in S0.items()},'pops',np.round(POPS,2))
    if OUT=='still':E.stills([float(x) for x in sys.argv[3].split(',')] if len(sys.argv)>3 else list(np.arange(.05,E.end,.42)),'ed_k.jpg',10)
    elif OUT!='none':sound('s.wav');sys.exit(E.export('s.wav',OUT))
