"""« WATCH THE SMOKE. » (fight 1): words, blows and sound laid on the film. edit_h.py takes.txt still [t,t..]|none|out.mp4"""
from edkit import *
import film as FI
from film import when,LEN,BURST,DUST,ft
OUT=sys.argv[2];RD=(255,92,64);GO=(255,150,40)
F0={n:min(a for a,_,_,_,m,_ in FI.MAP if m==n) for n,_,_ in FI.SH};F1={n:max(b for _,b,_,_,m,_ in FI.MAP if m==n) for n,_,_ in FI.SH};CUTS=sorted(F0.values())+[99]
KY=dict(draw=6.6598,lit=8.49,sign=9.5907,boom=10.0307,land=10.7218,back=12.5318,clash=14.4837,fire0=15.7037,cut=16.2701,hit=16.9907,fall=17.9511,stick=18.33,end_=18.4803,wait=19.32)
FALL=18.09                                                                # he is on the ground: cut on the sound of his sword
BEST=dict(wave='a1.mp4',brawl='a1.mp4',blade='e1.mp4',alone='a1.mp4',papers='a1.mp4',sign='a1.mp4',boom='b1.mp4',back='b1.mp4',clash='b1.mp4',fire='d3.mp4',hit='d3.mp4',end='d3.mp4')
NOBLADE={'a1.mp4'}                                                        # the first long take: smoke in front of his arm in « blade »
TAKES=[(f,float(o),float(k),float(a),float(b)) for f,o,k,a,b in (l.split() for l in open(sys.argv[1]) if l.strip())]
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
    for o in np.arange(.4,3,.01):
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
        seg=[(0,F0['boom']+2.2,1.),(F0['back'],FALL,1.),(F0['end'],LEN-.04,1.)];s.map=[];t=0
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
E=Film();Q=E.out;S0={n:E.out(v) for n,v in F0.items()};S1={n:E.out(min(v-1e-6,F0['boom']+2.2-1e-6)) if n=='boom' else E.out(v-1e-6) for n,v in F1.items()};Z={k:Q(v) for k,v in KY.items()};Z['stick']=S0['end']+.02;S1['hit']=S0['end']
POPS=[Q(ft(T)[0]) for T,_,_,_ in BURST if ft(T)];HIT,BOOM,CLASH,CUT=Z['hit'],Z['boom'],Z['clash'],Z['cut']
E.hits=[(BOOM,1.7),(CLASH,1.0),(HIT,2.0)];SOFT=[(t,.7) for t in POPS]+[(Z['land'],1.6),(CUT,.8),(Z['fall'],1.1),(Z['stick'],.7),(Z['sign'],.6)]
E.cuts=[S0[n] for n in('brawl','blade','alone','sign','back','clash','fire')]
def sharp(f):b=cv2.GaussianBlur(f,(0,0),1.6);return cv2.addWeighted(f,1.22,b,-.22,0)
def look(f,sc,t):
    f=sharp(grade(f,1.05,1.06))
    if t<S1['wave']:f=zoom(f,1+.05*(t/S1['wave'])**1.5)
    if KY['lit']<sc<KY['sign']-.5:u=(sc-KY['lit'])/.6;f=zoom(f,1+.05*u*u,5*u*math.sin(t*70),5*u*math.cos(t*61))
    if S0['sign']<=t<BOOM and sc>KY['sign']:u=(sc-KY['sign'])/.44;f=zoom(f,1+.10*u*u)
    if S0['end']<=t<Z['wait']:u=(t-S0['end'])/(Z['wait']-S0['end']);f=zoom(f,1+.035*u)
    if BOOM<=t<BOOM+1.5:u=t-BOOM;e=math.exp(-u*2.4)*13;f=zoom(f,1.02,e*math.sin(u*62),e*math.cos(u*55),.3*e/13*math.sin(u*48))
    for h_,a_ in SOFT:
        u=t-h_
        if 0<=u<.42:e=math.exp(-u*8);f=zoom(f,1+.05*e*a_,15*a_*e*math.sin(u*90),13*a_*e*math.cos(u*80),.9*e*math.sin(u*70))
    return vig(f,.55)
