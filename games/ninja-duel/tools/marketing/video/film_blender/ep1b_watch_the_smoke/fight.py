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
c4=Clone(C0+.75,9,13,.7,LT);c4.clip(C0+.75,'Copycat.Sprint',at=.1,sp=1.45,bl=0,ik=0).go(C0+.75,C0+1.22,'lin',x=3.9).clip(C0+1.18,'Copycat.Light1',bl=.07).go(C0+1.22,C0+1.30,'out',x=3.3)
UNDER=dict(Waist=(-10,34,0),Neck=(8,-26,0),Right=(-8,64,34),RightElbow=(84,0,0),Left=(40,0,-30),LeftElbow=(70,0,0),RightHip=(34,0,10),RightKnee=(-46,0,0),LeftHip=(-16,0,-10),LeftKnee=(-26,0,0))
foe.pose(C0+1.20,UNDER,bl=.12);foe.go(C0+1.14,C0+1.28,'io',y=-.62);dies(c4,C0+1.30,1.6)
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
# ================================================================= J 19.00-20.50 they run, they jump, they meet
J0=19.0;me.at(18.8,x=-15.5,y=0,z=.1,face=RT,pit=0);foe.at(18.8,x=15.5,y=0,z=0,face=LT,pit=0)
me.clip(18.8,'Copycat.Sprint',at=.1,sp=1.45,bl=0,ik=0);foe.clip(18.8,'Lion.Sprint',at=.2,sp=1.4,bl=0,ik=0)
me.go(18.8,J0+.42,'lin',x=-6.6);foe.go(18.8,J0+.42,'lin',x=6.6);me.go(J0+.36,J0+.44,'io',y=-.7);foe.go(J0+.36,J0+.44,'io',y=-.7)
LEAP=dict(Waist=(-6,-30,0),Neck=(4,22,0),Right=(-40,0,40),RightElbow=(70,0,0),Left=(80,0,-20),LeftElbow=(30,0,0),RightHip=(-20,0,6),RightKnee=(-60,0,0),LeftHip=(84,0,-8),LeftKnee=(-96,0,0))
CLM=dict(Waist=(-12,24,0),Neck=(8,-14,0),Right=(118,26,-6),RightElbow=(26,0,0),Left=(-30,0,-44),LeftElbow=(60,0,0),RightHip=(-36,0,6),RightKnee=(-36,0,0),LeftHip=(74,0,-8),LeftKnee=(-100,0,0))
CLF=dict(Waist=(-12,22,0),Neck=(8,-10,0),Right=(120,20,-8),RightElbow=(34,0,0),Left=(30,0,-50),LeftElbow=(50,0,0),RightHip=(70,0,8),RightKnee=(-96,0,0),LeftHip=(-34,0,-8),LeftKnee=(-40,0,0))
FLF=u(LEAP,dict(Right=(150,0,40),RightElbow=(60,0,0)))
CLASH=J0+.86
for a,s,po,cl_ in((me,-1,LEAP,CLM),(foe,1,FLF,CLF)):
    a.pose(J0+.46,po,bl=.12,ik=0);a.go(J0+.44,J0+.50,'out',y=0);a.go(J0+.44,CLASH,'lin',x=3.05*s);a.go(J0+.46,CLASH,'out',y=7.4);a.pose(CLASH-.04,cl_,bl=.12,ik=0);a.go(CLASH-.2,CLASH,'io',pit=-14)
    a.go(CLASH,CLASH+.10,'out',x=3.35*s);a.go(CLASH+.10,CLASH+.72,'lin',x=8.2*s);a.go(CLASH+.10,CLASH+.68,'in',y=0);a.go(CLASH+.10,CLASH+.5,'io',pit=10);a.pose(CLASH+.20,FALL,bl=.2,ik=0);a.go(CLASH+.55,CLASH+.68,'io',pit=0);a.clip(CLASH+.66,'Lion.Guard.Skid' if a is me else 'Copycat.Brake',bl=.09);a.go(CLASH+.68,CLASH+1.0,'out',x=9.8*s)
