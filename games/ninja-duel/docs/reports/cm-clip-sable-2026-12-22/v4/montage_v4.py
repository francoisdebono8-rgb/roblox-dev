"""« A SAND NINJA BEAT ME. » v4: clean sand, round two at sunset. p1, p2: training shots at half speed, f4: the real engine's fireball, r1, r2: scene s at half speed."""
from edkit import *
import wave
OUT=sys.argv[1];GO=(255,214,40);RD=(255,92,64);SD=(255,196,104)
SRC=[('p1.mp4',-100,100),('p2.mp4',-200,200),('f4.mp4',-600,600),('r1.mp4',1.117-800,800),('r2.mp4',1.182-900,900)]
def P(s):return 101.325+2*s if s<9.2 else 182.726+2*s                      # training second -> picture number
def N(s):return 800+2*s if s<10.2 else 900+2*(s-10.21)                     # scene second -> picture number
seg=lambda a,b,v=1.:(P(a),P(b),2*v)
new=lambda a,b,v=1.:(N(a),N(b),2*v)
hold=lambda n,d:('hold',n,d)
E=Edit(SRC,0,[
 new(2.02,2.60,1.),hold(N(2.60),.06),
 new(.06,1.80,1.18),
 seg(2.03,2.24),hold(P(2.24),.07),seg(2.24,3.20,1.25),
 seg(4.34,5.46,1.25),
 seg(6.36,7.30,1.2),
 seg(8.03,8.215),hold(P(8.215),.09),seg(8.215,8.70,1.1),
 seg(9.23,10.36,1.2),
 (605.04,605.42,1),('hold',605.43,.08),(605.43,605.80,1),
 new(4.50,5.22,1.15),
 new(5.64,5.80,1.),hold(N(5.80),.08),new(5.80,7.36,1.12),
 new(7.42,7.96,1.1),
 new(8.34,9.36,1.10),new(9.36,9.98,.74),
 new(10.28,11.34,1.2),
 new(11.42,11.76,1.),hold(N(11.76),.09),new(11.76,12.26,1.05),
 new(12.44,13.44,1.1),
 new(13.96,14.43,1.),hold(N(14.43),.10),new(14.43,14.92,1.),hold(N(14.92),.09),new(14.92,15.24,.72),new(15.24,15.86,1.15),
 new(16.02,16.12,1.),hold(N(16.12),.20),new(16.12,17.32,1.22),hold(N(17.32),.07),new(17.32,18.30,1.15),
 new(18.74,20.90,1.22)])
o=E.out;S=lambda s:o(P(s));Q=lambda s:o(N(s));at=lambda n:next(x[0] for x in E.map if x[2][0]=='hold' and abs(x[2][1]-n)<1e-6)
h_sw,h_p1,h_p30,h_f,h_rk,h_fire,h_fist,h_brk,h_stop,h_bonk=[at(n) for n in(N(2.60),P(2.24),P(8.215),605.43,N(5.80),N(11.76),N(14.43),N(14.92),N(16.12),N(17.32))]
E.hits=[(h_sw,1.3),(h_p1,.7),(h_p30,1.4),(h_f,1.4),(h_rk,1.2),(h_fire,1.9),(h_fist,1.3),(h_brk,2.0),(h_stop,.7),(h_bonk,1.0)]
E.cuts=[Q(.06),S(2.03),S(4.34),S(6.36),S(8.03),S(9.23),o(605.04),Q(4.50),Q(5.64),Q(7.42),Q(8.34),Q(10.28),Q(11.42),Q(12.44),Q(13.96),Q(16.02),Q(18.74)]
def sharp(f):b=cv2.GaussianBlur(f,(0,0),1.8);return cv2.addWeighted(f,1.45,b,-.45,0)
LUT=lambda g:np.clip(255*(np.arange(256)/255.)**g,0,255).astype(np.uint8)
G_,GD,GF_,GS=LUT(.92),LUT(.84),LUT(.68),LUT(.86)
def look(f,sc,t):
    g,c_,s_=G_,1.04,1.09
    if 100<sc<200:
        q_=(sc-101.325)/2
        if 2<=q_<3.9 or 6<=q_<9.19:g=GD
    if 600<sc<700:g=GF_
    if sc>=808:g,c_,s_=GS,1.03,.97                                           # the evening is already rich: lift the darks, calm the reds
    if 820.6<=sc<900 or sc<800:pass
    return vig(sharp(grade(cv2.LUT(f,g),c_,s_)),.45)