E.look=look
E.cap(['WATCH','*THE SMOKE.*'],0,S1['wave'],1490,size=190,big=236,col=GO)
E.cap(['EVERY CLONE','*LEFT* *A* *BOMB.*'],Q(F0['papers']+.42),S1['papers'],1570,size=150,big=170,col=GO)
E.cap(['1 DOWN.','*2* *TO* *GO.*'],Z['wait']+.12,E.end-1.37,1540,size=170,big=236,col=GO)
E.cta='SOON ON ROBLOX'
f_=K.font('body_bold',46);tg=Image.new('RGBA',(330,84),(0,0,0,0));d_=ImageDraw.Draw(tg);d_.rounded_rectangle((0,0,329,83),24,fill=INK+(225,));d_.text((165,41),'FIGHT 1 / 3',font=f_,fill=CREAM+(255,),anchor='mm')
E.extra=lambda f,sc,t:(over(f,tg,375,1716) if t<S1['wave'] else None,f)[1]
def noise(dur,w,seed):n=int(V.SR*dur);r=np.random.RandomState(seed).randn(n);return np.convolve(r,np.ones(w)/w,'same')*math.sqrt(w)
def hiss(dur,seed=3):n=int(V.SR*dur);r=np.random.RandomState(seed).randn(n);r=r-np.convolve(r,np.ones(6)/6,'same');q=np.arange(n)/V.SR;return r*(.55+.45*np.sin(q*70+np.sin(q*13)*3))*(q/dur)**.8*np.minimum(1,(dur-q)/.02)
def fire(dur,seed,a=.05,d=.2):
    n=int(V.SR*dur);q=np.arange(n)/V.SR;r=noise(dur,60,seed)*.8+noise(dur,14,seed+1)*.25;c=np.random.RandomState(seed+2);k=np.zeros(n)
    for i in c.randint(0,n,int(dur*26)):m=min(n-i,400);k[i:i+m]+=c.uniform(.3,1)*np.exp(-np.arange(m)/70)*c.choice([-1,1])
    return (r+k*.5)*np.minimum(1,q/a)*np.minimum(1,(dur-q)/d)*(.8+.2*np.sin(q*37))
def clang(f=1450,dur=1.0):
    n=int(V.SR*dur);q=np.arange(n)/V.SR;return sum(g*np.sin(2*np.pi*f*m*q)*np.exp(-q*d) for m,g,d in((1,1,5),(1.51,.7,6),(2.27,.6,8),(3.13,.45,11),(4.9,.3,18)))*.5
