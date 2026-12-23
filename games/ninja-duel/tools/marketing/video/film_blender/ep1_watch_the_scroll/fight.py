"""« WATCH THE SCROLL. », episode 1 of 3: the forest, the bandit, the invitation.
X = right of the picture, Z = toward the lens. His tree: trunk edge at X = -13.6, a branch over their heads.
He keeps the scroll away from the avatar; the avatar tears the bomb off the bandit's own kunai, lets him win, and pats him on the back."""
from act import *
def u(a,b):o=dict(a);o.update(b);return o
def lp(a,b,x):return a+(b-a)*x
def io(t,a,b):x=cl((t-a)/(b-a));return x*x*(3-2*x)
V3=lambda *a:np.array(a,float)
R_,L_,CAM=-90,90,180
TRUNK=-13.6;BR=V3(0,10.55,-1.75)                                       # the branch's line (y, z)
me=Actor('me',0,-.15,CAM-6);foe=Actor('foe',0,-4,0)
BLOWS=[]
def blow(t,a,part,name):BLOWS.append((t,a,part,name))
TUCK=dict(RightHip=(88,0,6),RightKnee=(-104,0,0),LeftHip=(100,0,-6),LeftKnee=(-112,0,0))
# ================================================================ A  he reads. Someone hangs from the branch
SNATCH=.98;SH0=V3(0,4.98,1.42);OW,OH=1.9,2.5                            # the open sheet: where, how wide, how high
me.clip(-9,'Novice.Idle',bl=0);me.stand(-9,(-.5,-.1),(.5,.1))
for sd,k in(('Left',1),('Right',-1)):me.hand(-9,1.42,sd,lambda t,k=k:SH0+V3(k*(1.02+.10*io(t,SNATCH,SNATCH+.06)),-.25-.10*io(t,SNATCH+.1,1.4),.0),pole=(.7,-1,.1),up=.01,dn=.16)
me.add(-9,.99,dict(Neck=(-7,0,0)),.01,.10);me.add(.99,1.62,dict(Neck=(24,0,0),Waist=(4,0,0)),.12,.16)
def swing(t):
    """hooked to the branch by the knees: from behind it, down and toward the lens, a hand on the scroll, then up first, over the head, and back"""
    if t<SNATCH:x=cl((t-.50)/(SNATCH-.50));th=lp(-118,44,x*x*(2.2-1.2*x))
    else:x=cl((t-SNATCH-.13)/.30);th=lp(44,-70,x*x*(3-2*x)*.5+x*x*.5)
    a=math.radians(th);r=1.62;up=3.7*EZ['io'](cl((t-SNATCH)/.19))+4.5*cl((t-1.18)/.28)**1.4+3.2*(1-io(t,.40,.62));return dict(x=.05,y=BR[1]-r*math.cos(a)-3+up,z=BR[2]+r*math.sin(a),face=0,pit=180-th)
foe.path(-9,1.50,swing)
HANG=dict(RightHip=(4,0,5),RightKnee=(-104,0,0),LeftHip=(4,0,-5),LeftKnee=(-104,0,0),RightAnkle=(-20,0,0),LeftAnkle=(-20,0,0),Waist=(6,0,0),Neck=(10,0,0),Right=(40,0,30),RightElbow=(70,0,0),Left=(40,0,-30),LeftElbow=(70,0,0))
foe.pose(-9,HANG,bl=0,ik=0)
def pull(t):                                                            # after the snatch his hands keep what they took: in front of him, over his head
    R,c=foe_chest(t);return R,c
def foe_chest(t):
    P,f,pi,ro,tw=foe.root(t);R=eul(pi,f,ro);return R,P+R@V3(0,1.15,0)
