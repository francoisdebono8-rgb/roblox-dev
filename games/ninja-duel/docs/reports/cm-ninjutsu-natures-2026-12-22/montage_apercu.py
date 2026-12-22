"""Preview of five ninjutsu of our own, one per nature. r1: fire, lightning; r3: water; r2: earth, wind. All at half speed."""
from edkit import *
O3=1.101
OUT=sys.argv[1];OR,BL,VI,ST,RD=(255,140,40),(110,214,240),(196,176,255),(224,196,130),(255,92,84)
SRC=[('r1.mp4',1.136-100,100),('r3.mp4',O3-200,200),('r1.mp4',1.136-300,300),('r2.mp4',1.136-400,400)]
N=lambda s:100+2*s if s<2.45 else 200+2*(s-2.46) if s<5.15 else 300+2*s if s<8.15 else 400+2*(s-8.16)
new=lambda a,b,v=1.:(N(a),N(b),2*v)
hold=lambda s,d:('hold',N(s),d)
E=Edit(SRC,0,[
 new(.14,1.30),hold(1.30,.07),new(1.30,2.20),
 new(2.60,3.76),hold(3.76,.07),new(3.76,4.80),
 new(5.30,7.01),hold(7.01,.09),new(7.01,7.95),
 new(8.32,9.13),hold(9.13,.08),new(9.13,10.01),hold(10.01,.08),new(10.01,11.62),
 new(11.92,13.88),hold(13.88,.09),new(13.88,14.75)])
Q=lambda s:E.out(N(s));at=lambda s:next(x[0] for x in E.map if x[2][0]=='hold' and abs(x[2][1]-N(s))<1e-6)
hf,hw,hb,he1,he2,hv=[at(x) for x in(1.30,3.76,7.01,9.13,10.01,13.88)]
E.hits=[(hf,1.3),(hw,1.3),(hb,1.8),(he1,1.8),(he2,1.2),(hv,1.4)];E.cuts=[Q(2.60),Q(5.30),Q(8.32),Q(11.92)]
def sharp(f):b=cv2.GaussianBlur(f,(0,0),1.8);return cv2.addWeighted(f,1.4,b,-.4,0)
E.look=lambda f,sc,t:vig(sharp(grade(zoom(f,1.03,14 if sc<400 else 6,-6),1.04,1.06)),.45)
for a,b,n,l,c in((.14,2.199,'CINDER','WHEEL',OR),(2.60,4.799,'TWIN','KOI',BL),(5.30,7.949,'THIRD','DRUM',VI),(8.32,11.619,'SUNKEN','BELL',ST),(11.92,14.75,'RED','GALE',RD)):E.cap([f'{n} *{l}*'],Q(a) if a>.2 else 0,Q(b) if b<14.7 else E.end+1,1480,size=135,big=200,col=c)
def noise(d,k,seed,a=.01,r=5.):n=int(V.SR*d);x=np.random.RandomState(seed).randn(n);x=np.convolve(x,np.ones(k)/k,'same')*k**.5;q=np.arange(n)/V.SR;return x*np.minimum(1,q/a)*np.exp(-q*r)*.8
def bong(d=2.2,f=98):n=int(V.SR*d);q=np.arange(n)/V.SR;return sum(g*np.sin(2*np.pi*f*m*q+.4*np.sin(2*np.pi*3*q))*np.exp(-q*k) for m,g,k in((1,1.,1.2),(2.02,.7,1.8),(2.74,.5,2.4),(3.9,.35,3.5),(5.4,.25,5.),(8.1,.12,8.)))*.6
def sound(path):
    A=Track(E.end,11);A.beat(140,.34,[(hb-.5,hb+.05),(he1-.35,he1+.05)])
    for a in(.14,2.60,5.30,8.32,11.92):
        for k in range(4):A(knock(560+60*k,.05),(Q(a) if a>.2 else 0)+.04+.10*k,.5)
    A(V.impact(.8),Q(.62),1.2);A(noise(1.5,24,3,.12,1.4),Q(.66),1.5);A(V.whoosh(.5),Q(.86),1.2);A(V.impact(1.4),hf,1.7);A(noise(.8,14,4),hf,1.2)
    A(noise(.5,40,5,.2,3.),Q(3.0),.8);A(noise(.7,9,6,.01,5.),Q(3.36),1.4);A(V.whoosh(.4),Q(3.40),1.);A(V.impact(1.2),hw,1.5);A(noise(.8,7,7,.01,5.),hw,1.4);A(noise(.8,10,8,.01,5.),Q(4.25),1.2)
    for s_,g in((6.13,1.),(6.45,1.25)):A(V.taiko(.8,70),Q(s_)-.02,1.7*g);A(V.zap(.3),Q(s_),.9*g);A(noise(.5,5,9,.004,9.),Q(s_),1.1*g)
    A(V.taiko(1.4,44),hb,2.2);A(V.zap(.5),hb,1.3);A(V.impact(2.),hb,2.);A(noise(1.5,12,10,.004,3.),hb,1.7)
    A(tone(900,240,.26),Q(8.86),.12);A(V.impact(1.8),he1,2.1);A(V.taiko(1.3,36),he1,1.8);A(noise(.8,30,11),he1,1.4)
    for k in range(4):A(knock(180+10*k,.06),Q(9.32)+.09*k,.6)
    A(knock(150,.2),he2,1.4);A(bong(),he2,1.7);A(V.impact(1.2),Q(11.05),1.4);A(noise(.8,22,12),Q(11.05),1.4)
    for k in range(4):A(tone(1100+90*k,1000+90*k,.09),Q(11.18)+.10*k,.05)
    A(noise(1.9,16,13,.6,.9),Q(12.25),1.2);A(V.whoosh(.6),Q(12.40),1.);A(V.whoosh(.4),Q(13.30),1.1);A(V.impact(1.5),hv,1.9);A(knock(200,.2),hv,1.4);A.save(path)
if __name__=='__main__':
    print('length %.2f'%E.end,[round(h,2) for h,_ in E.hits])
    if OUT=='still':E.stills(list(np.arange(.1,E.end,.36)),'ed_n.jpg',10)
    elif OUT!='none':sound('s.wav');sys.exit(E.export('s.wav',OUT))
