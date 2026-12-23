"""« WATCH THE SMOKE. »: fight 1. X = along the street (the right of a profile), Z = toward the lens of a profile. The sun goes down at +X.
Everybody he pops leaves smoke; in the smoke, every one of them leaves a paper bomb."""
from act import *
import random
RT,LT=-90,90                                                            # looking to the right of a profile (+x), to the left (-x: the front lens)
def u(a,b):o=dict(a);o.update(b);return o
me=Actor('me',0,0,LT);foe=Actor('foe',0,0,LT);CL_=[];BURST=[];DUST=[];SPARK=[]
class Clone:
    """one of his clones: its own clock starts at T0"""
    def __init__(s,T0,T1,x,z,face,y=0,air=False):s.a=Actor('c%d'%len(CL_),x,z,face);s.a.start['y']=y;s.T0,s.T1,s.air=T0,T1,air;CL_.append(s)
    def __getattr__(s,n):
        f=getattr(s.a,n)
        if n in('clip','pose','at','stand'):return lambda t,*k,**w:(f(t-s.T0,*k,**w),s)[1]
        if n in('go','hop','add','path','foot','hand'):return lambda a,b,*k,**w:(f(a-s.T0,b-s.T0,*k,**w),s)[1]
        return f
    def fin(s):
        L=s.T1-s.T0+.05;s.a.walk(L)
        if s.air:s.a.lift=np.zeros(int(L*HZ)+3)
        else:s.a.floor(L)
    def on(s,T):return s.T0<=T<s.T1
    def parts(s,T):return s.a.parts(T-s.T0)
def burst(T,p,s=1.5,tags=2):BURST.append((T,tuple(p),s,tags))
def pop(c,T,s=1.5,tags=2):c.T1=T;burst(T,c.parts(T-.001)[1][1] if c.a.__dict__.get('tr') else (0,0,0),s,tags)
POPS=[]                                                                  # (clone, time, size): filled in when the feet are known
def dies(c,T,s=1.5,tags=2):c.T1=T;POPS.append((c,T,s,tags))
# ================================================================= A 0.00-1.30 the wave
foe.clip(-9,'Copycat.Blade.Light1',at=.02,hold=.02,bl=0);foe.add(-9,1.5,dict(Neck=(15,8,0)),.1,.2);foe.go(.62,.92,'io',y=-.42);foe.go(.0,1.3,'lin',x=.0)
LA=((-13.2,1.5,1.6),(0,7.6,-.1),64)
def onscreen(eye,at,fov,sx,sy,d):e,R,f=camera(eye,at,fov);k=math.tan(math.radians(f)/2);return e+R@np.array([sx*k*9/16,sy*k,-1.])*d
AIR=[('Copycat.Air1',.02),('Lion.FlyingKick',.04),('Leaf.FlyingKick',.02),('Copycat.AirSpike',.02),('Lion.AirDrive',.03),('Copycat.Jump.Leap',.1),('Lion.Jump.Air',.1),('Copycat.AirJump',.05),('Lion.AirSpike',.02),('Leaf.Air2',.02)]
W_=[(-.66,.46,13.5),(.60,.56,15),(-.02,.82,18),(.84,.10,19),(-.92,.10,20),(.20,.42,22),(-.34,.24,25),(.66,.92,23),(-.52,.88,23),(-.94,.70,27),(.94,.44,27),(.42,.14,30),(-.12,.54,31),(.00,.20,37),(-.66,.04,33),(.70,-.03,34),(.26,.70,33),(-.28,.68,34),(.46,.36,38),(-.20,.96,32),(.34,.95,36),(-.70,.30,40),(.80,.70,40),(.14,.06,46),(-.42,.06,44),(.56,.20,47),(-.10,.36,48),(.28,.26,50),(-.48,.50,46),(.62,.44,50)]
r_=random.Random(5)
for i,(sx,sy,d) in enumerate(W_):
    p=onscreen(*LA,sx,sy,d);c=Clone(0,1.32,p[0],p[2],LT,air=True);n,t0=AIR[i%len(AIR)];f0=90+r_.uniform(-20,20)-sx*14;pt,rl=-r_.uniform(14,42),r_.uniform(-20,20);v=np.array([-r_.uniform(5.5,8.5),-r_.uniform(1.5,3.5),-p[2]*.34]);sp=r_.uniform(-26,26)
    c.a.clip(0,n,at=t0,sp=r_.uniform(.18,.3),ik=0,mir=i%2==0)
    c.a.path(-1,9,lambda t,p=p,v=v,f0=f0,pt=pt,rl=rl,sp=sp:dict(x=p[0]+v[0]*(t-.45),y=p[1]-3+v[1]*(t-.45)-7*(t-.45)**2*(1 if t>.45 else .6),z=p[2]+v[2]*(t-.45),face=f0,pit=pt+10*(t-.45),rol=rl+sp*(t-.45)))