for sd,k in(('Left',-1),('Right',1)):foe.hand(.74,1.55,sd,lambda t,k=k:(lambda q,w:(SH0+V3(k*.42,OH/2+.05,.05))*(1-w)+(q[1]+q[0]@V3(k*.42,2.05,-.95))*w)(foe_chest(t),io(t,SNATCH,SNATCH+.20)),pole=(1,.2,-.2),up=.18,dn=.05)
# ================================================================ B  he lands: « MINE. »
foe.path(1.50,1.90,lambda t:(lambda x:dict(x=lp(4.4,7.4,x),y=lp(8.2,-.05,x*x*.72+x*.28),z=lp(-1.4,0,x),face=L_,pit=-360*EZ['io'](cl(x/.86)) if x<.86 else 0))((t-1.50)/.40))
foe.pose(1.50,u(TUCK,dict(Right=(60,0,16),RightElbow=(80,0,0),Left=(60,0,-16),LeftElbow=(80,0,0),Waist=(-24,0,0))),bl=0,ik=0)
foe.at(1.90,x=7.4,y=0,z=0,face=L_,pit=0)
foe.clip(1.84,'Lion.Parkour.LandHard',at=.05,sp=1,bl=.07);foe.stand(1.6,(-.6,.5),(.55,-1.1));foe.go(1.90,1.99,'out',y=-.35);foe.go(2.02,2.26,'io',y=0)
foe.clip(2.10,'Rogue.Guard',bl=.18);foe.stand(2.2);foe.add(2.18,2.98,dict(Neck=(6,0,9),Waist=(4,16,0)),.14,.14)
foe.hand(2.12,3.02,'Right',lambda t:V3(6.75,7.25+.10*math.sin((t-2.2)*9),-.75),pole=(1,-.3,.2),up=.2,dn=.12)
me.go(1.50,1.80,'io',face=CAM+90+8);me.at(1.81,face=R_+8);me.clip(1.52,'Novice.Guard',bl=.2);me.stand(1.55);me.go(1.55,1.8,'io',z=0)
me.add(1.72,2.6,dict(Neck=(-8,0,0)),.1,.2)
# ================================================================ C  he charges: a step aside, a foot left behind
me.go(2.58,2.74,'io',y=-.45,pit=-14);me.clip(2.74,'Novice.Sprint',at=.05,sp=1.35,bl=.08,ik=0);me.go(2.73,2.84,'out',y=0,pit=-6);me.go(2.74,3.12,'in',x=4.0);me.go(3.12,3.26,'lin',x=6.5);me.go(2.7,2.8,'io',face=R_)
me.hand(2.98,3.34,'Right',lambda t:near_(me,scroll_at(t),2.2),up=.12,dn=.10)
foe.go(2.98,3.18,'io',z=2.75);me.go(2.86,3.12,'io',z=-.55);foe.go(3.00,3.16,'out',pit=9);foe.go(3.04,3.36,'io',face=L_+92);foe.go(3.2,3.36,'io',pit=0);foe.clip(3.02,'GentleFist.Guard',bl=.12)
foe.hand(3.02,3.40,'Right',lambda t:chest(foe,t,(.75,2.35,-.5)),pole=(1,0,-.2),up=.12,dn=.12)
def trip(t,P,f):p=V3(6.2,.0,.75);return (p[0],.16,p[2]),-6,18
foe.foot(3.05,3.36,'Left',trip,.10,.10)
FALLF=dict(Waist=(-26,0,0),Neck=(26,0,0),Right=(120,0,22),RightElbow=(20,0,0),Left=(104,0,-30),LeftElbow=(30,0,0),RightHip=(-26,0,4),RightKnee=(-30,0,0),LeftHip=(6,0,-4),LeftKnee=(-64,0,0))
me.pose(3.27,FALLF,bl=.09,ik=0);me.go(3.24,3.50,'io',pit=-46);me.go(3.26,3.62,'lin',x=10.2);me.hop(3.26,3.58,.9)
me.clip(3.56,'Lion.Parkour.LandRoll',at=.10,sp=1.25,bl=.08,ik=0);me.go(3.52,3.60,'io',pit=0);me.go(3.62,3.90,'out',x=12.4)
me.clip(3.94,'Novice.Guard',bl=.12);me.go(3.84,4.04,'io',face=R_-180)
foe.go(3.50,3.76,'io',face=R_+360,z=.6);foe.go(3.40,3.84,'io',x=7.6)
# ================================================================ D  one, two, three grabs: the scroll is never there
me.at(4.05,face=L_);me.go(4.02,4.24,'io',x=10.6,z=0)
foe.at(3.85,face=R_);foe.go(3.84,4.1,'io',z=0,x=7.3)
#   one: over the top, the scroll goes behind his back
me.clip(4.10,'Novice.Light1',at=.0,sp=.8,bl=.08);me.go(4.10,4.26,'io',x=9.75,pit=-8);me.hand(4.10,4.60,'Right',lambda t:V3(lp(8.7,8.05,io(t,4.12,4.26)),5.7,.35),up=.16,dn=.26);blow(4.26,me,'RH','grab 1')
foe.go(4.12,4.26,'out',pit=17,x=6.35,y=-.2);foe.add(4.12,4.46,dict(Waist=(16,0,0),Neck=(-18,0,0)),.12,.12)
foe.hand(3.76,4.24,'Right',lambda t:V3(8.55,5.7,.85),pole=(1,-.6,.2),up=.14,dn=.09)
BACKR=lambda t:chest(foe,t,(.25,-.75,1.02));BACKL=lambda t:chest(foe,t,(-.25,-.75,1.02))
foe.hand(4.18,4.52,'Right',BACKR,pole=(1,-.2,-.9),up=.09,dn=.10);foe.hand(4.24,4.74,'Left',BACKL,pole=(1,-.2,-.9),up=.12,dn=.001)
#   two: low, on the other side
me.go(4.40,4.60,'io',x=8.7,pit=-12,y=-.35);me.hand(4.38,4.90,'Left',lambda t:V3(lp(7.5,6.95,io(t,4.42,4.6)),3.7,-.75),up=.18,dn=.24);me.clip(4.42,'Novice.Light2',at=0,sp=.8,bl=.07);blow(4.60,me,'LH','grab 2')
me.hand(4.32,5.05,'Right',lambda t:chest(me,t,(1.15,-.35,-.75)),pole=(1,-.8,0),up=.24,dn=.2)
foe.go(4.42,4.60,'io',x=5.1,pit=12);foe.hand(4.44,5.95,'Left',lambda t:chest(foe,t,(-.75,2.25,.25)),pole=(1,0,-.3),up=.28,dn=.12);foe.go(4.44,4.62,'io',tw=-14);foe.go(4.76,4.92,'io',tw=0)
#   three: the legs. He jumps, the scroll held high
SW=dict(Waist=(14,-10,0),Neck=(-12,14,0),Right=(30,0,18),RightElbow=(96,0,0),Left=(-34,0,-34),LeftElbow=(12,0,0))
me.pose(4.78,SW,bl=.12,ik=1);me.go(4.76,4.92,'io',y=-1.62,pit=8,x=8.2);me.go(4.80,5.20,'lin',face=L_-360);me.at(5.201,face=L_)
def swp(t,P,f):
    R=yawR(f);p=P+R@V3(.45,0,-2.75);return (p[0],.12,p[2]),f-64,0