E.look=look;c=E.cap
c(['A SAND NINJA','*BEAT ME.*'],0,Q(.94),262,size=140,big=240,col=RD)
c(['DAY *1*'],S(2.03),S(7.299),250,size=150,big=230,col=SD)
c(['DAY *30*'],S(8.03),o(605.799),250,size=150,big=230,col=GO)
c(['ROUND *2.*'],Q(4.50),Q(5.219),1500,size=150,big=250,col=RD)
c(['*NEXT.*'],Q(19.06),E.end+1,250,big=250,col=GO)
E.bub('HOLD STILL.',Q(1.00),Q(1.799),716,330,size=84)
E.bub('PHEW.',Q(16.78),Q(17.27),770,830,size=88)
E.cta='SOON ON ROBLOX'
def game(k,t0,t1,fi=.006,fo=.05,hp=110):
    w=wave.open(f'rg_{k}.wav');x=np.frombuffer(w.readframes(w.getnframes()),np.int16)/32768;x=x[max(0,int(t0*V.SR)):int(t1*V.SR)].copy()
    X=np.fft.rfft(x);fr=np.fft.rfftfreq(len(x),1/V.SR);X*=np.clip((fr-hp*.5)/(hp*.5),0,1);x=np.fft.irfft(X,len(x));n,m=int(fi*V.SR),int(fo*V.SR);x[:n]*=np.linspace(0,1,n);x[-m:]*=np.linspace(1,0,m);return x
def sand(d=.6,seed=1,up=False):
    n=int(V.SR*d);r=np.random.RandomState(seed).randn(n);r=r-np.convolve(r,np.ones(5)/5,'same')*.6;r=np.convolve(r,np.ones(3)/3,'same');q=np.arange(n)/V.SR;e=np.minimum(1,q/(.7*d if up else .03))*np.minimum(1,(d-q)/(.05 if up else .7*d));return r*e*(.7+.3*np.sin(2*np.pi*23*q))*.9
def glassy(d=1.,seed=3,n=14,lo=1500,hi=5200,late=.5):
    m=int(V.SR*d);r=np.random.RandomState(seed);b=np.zeros(m)
    for k in range(n):
        a=int(r.rand()*late*m);f=r.uniform(lo,hi);q=np.arange(m-a)/V.SR;b[a:]+=np.sin(2*np.pi*f*q)*np.exp(-q*r.uniform(7,20))*r.uniform(.25,.7)
    return b*.35
def shatter(d=1.3,seed=5):
    n=int(V.SR*d);r=np.random.RandomState(seed).randn(n);r=r-np.convolve(r,np.ones(4)/4,'same');q=np.arange(n)/V.SR;return r*np.exp(-q*6)*1.1+glassy(d,seed,46,1800,7000,.75)*1.3
def rumble(d,seed=4):
    n=int(V.SR*d);r=np.random.RandomState(seed).randn(n);r=np.convolve(r,np.ones(160)/160,'same')*9;q=np.arange(n)/V.SR;return r*np.minimum(1,q/(.5*d))*np.minimum(1,(d-q)/(.25*d))