# ================================================================= B 2.00-4.15 the brawl (profile)
B0=2.0;foe.at(1.6,x=0,y=0);foe.clip(1.6,'Copycat.Blade.Light1',at=.02,hold=.02,bl=0)
b1=Clone(B0-.1,9,-10.2,.2,RT);b1.clip(B0-.1,'Copycat.Sprint',sp=1.4,bl=0,ik=0).go(B0-.1,B0+.24,'lin',x=-3.3).clip(B0+.20,'Copycat.Light1',sp=1,bl=.06).go(B0+.24,B0+.34,'out',x=-2.75)
foe.go(B0+.16,B0+.30,'out',pit=17,x=.35,y=-.2);foe.add(B0+.16,B0+.50,dict(Waist=(18,0,0),Neck=(-20,0,0)),.12,.12)
foe.clip(B0+.40,'Copycat.Light1',sp=.95,bl=.07);foe.go(B0+.38,B0+.50,'in',pit=-6,x=-.35,y=0);dies(b1,B0+.54)
b2=Clone(B0+.45,9,11,.0,LT,air=True);b2.clip(B0+.45,'Lion.FlyingKick',at=.10,sp=.25,bl=0,ik=0).path(0,9,lambda T:dict())
def b2p(t):T=t+B0+.45;w=cl((T-B0-.45)/.52);return dict(x=11-16.4*w,y=2.3+4*1.5*w*(1-w)-2.3*w*w,z=.0,face=LT+(180*EZ['io'](cl((T-B0-.92)/.16))),pit=-6)
b2.a.paths[:]=[(-1,9,b2p)];b2.clip(B0+.94,'Copycat.Land',sp=1,bl=.08,ik=0)
foe.go(B0+.60,B0+.72,'out',y=-1.86,pit=-10);foe.add(B0+.58,B0+.94,dict(Waist=(-26,0,0),Neck=(16,0,0)),.13,.12)
foe.clip(B0+.90,'Copycat.Blade.Launcher',at=.0,sp=.95,bl=.08);foe.go(B0+.88,B0+1.06,'io',x=-3.0,y=0,pit=0);dies(b2,B0+1.08)
b3=Clone(B0+.9,9,-12.5,-.2,RT);b3.clip(B0+.9,'Copycat.Sprint',at=.1,sp=1.45,bl=0,ik=0).go(B0+.9,B0+1.42,'lin',x=-3.2).clip(B0+1.38,'Leaf.Light5',at=.0,sp=.9,bl=.07).go(B0+1.42,B0+1.52,'out',x=-2.7)
b4=Clone(B0+.95,9,10.2,.2,LT);b4.clip(B0+.95,'Lion.Sprint',at=.1,sp=1.45,bl=0,ik=0).go(B0+.95,B0+1.42,'lin',x=1.8).clip(B0+1.39,'Copycat.Light2',at=.0,sp=.9,bl=.07).go(B0+1.42,B0+1.52,'out',x=1.1)
foe.go(B0+1.20,B0+1.30,'io',y=-.8);foe.go(B0+1.18,B0+1.34,'io',x=-.8);TUCK=dict(RightHip=(86,0,8),RightKnee=(-104,0,0),LeftHip=(98,0,-8),LeftKnee=(-112,0,0),Waist=(-14,0,0),Right=(150,0,24),RightElbow=(30,0,0),Left=(40,0,-40),LeftElbow=(40,0,0))
foe.pose(B0+1.32,TUCK,bl=.12,ik=0);foe.go(B0+1.30,B0+1.36,'out',y=0);foe.hop(B0+1.32,B0+1.90,5.4);dies(b3,B0+1.55,1.7);dies(b4,B0+1.56,1.7)
b5=Clone(B0+1.3,9,12.4,.9,LT);b5.clip(B0+1.3,'Copycat.Sprint',at=.2,sp=1.45,bl=0,ik=0).go(B0+1.3,B0+1.84,'lin',x=2.0).clip(B0+1.80,'Copycat.Guard',bl=.1).go(B0+1.84,B0+1.95,'out',x=1.5)
foe.go(B0+1.50,B0+1.74,'io',face=LT-180);foe.go(B0+1.40,B0+1.90,'lin',x=-.9);foe.clip(B0+1.78,'Copycat.Blade.Slam',at=.0,sp=.8,bl=.10,ik=1);dies(b5,B0+1.93,1.8)
DUST+=[(B0+.30,(-3,.2,0),.7,4),(B0+1.90,(-.6,.2,0),1.5,9),(B0+1.32,(-.8,.2,0),1.0,6)]
foe.go(B0+1.92,B0+2.02,'out',y=-.5);foe.go(B0+2.05,B0+2.2,'io',y=-.2)
# ================================================================= C 5.00-6.70 the blade, he does not even look (front lens)
C0=5.0;foe.at(4.6,x=0,y=0,z=0,face=LT,pit=0);foe.clip(4.6,'Copycat.Blade.Light1',at=.02,hold=.02,bl=0)
c1=Clone(C0-.1,9,5.4,-10.5,180);c1.clip(C0-.1,'Copycat.Sprint',at=.1,sp=1.45,bl=0,ik=0).go(C0-.1,C0+.26,'lin',x=.2,z=-3.6).clip(C0+.22,'Copycat.Light3',bl=.07).go(C0+.26,C0+.34,'out',z=-3.1);c1.a.start['face']=150;c1.go(C0,C0+.2,'io',face=180)
foe.clip(C0+.16,'Copycat.Blade.Light1',at=.0,sp=.95,bl=.05);foe.go(C0+.10,C0+.25,'io',face=LT-58);foe.go(C0+.12,C0+.28,'io',z=-.6);dies(c1,C0+.31,1.35)
c2=Clone(C0+.05,9,6.2,10.5,0);c2.clip(C0+.05,'Lion.Sprint',at=.2,sp=1.45,bl=0,ik=0).go(C0+.05,C0+.56,'lin',x=.0,z=3.5).clip(C0+.50,'Leaf.Light1',bl=.07).go(C0+.56,C0+.64,'out',z=3.0)
foe.clip(C0+.46,'Copycat.Blade.Light2',at=.0,sp=.95,bl=.07);foe.go(C0+.42,C0+.58,'io',face=LT+56);foe.go(C0+.42,C0+.60,'io',z=.5);dies(c2,C0+.62,1.35)
c3=Clone(C0+.45,9,13,-.6,LT,air=True);c3.clip(C0+.45,'Copycat.AirSpike',at=.0,sp=.28,bl=0,ik=0);c3.a.paths[:]=[(-1,9,lambda t:dict(x=13-10.4*cl(t/.52),y=8.6-5.4*cl(t/.52)**2+1.2*math.sin(math.pi*cl(t/.52)),z=-.6+.4*cl(t/.52),face=LT,pit=-24))]
OVER=dict(Waist=(6,8,0),Neck=(-4,4,0),Right=(196,0,14),RightElbow=(26,0,0),Left=(10,0,-26),LeftElbow=(40,0,0),RightHip=(22,0,8),RightKnee=(-34,0,0),LeftHip=(-12,0,-8),LeftKnee=(-22,0,0))
foe.pose(C0+.86,OVER,bl=.10);foe.go(C0+.76,C0+.92,'io',face=LT,z=0,y=-.35);dies(c3,C0+.96,1.7)
c4=Clone(C0+.70,9,12.0,-1.35,LT);c4.clip(C0+.70,'Copycat.Sprint',at=.1,sp=1.45,bl=0,ik=0).go(C0+.70,C0+1.24,'lin',x=4.1).clip(C0+1.18,'Copycat.Light1',bl=.07).go(C0+1.24,C0+1.32,'out',x=3.75)
STAB=C0+1.34;UNDER=dict(Waist=(-3,-14,0),Neck=(2,10,0),Right=(-20,0,20),RightElbow=(70,0,0),Left=(46,0,-26),LeftElbow=(80,0,0),RightHip=(26,0,10),RightKnee=(-44,0,0),LeftHip=(-14,0,-10),LeftKnee=(-26,0,0))
foe.pose(C0+1.06,UNDER,bl=.12);foe.go(C0+1.04,C0+1.16,'io',y=-.5);dies(c4,STAB+.10,1.5)
def under(t):w=EZ['in3'](cl((t-STAB+.09)/.09));return np.array([-1.05+1.55*w,3.05,-1.62])                       # the fist goes back along the hip, on the side of the lens
foe.hand(C0+1.10,C0+1.95,'Right',under,pole=(.5,.2,1.),up=.10,dn=.12)
# ================================================================= E 8.00-9.70 alone in the smoke (front lens)
E0=8.0;LOW=dict(Waist=(2,0,0),Neck=(2,0,0),Right=(16,0,22),RightElbow=(22,0,0),Left=(-6,0,-16),LeftElbow=(30,0,0),RightHip=(4,0,7),RightKnee=(-6,0,0),LeftHip=(4,0,-7),LeftKnee=(-6,0,0))
foe.at(7.0,x=0,y=0,z=0,face=LT,pit=0);foe.pose(7.0,u(LOW,dict(Neck=(-12,0,0),Waist=(-10,0,0))),bl=0);foe.pose(E0+.55,LOW,bl=.35);foe.stand(7.0,(-.72,.1),(.72,-.1))
for i in range(5):foe.add(7.2+i*.62,7.82+i*.62,dict(Waist=(3.2,0,0),Right=(-3,0,1.5),Left=(-3,0,-1.5)),.31,.31)
foe.add(E0+.70,E0+1.20,dict(Neck=(8,0,0)),.12,.14);foe.add(E0+1.16,E0+3.6,dict(Neck=(-24,6,0),Waist=(-5,0,0)),.16,.2)             # he looks up at the paper, then down
# ================================================================= F 9.70-11.00 the papers (from above): he turns on himself
foe.go(E0+1.95,E0+2.35,'io',face=LT+70);foe.go(E0+2.45,E0+2.85,'io',face=LT-60);foe.add(E0+1.7,E0+3.2,dict(Neck=(-10,0,0),Left=(14,0,-26),Right=(6,0,16)),.2,.2);foe.pose(E0+2.0,u(LOW,dict(RightHip=(14,0,16),LeftHip=(10,0,-16),RightKnee=(-26,0,0),LeftKnee=(-24,0,0),Waist=(-10,0,0))),bl=.25);foe.go(E0+1.9,E0+2.15,'io',y=-.25)
# ================================================================= G 12.00-13.10 the real one, on the roof: three signs
G0=12.0;ROOF=(-3.,40.5,-62.)
def seal(r,l,**k):
    a,_=reach(np.array(r),'Right',(60,-30,-10,90));b,_=reach(np.array(l),'Left',(50,30,10,90));o=dict(Waist=(2,0,0),Neck=(2,0,0),RightHip=(8,0,7),LeftHip=(-6,0,-7),RightKnee=(-10,0,0),LeftKnee=(-6,0,0));o.update(Right=a[:3],RightElbow=(a[3],0,0),Left=b[:3],LeftElbow=(b[3],0,0));o.update(k);return o