me.foot(4.84,5.20,'Right',swp,.10,.10);blow(5.06,me,'RF','sweep')
foe.go(4.72,4.84,'io',y=-.5,pit=0);foe.pose(4.84,TUCK,bl=.09,ik=0);foe.go(4.84,4.90,'out',y=0);foe.hop(4.84,5.30,2.7);foe.go(4.84,5.28,'lin',x=4.6);foe.pose(5.20,dict(Waist=(2,0,0)),bl=.10,ik=1);foe.go(5.29,5.35,'out',y=-.45);foe.go(5.36,5.5,'io',y=0)
#   and the palm on his forehead: his arms are too short
me.clip(5.22,'Novice.Guard',bl=.12);me.go(5.20,5.36,'io',y=0,pit=0);me.go(5.26,5.56,'io',x=7.75);me.go(5.44,5.62,'io',pit=-15);me.stand(5.2,(-.55,-.2),(.55,.9))
PALM=(5.44,6.34)
foe.hand(PALM[0],PALM[1],'Right',lambda t:part(me,'Head',t,(0,.14,-1.16)),pole=(.8,-.5,-.1),up=.12,dn=.08);foe.stand(5.3,(-.5,.95),(.55,-.55))
foe.hand(5.50,6.75,'Left',lambda t:chest(foe,t,(-.78+.15*math.sin((t-5.5)*7),2.12,1.35)),pole=(1,0,-.3),up=.26,dn=.24);foe.add(5.5,6.3,dict(Neck=(9,0,-8),Waist=(6,0,0)),.12,.1)
for sd,k in(('Right',0),('Left',math.pi)):me.hand(5.50,6.30,sd,lambda t,k=k,s=(1 if sd=='Right' else -1):chest(me,t,(s*.75,.35+.75*math.sin((t-5.5)*21+k),-1.75-.25*math.cos((t-5.5)*21+k))),pole=(1,-.4,0),up=.10,dn=.08)
# ================================================================ E  he lets him fall forward, and a boot sends him to the tree
foe.go(6.24,6.44,'io',z=2.7);me.go(6.22,6.42,'io',z=-.55);foe.go(6.26,6.44,'io',face=R_+80);foe.clip(6.30,'GentleFist.Guard',bl=.12);foe.stand(6.3)
me.pose(6.32,FALLF,bl=.12,ik=0);me.go(6.28,6.56,'io',pit=-34);me.go(6.28,6.62,'in',x=4.9);me.hop(6.30,6.62,.35)
foe.go(6.44,6.60,'io',face=R_+180+16,z=1.1,x=6.2);foe.at(6.601,face=L_+16);foe.go(6.62,6.72,'io',face=L_)
KICK=dict(Waist=(20,0,0),Neck=(-6,0,0),Right=(20,0,40),RightElbow=(60,0,0),Left=(60,0,-60),LeftElbow=(30,0,0),RightHip=(30,0,0),RightKnee=(-80,0,0),LeftHip=(-4,0,0),LeftKnee=(-10,0,0))
foe.pose(6.50,KICK,bl=.10,ik=1);foe.foot(6.54,6.86,'Right',lambda t,P,f:(((lp(5.3,3.7,io(t,6.58,6.68)),3.05,-.05)),L_,62),.06,.12);blow(6.67,foe,'RF','boot');foe.go(6.56,6.68,'out',pit=16);foe.go(6.82,7.0,'io',pit=0,z=0,x=3.6);foe.go(7.0,7.5,'io',x=1.0)
me.go(6.66,6.70,'out',pit=-58);me.go(6.64,7.06,'out',x=-6.6);me.hop(6.66,7.08,2.3);me.go(6.9,7.06,'io',pit=0)
me.clip(7.02,'Lion.Parkour.LandRoll',at=.08,sp=1.25,bl=.08,ik=0);me.go(7.06,7.44,'out',x=-11.5);me.clip(7.44,'Novice.Guard',bl=.12);me.go(7.30,7.56,'io',face=L_-180);me.at(7.561,face=R_)
# ================================================================ F  the scroll in the air, a kunai with a bomb
X0=-3.3;TOSS=7.34;CATCHT=9.24                                                  # the scroll leaves his hand ... both hands meet on it
foe.clip(6.98,'Rogue.Guard',bl=.14);foe.stand(7.0);foe.go(7.14,7.28,'io',y=-.3);foe.go(7.28,7.38,'out',y=0)
foe.hand(6.55,7.66,'Left',lambda t:chest(foe,t,(-.7,lp(lp(1.9,.3,io(t,6.95,7.22)),2.5,io(t,7.25,7.36)),-.95)),pole=(1,-.4,-.2),up=.2,dn=.16)
THROW=7.86;STICK=8.10;KP=V3(-13.75,5.90,.98);KA=0
foe.hand(7.44,7.70,'Right',lambda t:chest(foe,t,(-.25,.15,-.82)),pole=(1,-.6,0),up=.12,dn=.10)            # to the blades on his chest
foe.clip(7.70,'Copycat.Throw.Kunai',at=0,sp=.85,bl=.07);foe.go(7.66,7.76,'io',pit=9);foe.go(7.78,7.88,'out',pit=-8,x=.7);foe.go(8.05,8.25,'io',pit=0)
me.go(7.93,8.055,'out',y=-1.70,pit=-4);me.go(7.93,8.07,'io',z=-.35,x=-11.75);me.add(7.93,8.30,dict(Waist=(-20,0,0),Neck=(14,0,0)),.10,.14);me.go(8.15,8.31,'io',y=0,pit=0);blow(8.08,foe,'RH','kunai')
me.add(8.20,8.44,dict(Neck=(0,-46,0)),.12,.14)                         # he looks at what hangs next to his ear
# ================================================================ G  he takes the bomb, and the tree is a stair
RIP=8.53
me.go(8.30,8.48,'io',face=R_-140);me.go(8.62,8.74,'io',face=R_-180);me.at(8.80,face=L_)
me.hand(8.30,8.94,'Left',lambda t:(lambda k:tag_at(min(t,RIP-.001))[1]*(1-k)+(chest(me,t,(-.75,.55,-1.35))*k if k>0 else 0))(io(t,RIP,RIP+.13)),pole=(.8,-.8,0),up=.2,dn=.14)
me.clip(8.65,'Copycat.Sprint',at=.1,sp=1.4,bl=.08,ik=0);me.go(8.66,8.76,'in',x=-12.0,z=0)
me.clip(8.74,'Lion.Parkour.WallRun',at=0,sp=1.7,bl=.10,ik=0);me.go(8.70,8.82,'io',pit=86);me.go(8.70,8.82,'out',y=1.4,x=-10.75);me.go(8.82,8.95,'lin',y=4.4)
SPRING=dict(TUCK,Right=(150,0,14),RightElbow=(20,0,0),Left=(-20,0,-24),LeftElbow=(50,0,0),Waist=(-14,0,0))
me.pose(8.94,SPRING,bl=.10,ik=0)
A0,A1=8.95,9.62                                                        # in the air
def fly_me(t):
    x=(t-A0)/(CATCHT-A0)
    if t<=CATCHT:
        y=4.4+ (3.0*math.sin(math.pi*cl(x/.52))*.35 if x<.52 else 0)+ (lp(0,2.55,EZ['out'](cl((x-.46)/.54))))
        return dict(x=lp(-10.6,X0-2.15,x**.9),y=y,z=0,face=L_,pit=lp(86,14,io(x,0,.46)),tw=180*io(x,.02,.44))
    d=t-CATCHT;y0=6.95;return dict(x=X0+lp(-2.15,-1.85,cl(d/.4)),y=y0-0.2*d-42*d*d,z=0,face=R_,pit=lp(-14,0,cl(d/.3)))
