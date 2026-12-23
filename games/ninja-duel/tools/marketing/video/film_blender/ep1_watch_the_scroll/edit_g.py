"""« WATCH THE SCROLL. » (episode 1): words, bubbles, blows and sound laid on the film. edit_g.py takes.txt still [t,t..]|none|out.mp4"""
from edkit import *
import film as FI
from film import when,out,camera,View,me,foe,LEN,PAT,AW,BOOM,BACK,CATCH2,RIP,STICK,THROW,TOSS,CATCHT,LAND,GO_,M0,STEP2,SNATCH,F0 as JUMP
OUT=sys.argv[2];GO,RD=(255,214,40),(255,92,64)
F0={n:min(a for a,_,_,_,m,_ in FI.MAP if m==n) for n,_,_ in FI.SH};F1={n:max(b for _,b,_,_,m,_ in FI.MAP if m==n) for n,_,_ in FI.SH};CUTS=sorted(F0.values())+[99]
TAKES=[l.split() for l in open(sys.argv[1]) if l.strip()]                 # file, start in the file, film time there, speed, from, to
class Film(Edit):
    def __init__(s):
        a,b=F0['p1'],F1['p2'];s.map=[];t=0
        for g in((0,a,1.),(a,b,.80),(b,LEN,1.)):d=(g[1]-g[0])/g[2];s.map.append((t,t+d,g));t+=d
        s.end=t;s.caps=[];s.bubs=[];s.hits=[];s.cuts=[];s.extra=None;s.look=None;s.cta=None;s.f=None
        s.need=np.array([s.scene(i/FPS) for i in range(int(s.end*FPS))]);s.pick=None
    def choose(s):
        """for every picture of the film, the captured image nearest to its instant, on the right side of the cut; takes are deterministic, so they can be mixed"""
        C=[]
        for k,(file,st,org,sp,fr,to) in enumerate(TAKES):
            v=cv2.VideoCapture(file);i=0;st,org,sp,fr,to=map(float,(st,org,sp,fr,to))
            while v.grab():
                q=org+(v.get(cv2.CAP_PROP_POS_MSEC)/1000-st)*sp
                if fr-.01<=q<=to:C.append((q,k,i))
                i+=1
        C=np.array(C);C=C[np.argsort(C[:,0])];s.pick=[];gap=[];last=None
        for sc in s.need:
            lo=max(c for c in CUTS if c<=sc+1e-6);hi=min(c for c in CUTS if c>sc+1e-6);d=abs(C[:,0]-(sc+.004))+((C[:,0]<lo+.018)|(C[:,0]>hi-.016))*9;d=d+.004*(C[:,1]!=last if last is not None else 0);j=int(np.argmin(d));last=C[j,1];s.pick.append((int(C[j,1]),int(C[j,2])));gap.append((abs(C[j,0]-sc),sc))
        rep=[round(float(s.need[i]),2) for i in range(1,len(s.pick)) if s.pick[i]==s.pick[i-1]];print('pictures',len(s.pick),'far from their instant (>1/40 s):',[(round(float(b),2),round(float(a),3)) for a,b in gap if a>.025],'| repeated:',rep)
        s.gap=gap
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
E=Film();Q=lambda t,n:E.out(out(t,n)[0]);S0={n:E.out(v) for n,v in F0.items()};S1={n:E.out(v-1e-6) for n,v in F1.items()}
HIT=S0['boom']
E.hits=[(HIT-.034,2.0)];SOFT=[(Q(1.92,'mine'),1.0),(Q(6.67,'boot'),1.5),(Q(STICK,'kunai'),1.2),(Q(LAND,'meet'),1.2),(Q(BACK,'catch'),1.3),(S0['hook']-.02,.5)]
E.cuts=[S0[n] for n in S0 if n not in('hook','p1','p2','boom','turn')]
def sharp(f):b=cv2.GaussianBlur(f,(0,0),1.6);return cv2.addWeighted(f,1.22,b,-.22,0)
def look(f,sc,t):
    f=sharp(grade(f,1.03,1.05))
    for h_,a_ in SOFT:
        u=t-h_
        if 0<=u<.42:e=math.exp(-u*8);f=zoom(f,1+.05*e*a_,15*a_*e*math.sin(u*90),13*a_*e*math.cos(u*80),.9*e*math.sin(u*70))
    if F0['p1']<=sc<F1['p2']-1e-6:                                           # what we did not look at
        g=cv2.cvtColor(f,cv2.COLOR_BGR2GRAY);tag=red(f);f2=cv2.merge([cv2.LUT(g,np.uint8(np.clip(np.arange(256)*k,0,255))) for k in(1.10,.98,.88)]);f=f2
        k=min(sc-F0[n] for n in('p1','p2') if sc>=F0[n]-1e-6)
        if k<.034:f=cv2.addWeighted(f,.45,np.full_like(f,255),.55,0)
    return vig(f,.50)