S1=seal((.20,.10,-1.10),(-.20,.10,-1.10));S2=seal((.16,.02,-1.16),(-.18,.42,-1.02));S3=seal((.20,.62,-1.08),(-.16,.34,-1.10));S0=seal((.52,-.30,-.86),(-.52,-.30,-.86))
me.at(11.0,x=ROOF[0],y=ROOF[1],z=ROOF[2],face=LT);me.pose(11.0,S0,bl=0);me.stand(11.0,(-.62,.18),(.62,-.18));me.pose(G0+.14,S1,bl=.10);me.pose(G0+.34,S2,bl=.09);me.pose(G0+.54,S3,bl=.09);me.add(G0+.54,G0+2,dict(Neck=(-5,0,0)),.12,.1);me.go(G0+.52,G0+.64,'out',y=ROOF[1]-.12)
# ================================================================= H 13.20-16.0 the street goes up; he lands in front of it and walks away from it
H0=13.4;BOOM=H0+.02;me.at(13.15,x=2.0,y=14,z=-.2,face=LT,pit=0);FALL=dict(Waist=(-8,0,0),Neck=(8,0,0),Right=(60,0,64),RightElbow=(30,0,0),Left=(60,0,-64),LeftElbow=(30,0,0),RightHip=(64,0,10),RightKnee=(-84,0,0),LeftHip=(24,0,-10),LeftKnee=(-60,0,0))
me.pose(13.15,FALL,bl=0,ik=0);me.go(H0+.02,H0+.52,'in',y=0);me.go(H0-.1,H0+.54,'lin',x=-4.6);me.clip(H0+.50,'Lion.Parkour.LandHard',at=.04,sp=.95,bl=.07);me.go(H0+.52,H0+.60,'out',y=-.1,x=-4.9)
WALK=1.02;me.clip(H0+1.16,'Trained.Walk.F',at=.0,sp=WALK,bl=.26,ik=0);me.go(H0+.95,H0+1.15,'io',y=0);me.go(H0+1.16,H0+2.7,'lin',x=-9.0);me.stand(13.0,(-.55,-.1),(.55,.1));DUST+=[(H0+.54,(-4.8,.2,-.2),1.5,9)]
# ================================================================= I 17.00-18.40 he walks out of the fire
I0=17.0;foe.at(16.6,x=7.6,y=0,z=.2,face=LT,pit=0);foe.clip(16.6,'Lion.Walk.F',at=.2,sp=.95,bl=0,ik=0);foe.go(16.6,18.6,'lin',x=1.8);foe.add(16.6,18.8,dict(Neck=(-6,0,0),Waist=(-8,0,0)),.1,.1)
# ================================================================= J 19.00 they run at each other
def kp(*k):                                                              # a place given by its moments
    T=[q[0] for q in k];P_=[np.array(q[1],float) for q in k];E_=[q[2] if len(q)>2 else 'io' for q in k]
    def f(t):
        if t<=T[0]:return P_[0]
        for i in range(len(T)-1):
            if t<T[i+1]:return P_[i]+(P_[i+1]-P_[i])*EZ[E_[i+1]]((t-T[i])/(T[i+1]-T[i]))
        return P_[-1]
    return f