GO_IN=CATCHT+math.sqrt(6.95/42)-.003+.26+.72
TL=math.sqrt(6.95/42)                                                  # the fall's time
LAND=CATCHT+TL-.003
me.path(A0,LAND,fly_me)
STEP2=A0+(CATCHT-A0)*.46                                               # the second jump: on nothing
AIR=dict(Waist=(8,0,0),Neck=(10,0,0),RightHip=(20,0,4),RightKnee=(-60,0,0),LeftHip=(62,0,-4),LeftKnee=(-90,0,0),Right=(150,0,8),RightElbow=(6,0,0),Left=(-26,0,-26),LeftElbow=(40,0,0))
me.pose(STEP2-.02,u(AIR,dict(RightHip=(60,0,4),RightKnee=(-100,0,0))),bl=.07,ik=0);me.pose(STEP2+.05,AIR,bl=.08,ik=0)
me.hand(CATCHT-.16,10.62,'Right',lambda t:near_(me,scroll_end(t,-1),2.24),pole=(.6,-1,0),up=.14,dn=.05)
foe.go(8.30,8.52,'io',face=L_);foe.add(8.2,8.9,dict(Neck=(26,0,0)),.12,.14)
foe.go(8.62,8.84,'io',y=-1.05,pit=-12);F0=8.88
def fly_foe(t):
    x=(t-F0)/(CATCHT-F0)
    if t<=CATCHT:return dict(x=lp(.7,X0+1.95,x),y=lp(-1.05,6.75,EZ['out'](x)),z=0,face=L_,pit=lp(-12,-10,x))
    d=t-CATCHT;return dict(x=X0+lp(1.95,1.75,cl(d/.4)),y=6.75-.2*d-42*d*d*6.75/6.95,z=0,face=L_,pit=lp(-10,0,cl(d/.3)))