XC=np.array([0,10.75,.2]);SPARK.append((CLASH,tuple(XC),1.3));DUST+=[(J0+.46,(-6.4,.2,0),1.2,7),(J0+.46,(6.4,.2,0),1.2,7),(CLASH+.68,(-8.6,.2,0),1.2,7),(CLASH+.68,(8.6,.2,0),1.2,7)]
# ================================================================= K 22.00-23.60 fire; he cuts it; the other is right behind it
K0=22.0;me.at(21.7,x=-7.6,y=0,z=.1,face=RT,pit=0);foe.at(21.7,x=6.4,y=0,z=0,face=LT,pit=0);me.pose(21.7,S1,bl=0);me.pose(K0+.05,S2,bl=.07);me.pose(K0+.17,S3,bl=.07);me.stand(21.7,(-.7,-.7),(.7,.6))
INH=dict(Waist=(16,0,0),Neck=(12,0,0),Right=(60,-20,24),RightElbow=(116,0,0),Left=(-30,0,-34),LeftElbow=(40,0,0),RightHip=(16,0,8),RightKnee=(-30,0,0),LeftHip=(-14,0,-8),LeftKnee=(-20,0,0));BLOW=u(INH,dict(Waist=(-18,0,0),Neck=(6,0,0),Left=(-50,0,-40)))
me.pose(K0+.32,INH,bl=.10);me.go(K0+.26,K0+.40,'io',pit=8);me.pose(K0+.50,BLOW,bl=.07);me.go(K0+.44,K0+.54,'out',pit=-8,y=-.5);FIRE0,CUT=K0+.50,K0+1.02
foe.clip(21.7,'Copycat.Blade.Light1',at=.02,hold=.02,bl=0);RAISE=dict(Waist=(12,10,0),Neck=(-6,-6,0),Right=(168,0,10),RightElbow=(40,0,0),Left=(150,0,-14),LeftElbow=(50,0,0),RightHip=(-10,0,8),RightKnee=(-20,0,0),LeftHip=(30,0,-8),LeftKnee=(-34,0,0));DOWN=dict(Waist=(-26,-16,0),Neck=(18,12,0),Right=(58,30,-8),RightElbow=(14,0,0),Left=(52,-24,8),LeftElbow=(34,0,0),RightHip=(54,0,8),RightKnee=(-62,0,0),LeftHip=(-28,0,-8),LeftKnee=(-16,0,0))
foe.pose(K0+.74,RAISE,bl=.20);foe.pose(CUT-.02,DOWN,bl=.07);foe.go(CUT-.05,CUT+.05,'out',y=-.55,x=5.9)
DASH=dict(Waist=(-10,-38,0),Neck=(6,34,0),Right=(20,-30,60),RightElbow=(118,0,0),Left=(74,0,-14),LeftElbow=(20,0,0),RightHip=(-24,0,4),RightKnee=(-50,0,0),LeftHip=(64,0,-4),LeftKnee=(-70,0,0))
me.clip(K0+.74,'Copycat.Sprint',at=.1,sp=1.5,bl=.08,ik=0);me.go(K0+.72,K0+.82,'io',pit=-4,y=0);me.go(K0+.76,CUT+.02,'in',x=-3.4);me.pose(CUT+.0,DASH,bl=.10,ik=0);me.go(CUT+.02,CUT+.30,'lin',x=2.5);me.go(CUT-.02,CUT+.10,'out',y=1.9,pit=-20);me.go(CUT+.12,CUT+.30,'in',y=-.1)
# ================================================================= L the hit
HIT=CUT+.33;STR=dict(Waist=(-14,44,0),Neck=(8,-40,0),Right=(92,34,8),RightElbow=(4,0,0),Left=(-10,0,-30),LeftElbow=(112,0,0),RightHip=(-36,0,4),RightKnee=(-14,0,0),LeftHip=(62,0,-6),LeftKnee=(-62,0,0))
me.pose(HIT-.04,STR,bl=.07,ik=1);me.go(CUT+.30,HIT+.03,'out',x=3.05,y=-.55,pit=-12);foe.go(CUT+.18,HIT-.02,'io',pit=-4,y=-.3)
FOLD=dict(Waist=(-40,0,0),Neck=(24,0,12),Right=(66,0,30),RightElbow=(20,0,0),Left=(60,0,-34),LeftElbow=(24,0,0),RightHip=(50,0,8),RightKnee=(-30,0,0),LeftHip=(66,0,-10),LeftKnee=(-20,0,0))
foe.pose(HIT,FOLD,bl=.05,ik=0);foe.go(HIT,HIT+.05,'out',x=6.3,y=.2,pit=16);foe.go(HIT+.05,HIT+.55,'lin',x=20.5);foe.go(HIT+.05,HIT+.28,'out',y=2.2);foe.go(HIT+.28,HIT+.60,'in',y=-2.2);foe.go(HIT+.05,HIT+.58,'lin',pit=84);foe.clip(HIT+.56,'Lion.Down',bl=.12,ik=0);foe.go(HIT+.58,HIT+.62,'out',pit=0,y=0);foe.go(HIT+.60,HIT+1.1,'out',x=24.5)
me.go(HIT+.55,HIT+.95,'io',y=0,pit=0);DUST+=[(HIT+.02,(4.6,3.4,.1),1.6,10),(HIT+.02,(3.2,.2,0),1.2,7),(HIT+.60,(20.6,.3,0),1.8,12)]
PROUD=dict(Waist=(4,0,0),Neck=(4,0,0),Right=(4,0,14),RightElbow=(20,0,0),Left=(-4,0,-14),LeftElbow=(20,0,0),RightHip=(2,0,6),LeftHip=(2,0,-6))
me.pose(HIT+.75,PROUD,bl=.32)
# his blade leaves his hand at the hit, turns, and stands in the ground between them
STICK=HIT+.98;STP=np.array([18.6,.0,-1.0])
# ================================================================= M 25.00-28.0 one down
M0=25.0;me.at(24.6,x=-3.6,y=0,z=.9,face=LT,pit=0);me.pose(24.6,PROUD,bl=0);me.stand(24.6,(-.66,.12),(.66,-.12));foe.at(24.6,x=7.6,y=0,z=-1.2,face=LT+24,pit=0);foe.clip(24.6,'Lion.Down',bl=0,ik=0)
for i in range(4):me.add(24.8+i*.9,25.7+i*.9,dict(Waist=(2.4,0,0),Right=(-2,0,1.2),Left=(-2,0,-1.2)),.45,.45)
me.add(M0+.95,M0+3.6,dict(Neck=(3,-30,0)),.20,.2)                    # he looks up: two more, on the roofs
WAIT=[('sand',14.0,-6.7,LT+4),('tide',14.6,7.3,LT-6)];WAITT=M0+.85
END=28.2
# ---------------------------------------------------------------- the blade
def tiltk(t):
    K_=[(-9,0),(1.5,0),(1.51,-6),(B0+.86,-6),(B0+.96,-50),(B0+1.16,-50),(B0+1.32,-20),(B0+1.76,-20),(B0+1.84,-50),(4.5,-50),(4.51,-6),(C0+.12,-6),(C0+.22,-50),(7.0,-50),(7.01,-78),(11.5,-78),(16.5,-74),(18.7,-74),(18.71,-10),(J0+.5,30),(CLASH-.06,62),(CLASH+.2,30),(21.6,0),(K0+.6,0),(K0+.76,34),(CUT-.05,30),(CUT+.02,-40),(99,-40)]
    for (a,x),(b,y) in zip(K_,K_[1:]):
        if t<b:return x+(y-x)*EZ['io'](cl((t-a)/(b-a)))
    return 0
