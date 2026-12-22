"""Clip: « 1V1 FOR THE LAST RAMEN. » Scene time: 0-20 film shots (r3), 300+ real duel, bowl on the avatar's head (d3, file time), 400+ real fireball (d4, file time)."""
from edkit import *
import wave
OUT=sys.argv[1];GO=(255,214,40);TEAL=(120,226,240);RD=(255,92,64)
E=Edit([('r3.mp4',1.299,-1),('d3.mp4',-300,300),('d4.mp4',-400,400),('r4.mp4',-500,500)],0,[
 (0.03,2.08,1.04),
 (306.08,306.24,1),('hold',306.24,.06),(306.24,306.44,1),(306.80,306.90,1),('hold',306.90,.05),(306.90,307.21,1),('hold',307.21,.05),(307.21,307.60,1.05),('hold',307.60,.05),(307.60,307.93,1.05),('hold',307.93,.10),(307.93,308.40,1),
 (3.06,4.62,1.06),
 (406.40,406.79,1),('hold',406.79,.07),(406.79,407.16,1),
 (5.08,6.58,1.04),
 (7.04,8.02,1.04),
 (501.50,501.93,1),('hold',501.93,.12),(501.93,502.36,.92),(502.36,502.92,1.2),(502.92,503.70,1.06),
 (12.04,13.28,1.0),
 (14.02,15.42,1.10),(15.42,17.28,1.16),(17.28,19.36,1.0)])
o=E.out;at=lambda t:next(x[0] for x in E.map if x[2][0]=='hold' and x[2][1]==t)
A1,A2=o(14.58),o(14.70)
E.hits=[(at(306.24),.9),(at(306.90),.7),(at(307.21),.8),(at(307.60),.8),(at(307.93),1.4),(at(406.79),1.8),(at(501.93),1.6)]
E.cuts=[o(x) for x in(306.08,3.06,406.40,7.04,501.50,12.04,14.02)]
def sharp(f):b=cv2.GaussianBlur(f,(0,0),1.8);return cv2.addWeighted(f,1.45,b,-.45,0)
LUT=lambda g:np.clip(255*(np.arange(256)/255.)**g,0,255).astype(np.uint8)
G_,GD=LUT(.90),LUT(.80)
def look(f,sc,t):
    if 300<sc<400:k=np.clip((sc-307.62)/.22,0,1)*np.clip((308.40-sc)/.12,0,1);f=zoom(f,1.05+.05*k,-8+58*k,0);return vig(sharp(grade(cv2.LUT(f,GD),1.08,1.10)),.5)
    if 400<sc<500:f=zoom(f,1.22,0,40)
    if 18.0<sc<20:k=np.clip((sc-18.0)/1.3,0,1);f=zoom(f,1+.05*k*(2-k),0,-6*k)                          # the last picture keeps moving
    return vig(sharp(grade(cv2.LUT(f,G_),1.08,1.09)),.5)
E.look=look;c=E.cap
c(['1V1 FOR THE','LAST *RAMEN.*'],0,o(2.0),1500,size=140,big=230,col=GO)
c(["DON'T *SPILL* IT."],o(306.10),o(308.0),1590,size=118,big=150,col=RD)
c(['*NOOOOO!*'],o(12.10),o(13.27),205,big=230,col=RD)
c(['*REMATCH?*'],o(18.16),E.end+1,250,big=210,col=GO)
E.bub('THANKS. IT WAS COLD.',o(5.62),o(6.57),540,1150,size=72,flip=True)
E.bub('DELICIOUS.',o(16.62),o(17.27),540,560,size=78)
E.cta='SOON ON ROBLOX'
def game(k,t0,t1,fi=.006,fo=.05,hp=110):
    w=wave.open(f'rg_{k}.wav');x=np.frombuffer(w.readframes(w.getnframes()),np.int16)/32768;x=x[max(0,int(t0*V.SR)):int(t1*V.SR)].copy()
    X=np.fft.rfft(x);fr=np.fft.rfftfreq(len(x),1/V.SR);X*=np.clip((fr-hp*.5)/(hp*.5),0,1);x=np.fft.irfft(X,len(x));n,m=int(fi*V.SR),int(fo*V.SR);x[:n]*=np.linspace(0,1,n);x[-m:]*=np.linspace(1,0,m);return x