foe.path(F0,LAND,fly_foe);foe.pose(F0-.01,u(AIR,dict(Left=(150,0,-8),LeftElbow=(6,0,0),Right=(-20,0,30),RightHip=(-10,0,4),RightKnee=(-40,0,0))),bl=.08,ik=0)
foe.hand(CATCHT-.14,GO_IN,'Left',lambda t:near_(foe,scroll_end(t,1),2.24),pole=(.6,-1,0),up=.14,dn=.001)
# ================================================================ H  they come down together; each pulls
for a,x_ in((me,X0-1.85),(foe,X0+1.75)):
    a.at(LAND,x=x_,y=0,z=0,pit=0,face=R_ if a is me else L_);a.pose(LAND-.05,dict(Waist=(-16,0,0),Neck=(10,0,0),Right=(70,0,30),RightElbow=(40,0,0),Left=(20,0,-40),LeftElbow=(60,0,0)),bl=.07,ik=1);a.go(LAND,LAND+.07,'out',y=-1.15,pit=8);a.go(LAND+.10,LAND+.26,'io',y=-.35,pit=6)
    a.pose(LAND+.16,dict(Waist=(-10,0,0),Neck=(8,0,0),Right=(40,0,30),RightElbow=(60,0,0),Left=(40,0,-30),LeftElbow=(60,0,0)),bl=.16)
me.stand(LAND,(-.55,.7),(.6,-1.2));foe.stand(LAND,(-.6,-1.2),(.55,.7))
T0=LAND+.26;PUL=[(T0,.0),(T0+.20,-.55),(T0+.44,.55),(T0+.66,-.6)]
def tug(t):
    v=0
    for (a,p),(b,q) in zip(PUL,PUL[1:]):
        if t>=a:v=lp(p,q,io(t,a,b))
    return v
GO_=T0+.72                                                             # he opens his hand
me.path(T0,GO_,lambda t:dict(x=X0-1.85+tug(t)*.8,y=-.35,z=0,face=R_,pit=6-tug(t)*22));foe.path(T0,GO_,lambda t:dict(x=X0+1.75+tug(t)*.8,y=-.35,z=0,face=L_,pit=6+tug(t)*22))
me.at(GO_,x=X0-1.85+tug(GO_)*.8,y=-.35,pit=6-tug(GO_)*22);foe.at(GO_,x=X0+1.75+tug(GO_)*.8,y=-.35,pit=6+tug(GO_)*22)
me.clip(GO_+.04,'Novice.Idle',bl=.22);me.go(GO_+.04,GO_+.3,'io',y=0,pit=0);me.stand(GO_+.1,(-.5,-.1),(.5,.1))
STUM=dict(Waist=(18,0,0),Neck=(-10,0,0),Right=(80,0,60),RightElbow=(20,0,0),Left=(100,0,-20),LeftElbow=(30,0,0))
foe.pose(GO_+.02,STUM,bl=.10);foe.go(GO_,GO_+.20,'out',pit=30,y=-.4);foe.go(GO_,GO_+.42,'out',x=X0+4.4);foe.go(GO_+.24,GO_+.50,'io',pit=0,y=0);foe.stand(GO_,(-.6,.3),(.6,.5))
foe.clip(GO_+.46,'Rogue.Guard',bl=.2)
foe.hand(GO_-.001,GO_+.90,'Left',lambda t:(lambda k:(V3(X0-.1+tug(GO_)*.95+.72,TP[1]-6.95,0)*(1-k)+chest(foe,t,(-.55,.9+.9*io(t,GO_+.1,GO_+.5),-1.45))*k))(io(t,GO_,GO_+.22)),pole=(1,-.8,0),up=.001,dn=.24)
# ================================================================ I  « GG. »: he comes to pat him on the back
W0=GO_+.44;PAT=GO_+1.36;BOOM=PAT+.74+2.02
foe.go(W0,W0+.34,'io',face=CAM+10);foe.stand(W0+.1,(-.6,0),(.6,.05));foe.pose(W0+.08,dict(Waist=(5,0,0),Neck=(4,0,0),Right=(-6,0,10),RightElbow=(30,0,0),Left=(30,0,-20),LeftElbow=(60,0,0)),bl=.22)
foe.hand(W0+.06,BOOM,'Left',lambda t:chest(foe,t,(-1.05,2.2+.10*math.sin((t-W0)*10),-.35)) if t<AW else chest(foe,t,(-1.0,1.55,-.9)),pole=(1,-.3,0),up=.24,dn=.2)
me.add(GO_+.14,W0+.3,dict(Neck=(-4,0,-10)),.12,.14)
me.go(W0+.02,PAT-.18,'io',x=X0+1.9,z=-.35);me.go(W0,W0+.18,'io',face=R_);me.go(PAT-.40,PAT-.10,'io',face=R_-60);me.clip(W0+.04,'Novice.Walk.F',at=0,sp=1.5,bl=.14);me.clip(PAT-.20,'Novice.Idle',bl=.18);me.stand(PAT-.2,(-.45,0),(.45,0))
me.hand(GO_+.06,PAT-.02,'Left',lambda t:chest(me,t,(-.35,-.85,.98)),pole=(1,-.2,-.9),up=.16,dn=.16)       # the hand he keeps behind his back
def pat(t):
    n=max(0,math.sin((t-PAT)*2*math.pi/.24)) if t>PAT+.04 else 0;R,c=foe_b(t);return c+R@V3(-.05,.25,.98+.55*n+.9*(1-io(t,PAT-.16,PAT)))