def red(f):return None
E.look=look
def head(t,who,up=1.6):
    a,n,c=when(E.scene(t));V=View(camera(*c(a)),W,H);p,_=V.pr(who.parts(a)[2][1]+np.array([0,up,0]));return p[0]
def tailed(text,size,dx):
    f=K.font('body_bold',size);d=ImageDraw.Draw(Image.new('RGBA',(1,1)));w_=int(d.textlength(text,font=f))+92;h_=150;L=Image.new('RGBA',(w_+24,h_+92),(0,0,0,0));d=ImageDraw.Draw(L);cx=int(np.clip(w_//2+12+dx,70,w_-46))
    for g,c in((11,INK),(0,CREAM)):d.rounded_rectangle((12-g,12-g,w_+12+g,h_+12+g),40+g//2,fill=c+(255,));d.polygon([(cx-34-g,h_+6),(cx+34+g,h_+6),(cx+dx*.08,h_+70+g*1.6)],fill=c+(255,))
    d.text((58,12+(150-size*1.25)/2),text,font=f,fill=INK+(255,));return K.shadowed(L,radius=10,alpha=.45)
def say(text,a,b,who,size,up=1.9,dx=0,dy=0):
    x,y=head((a+b)/2,who,up);w=bubble(text,size).width/2;X=int(np.clip(x+dx,w+26,W-w-26));E.bubs.append((tailed(text,size,x-X),a,b,X,int(max(300,y-60+dy))))
E.cap(['WATCH','*THE SCROLL.*'],0,S1['hook'],1330,size=190,big=236,col=GO)
say('MINE.',Q(2.22,'mine'),Q(2.86,'mine'),foe,100,2.9)
say('ALMOST.',S0['palm']+.10,S1['palm'],foe,92,2.4,60)
say('TOO EASY.',Q(GO_+.50,'win'),S1['win'],foe,88,2.9)
say('GG.',S0['gg']+.06,S1['gg'],me,110,1.9)
say('HUH?',S0['turn']+.15,S1['turn']-.045,foe,92,2.2)
say('YOU WATCHED THE SCROLL.',Q(CATCH2+.10,'catch'),Q(CATCH2+.76,'catch'),me,60,2.2,60)
say('SO DID HE.',Q(CATCH2+.78,'catch'),S1['catch'],me,96,2.2,40)
E.cap(['3 SEALS','*TO GO.*'],S0['seals']+.10,Q(M0+1.36,'seals'),1560,size=190,big=236,col=GO)
E.cta='SOON ON ROBLOX'
f_=K.font('body_bold',46);tg=Image.new('RGBA',(330,84),(0,0,0,0));d_=ImageDraw.Draw(tg);d_.rounded_rectangle((0,0,329,83),24,fill=INK+(225,));d_.text((165,41),'EPISODE 1',font=f_,fill=CREAM+(255,),anchor='mm')
E.extra=lambda f,sc,t:(over(f,tg,375,1508) if t<S1['hook'] else None,f)[1]
def hiss(dur,seed=3):
    n=int(V.SR*dur);r=np.random.RandomState(seed).randn(n);r=r-np.convolve(r,np.ones(6)/6,'same');q=np.arange(n)/V.SR;return r*(.55+.45*np.sin(q*70+np.sin(q*13)*3))*np.minimum(1,q/.05)*np.minimum(1,(dur-q)/.02)
def rip(dur=.22):
    n=int(V.SR*dur);r=np.random.RandomState(9).randn(n);q=np.arange(n)/V.SR;return (r-np.convolve(r,np.ones(9)/9,'same'))*(np.sin(q*260)**2*.7+.3)*np.minimum(1,q/.01)*np.exp(-q*5)
def sound(path):
    A=Track(E.end,11);R=np.random.RandomState(5)
    def air(t,g=.8,d=.24):A(V.whoosh(d),max(0,t-.10),g)
    def step(t,g=.5):A(V.taiko(.14,95),t,g);A(poof(.10,int(t*100)),t,.10*g)
    def cloth(t,g=.25):A(poof(.16,int(t*77)+1),t,g)
    bpm=150;st=60/bpm/4;talk=[(0,S0['mine']+.2),(S0['kunai']+.10,S0['stair']+.05),(Q(GO_-.05,'meet'),HIT+.02),(HIT+.05,Q(CATCH2+.0,'catch')),(S0['seals']+1.30,E.end+1)]
    A.beat(bpm,.40,talk);D=[146.8,174.6,196.,220.,261.6,293.7,349.2,392.];M=[0,-1,3,2,4,-1,3,5,-1,4,3,-1,2,3,-1,1]
    for i in range(int(E.end/st)):
        t=i*st
        if any(a-.03<=t<z for a,z in talk):continue
        n=M[i%16]
        if n>=0:A(pluck(D[n],.30),t,.24)
        if i%8==0:A(pluck(D[(0,2,3,1)[(i//8)%4]]/2,.8,.998),t,.30);A(V.taiko(.3,58),t,.45)
    A(V.whoosh(.55),.02,1.1);A(tone(74,62,1.0,.22),.02);A(V.taiko(.7,50),S0['read'],.8);A(poof(.2,21),S0['read']+.04,.35)       # the paper
    air(Q(.72,'read'),1.0,.34);A(V.ting(.6),Q(SNATCH,'read'),.5);A(rip(.14),Q(SNATCH,'read'),.35);A(V.taiko(.4,70),Q(SNATCH,'read'),.8);air(Q(1.20,'read'),1.0,.3)
    A(V.impact(.7),Q(1.90,'mine'),.9);A(V.taiko(.5,54),Q(1.90,'mine'),.9);[air(Q(2.34+k*.13,'mine'),.35,.12) for k in range(4)];A(knock(520,.10),Q(2.22,'mine'),.4)
    for t in(2.80,2.90,3.0):step(Q(t,'mine') if t<2.88 else Q(t,'trip'),.7)
    air(Q(3.10,'trip'),1.0);cloth(Q(3.12,'trip'),.3);A(knock(210,.14),Q(3.22,'trip'),.8);air(Q(3.36,'trip'),.8,.3)
    for t,g in((4.24,1.),(4.58,1.),(5.02,1.2)):air(Q(t,'grab'),g);cloth(Q(t,'grab')+.02,.3)
    step(Q(4.86,'grab'),.7);step(min(S1['grab'],Q(5.27,'grab')),.8)
    A(knock(330,.18),S0['palm']+.12,1.0);A(V.taiko(.25,110),S0['palm']+.12,.6)
    for k in range(7):cloth(S0['palm']+.20+k*.105,.20);A(V.whoosh(.10),S0['palm']+.18+k*.105,.18)
    air(Q(6.62,'boot'),1.0);A(V.impact(1.0),Q(6.67,'boot'),1.3);A(V.taiko(.6,48),Q(6.67,'boot'),1.1);air(Q(6.80,'boot'),.8,.4)
    air(Q(TOSS,'throw'),.9,.3);A(V.ting(.4),Q(7.62,'throw'),.35);air(Q(THROW,'throw'),1.3,.2)
    A(V.whoosh(.30),Q(8.0,'kunai')-.12,1.2);w=Q(STICK,'kunai');A(knock(180,.24),w,1.3);A(V.taiko(.4,80),w,.9);A(V.ting(.9),w+.01,.45);A(tone(520,500,.5,.05,.06),w+.02)
    A(rip(.20),Q(RIP,'stair'),.42)
    for t in(8.74,8.80,8.86,8.92):A(knock(230,.10),Q(t,'stair'),.6);step(Q(t,'stair'),.5)
    A(poof(.28,33),Q(STEP2,'stair'),.8);A(V.taiko(.3,120),Q(STEP2,'stair'),.5);air(Q(STEP2+.02,'stair'),1.0,.3);step(Q(JUMP,'stair'),.7)
    A(knock(420,.14),Q(CATCHT,'meet'),.9);A(V.taiko(.5,60),Q(CATCHT,'meet'),.9);A(V.impact(.8),Q(LAND,'meet'),1.0);A(V.taiko(.6,50),Q(LAND,'meet'),1.0)
    for k,t in enumerate((LAND+.30,LAND+.52,LAND+.76)):A(tone(150+30*k,210+34*k,.20,.16,.02),Q(t,'meet'));step(Q(t,'meet'),.4)
    air(Q(GO_+.02,'win'),.9,.26);step(Q(GO_+.12,'win'),.7);step(Q(GO_+.26,'win'),.7);step(Q(GO_+.42,'win'),.6)
    for k in range(3):A(knock(165,.12),Q(PAT+.10+k*.24,'gg') if PAT+.10+k*.24<AW else S1['gg'],.75);cloth(Q(PAT+.10+k*.24,'gg') if PAT+.10+k*.24<AW else S1['gg'],.25)
    # the fuse: from the moment we see his back to the blast
    a=S0['away'];A(hiss(HIT-a),a,.11);A(V.ting(.5),a+.02,.35)
    for i in range(int((HIT-a)/.30)):A(knock(760+18*i,.05),a+i*.30,.22+.02*i)
    for n,f in(('p1',392.),('p2',523.)):A(pluck(f,.5,.998),S0[n],.55);A(knock(620,.12),S0[n],.35)
    A(rip(.18),S0['p1']+.10,.35);A(knock(165,.12),S0['p2']+.08,.6);A(V.heartbeat(),S0['turn'],.8)
    A(V.impact(1.6),HIT,2.4);A(V.taiko(1.2,32),HIT,2.0);A(V.taiko(.6,58),HIT+.02,1.1);n_=int(V.SR*1.1);r_=np.random.RandomState(6).randn(n_);r_=np.convolve(r_,np.ones(40)/40,'same');A(r_*np.exp(-np.arange(n_)/V.SR*3.4)*5,HIT,1.0)
    for i in range(6):A(knock(R.uniform(240,460),.12),HIT+.18+R.uniform(0,.5),.12)
    t0=HIT+.42;t1=Q(BACK,'catch');A(tone(1150,330,t1-t0,.085,.012),t0)                                  # someone is falling
    c=Q(CATCH2,'catch');A(knock(300,.14),c,.9);A(poof(.14,8),c,.3);A(V.ting(.4),c+.01,.3);A(V.impact(.9),t1,1.2);A(V.taiko(.7,44),t1,1.2)
    for b,t in((196.,CATCH2+.10),(261.6,CATCH2+.76)):[A(pluck(b*m_,1.2,.999),Q(t,'catch')+.04*i,.5) for i,m_ in enumerate((1,1.5,2))]
    s=S0['seals'];A(rip(.16),s,.3);A(V.taiko(.6,55),s+.02,.9);[A(V.taiko(.35,84+10*i),s+.16+.16*i,.8) for i in range(3)]
    z=Q(M0+1.46,'seals');A(V.whoosh(.3),z-.1,.5);A(V.taiko(.9,40),z+.06,1.4);A(tone(110,104,E.end-z-.1,.16,.004),z+.06);[A(pluck(f_,1.3,.999),z+.10+.05*i,.45) for i,f_ in enumerate((146.8,174.6,220.))]
    A.save(path)
if __name__=='__main__':
    print('length %.2f'%E.end,'boom %.2f'%HIT,{k:round(v,2) for k,v in S0.items()},[(b[3],b[4]) for b in E.bubs])
    if OUT=='still':E.stills([float(x) for x in sys.argv[3].split(',')] if len(sys.argv)>3 else list(np.arange(.05,E.end,.4)),'ed_g.jpg',10)
    elif OUT!='none':sound('s.wav');sys.exit(E.export('s.wav',OUT))