J0=19.0;LOCK=19.52;BRK=20.42;CA=20.71;CB=20.98;THR=21.34;POOF=THR+.13
me.at(18.7,x=-13.4,y=0,z=.1,face=RT,pit=0);foe.at(18.7,x=13.4,y=0,z=0,face=LT,pit=0);me.clip(18.7,'Copycat.Sprint',at=.1,sp=1.5,bl=0,ik=0);foe.clip(18.7,'Lion.Sprint',at=.2,sp=1.45,bl=0,ik=0)
me.go(18.7,LOCK-.06,'lin',x=-2.5);foe.go(18.7,LOCK-.06,'lin',x=2.5)
# the lock: his blade comes down, the kunai stops it above their eyes; both push
PAR=dict(Waist=(-10,14,0),Neck=(10,-10,0),Right=(100,0,10),RightElbow=(50,0,0),Left=(80,-20,0),LeftElbow=(60,0,0),RightHip=(-26,0,10),RightKnee=(-26,0,0),LeftHip=(48,0,-8),LeftKnee=(-58,0,0))
PRS=dict(Waist=(-16,10,0),Neck=(14,-6,0),Right=(110,0,10),RightElbow=(40,0,0),Left=(100,0,-10),LeftElbow=(40,0,0),RightHip=(-30,0,10),RightKnee=(-20,0,0),LeftHip=(50,0,-8),LeftKnee=(-56,0,0))
UPB=u(PRS,dict(Waist=(12,10,0),Neck=(-6,-6,0),Right=(168,0,10),RightElbow=(50,0,0),Left=(150,0,-14),LeftElbow=(60,0,0)))
foe.pose(LOCK-.30,UPB,bl=.12,ik=0);foe.pose(LOCK-.05,PRS,bl=.07);me.pose(LOCK-.12,PAR,bl=.10);foe.go(LOCK-.08,LOCK+.02,'out',x=1.72,y=-.32);me.go(LOCK-.08,LOCK+.02,'out',x=-1.72,y=-.42)
me.stand(LOCK-.2,(-.5,-1.0),(.6,1.15));foe.stand(LOCK-.2,(-.5,-1.05),(.6,1.1))
me.go(LOCK+.05,LOCK+.42,'io',x=-2.02,y=-.62);foe.go(LOCK+.05,LOCK+.42,'io',x=1.42,y=-.42);me.go(LOCK+.46,LOCK+.84,'io',x=-1.70,y=-.40);foe.go(LOCK+.46,LOCK+.84,'io',x=1.74,y=-.34)
XC=np.array([0.,4.95,.55])
def push(t):return .5*(me.ch('x',t)+foe.ch('x',t))
def tremble(t,k):return np.array([.035*math.sin(t*71+k),.045*math.sin(t*83+2*k),.02*math.sin(t*59+k)]) if LOCK<t<BRK else np.zeros(3)
SDIR=[(LOCK-.34,(.45,.88,.1)),(LOCK-.12,(.55,.83,.1)),(LOCK,(-.74,.66,.12)),(BRK,(-.74,.66,.12)),(BRK+.12,(.35,.90,.24)),(CA-.09,(.10,.80,.60)),(CA,(-.965,.158,.206)),(CA+.10,(-.62,-.50,.60)),(CB-.09,(-.20,-.70,.68)),(CB,(-.913,-.371,.176)),(CB+.12,(-.60,.55,.58)),(THR-.16,(-.985,.10,.14)),(THR,(-.995,.0,.02)),(POOF+.16,(-.99,-.06,.02)),(POOF+.46,(-.93,-.36,.02)),(22.6,(-.93,-.36,.02))]
KDIR=[(LOCK-.2,(.9,.3,.2)),(LOCK,(.72,.69,-.10)),(BRK,(.72,.69,-.10)),(CA-.10,(.55,.80,.2)),(CA,(.10,.985,.14)),(CA+.12,(.5,.7,.5)),(CB-.06,(.3,-.93,.2)),(CB,(.06,-.99,.12)),(CB+.12,(-.2,-.75,.62)),(22.,(-.2,-.75,.62))]
def dirk(K_,t):
    if t<=K_[0][0]:return np.array(K_[0][1],float)
    for (a,x),(b,y) in zip(K_,K_[1:]):
        if t<b:w=EZ['io']((t-a)/(b-a));d=np.array(x)*(1-w)+np.array(y)*w;return d/np.linalg.norm(d)
    return np.array(K_[-1][1],float)
def at_lock(t,back,D_):return np.array([push(t),0,0])+XC-back*dirk(D_,t)+tremble(t,back)
# where the fists are: kunai's hand, sword's hand
def meR(t):
    if t<BRK:return at_lock(t,1.02,KDIR)
    return kp((BRK,at_lock(BRK-.001,1.02,KDIR)),(CA-.05,(-1.0,4.35,.75)),(CA,(-1.15,4.42,.85)),(CA+.08,(-1.6,4.5,.85)),(CB-.05,(-2.1,3.95,.8)),(CB,(-2.25,4.0,.85)),(CB+.08,(-2.8,4.1,.9)),(CB+.24,(-4.7,3.5,1.7)),(23,(-4.9,3.5,1.7)))(t)
def foeR(t):
    if t<LOCK:return kp((LOCK-.34,(2.9,6.6,-.2)),(LOCK-.10,(2.5,6.7,-.1)),(LOCK,at_lock(LOCK+.001,1.35,SDIR),'in'))(t)
    if t<BRK:return at_lock(t,1.35,SDIR)
    x=lambda t_:foe.ch('x',t_)
    return kp((BRK,at_lock(BRK-.001,1.35,SDIR)),(BRK+.13,(x(BRK+.13)-.3,5.7,.4)),(CA-.09,(x(CA)-.5,5.5,-.4)),(CA,(x(CA)-1.35,4.9,.25),'in'),(CA+.10,(x(CA)-1.2,3.8,.7)),(CB-.09,(x(CB)-.8,3.8,.9)),(CB,(x(CB)-1.4,4.2,.4),'in'),(CB+.13,(x(CB+.13)-.6,4.5,-.7)),(THR-.13,(x(THR-.13)+.15,4.25,-1.05)),(THR,(x(THR)-1.95,4.25,-.12),'in'),(POOF+.16,(x(THR)-1.95,4.2,-.12)),(POOF+.46,(x(THR)-1.85,3.75,-.12)),(22.6,(x(THR)-1.85,3.75,-.12)))(t)