def foe_b(t):P=foe.bare(t);return P[PN['UpperTorso']]
AW=PAT+.74
me.hand(PAT-.18,AW+.02,'Left',pat,pole=(1,-.1,.1),up=.16,dn=.14)
me.add(PAT-.1,AW,dict(Neck=(2,0,8)),.12,.14);foe.add(PAT+.02,PAT+.60,dict(Waist=(-5,0,0)),.05,.1)
# ================================================================ J  he walks away with it. Look at his back
foe.go(AW,AW+.30,'io',face=CAM+10+152);foe.clip(AW+.04,'Rogue.Guard',bl=.16);foe.go(AW+.10,AW+1.75,'lin',x=X0+4.5,z=-7.2);foe.stand(AW,(-.5,-.2),(.5,-.2))
foe.pose(AW+.10,dict(Waist=(6,0,0),Neck=(8,0,0),Right=(-14,0,16),RightElbow=(30,0,0),Left=(40,0,-20),LeftElbow=(60,0,0)),bl=.2)
for k in range(4):foe.add(AW+.2+.4*k,AW+.6+.4*k,dict(Right=((26 if k%2 else -26),0,0),Waist=(0,(6 if k%2 else -6),0)),.18,.18)
me.go(AW+.06,AW+.60,'io',x=X0+.5,z=3.6);me.go(AW,AW+.30,'io',face=CAM-360-4);me.clip(AW+.04,'Novice.Walk.F',at=.2,sp=1.6,bl=.12);me.clip(AW+.60,'Novice.Idle',bl=.16)
EAR=AW+.66;BOOM=AW+2.02
for sd,s in(('Right',1),('Left',-1)):me.hand(EAR-.14,BOOM+.62,sd,lambda t,s=s:part(me,'Head',t,(s*1.0,-.02,-.02)),pole=(1,-.7,.05),up=.20,dn=.2,wr=0)
me.add(EAR,BOOM+.5,dict(Neck=(-3,0,0)),.15,.2)
#   something hisses. He stops, he looks
STOP=AW+1.56;foe.go(STOP+.0,STOP+.22,'io',face=CAM+10+152-14);foe.add(STOP+.02,BOOM+.2,dict(Neck=(-6,-76,0),Waist=(0,-40,0)),.16,.02)
# ================================================================ K  boom
FLUNG=dict(Waist=(-30,0,10),Neck=(-10,0,0),Right=(110,0,60),RightElbow=(20,0,0),Left=(120,0,-60),LeftElbow=(20,0,0),RightHip=(50,0,20),RightKnee=(-40,0,0),LeftHip=(10,0,-24),LeftKnee=(-70,0,0))
foe.pose(BOOM,FLUNG,bl=.03,ik=0);BACK=BOOM+1.34
def flung(t):
    x=(t-BOOM)/(BACK-BOOM);p0=foe.root0;return dict(x=lp(p0[0],X0+5.4,x),y=4*30*x*(1-x)*1.0+lp(0,-2.35,x),z=lp(p0[2],-7.0,x),face=CAM-30,pit=lp(0,-90-720,x),rol=20*math.sin(9*x))