def slurp(d=.42,f0=500,f1=1900,seed=3):
    n=int(V.SR*d);r=np.random.RandomState(seed).randn(n);q=np.arange(n)/V.SR;f=f0+(f1-f0)*(q/d)**1.6;y=np.zeros(n);a=b=0.
    for i in range(n):                                                                                   # a resonance that climbs through noise
        w=2*np.pi*f[i]/V.SR;R=.985;z=r[i]*.06+2*R*math.cos(w)*a-R*R*b;b=a;a=z;y[i]=z
    y/=np.abs(y).max();return y*np.minimum(1,q/.03)*np.minimum(1,(d-q)/.02)*(.75+.25*np.sin(2*np.pi*31*q))
clack=lambda f=900:np.concatenate([knock(f,.10)*.7+knock(f*1.52,.10)*.4,np.zeros(10)])
tw=lambda x:o(x+492.48)                                                                             # the top of the village: film time -> r4
def sound(path):
    A=Track(E.end,7);bpm=138;st=60/bpm/4;hi=[t for t,_ in E.hits]
    rest=[(o(.50),o(.88)),(o(3.66),o(406.40)),(o(406.79)-.02,o(7.04)),(tw(9.90),o(12.04)),(o(14.86),o(17.36))]
    A.beat(bpm,.42,[(0,o(.15))]+rest);D=[220.,261.6,293.7,329.6,392.,440.,523.3,587.3,659.3];M=[0,-1,2,3,-1,4,3,-1,5,-1,4,3,2,-1,3,-1];N_=[2,-1,3,4,-1,5,-1,6,5,-1,4,-1,3,2,-1,0]
    for k in range(int(E.end/st)):
        t=k*st
        if any(a-.03<=t<b for a,b in rest):continue
        m=(M if (k//16)%2==0 else N_)[k%16]
        if m>=0:A(pluck(D[m],.30),t,.26);A(pluck(D[m]*2,.16),t,.07)
        if k%4==0:A(pluck(D[(0,3,1,2)[(k//8)%4]]/2,.5,.997),t,.30)
        if k%8==4:A(knock(760,.05),t,.16)
    # two hands on the bowl; the stare; the pull
    A(V.taiko(.8,52),0,1.0);A(clack(820),o(.14),1.2);A(clack(980),o(.17),1.0);A(tone(300,220,.10),o(.52),.10);A(V.taiko(.7,58),o(.56),1.1)
    for k in range(6):A(knock(330+20*k,.05),o(.86+.15*k),.30+.05*k)
    A(V.whoosh(.32),o(1.62)-.04,.9);A(tone(420,980,.26),o(1.62),.10);A(clack(860),o(1.95),1.3)
    # the real duel
    A(game('d3',6.06,6.24),o(306.081),1.2);A(game('d3',6.24,6.46),hi[0],1.5);A(V.ting(.9,2300),hi[0],.7);A(V.impact(.7),hi[0],.9)
    A(game('d3',6.90,7.20),hi[1],1.4);A(V.impact(.6),hi[1],.8);A(game('d3',7.21,7.60),hi[2],1.5);A(V.impact(.8),hi[2],1.);A(game('d3',7.60,7.93),hi[3],1.5);A(V.impact(.8),hi[3],1.)
    A(V.whoosh(.2),hi[4]-.16,1.);A(game('d3',7.93,8.44,fo=.12),hi[4],1.6);A(V.impact(1.3),hi[4],1.4);A(V.taiko(1.,44),hi[4],1.)
    for k in(306.3,306.95,307.3,307.7,308.05,308.25):A(clack(1500),o(k),.16)                                        # the bowl rattles, never falls
    # robbed
    A(V.whoosh(.26),o(3.32)-.05,.8);A(clack(900),o(3.46),.7);A(V.whoosh(.30),o(3.60),.9);A(tone(500,1150,.16),o(3.60),.08)
    for k in(4.02,4.14,4.27,4.39):A(knock(230,.06),o(k),.42)
    A(V.taiko(.6,60),o(4.17),.9)
    # fire
    A(game('d4',6.38,6.79),o(406.401),1.7);A(V.whoosh(.30),hi[5]-.24,1.);A(V.impact(1.8),hi[5],1.9);A(V.taiko(1.3,40),hi[5],1.5);A(game('d4',6.79,7.9,fo=.4),hi[5],1.7);A(poof(1.1,4),hi[5]+.03,.9)
    A(poof(.35,8),o(5.34),.5);A(poof(.30,9),o(5.70),.4);A(knock(520,.05),o(5.62),.6);A(tone(330,440,.10),o(5.64),.10);A(tone(440,392,.18),o(5.78),.10)
    for k in range(9):A(poof(.05,60+k),o(5.2)+.13*k,.10)                                                       # it still sizzles
    # the roofs
    for k in range(9):A(knock(150 if k%2 else 175,.06),o(7.06)+k*.105,.5)
    A(V.whoosh(.5),o(7.10),.5)
    # the top of the village
    for k in range(4):A(knock(140,.06),tw(9.06)+k*.085,.5)
    A(V.whoosh(.3),hi[6]-.26,1.3);A(V.impact(1.7),hi[6],1.8);A(V.taiko(1.2,42),hi[6],1.5);A(V.zap(.2),hi[6]+.02,.6);A(game('r4',1.90,2.7,fo=.3),hi[6],1.3);A(tone(300,1500,.55),hi[6]+.04,.10)
    A(knock(480,.05),tw(9.96),.5);A(knock(450,.05),tw(9.98),.4);w=tw(10.40);A(tone(1500,420,tw(10.76)-w),w,.10);A(V.whoosh(.25),tw(10.50),1.0);A(knock(500,.05),tw(10.54),.4)
    A(V.taiko(.6,60),tw(10.80),1.0);A(V.taiko(.8,54),tw(10.80)+.16,1.1)
    # falling
    A(V.whoosh(1.2),o(12.04),1.0);A(tone(1250,360,1.18,vib=.02),o(12.05),.10);A(tone(620,190,1.18,vib=.035),o(12.05),.16);A(tone(700,230,1.18,vib=.03),o(12.07),.12)
    # the old lady
    A(clack(760),o(14.31),1.6);A(V.ting(.5,1700),o(14.31),.35);A(tone(520,660,.10),o(14.36),.08)
    for u,g in((A1,1.4),(A2,1.6)):A(V.whoosh(.16),u-.13,.9);A(V.impact(1.3),u,g);A(V.taiko(1.,44),u,g*.8);A(poof(.5,int(u*10)),u+.02,.8);A(knock(110,.2),u,1.)
    for k in(14.92,15.16,15.40):A(tone(330,310,.05),o(k),.05)
    for k in range(2):A(knock(1900,.03),o(15.60)+k*.36,.25);A(slurp(.30,480,1700+200*k,3+k),o(15.66)+k*.36,.55)
    A(slurp(.22,700,2300,9),o(16.38),.5);A(clack(1050),o(16.62),1.0)
    for k,f in enumerate((523.3,659.3,784.,1046.5)):A(pluck(f,.9,.999),o(16.66)+.05*k,.34)
    # they come out
    for k in(17.46,17.56):A(poof(.3,int(k*10)),o(k),.8);A(tone(260,620,.10),o(k),.14);A(knock(260,.08),o(k)+.02,.6)
    A(tone(300,220,.10),o(18.16),.10);A(V.taiko(.9,50),o(18.18),1.3);A(V.whoosh(.3),E.end-1.42,.4);A(V.impact(.9),E.end-1.33,.8);A(pluck(880.,.8,.999),E.end-.45,.3);A(pluck(1318.5,.8,.999),E.end-.38,.3);A.save(path)
if __name__=='__main__':
    print('length %.2f'%E.end,'hits',[round(h,2) for h,_ in E.hits],'shots',[round(o(x),2) for x in(306.08,3.06,406.40,5.08,7.04,501.50,12.04,14.02,17.28)])
    if OUT=='still':E.stills([float(x) for x in sys.argv[2].split(',')] if len(sys.argv)>2 else list(np.arange(0,E.end,.29)),'ed_r.jpg',12)
    elif OUT!='none':sound('s.wav');sys.exit(E.export('s.wav',OUT))