me.hand(LOCK-.18,CB+.42,'Right',meR,up=.10,dn=.14);me.hand(LOCK-.10,BRK+.04,'Left',lambda t:meR(t)+np.array([-.22,-.55,-.42]),up=.10,dn=.10)
foe.hand(LOCK-.34,22.55,'Right',foeR,up=.08,dn=.1);foe.hand(LOCK-.34,BRK+.02,'Left',lambda t:foeR(t)-.55*dirk(SDIR,t)+np.array([.05,-.05,.25]),up=.08,dn=.10)
# he is driven back: two parries, the third gets through
CUTS=u(PRS,dict(Waist=(-10,-20,0),Neck=(8,16,0),Left=(20,0,-44),LeftElbow=(70,0,0)));LUN=dict(Waist=(-16,34,0),Neck=(12,-26,0),Right=(92,0,0),RightElbow=(6,0,0),Left=(-40,0,-34),LeftElbow=(40,0,0),RightHip=(58,0,8),RightKnee=(-66,0,0),LeftHip=(-40,0,-8),LeftKnee=(-12,0,0))
foe.go(BRK,BRK+.13,'out',x=3.6,y=-.1);me.go(BRK,BRK+.14,'out',x=-2.75,y=-.25);foe.pose(BRK+.12,u(PRS,dict(Waist=(4,-14,0),Left=(30,0,-40),LeftElbow=(70,0,0))),bl=.12);me.pose(BRK+.12,u(PAR,dict(Waist=(-4,20,0),Left=(-10,0,-40),LeftElbow=(80,0,0))),bl=.12)
foe.go(CA-.13,CA,'in',x=3.30,y=-.3);me.go(CA-.01,CA+.15,'out',x=-3.8);foe.pose(CA-.06,CUTS,bl=.08);foe.go(CB-.13,CB,'in',x=2.15,y=-.35);me.go(CB-.01,CB+.17,'out',x=-4.5);foe.pose(CB-.06,u(CUTS,dict(Waist=(-14,16,0),Neck=(10,-12,0))),bl=.09)
OPEN=dict(Waist=(8,30,0),Neck=(-2,-20,0),Right=(40,0,60),RightElbow=(30,0,0),Left=(30,0,-50),LeftElbow=(50,0,0),RightHip=(-20,0,10),RightKnee=(-20,0,0),LeftHip=(30,0,-10),LeftKnee=(-40,0,0))
me.pose(CB+.06,OPEN,bl=.12);foe.go(CB+.05,THR-.11,'io',x=1.0,y=-.15);foe.pose(THR-.16,u(LUN,dict(Waist=(4,-30,0),Neck=(0,24,0),Right=(30,0,30),RightElbow=(100,0,0),RightHip=(10,0,8),RightKnee=(-20,0,0))),bl=.12)
foe.pose(THR-.05,LUN,bl=.08);foe.go(THR-.09,THR+.01,'in',x=-.95,y=-.55);me.pose(THR,dict(Waist=(-34,0,0),Neck=(26,0,0),Right=(50,0,40),RightElbow=(20,0,0),Left=(50,0,-40),LeftElbow=(20,0,0),RightHip=(20,0,8),LeftHip=(26,0,-8),RightKnee=(-30,0,0),LeftKnee=(-26,0,0)),bl=.05);me.go(THR,THR+.05,'out',x=-4.75)
DUST+=[(LOCK+.01,(-2.6,.2,.4),1.0,6),(LOCK+.01,(2.6,.2,.4),1.0,6),(THR,(-.4,.2,0),1.0,6)];BURST.append((POOF,(-4.9,3.4,-.9),1.35,0))
# ---------------------------------------------------------------- the log: his blade is deep in it; it is heavy
FREE=27.98;LOGX=-4.85
def log(t):
    if not POOF+.03<=t<FREE:return None
    k=EZ['in'](cl((t-POOF-.05)/.34));y=3.3-1.35*k;w=0
    for a in(21.96,22.16):w+=4.2*math.sin(math.pi*cl((t-a)/.16))
    return qmat(qrot(0,0,-3+3*k-w)),np.array([LOGX+.03*w,y,-.12])