def sound(path):
    A=Track(E.end,11);bpm=140;st=60/bpm/4
    rest=[(h_sw-.02,S(2.03)-.02),(S(5.10),S(6.36)),(S(6.70),S(8.03)-.02),(o(605.80)-.02,Q(5.64)),(Q(7.42)-.02,Q(8.34)-.02),(Q(9.36),Q(10.28)),(h_fire-.25,h_brk+.10),(Q(15.86)-.1,Q(18.74)),(Q(18.74),Q(19.06))]
    A.beat(bpm,.46,rest);D=[146.8,174.6,196.,220.,261.6,293.7,349.2,392.,440.];M=[0,-1,3,2,-1,3,4,-1,5,-1,4,3,-1,2,3,-1];N_=[5,-1,4,5,-1,7,-1,6,5,-1,4,-1,5,3,-1,2]
    b=S(8.03)
    for k in range(int(E.end/st)):
        t=k*st
        if any(a-.03<=t<z for a,z in rest):continue
        m=(M if t<b or (k//16)%2==0 else N_)[k%16]
        if m>=0:A(pluck(D[m]*(2 if t>b else 1),.32),t,.26)
        if k%8==0:A(pluck(D[(0,2,3,1)[(k//8)%4]]/2,.8,.998),t,.32)
        if t>b and k%4==0:A(V.taiko(.28,66 if k%8 else 54),t,.45)
        if t>Q(5.64) and k%2==0:A(V.taiko(.20,74),t,.30)
    # the first wave, then the garden
    A(V.taiko(1.,46),0,1.3);A(knock(150,.14),.06,1.);A(sand(.56,3,True),.02,1.5);A(rumble(.6),0,1.);A(V.impact(1.4),h_sw,1.8);A(V.taiko(1.2,42),h_sw,1.5);A(sand(1.,4),h_sw,1.3)
    for k in range(5):A(tone(1100+90*k,1000+90*k,.09),Q(.12)+.13*k,.05)
    for k in range(3):A(sand(.34,20+k),Q(.30)+.46*k,.38)
    A(knock(210,.10),Q(1.0),.6)
    # day one
    A(V.whoosh(.16),h_p1-.13,.8);A(knock(300,.16),h_p1,1.6);A(knock(190,.2),h_p1,1.2);A(tone(900,1500,.35,vib=.03),h_p1+.12,.10)
    for k in range(4):A(knock(260-12*k,.05),S(4.36)+k*.08,.5)
    A(tone(700,900,.12),S(4.70),.08);A(tone(1300,300,S(5.16)-S(4.86)),S(4.86),.12);A(V.impact(1.),S(5.16),1.5);A(knock(120,.25),S(5.16),1.4);A(poof(.4,7),S(5.16)+.02,.7)
    A(V.whoosh(.2),S(6.50),.6);A(poof(.14,8),S(6.63),.5);A(tone(330,300,.05),S(6.66),.10);A(tone(300,280,.05),S(6.80),.08);A(tone(250,170,.24),S(7.00),.14)
    # day thirty
    A(V.taiko(1.,46),S(8.03),1.3);A(V.whoosh(.16),h_p30-.14,1.2);A(V.impact(1.4),h_p30,1.7);A(knock(260,.25),h_p30,1.6);A(knock(420,.18),h_p30+.03,1.1);A(poof(.4,9),h_p30+.02,.7)
    for k in range(8):A(knock(230+22*k,.05),S(9.42)+k*.058,.55)
    A(V.whoosh(.35),S(9.94),1.1);A(knock(140,.14),S(10.22),1.2);A(V.taiko(.7,56),S(10.22),1.)
    A(game('f4',5.04,5.42),o(605.041),1.6);A(V.whoosh(.25),h_f-.2,1.);A(V.impact(1.6),h_f,1.8);A(V.taiko(1.2,40),h_f,1.4);A(game('f4',5.42,6.3,fo=.4),h_f,1.5)
    # round two
    A(V.taiko(1.2,42),Q(4.50),1.6);A(V.taiko(.8,58),Q(4.50)+.24,1.1);A(V.taiko(.8,50),Q(4.50)+.46,1.2)
    A(V.whoosh(.16),h_rk-.14,1.2);A(knock(170,.2),h_rk,1.4);A(V.impact(1.5),h_rk,1.7);d=Q(7.36)-h_rk;A(rumble(d+.2,6),h_rk+.04,2.4);A(sand(d,9,True),h_rk+.05,1.5);A(V.impact(1.2),Q(6.98),1.2);A(V.taiko(1.2,38),Q(6.98),1.4)
    A(V.taiko(.6,44),Q(7.42),1.2);A(V.taiko(.6,44),Q(7.42)+.24,1.2)
    for k in range(4):A(knock(170+8*k,.06),Q(8.36)+k*.075,.7)
    for k in range(7):A(knock(240+24*k,.05),Q(8.64)+k*.07,.7);A(sand(.09,30+k),Q(8.64)+k*.07,.5)
    A(rumble(1.,8),Q(8.34),1.6);A(sand(.8,10),Q(9.34),1.5);A(V.impact(1.2),Q(9.36),1.4);A(V.whoosh(.6),Q(9.40),1.3)
    for k in range(5):A(knock(620+50*k,.05),Q(10.32)+.10*k,.6)
    A(poof(.3,12),Q(10.86),.9);A(game('f4',5.04,5.42),Q(10.90),1.6);A(V.whoosh(.4),Q(11.36)-.1,1.3)
    A(game('f4',5.10,5.42),Q(11.42),1.4);A(V.impact(2.),h_fire,2.);A(V.taiko(1.4,36),h_fire,1.7);A(game('f4',5.42,6.6,fo=.6),h_fire,1.9)
    # glass: everything goes quiet
    A(glassy(1.2,3,16,1400,3600,.35),Q(12.44)-.05,.8);A(tone(1760,1770,.9,vib=.002),Q(12.50),.05);A(tone(2637,2650,.8,vib=.002),Q(12.60),.03)
    for k in range(3):A(tone(1900-120*k,1700-120*k,.05),Q(13.28)+.05*k,.05)
    A(V.whoosh(.3),h_fist-.26,1.3);A(knock(520,.3),h_fist,1.5);A(V.impact(.9),h_fist,1.5);A(glassy(.5,8,12,2500,6000,.6),h_fist,1.)
    for k in range(6):A(knock(900+170*k,.05),h_fist+.16+.055*k,.45)
    A(V.impact(2.2),h_brk,2.1);A(V.taiko(1.4,36),h_brk,1.8);A(shatter(1.5),h_brk,1.7);A(shatter(1.,9),h_brk+.16,.8)
    # mercy, then the rake
    A(V.whoosh(.14),h_stop-.12,1.4);A(V.impact(.6),h_stop,1.2);A(sand(.3,13),h_stop,.6);A(tone(420,330,.22),Q(16.80),.10)
    A(tone(1500,520,max(.12,h_bonk-Q(16.94))),Q(16.94),.10);A(knock(330,.3),h_bonk,2.);A(knock(495,.25),h_bonk,1.2);A(knock(130,.2),Q(17.72),1.2);A(poof(.3,14),Q(17.72),.7);A(knock(260,.1),Q(17.86),.8);A(knock(240,.08),Q(17.98),.5)
    for s_,k in((18.80,0),(18.94,1)):A(V.whoosh(.16),Q(s_)-.10,1.);A(V.impact(1.1),Q(s_),1.5);A(V.taiko(1.1,44-4*k),Q(s_),1.4)
    A(V.zap(.25),Q(19.2),.5);A(V.whoosh(.3),E.end-1.42,.4);A(V.impact(.9),E.end-1.33,.7);A.save(path)
if __name__=='__main__':
    print('length %.2f'%E.end,'hits',[round(h,2) for h,_ in E.hits],'shots',[round(x,2) for x in E.cuts])
    if OUT=='still':E.stills([float(x) for x in sys.argv[2].split(',')] if len(sys.argv)>2 else list(np.arange(0,E.end,.36)),'ed_y.jpg',12)
    elif OUT!='none':sound('s.wav');sys.exit(E.export('s.wav',OUT))