def sound(path):
    A=Track(E.end,11);R=np.random.RandomState(5)
    def air(t,g=.8,d=.24):A(V.whoosh(d),max(0,t-.10),g)
    def step(t,g=.5):A(V.taiko(.14,95),t,g);A(poof(.10,int(t*100)),t,.10*g)
    def pop(t,g=1.,k=0):A(V.impact(.6),t,.75*g);A(knock(230-10*k,.10),t,.6*g);A(V.taiko(.4,62),t,.8*g);A(poof(.5,40+k),t+.03,.62*g);A(tone(300,900,.07,.22*g),t+.03)
    def blade(t,g=1.):A(V.whoosh(.16),t-.10,1.1*g);A(V.ting(.35,3100),t-.02,.30*g)
    bpm=156;st=60/bpm/4;talk=[(0,S0['brawl']-.02),(S0['alone'],S0['clash']-.02),(CLASH,CLASH+.42),(CUT-.02,CUT+.16),(HIT-.02,E.end+1)]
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
    # nine clones
    for k,t in enumerate(POPS):blade(t,.9+.03*k);pop(t,.95+.03*k,k)
    for t in(1.76,1.86,2.01,3.11,3.75):step(Q(t),.7)
    air(Q(3.0),1.0,.35);air(Q(3.55),1.0,.3);A(V.ting(.7,2600),S0['blade'],.35)
    # alone: nothing but air and one sheet of paper
    a=S0['alone'];A(V.taiko(1.2,40),a,1.3);A(noise(S1['papers']-a,90,8)*.5*np.linspace(1,.7,int(V.SR*(S1['papers']-a))),a,.16);A(V.heartbeat(),a+.30,.8);A(V.heartbeat(),a+1.02,.95)
    for k in range(5):A(poof(.09,60+k),Z['draw']+.05+k*.16,.16)
    A(V.ting(.9,1900),Q(7.18),.35);A(pluck(98,1.4,.999),Q(7.18),.6)
    p=S0['papers'];A(V.taiko(1.,38),p,1.6);[A(pluck(f,1.4,.999),p+.03*i,.5) for i,f in enumerate((146.8,155.6,207.7))];A(V.whoosh(.6),p,.8)
    a=Z['lit'];A(hiss(BOOM-a),a,.20);A(tone(180,760,BOOM-a,.075,.01),a)
    for i in range(12):A(V.taiko(.12,92+5*i),a+(BOOM-a)*(1-(1-i/12)**1.6),.35+.05*i)
    for i in range(7):A(poof(.12,80+i),a+.07*i,.25);A(knock(640+50*i,.05),a+.07*i,.18)
    # one sign
    s=S0['sign'];air(s+.06,.9,.2);A(knock(520,.10),Z['sign']-.24,.6);A(knock(330,.22),Z['sign'],1.3);A(V.taiko(.6,48),Z['sign'],1.6);A(V.ting(.7,2200),Z['sign'],.5)
    # the street
    t=BOOM;A(V.impact(1.8),t,2.6);A(V.taiko(1.6,28),t,2.6);A(V.taiko(.8,52),t+.02,1.5);n=int(V.SR*2.1);A(noise(2.1,46,6)*np.exp(-np.arange(n)/V.SR*1.5),t,.85);A(noise(1.0,8,9)*np.exp(-np.arange(int(V.SR*1.0))/V.SR*5),t,.5)
    for k in range(1,6):A(V.impact(.9),t+.09*k+R.uniform(0,.03),1.2-.15*k);A(V.taiko(.6,40+5*k),t+.09*k,1.0-.1*k)
    for k in range(9):A(knock(R.uniform(200,430),.12),t+.35+R.uniform(0,1.0),.14)
    A(fire(S1['back']-t-.3,21,.3,.4),t+.3,.34)
    l=Z['land'];A(V.impact(.9),l,1.5);A(V.taiko(.9,40),l,1.8);A(poof(.4,30),l,.5)
    for k,x in enumerate((1.12,1.50,1.88)):step(l+x-.35,.8);A(V.taiko(.5,50),l+x-.35,.9);A(pluck((146.8,174.6,196.)[k],.9,.999),l+x-.35,.5)
    # he is still standing
    b=S0['back'];A(V.taiko(1.2,34),b,1.7);A(tone(98,92,1.2,.22,.012),b);[A(pluck(f,1.2,.999),b+.04*i,.5) for i,f in enumerate((110.,116.5,164.8))]
    for x in(.30,.66,1.02):step(b+x,.9)
    A(V.ting(1.0,2900),b+.72,.55);A(V.whoosh(.2),b+.66,.6)
    # the air
    c=S0['clash'];step(c+.10,1.0);A(V.impact(.5),c+.10,.8);air(c+.22,1.2,.5);blade(CLASH-.03,1.2)
    A(clang(),CLASH,1.0);A(clang(2140,.7),CLASH+.01,.5);A(V.impact(1.0),CLASH,1.6);A(V.taiko(.8,46),CLASH,1.5);A(noise(.3,3,4)*np.exp(-np.arange(int(V.SR*.3))/V.SR*14),CLASH,.35)
    # fire against the blade
    f=S0['fire'];[A(knock(300+70*k,.12),f+x,.9) or A(V.taiko(.22,90+14*k),f+x,.7) for k,x in enumerate((.08,.22,.36))]
    z=Z['fire0'];A(V.whoosh(.5),z-.06,1.4);A(fire(HIT-z+.3,33,.10,.3),z,.95);A(V.taiko(.8,44),z,1.3);A(V.impact(.7),z,.9)
    blade(CUT,1.4);A(clang(1800,.5),CUT,.45);A(noise(.45,20,12)*np.exp(-np.arange(int(V.SR*.45))/V.SR*7),CUT,.7);A(V.impact(.6),CUT,.9);air(HIT-.22,1.3,.3)
    A(V.impact(1.8),HIT,2.7);A(V.taiko(1.4,30),HIT,2.4);A(V.taiko(.6,58),HIT+.02,1.4);A(knock(150,.2),HIT,1.2);A(noise(.8,30,14)*np.exp(-np.arange(int(V.SR*.8))/V.SR*5),HIT+.01,.8)
    air(HIT+.45,.8,.5);A(V.taiko(.7,44),Z['fall'],1.7);A(V.impact(.8),Z['fall'],1.3);A(poof(.5,51),Z['fall'],.6);[A(V.whoosh(.12),HIT+.50+k*.17,.35) for k in range(4)]
    A(knock(190,.26),Z['stick'],1.1);A(clang(2300,.9),Z['stick'],.35);A(V.taiko(.4,72),Z['stick'],.9)
    # the next two
    e=S0['end'];[A(pluck(f,1.4,.999),e+.05*i,.5) for i,f in enumerate((146.8,220.,293.7))];A(V.taiko(.8,46),e,1.0)
    w=Z['wait'];[(A(poof(.5,70+k),w+.09*k,.8),A(V.impact(.6),w+.09*k,.8),A(V.taiko(.8,42-3*k),w+.09*k,1.5)) for k in range(2)];A(V.taiko(.5,56),w+.42,1.2);A(V.taiko(.5,56),w+.60,1.2)
    y=E.end-1.35;A(V.whoosh(.3),y-.12,.7);A(V.taiko(1.0,38),y+.04,1.9);A(V.impact(1.0),y+.04,.9);A(tone(73.4,73.4,E.end-y-.1,.24,.004),y+.05);[A(pluck(f_,1.3,.999),y+.06+.05*i,.55) for i,f_ in enumerate((146.8,174.6,220.,293.7))]
    A.save(path)
if __name__=='__main__':
    print('length %.2f'%E.end,{k:round(v,2) for k,v in S0.items()},'pops',np.round(POPS,2))
    if OUT=='still':E.stills([float(x) for x in sys.argv[3].split(',')] if len(sys.argv)>3 else list(np.arange(.05,E.end,.42)),'ed_h.jpg',10)
    elif OUT!='none':sound('s.wav');sys.exit(E.export('s.wav',OUT))