WTF=dict(Waist=(-8,14,0),Neck=(14,-16,0),Right=(80,0,10),RightElbow=(30,0,0),Left=(20,0,-40),LeftElbow=(60,0,0),RightHip=(50,0,8),RightKnee=(-60,0,0),LeftHip=(-34,0,-8),LeftKnee=(-16,0,0))
foe.pose(POOF+.12,WTF,bl=.16);foe.go(POOF+.05,POOF+.45,'io',y=-.35)
for a in(21.96,22.16):foe.add(a,a+.16,dict(Waist=(13,0,0),Neck=(-8,0,0)),.07,.08)                                     # he pulls: it holds
foe.add(22.24,22.9,dict(Neck=(-6,34,0),Waist=(4,16,0)),.10,.2)                                                          # where is he?
# ================================================================= K 23.00 behind him, far: he lands, slides, puts distance between them
A1=23.0;MX=17.0;SKID=dict(Waist=(-30,-10,0),Neck=(34,8,0),Right=(-50,0,44),RightElbow=(40,0,0),Left=(40,0,-24),LeftElbow=(20,0,0),RightHip=(-46,0,16),RightKnee=(-30,0,0),LeftHip=(84,0,-22),LeftKnee=(-112,0,0))
me.at(22.8,x=9.6,y=8.6,z=.2,face=LT,pit=0);me.pose(22.8,FALL,bl=0,ik=0);me.go(22.8,A1+.22,'in',y=0);me.go(22.8,A1+.22,'lin',x=12.2);me.pose(A1+.18,SKID,bl=.07);me.go(A1+.20,A1+.28,'out',y=-1.15);me.go(A1+.22,A1+.86,'out',x=MX);me.stand(22.8,(-.8,-.9),(.8,1.0))
me.hand(A1+.20,A1+.95,'Left',lambda t:np.array([me.ch('x',t)-1.25,.42,1.0 if False else 1.05]),up=.06,dn=.12)
DUST+=[(A1+.22,(12.6,.1,.2),1.1,7)]+[(A1+.30+.08*i,(13.9+.8*i,.05,1.25*(-1)**i),.55,4) for i in range(5)]
# ================================================================= L 24.00 chakra
A2=24.0;AURA=A2+.26;SEAL=S3;LOWS=u(S1,dict(Waist=(-10,0,0),Neck=(8,0,0),RightHip=(26,0,18),LeftHip=(26,0,-18),RightKnee=(-46,0,0),LeftKnee=(-46,0,0)))
me.at(23.95,x=MX,y=-.55,z=0,face=LT,pit=0);me.pose(23.95,LOWS,bl=0);me.stand(23.95,(-.95,.1),(.95,-.1));me.pose(AURA-.03,u(LOWS,dict(Waist=(4,0,0),Neck=(-8,0,0))),bl=.07);me.go(AURA-.03,AURA+.12,'out',y=-.32)
for i in range(3):me.add(AURA+.10+i*.28,AURA+.38+i*.28,dict(Waist=(2.6,0,0),Neck=(-1.5,0,0)),.15,.15)
# ================================================================= M 25.40 three signs, close
A3=25.4;SG=[A3+.10,A3+.32,A3+.54]
SA=seal((.24,.30,-1.10),(-.24,.30,-1.10));SB=seal((.34,.34,-1.02),(-.10,.42,-1.16));SC=seal((.10,.62,-1.10),(-.12,.18,-1.10))
me.at(25.2,x=MX,y=-.3,z=0,face=LT);me.pose(25.2,u(SA,dict(Right=(40,0,10),Left=(40,0,-10))),bl=0);me.pose(SG[0]-.05,SA,bl=.05);me.pose(SG[1]-.05,SB,bl=.05);me.pose(SG[2]-.05,SC,bl=.05);me.add(SG[2],A3+1.2,dict(Neck=(-6,0,0)),.05,.1)
# ================================================================= N 26.50 the fire leaves his mouth; he does not stay near it
A4=26.5;INH=dict(Waist=(16,0,0),Neck=(12,0,0),Right=(60,-20,24),RightElbow=(116,0,0),Left=(-30,0,-34),LeftElbow=(40,0,0),RightHip=(16,0,8),RightKnee=(-30,0,0),LeftHip=(-14,0,-8),LeftKnee=(-20,0,0));BLOW=u(INH,dict(Waist=(-20,0,0),Neck=(8,0,0),Left=(-50,0,-40)))
FIRE0=A4+.30;OFF=FIRE0+.42;me.at(26.3,x=MX,y=0,z=.1,face=LT,pit=0);me.pose(26.3,SC,bl=0);me.pose(A4+.04,INH,bl=.13);me.go(A4+.02,A4+.24,'io',pit=9);me.pose(FIRE0-.05,BLOW,bl=.07);me.go(FIRE0-.06,FIRE0+.04,'out',pit=-8,y=-.45);me.stand(26.3,(-.7,-.75),(.7,.75))
me.hand(A4+.06,OFF+.06,'Right',lambda t:(lambda r:r[2][1]+r[2][0]@np.array([.30,-.34,-1.22]))(me.bare(t)),pole=(.6,-.6,.2),up=.10,dn=.10)
me.go(FIRE0+.04,OFF,'out',x=MX+1.5)                                      # the blast pushes him back on his feet...
HOPB=dict(Waist=(-22,0,0),Neck=(20,0,0),Right=(70,0,50),RightElbow=(40,0,0),Left=(70,0,-50),LeftElbow=(40,0,0),RightHip=(70,0,10),RightKnee=(-92,0,0),LeftHip=(46,0,-10),LeftKnee=(-70,0,0))
me.pose(OFF+.0,HOPB,bl=.12,ik=0);me.go(OFF,OFF+.06,'out',y=0,pit=6);me.hop(OFF+.02,OFF+.44,2.7);me.go(OFF+.02,OFF+.44,'lin',x=MX+6.4);me.pose(OFF+.40,SKID,bl=.08);me.go(OFF+.42,OFF+.5,'out',y=-.9,pit=0);me.go(OFF+.44,OFF+.8,'out',x=MX+8.2)   # ...and he leaps away from it
DUST+=[(FIRE0+.03,(MX+.6,.2,.4),1.0,6),(FIRE0+.22,(MX+1.6,.2,.4),.9,5),(OFF+.03,(MX+1.6,.2,.2),1.1,7),(OFF+.44,(MX+6.6,.2,.2),1.1,7)]
# ================================================================= O 28.00 he frees his blade, and cuts the fire in two
A5=28.0;CUT=A5+.46;RAISE=dict(Waist=(12,10,0),Neck=(-6,-6,0),Right=(168,0,10),RightElbow=(40,0,0),Left=(150,0,-14),LeftElbow=(50,0,0),RightHip=(-10,0,8),RightKnee=(-20,0,0),LeftHip=(30,0,-8),LeftKnee=(-34,0,0));DOWN=dict(Waist=(-26,-10,0),Neck=(24,8,0),Right=(58,26,-8),RightElbow=(14,0,0),Left=(52,-24,8),LeftElbow=(34,0,0),RightHip=(54,0,8),RightKnee=(-62,0,0),LeftHip=(-28,0,-8),LeftKnee=(-16,0,0))
foe.at(27.7,x=-1.0,y=0,z=0,face=RT,pit=0);foe.pose(27.7,u(DOWN,dict(Waist=(-10,-40,0),Neck=(10,34,0))),bl=0);foe.pose(A5+.06,RAISE,bl=.20);foe.stand(27.7,(-.8,-.7),(.8,.8));foe.pose(CUT-.05,DOWN,bl=.07);foe.go(CUT-.07,CUT+.03,'out',y=-.6,x=-.4)
SDIR2=[(27.7,(-.80,.10,-.6)),(A5+.02,(-.70,.3,-.6)),(A5+.26,(-.60,.78,.12)),(CUT-.08,(-.42,.90,.08)),(CUT-.015,(.62,.78,.05)),(CUT+.035,(.80,-.58,.05)),(CUT+.9,(.80,-.58,.05))]
def fireball(t):
    """centre, size, how far apart its two halves are"""
    if FIRE0<=t<A4+1.27:w=(t-FIRE0)/.95;m=me.parts(min(t,OFF))[2];x0=m[1]+m[0]@np.array([0,-.3,-1.2]);return x0+np.array([-1.0-13.5*w**1.25,.1*w-.2,0]),.40+2.2*EZ['out'](cl(w*1.7)),0.
    if A5-.2<=t<CUT:w=(t-A5+.2)/(CUT-A5+.2);return np.array([15.0-12.6*w,4.7,.1]),2.75,0.
    if CUT<=t<CUT+.62:w=(t-CUT)/.62;return np.array([2.3-13*w,4.6-.6*w,.1]),2.7*(1-.12*w),4.6*EZ['out'](cl(w*1.9))
    return None