def aim(d,ref=(0,0,1)):                                                    # the turn that puts a blade's +Y along d
    d=np.array(d,float);d/=np.linalg.norm(d);x=np.cross(d,ref);x/=np.linalg.norm(x);return np.stack([x,d,np.cross(x,d)],1)
AIM=[(B0+1.84,B0+2.3,.05,lambda t:(.95,-.16,.2)),(C0+.78,C0+1.12,.10,lambda t:(.62,.78,.10)),(C0+1.12,C0+1.9,.08,lambda t:(.98,-.02,.18)),(CLASH-.16,CLASH+.30,.10,lambda t:(-.62,.78,.06)),(CUT-.02,HIT+.05,.05,lambda t:(-.72,-.34,.5)),(16.5,18.7,.01,lambda t:(-.20,-.93,-.42)),(7.0,11.6,.01,lambda t:(-.25,-.86,-.44))]
def turned(t,R):
    for a,b,r,f in AIM:
        if a-r<t<b+r:R=qmat(slerp(matq(R),matq(aim(f(t))),EZ['io'](cl((t-a+r)/r))*EZ['io'](cl((b+r-t)/r))))
    return R
def blade(t):
    """-> turn, place of the guard; the blade goes on along its own +Y"""
    if t>=24.5:return qmat(qrot(0,20,0))@qmat(qrot(0,0,192)),np.array([4.6,4.05,-2.7])
    if t<HIT+.02 or t>24.4:
        R,c=foe.parts(t)[7];k=tiltk(t)
        return turned(t,R@qmat(qrot(-90+k,0,0))@yawR(90)),c+R@np.array([0,-.12,0])
    a=blade(HIT+.019);w=cl((t-HIT-.02)/(STICK-HIT-.02));e=STP+np.array([0,4.05,0]);p=a[1]+(e-a[1])*w+np.array([0,4*4.6*w*(1-w),0]);R1=qmat(qrot(0,20,0))@qmat(qrot(0,0,192))
    if w>=1:k=math.exp(-(t-STICK)*10)*math.sin((t-STICK)*60)*7;return R1@qmat(qrot(0,0,k)),e
    return qmat(slerp(matq(a[0]),matq(R1),EZ['io'](w)))@qmat(qrot(0,0,-1080*(1-w))),p
def knife(t):                                                            # his kunai, for the clash
    if J0-.3<t<CLASH+.6:R,c=me.parts(t)[7];w=EZ['io'](cl((t-CLASH+.16)/.1));d=np.array([.70,.70,.08]);z=-d/np.linalg.norm(d);x=np.cross([0,0,1],z);x/=np.linalg.norm(x);R2=np.stack([x,np.cross(z,x),z],1);Q=qmat(slerp(matq(R),matq(R2),w));return Q,c+Q@np.array([0,0,-.75])
# ---------------------------------------------------------------- the ball of fire: centre, size, how far its two halves are
def fireball(t):
    if t<FIRE0 or t>CUT+.75:return None
    if t<CUT:w=(t-FIRE0)/(CUT-FIRE0);return np.array([-6.0+9.8*w**1.15,4.6+.5*w,.1]),.45+2.1*EZ['out'](cl(w*1.5)),0.
    w=(t-CUT)/.75;return np.array([3.8+15*w,5.1,.1]),2.55*(1-.35*w),3.1*EZ['out'](cl(w*3.2))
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