foe.root0=(lp(foe.ch('x',BOOM-.001),0,0),0,foe.ch('z',BOOM-.001))
foe.path(BOOM,BACK,flung)
me.go(BOOM,BOOM+.07,'out',y=-.42,pit=-9);me.go(BOOM+.10,BOOM+.42,'io',y=0,pit=0)
#   he falls flat behind him, then sits up, black with soot
foe.at(BACK,x=X0+5.4,y=-2.35,z=-7.0,face=CAM-30,pit=-90,rol=0);foe.go(BACK,BACK+.05,'out',y=-2.42);LIE=dict(Waist=(4,0,0),Neck=(18,0,0),Right=(150,0,40),RightElbow=(20,0,0),Left=(150,0,-40),LeftElbow=(20,0,0),RightHip=(0,0,14),RightKnee=(-6,0,0),LeftHip=(0,0,-14),LeftKnee=(-8,0,0))
foe.pose(BACK-.06,LIE,bl=.08,ik=0);foe.hop(BACK+.03,BACK+.25,.55)
SITS=dict(Waist=(-8,0,0),Neck=(-4,0,10),Right=(8,0,20),RightElbow=(14,0,0),Left=(8,0,-20),LeftElbow=(14,0,0),RightHip=(88,0,16),RightKnee=(-4,0,0),LeftHip=(96,0,-14),LeftKnee=(-24,0,0))
foe.go(BACK+.42,BACK+.74,'io',pit=0,y=-2.28);foe.pose(BACK+.44,SITS,bl=.30,ik=0)
# ================================================================ L  the scroll comes back to the one who waited
CATCH2=BOOM+1.16;HOLD=V3(1.0,0,0)
def palm(t):return chest(me,t,(1.72,.45+.35*io(t,CATCH2-.3,CATCH2-.06)-.28*math.exp(-abs(t-CATCH2-.05)*14)*(t>CATCH2),-1.05))
me.hand(CATCH2-.52,CATCH2+1.55,'Right',palm,pole=(.8,-1,0),up=.26,dn=.2)
me.add(CATCH2-.2,CATCH2+.25,dict(Neck=(6,-16,0)),.14,.16)
me.hand(BOOM+.70,CATCH2+1.55,'Left',lambda t:chest(me,t,(-1.22,-1.62,-.10)),pole=(.6,-.3,.6),up=.3,dn=.2)
END1=CATCH2+1.60
# ================================================================ M  three seals. And three who wait
M0=END1+.02;END=M0+2.72
foe.path(M0,END+9,lambda t:dict(x=60,y=0,z=-60,face=0))
me.path(M0,END+9,lambda t:dict(x=-1.2,y=0,z=3.0,face=CAM+4))
me.clip(M0-.005,'Novice.Idle',at=.2,bl=0,hold=.2)
SH1=lambda t:V3(-1.2,lp(4.55,2.75,io(t,M0+1.36,M0+1.62)),4.75)
for sd,k in(('Left',1),('Right',-1)):me.hand(M0-.01,END+9,sd,lambda t,k=k:SH1(t)+V3(k*(1.02+.13*io(t,M0+1.36,M0+1.62)),.35,-.02),pole=(.9,-.9,.1),up=.001,dn=.1)
me.add(M0+1.66,END+9,dict(Neck=(0,46,0),Waist=(0,10,0)),.14,.1)
# ---------------------------------------------------------------- what they hold
def part(a,n,t,off=(0,0,0)):R,c=(a.bare(t) if n in('Head','UpperTorso','LowerTorso') else a.parts(t))[PN[n]];return c+R@np.array(off,float)
def chest(a,t,off):
    P,f,pi,ro,tw=a.root(t)
    if a.lift is not None:P=P+V3(0,a.lift[min(len(a.lift)-1,int(max(0,t)*HZ))],0)
    R=eul(pi,f,ro);R=R@yawR(tw) if tw else R;q,p,_=a.mixd(t);r0=R@qmat(q[0]);r1=r0@qmat(q[1]);c1=P+R@p+r0@V3(0,.65,0)-r1@V3(0,-.5,0);return c1+r1@np.array(off,float)
def near_(a,g,r):                                                      # as far as an arm goes
    return g
def grip(a,side,t,off=(0,-.05,-.02)):
    R,c=a.parts(t)[PN[side]];return R@yawR(90),c+R@np.array(off,float)
def arc(t,t0,t1,p0,p1,g=60.):
    x=(t-t0);T=t1-t0;v=(p1-p0)/T+V3(0,g*T/2,0);return p0+v*x-V3(0,g*x*x/2,0)
OPEN0=lambda t:('open',eul(-6,0,0),SH0)
TP=V3(X0-.12,10.05,0)                                                    # where both hands meet
def scroll(t):
    """-> 'open' | 'open2' | 'roll', turn, centre"""
    if t<SNATCH:return OPEN0(t)
    if t<1.40:
        a,b=part(foe,'LH',t),part(foe,'RH',t);c=(a+b)/2;w=math.radians(-34*io(t,SNATCH+.02,SNATCH+.16));R=qmat(qrot(math.degrees(w),0,0));return 'open',R,c-R@V3(0,OH/2,0)
    if t<2.12:R,c=grip(foe,'RH',t);return 'roll',R,c
    if t<4.32:
        R,c=grip(foe,'RH',t);tw=720*io(t,2.26,2.86);return 'roll',qmat(qrot(0,0,tw))@R if 0<tw<720 else R,c
    if t<7.34:
        A,B_=grip(foe,'RH',t),grip(foe,'LH',t);k=io(t,4.32,4.40);return 'roll',qmat(slerp(matq(A[0]),matq(B_[0]),k)),A[1]*(1-k)+B_[1]*k
    if t<CATCHT:
        p0=grip(foe,'LH',TOSS)[1];x=(t-TOSS)/(CATCHT-TOSS);return 'roll',qmat(qrot(0,0,-360*4*x))@qmat(qrot(0,20*math.sin(9*x),0)),arc(t,TOSS,CATCHT,p0,TP,34.)
    if t<LAND:
        d=t-CATCHT;return 'roll',np.eye(3),TP-V3(0,.2*d+42*d*d*.99,0)+V3(0,-.35*io(t,CATCHT,LAND),0)
    if t<GO_:
        y0=TP[1]-6.95-.35;return 'roll',qmat(qrot(0,0,6*tug(t))),V3(X0-.1+tug(t)*.95,y0+lp(0,.35,io(t,LAND,LAND+.25))-.12*(1-abs(tug(t))),0)
    if t<BOOM:
        R,c=grip(foe,'LH',t);k=io(t,GO_,GO_+.16);R0,c0=np.eye(3),V3(X0-.1+tug(GO_)*.95,TP[1]-6.95,0);w=qmat(qrot(0,0,-14*math.sin((t-W0)*10))) if W0+.3<t<PAT else np.eye(3);return 'roll',qmat(slerp(matq(R0),matq(w@R@qmat(qrot(0,0,0))),k)),c0*(1-k)+c*k
    if t<CATCH2:
        p0=grip(foe,'LH',BOOM-.01)[1];p1=palm(CATCH2)+V3(0,.30,0);x=(t-BOOM)/(CATCH2-BOOM);return 'roll',qmat(qrot(0,0,1080*x+78*x)),arc(t,BOOM,CATCH2,p0,p1,70.)
    if t<END1:return 'roll',qmat(qrot(0,0,78+16*math.exp(-(t-CATCH2)*7)*math.sin((t-CATCH2)*26))),palm(t)+V3(.05,.30,0)
    return 'open2',eul(-4,0,0),SH1(t)