# ================================================================= P 30.00 he charges out of the smoke; under the blade; the fist
A6=30.0;SL=A6+.52;HIT=SL+.24;HX=13.6
foe.at(29.7,x=-3.6,y=0,z=0,face=RT,pit=0);foe.clip(29.7,'Lion.Sprint',at=.1,sp=1.5,bl=0,ik=0);foe.go(29.7,SL-.10,'lin',x=HX-1.2)
mirp=lambda d:{(k.replace('Right','@').replace('Left','Right').replace('@','Left')):(v[0],-v[1],-v[2]) for k,v in d.items()}
me.at(29.7,x=HX+4.0,y=-.55,z=.15,face=LT,pit=0);WAITP=dict(Waist=(-16,-34,0),Neck=(12,30,0),Right=(-34,0,26),RightElbow=(84,0,0),Left=(60,0,-20),LeftElbow=(60,0,0),RightHip=(-30,0,14),RightKnee=(-38,0,0),LeftHip=(60,0,-12),LeftKnee=(-76,0,0));me.pose(29.7,mirp(WAITP),bl=0);me.stand(29.7,(-.7,1.15),(.6,-1.0))
DUCK=dict(Waist=(-44,-36,0),Neck=(34,30,0),Right=(-50,0,24),RightElbow=(96,0,0),Left=(40,0,-26),LeftElbow=(70,0,0),RightHip=(-10,0,18),RightKnee=(-84,0,0),LeftHip=(96,0,-16),LeftKnee=(-124,0,0))
STR=dict(Waist=(-10,46,0),Neck=(8,-42,0),Right=(88,30,8),RightElbow=(6,0,0),Left=(-14,0,-30),LeftElbow=(112,0,0),RightHip=(-38,0,6),RightKnee=(-14,0,0),LeftHip=(64,0,-8),LeftKnee=(-66,0,0))
SWG0=dict(Waist=(2,-44,0),Neck=(0,38,0),Right=(86,60,30),RightElbow=(40,0,0),Left=(20,0,-46),LeftElbow=(60,0,0),RightHip=(-30,0,8),RightKnee=(-20,0,0),LeftHip=(52,0,-8),LeftKnee=(-50,0,0));SWG1=u(SWG0,dict(Waist=(-8,46,0),Neck=(6,-38,0),Right=(88,-30,0),RightElbow=(14,0,0)))
foe.pose(SL-.24,SWG0,bl=.12,ik=0);foe.go(SL-.10,SL+.10,'out',x=HX,y=-.2);foe.pose(SL-.02,SWG1,bl=.12);foe.stand(29.9,(-.6,-1.0),(.7,1.0))
me.pose(SL-.16,mirp(DUCK),bl=.10);me.go(SL-.18,SL-.03,'out',y=-1.45,x=HX+3.5);me.pose(HIT-.06,mirp(STR),bl=.07);me.go(SL+.08,HIT,'in',x=HX+2.35,y=-.62,pit=-6)
SDIR3=[(29.7,(-.93,-.30,.2)),(SL-.26,(-.93,-.30,.2)),(SL-.10,(-.05,.12,.99)),(SL-.02,(.72,.05,.69)),(SL+.05,(.86,.02,-.50)),(SL+.13,(.10,-.05,-.99)),(HIT+.02,(-.25,-.12,-.96)),(HIT+.3,(-.25,-.12,-.96))]
def foeS(t):x=foe.ch('x',t);return kp((SL-.26,(x-.4,3.6,1.3)),(SL-.10,(x+.35,5.15,1.75)),(SL-.02,(x+1.55,5.45,.9),'in'),(SL+.05,(x+1.75,5.45,-.1),'lin'),(SL+.13,(x+1.0,5.35,-1.4),'out'),(HIT+.4,(x+.7,5.0,-1.6)))(t)
foe.hand(SL-.26,HIT+.0,'Right',foeS,up=.10,dn=.04)
def fist(t):return np.array([HX+.66,3.35,.35])
me.hand(HIT-.07,HIT+.34,'Left',fist,pole=(.5,-.8,.3),up=.06,dn=.16)
FOLD=dict(Waist=(-44,0,0),Neck=(24,0,12),Right=(66,0,30),RightElbow=(20,0,0),Left=(60,0,-34),LeftElbow=(24,0,0),RightHip=(50,0,8),RightKnee=(-30,0,0),LeftHip=(66,0,-10),LeftKnee=(-20,0,0))
foe.pose(HIT,FOLD,bl=.05,ik=0);foe.go(HIT,HIT+.05,'out',x=HX-.3,y=.25,pit=14);foe.go(HIT+.05,HIT+.58,'lin',x=HX-15.5);foe.go(HIT+.05,HIT+.29,'out',y=2.4);foe.go(HIT+.29,HIT+.62,'in',y=-2.2);foe.go(HIT+.05,HIT+.60,'lin',pit=84);foe.clip(HIT+.58,'Lion.Down',bl=.12,ik=0);foe.go(HIT+.60,HIT+.64,'out',pit=0,y=0);foe.go(HIT+.62,HIT+1.1,'out',x=HX-19.5)
me.go(HIT+.45,HIT+.9,'io',y=0,pit=0);DUST+=[(SL-.02,(HX+3.4,.2,.3),.9,5),(HIT+.02,(HX+2.6,.2,0),1.4,8),(HIT+.62,(HX-15.6,.3,0),1.8,12)]
PROUD=dict(Waist=(4,0,0),Neck=(4,0,0),Right=(4,0,14),RightElbow=(20,0,0),Left=(-4,0,-14),LeftElbow=(20,0,0),RightHip=(2,0,6),LeftHip=(2,0,-6));me.pose(HIT+.75,PROUD,bl=.32)
STICK=HIT+.98;STP=np.array([HX-13.4,.0,-1.0])
# ================================================================= Q 33.00 one rank up; two more behind him
M0=33.0;me.at(32.6,x=-3.6,y=0,z=.6,face=LT,pit=0);me.pose(32.6,PROUD,bl=0);me.stand(32.6,(-.66,.12),(.66,-.12));foe.at(32.6,x=7.6,y=0,z=-1.2,face=LT+24,pit=0);foe.clip(32.6,'Lion.Down',bl=0,ik=0)
for i in range(5):me.add(32.8+i*.9,33.7+i*.9,dict(Waist=(2.4,0,0),Right=(-2,0,1.2),Left=(-2,0,-1.2)),.45,.45)
WAITT=M0+1.35;me.add(WAITT+.12,M0+4.4,dict(Neck=(3,-30,0)),.20,.2)
WAIT=[('sand',14.0,-6.7,LT+4),('tide',14.6,7.3,LT-6)]
END=37.0
# ---------------------------------------------------------------- the blade
def tiltk(t):
    K_=[(-9,0),(1.5,0),(1.51,-6),(B0+.86,-6),(B0+.96,-50),(B0+1.16,-50),(B0+1.32,-20),(B0+1.76,-20),(B0+1.84,-50),(4.5,-50),(4.51,-6),(C0+.12,-6),(C0+.22,-50),(7.0,-50),(7.01,-78),(11.5,-78),(16.5,-74),(18.6,-74),(18.61,-10),(99,-10)]
    for (a,x),(b,y) in zip(K_,K_[1:]):
        if t<b:return x+(y-x)*EZ['io'](cl((t-a)/(b-a)))
    return 0
def aim(d,ref=(0,0,1)):                                                    # the turn that puts a blade's +Y along d
    d=np.array(d,float);d/=np.linalg.norm(d);ref=(0,1,0) if abs(d@np.array(ref))>.93 else ref;x=np.cross(d,ref);x/=np.linalg.norm(x);return np.stack([x,d,np.cross(x,d)],1)
def aimc(d):                                                              # the same, without a jump when the blade passes the axis of the lens
    d=np.array(d,float);d/=np.linalg.norm(d);r=np.array([-d[1],d[0],0.]) if math.hypot(d[0],d[1])>.25 else np.array([-.2,1,0.]);x=r-d*(r@d);x/=np.linalg.norm(x);return np.stack([x,d,np.cross(x,d)],1)
AIM=[(B0+1.84,B0+2.3,.05,lambda t:(.95,-.16,.2)),(C0+.78,C0+1.06,.08,lambda t:(.62,.78,.10)),(C0+1.12,C0+1.9,.06,lambda t:(.99,.10,-.02)),(16.5,18.6,.01,lambda t:(-.20,-.93,-.42)),(7.0,11.6,.01,lambda t:(-.25,-.86,-.44)),
(LOCK-.34,22.7,.10,lambda t:dirk(SDIR,t)),(27.7,CUT+.9,.05,lambda t:dirk(SDIR2,t)),(29.7,HIT+.3,.05,lambda t:dirk(SDIR3,t))]
def turned(t,R):
    for a,b,r,f in AIM:
        if a-r<t<b+r:R=qmat(slerp(matq(R),matq((aimc if t>18.6 else aim)(f(t))),EZ['io'](cl((t-a+r)/r))*EZ['io'](cl((b+r-t)/r))))
    return R
def blade(t):
    """-> turn, place of the guard; the blade goes on along its own +Y"""
    if t>=32.5:return qmat(qrot(0,20,0))@qmat(qrot(0,0,192)),np.array([4.6,4.05,-2.7])
    if t<HIT+.02:
        R,c=foe.parts(t)[7];k=tiltk(t)
        return turned(t,R@qmat(qrot(-90+k,0,0))@yawR(90)),c+R@np.array([0,-.12,0])*(0 if t>18.6 else 1)
    a=blade(HIT+.019);w=cl((t-HIT-.02)/(STICK-HIT-.02));e=STP+np.array([0,4.05,0]);p=a[1]+(e-a[1])*w+np.array([0,4*4.6*w*(1-w),0]);R1=qmat(qrot(0,20,0))@qmat(qrot(0,0,192))
    if w>=1:k=math.exp(-(t-STICK)*10)*math.sin((t-STICK)*60)*7;return R1@qmat(qrot(0,0,k)),e
    return qmat(slerp(matq(a[0]),matq(R1),EZ['io'](w)))@qmat(qrot(0,0,1080*(1-w))),p
def knife(t):                                                            # his kunai, big enough to be seen; its point is -Z
    if LOCK-.6<t<POOF:
        R,c=me.parts(t)[7];w=EZ['io'](cl((t-LOCK+.2)/.12));d=dirk(KDIR,t);z=-d;x=np.cross([0,0,1],z);x/=np.linalg.norm(x);R2=np.stack([x,np.cross(z,x),z],1);Q=qmat(slerp(matq(R),matq(R2),w));return Q,c+Q@np.array([0,0,-.62])
def crossing(t):                                                         # where the two blades touch
    if LOCK-.01<=t<=BRK:return np.array([push(t),0,0])+XC
    return meR(t)+1.0*dirk(KDIR,t)
SPARK+=[(CA,tuple(crossing(CA)),1.0),(CB,tuple(crossing(CB)),1.0)]
for a in(me,foe):a.walk(END);a.floor(END)
for c in CL_:c.fin()
for c,T,s,n in POPS:burst(T,c.parts(T-.001)[1][1]+np.array([0,-.4,0]),s,n)
# ---------------------------------------------------------------- the papers on the ground: where, turned how; lit in a wave from him outward
rr=np.random.RandomState(2);TAGS=[]
def field(n=78,rmin=2.0,rmax=10.5):
    P_=[]
    for _ in range(6000):
        if len(P_)>=n:break
        a=rr.uniform(0,6.28);d=rmin+(rmax-rmin)*math.sqrt(rr.uniform(0,1));p=np.array([d*math.cos(a),0,d*math.sin(a)])
        if all(np.linalg.norm(p-q)>1.75 for q in P_):P_.append(p)
    return P_
LIT=E0+2.45
for i,p in enumerate(field()):TAGS.append((p[0],.06+.012*(i%4),p[2],rr.uniform(0,360),LIT+.045*np.linalg.norm(p)+rr.uniform(0,.05)))
LAST=(E0+.62,E0+1.55)                                                    # one last paper falls before his eyes
def paper(t):
    a,b=LAST
    if not a-.2<t<E0+2.0:return None
    w=cl((t-a+.2)/(b-a+.2));y=8.6*(1-w)+.08;return yawR(90+30*math.sin(t*5))@qmat(qrot((24*math.sin(t*7))*(1-w)+90*EZ['io'](cl((w-.86)/.14)),0,16*math.cos(t*5)*(1-w))),np.array([-2.3,max(.10,y),.9*math.sin(t*4.2)*(1-w)+.35])