def scroll_at(t):return scroll(t)[2]
def scroll_end(t,s):
    k,R,c=scroll(t);return c+R@V3(.72*s,0,0)
def kunai(t):
    """its point is -Z of its own frame -> turn, centre, or None"""
    if t<7.60 or t>=RIP+.9:return None
    if t<THROW:
        R,c=foe.parts(t)[PN['RH']];return R@qmat(qrot(70,0,0)),c+R@V3(0,-.10,-.25)
    a=foe.parts(THROW)[PN['RH']][1];k=cl((t-THROW)/(STICK-THROW));p=a*(1-k)+KP*k;d=KP-a;f=math.degrees(math.atan2(-d[0],-d[2]));e=math.degrees(math.atan2(d[1],math.hypot(d[0],d[2])));q=0 if t<STICK else 7*math.exp(-(t-STICK)*11)*math.sin((t-STICK)*75);return yawR(f)@qmat(qrot(e+q,0,0)),p
TAGK=1.0
def tag_at(t):
    """the paper: its top edge at the knot, it hangs along -Y of its frame -> turn, place of the knot, or None"""
    if t<7.60 or t>=BOOM:return None
    if t<RIP:
        R,c=kunai(t);ring=c+R@V3(0,0,.76)
        if t<THROW:return R@qmat(qrot(-90,0,0)),ring
        w=cl((t-STICK)/.12);R1=R@qmat(qrot(-90+12*math.sin(t*46),0,8*math.sin(t*31)));R2=yawR(150)@qmat(qrot(6+9*math.exp(-(t-STICK)*5)*math.sin((t-STICK)*22),0,4*math.sin(t*5)));return qmat(slerp(matq(R1),matq(R2),w)),ring
    if t<PAT:
        R,c=me.parts(t)[PN['LH']];k=io(t,RIP,RIP+.08);w=9*math.sin(t*37);return R@qmat(qrot(20+w,0,0))@yawR(75*(1-io(t,RIP+.20,RIP+.45))),c+R@V3(0,-.12,-.30)
    R,c=foe_b(t);return R@qmat(qrot(0,180,3)),c+R@V3(.0,.66,.66)
def fuse(t):return cl((t-(AW-.05))/(BOOM-AW+.05))                       # how much of it has burnt
DUST=[(1.88,(7.4,.2,0),1.3,8),(2.80,(.3,.2,0),.8,5),(3.60,(10.0,.2,0),1.2,7),(4.90,(7.6,.2,.4),.8,5),(5.30,(4.6,.2,0),1.0,6),(6.70,(3.2,2.9,.3),.9,6),(7.08,(-6.8,.2,0),1.3,8),(8.72,(-13.3,1.6,0),.7,4),(8.84,(-13.3,3.6,0),.7,4),(8.95,(-13.2,5.4,0),1.0,6),(STEP2,(-8.0,4.6,0),1.1,8),(F0,(.7,.2,0),1.1,7),(LAND,(X0-1.8,.2,.2),1.3,8),(LAND+.01,(X0+1.8,.2,.2),1.3,8),(GO_+.12,(X0+3.2,.2,.2),.9,5),(BACK,(X0+5.4,.3,-6.4),1.7,12)]
for a in(foe,me):a.walk(END)
for a in(foe,me):a.floor(END)

# three who wait at the end: (wardrobe, x, z, facing)
WAIT=[('storm',1.15,-17,CAM+4),('sand',3.35,-19,CAM-2),('tide',5.6,-17,CAM-8)]

def face_me(t):
    if t<.99:return ''
    if t<1.75:return 'AvWide'
    if t<3.05:return 'AvAngry'
    if t<4.0:return 'AvWide'
    if t<6.30:return 'AvAngry'
    if t<8.22:return 'AvWide'
    if t<8.40:return ''
    if t<GO_:return 'AvAngry'
    if t<M0+1.66:return ''
    return 'AvWide'
def face_foe(t):
    if GO_<=t<GO_+.40 or STOP+.12<=t<BOOM:return 'Shock'
    if t>=BOOM:return 'Dizzy'
    return 'Face'

def tagk(t):return 1+.32*io(t,PAT,PAT+.05)
