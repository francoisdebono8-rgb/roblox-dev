"""ONE JUTSU LEFT. - the fight, in fight seconds. x: right of the picture, z: towards the camera, the sun is behind, on the left. me looks right (-90), the foe left (90)."""
from act import *
ME,FO=-90,90
def u(a,**b):o=dict(a);o.update(b);return o
me=Actor('me',-2.15,0,ME);foe=Actor('foe',2.05,0,FO);BLOWS=[];WET=[]             # WET: (t, x, z, force, kind) what the water feels
def blow(t,who,part,name,f=1.):BLOWS.append((t,who.who,part,name,f))
def P(a,i,t):return a.bare(max(0,t))[i][1]
def onto(who,side,tb,other,part,off=(0,0,0),a=.09,b=.10,wr=0,dn=.10):          # the hand goes exactly there at tb
    o=np.array(off,float);who.hand(tb-a,tb+b,side,lambda t:P(other,PN[part],tb)+o,up=a*.95,dn=dn,wr=wr)
# ---------------------------------------------------------------- the poses written for the film
TIRED=dict(Waist=(-20,0,0),Neck=(-8,0,0),Right=(14,0,12),RightElbow=(26,0,0),Left=(18,0,-12),LeftElbow=(30,0,0),y=-.42)
KNEEL=dict(Root=(-10,0,0),Waist=(-26,0,0),Neck=(-30,0,0),Right=(38,0,6),RightElbow=(14,0,0),Left=(52,0,-10),LeftElbow=(64,0,0),RightHip=(-6,0,4),RightKnee=(-92,0,0),RightAnkle=(-30,0,0),LeftHip=(96,0,-6),LeftKnee=(-92,0,0))
SIGN=dict(Root=(-4,0,0),Waist=(-8,0,0),Neck=(6,0,0),Right=(70,0,-30),RightElbow=(76,0,0),Left=(70,0,30),LeftElbow=(76,0,0),RightHip=(-6,0,4),RightKnee=(-92,0,0),RightAnkle=(-30,0,0),LeftHip=(96,0,-6),LeftKnee=(-92,0,0))
FOLD=dict(Waist=(-46,0,0),Neck=(-20,0,0),Right=(70,0,16),RightElbow=(24,0,0),Left=(76,0,-16),LeftElbow=(20,0,0),RightHip=(58,0,8),RightKnee=(-34,0,0),LeftHip=(70,0,-8),LeftKnee=(-24,0,0))
FLUNG=dict(Waist=(-30,10,0),Neck=(-24,0,0),Right=(96,0,34),RightElbow=(16,0,0),Left=(104,0,-26),LeftElbow=(22,0,0),RightHip=(64,0,12),RightKnee=(-22,0,0),LeftHip=(38,0,-10),LeftKnee=(-50,0,0))
SPRAWL=dict(Waist=(16,0,8),Neck=(20,0,0),Right=(150,0,50),RightElbow=(24,0,0),Left=(120,0,-54),LeftElbow=(30,0,0),RightHip=(24,0,16),RightKnee=(-40,0,0),LeftHip=(-12,0,-14),LeftKnee=(-30,0,0))
SWP=dict(Waist=(-30,-10,0),Neck=(10,14,0),Right=(30,0,30),RightElbow=(70,0,0),Left=(-20,0,-44),LeftElbow=(12,0,0))
TUCK=dict(Waist=(-24,0,0),Neck=(0,0,0),Right=(60,0,20),RightElbow=(70,0,0),Left=(66,0,-20),LeftElbow=(70,0,0),RightHip=(94,0,6),RightKnee=(-104,0,0),LeftHip=(84,0,-6),LeftKnee=(-96,0,0))
AIRK=dict(Waist=(8,30,0),Neck=(-6,-26,0),Right=(20,0,64),RightElbow=(30,0,0),Left=(64,0,-34),LeftElbow=(70,0,0),RightHip=(92,0,10),RightKnee=(-4,0,0),RightAnkle=(-20,0,0),LeftHip=(24,0,-8),LeftKnee=(-116,0,0))
LEAN=dict(Waist=(30,0,0),Neck=(-20,0,0),Right=(-26,0,34),RightElbow=(30,0,0),Left=(-20,0,-38),LeftElbow=(36,0,0))
WALKC=dict(Waist=(2,0,0),Neck=(-6,0,0))
CAST0=dict(Waist=(-10,0,0),Neck=(4,0,0),Right=(76,0,-28),RightElbow=(80,0,0),Left=(76,0,28),LeftElbow=(80,0,0),y=-.35)
CAST1=dict(Waist=(16,0,0),Neck=(-14,0,0),Right=(172,0,26),RightElbow=(14,0,0),Left=(172,0,-26),LeftElbow=(14,0,0),y=-.1)
CAST2=dict(Waist=(-18,0,0),Neck=(8,0,0),Right=(92,0,10),RightElbow=(4,0,0),Left=(92,0,-10),LeftElbow=(4,0,0),y=-.55)
LAUGH=dict(Waist=(20,0,0),Neck=(26,0,0),Right=(20,0,34),RightElbow=(60,0,0),Left=(20,0,-34),LeftElbow=(60,0,0),y=-.05)
LOOKUP=dict(Waist=(16,0,0),Neck=(34,0,0),Right=(10,0,30),RightElbow=(34,0,0),Left=(14,0,-30),LeftElbow=(34,0,0),y=-.2)
SHIELD=dict(Waist=(22,0,0),Neck=(18,0,0),Right=(136,-28,10),RightElbow=(66,0,0),Left=(130,28,-10),LeftElbow=(70,0,0),y=-.7)
COCK=dict(Waist=(14,-44,0),Neck=(-10,40,0),Right=(24,-46,74),RightElbow=(112,0,0),Left=(52,10,-52),LeftElbow=(16,0,0),RightHip=(20,0,14),RightKnee=(-92,0,0),LeftHip=(78,0,-10),LeftKnee=(-104,0,0))
SMASH=dict(Waist=(-26,46,0),Neck=(6,-36,0),Right=(100,-26,8),RightElbow=(2,0,0),Left=(-24,0,-46),LeftElbow=(66,0,0),RightHip=(34,0,12),RightKnee=(-72,0,0),LeftHip=(-16,0,-10),LeftKnee=(-58,0,0))
STAND=dict(Waist=(2,0,0),Neck=(2,0,0),Right=(6,0,16),RightElbow=(26,0,0),Left=(6,0,-16),LeftElbow=(26,0,0),y=-.05)
FIST=dict(Waist=(-4,14,0),Neck=(4,-10,0),Right=(88,0,10),RightElbow=(16,0,0),Left=(6,0,-18),LeftElbow=(34,0,0),y=-.08)
FLOAT=dict(Waist=(6,0,0),Neck=(10,0,10),Right=(16,0,72),RightElbow=(20,0,0),Left=(24,0,-80),LeftElbow=(30,0,0),RightHip=(6,0,14),RightKnee=(-16,0,0),LeftHip=(10,0,-16),LeftKnee=(-28,0,0))
# ---------------------------------------------------------------- the second writing: every blow opens the chest to the camera (the avatar strikes with his left side, the foe with his right)
def sw(d):
    o={}
    for n,v in d.items():o[n if n=='y' else n.replace('Right','@').replace('Left','Right').replace('@','Left')]=v if n=='y' else (v[0],-v[1],-v[2])
    return o
GD=dict(Waist=(-6,30,0),Neck=(4,-24,0),Right=(58,-6,10),RightElbow=(66,0,0),Left=(40,10,-18),LeftElbow=(98,0,0),y=-.40)
STR=dict(Root=(-6,0,0),Waist=(-12,54,0),Neck=(10,-44,0),Right=(94,-14,4),RightElbow=(2,0,0),Left=(-6,0,-34),LeftElbow=(104,0,0),y=-.62)
STR0=dict(Waist=(4,-14,0),Neck=(-2,12,0),Right=(20,-10,40),RightElbow=(118,0,0),Left=(64,0,-10),LeftElbow=(60,0,0),y=-.40)
HOOK=dict(Waist=(-8,58,4),Neck=(6,-40,0),Right=(88,-6,48),RightElbow=(40,0,0),Left=(34,0,-26),LeftElbow=(104,0,0),y=-.35)
BODY=dict(Root=(-8,0,0),Waist=(-14,52,6),Neck=(12,-40,0),Right=(52,-10,8),RightElbow=(44,0,0),Left=(20,0,-34),LeftElbow=(110,0,0),y=-.80)
BENT=dict(Root=(-10,0,0),Waist=(-44,16,0),Neck=(-6,-14,0),Right=(74,0,26),RightElbow=(30,0,0),Left=(66,0,-30),LeftElbow=(36,0,0),y=-.30)
KNE=dict(Waist=(16,26,0),Neck=(-8,-22,0),Right=(-24,0,38),RightElbow=(84,0,0),Left=(48,0,-24),LeftElbow=(84,0,0),RightHip=(116,0,4),RightKnee=(-120,0,0),RightAnkle=(-30,0,0),LeftHip=(-8,0,-4),LeftKnee=(-8,0,0))
CHAM=dict(Waist=(-4,6,-14),Neck=(0,-54,6),Right=(24,0,34),RightElbow=(90,0,0),Left=(40,0,-34),LeftElbow=(90,0,0),RightHip=(70,0,60),RightKnee=(-112,0,0),LeftHip=(4,0,-30),LeftKnee=(-14,0,0))
SIDE=dict(Waist=(0,4,-6),Neck=(0,-60,10),Right=(34,0,6),RightElbow=(112,0,0),Left=(4,0,-86),LeftElbow=(22,0,0),RightHip=(4,0,92),RightKnee=(-2,0,0),RightAnkle=(4,0,0),LeftHip=(4,0,-34),LeftKnee=(-10,0,0))
AIRS=u(SIDE,LeftHip=(74,0,-14),LeftKnee=(-118,0,0))
BACKF=dict(Waist=(0,-16,0),Neck=(0,-46,0),Right=(4,0,92),RightElbow=(4,0,0),Left=(36,0,-30),LeftElbow=(100,0,0),y=-.35)
CROSS=dict(Waist=(-8,0,0),Neck=(-4,0,0),Right=(116,34,-6),RightElbow=(58,0,0),Left=(116,-34,6),LeftElbow=(58,0,0),y=-.40)
SWPR=dict(Waist=(-34,-14,0),Neck=(14,-10,0),Right=(20,0,50),RightElbow=(60,0,0),Left=(60,0,-30),LeftElbow=(10,0,0))
DUCK=dict(Root=(-10,0,0),Waist=(-34,-26,-6),Neck=(24,20,0),Right=(60,0,20),RightElbow=(104,0,0),Left=(60,0,-20),LeftElbow=(104,0,0),y=-1.45)
LF=((-.55,-.66),(.55,.66));RF=((-.55,.66),(.55,-.66))
def under(who,z=0.,dx=0.):return lambda t,p,f:((p[0]+dx,0.,p[2]+z),f,0)
# ---------------------------------------------------------------- A. in the middle of it
me.stand(-9,*LF);foe.stand(-9,*RF)
me.pose(-9,sw(GD),bl=0);foe.pose(-9,GD,bl=0)
me.pose(.02,sw(STR0),bl=.03);me.pose(.10,sw(STR),bl=.075);me.go(.02,.18,'out',x=-1.70);foe.go(.02,.18,'out',x=1.75)
foe.hand(.06,.34,'Right',lambda t:P(me,2,.19)*0+np.array([.55,4.25,-.30]),up=.10,dn=.12);onto(me,'Left',.19,foe,'Head',(-1.0,-.15,-.55),.09,.08);blow(.19,me,'LH','straight, parried',.8)
foe.pose(.32,u(STR0,y=-.3),bl=.08);foe.pose(.42,HOOK,bl=.075);foe.go(.34,.52,'out',x=1.45);blow(.52,foe,'RH','hook over his head',.4)
me.pose(.38,sw(DUCK),bl=.11);me.go(.38,.52,'out',x=-1.35)
# two high kicks meet: shin on shin, an X drawn against the sky
KICK=1.03;HK=1.62
me.pose(.62,sw(CHAM),bl=.14,ik=0);foe.pose(.62,CHAM,bl=.14,ik=0);me.go(.60,.86,'io',face=ME-72,x=-HK-.1,z=-.24);foe.go(.60,.86,'io',face=FO+72,x=HK+.1,z=.24)
me.foot(.58,1.16,'Right',under(me,0,-.28),.10,.10);foe.foot(.58,1.16,'Left',under(foe,0,.28),.10,.10)
me.pose(.90,sw(SIDE),bl=.12,ik=0);foe.pose(.90,SIDE,bl=.12,ik=0);me.go(.80,1.03,'in',rol=-40,x=-HK);foe.go(.80,1.03,'in',rol=40,x=HK);me.go(.66,1.02,'io',y=-.14);foe.go(.66,1.02,'io',y=-.14)
blow(KICK,me,'LLL','shin on shin',1.7);WET.append((KICK,0,0,1.5,'ring'))
me.go(KICK+.05,KICK+.60,'out3',x=-7.2);foe.go(KICK+.05,KICK+.60,'out3',x=7.2);me.go(KICK+.05,KICK+.24,'io',y=0,z=0,rol=0,face=ME);foe.go(KICK+.05,KICK+.24,'io',y=0,z=0,rol=0,face=FO)
SKID=dict(Root=(-12,0,0),Waist=(-26,24,0),Neck=(22,-20,0),Right=(46,0,34),RightElbow=(50,0,0),Left=(10,0,-46),LeftElbow=(40,0,0),y=-.95)
me.pose(KICK+.10,sw(SKID),bl=.13);foe.pose(KICK+.10,SKID,bl=.13);me.stand(KICK+.1,(-.8,-.9),(.7,.9));foe.stand(KICK+.1,(-.7,.9),(.8,-.9))
# ---------------------------------------------------------------- B. out of breath
me.pose(1.78,TIRED,bl=.28);foe.pose(1.86,u(TIRED,Waist=(-12,8,0),Right=(4,0,14),y=-.25),bl=.30);me.stand(1.8,*LF);foe.stand(1.8,*RF)
for k in range(5):
    a=1.95+k*.46;me.add(a,a+.44,dict(Waist=(7,0,0),Neck=(-5,0,0),Right=(0,0,5),Left=(0,0,-5)),.20,.22);foe.add(a+.12,a+.54,dict(Waist=(5,0,0),Neck=(-4,0,0),Right=(0,0,4),Left=(0,0,-4)),.20,.22)
me.pose(3.72,sw(GD),bl=.24);foe.pose(3.84,GD,bl=.24)
# ---------------------------------------------------------------- C. hand to hand
me.go(4.06,4.22,'io',y=-.3,pit=-16);foe.go(4.08,4.24,'io',y=-.3,pit=-14)
me.clip(4.22,'Copycat.Sprint',at=.05,sp=1.45,bl=.08,ik=0);foe.clip(4.24,'Lion.Sprint',at=.10,sp=1.45,bl=.08,ik=0);me.go(4.22,4.34,'out',y=0,pit=-8);foe.go(4.24,4.36,'out',y=0,pit=-8)
me.go(4.20,4.80,'in',x=-2.7);foe.go(4.22,4.80,'in',x=2.35);me.go(4.74,4.86,'io',pit=0);foe.go(4.72,4.84,'io',pit=0)
C1=4.95;me.pose(4.72,sw(STR0),bl=.10);me.pose(4.86,sw(STR),bl=.075);me.go(4.80,4.95,'out',x=-1.65);foe.pose(4.74,GD,bl=.09)
onto(me,'Left',C1,foe,'Head',(-.10,.10,-1.20),.09,.09);blow(C1,me,'LH','straight, slipped',.4);foe.go(4.84,4.96,'out',x=1.75,z=.55,rol=0);foe.add(4.82,5.14,dict(Waist=(-4,0,22),Neck=(2,0,-12)),.12,.12)
foe.pose(5.02,u(STR0,y=-.35),bl=.07);foe.pose(5.11,HOOK,bl=.075);C2=5.21;blow(C2,foe,'RH','hook, ducked',.4);foe.go(5.05,5.21,'out',x=1.35,z=.15)
me.pose(5.05,sw(DUCK),bl=.12);me.go(5.04,5.20,'out',x=-1.20)
C3=5.43;me.pose(5.27,sw(u(STR0,y=-1.2,Waist=(-16,-22,0))),bl=.07);me.pose(5.35,sw(BODY),bl=.07);me.go(5.27,C3,'out',x=-.92);onto(me,'Left',C3,foe,'UpperTorso',(-.72,-.35,-.15),.08,.12);blow(C3,me,'LH','to the body',1.3)
foe.pose(C3-.005,BENT,bl=.045);foe.go(C3,C3+.05,'out',y=.35);foe.go(C3+.05,C3+.20,'io',y=0);foe.go(C3,C3+.19,'out',x=2.95)
C4=5.72;me.pose(5.55,sw(u(KNE,RightHip=(20,0,4),RightKnee=(-100,0,0))),bl=.08,ik=0);me.pose(5.63,sw(KNE),bl=.075,ik=0);me.foot(5.50,5.90,'Right',under(me,0,-.1),.08,.10);me.go(5.52,C4,'out',x=.60,y=-.05);blow(C4,me,'LLL','knee, blocked',1.)
foe.pose(5.60,u(GD,Waist=(-10,0,0),Neck=(-6,0,0),y=-.6),bl=.09);foe.hand(5.58,5.88,'Right',lambda t:P(me,12,C4)+np.array([.62,.42,-.28]),up=.10,dn=.1);foe.hand(5.58,5.88,'Left',lambda t:P(me,12,C4)+np.array([.62,.42,.28]),up=.10,dn=.1);foe.go(C4,C4+.17,'out',x=4.05);me.pose(5.82,sw(GD),bl=.10);me.go(5.80,5.92,'io',y=0,x=.45)
# he turns on himself: the back of the fist
C5=6.13;foe.pose(5.90,u(GD,Waist=(-4,-30,0),Neck=(0,20,0),RightElbow=(110,0,0),Right=(60,-20,10)),bl=.09);foe.go(5.88,C5,'io',face=-180,x=3.95);foe.pose(6.03,BACKF,bl=.09)
onto(foe,'Right',C5,me,'Head',(1.15,-.05,-.30),.09,.13);blow(C5,foe,'RH','back fist, blocked',1.1);me.hand(5.96,6.36,'Left',lambda t:P(me,2,t)+np.array([.62,.02,-.55]),pole=(0,-1,-.2),up=.11,dn=.12);me.go(C5,C5+.12,'out',x=.15,rol=0);me.add(C5-.01,C5+.26,dict(Waist=(4,0,12),Neck=(0,0,8)),.05,.18)
# the sweep: he is not there any more
foe.pose(6.34,SWPR,bl=.12);foe.go(6.28,6.44,'io',y=-1.62,pit=6,x=3.55);foe.go(6.32,6.80,'io',face=-630);foe.at(6.95,face=FO)
def swp(t,p,f):
    R=yawR(f+12);q=p+R@np.array([.4,0,-2.85]);return (q[0],.14,q[2]),f-64,0
foe.foot(6.38,6.84,'Right',swp,.12,.12);C6=6.56;blow(C6,foe,'RF','sweep, jumped',.3);WET.append((6.54,2.4,.6,.9,'spray'))
me.go(6.32,6.43,'io',y=-.6);me.pose(6.44,TUCK,bl=.10,ik=0);me.go(6.43,6.48,'out',y=0);me.hop(6.44,7.20,2.8);me.go(6.44,6.92,'lin',x=1.35)
# and in the air he opens: the flat of the foot on the crossed arms
C7=6.92;me.pose(6.64,sw(CHAM),bl=.11,ik=0);me.go(6.60,6.84,'io',face=ME-66);me.pose(6.82,sw(AIRS),bl=.085,ik=0);me.go(6.76,6.92,'in',rol=-14);blow(C7,me,'LF','flying kick on the crossed arms',1.8)
foe.pose(6.74,CROSS,bl=.12);foe.go(6.72,6.86,'out',y=0,pit=0,x=4.75);foe.go(C7,C7+.36,'out3',x=8.3);foe.pose(C7,u(CROSS,Waist=(-26,0,0),Neck=(6,0,0),y=-.95),bl=.06);WET.append((C7,4.4,0,.8,'spray'))
me.pose(C7+.07,sw(TUCK),bl=.12,ik=0);me.go(C7+.03,C7+.20,'io',rol=0,face=ME);me.go(C7,7.20,'out',x=1.9);me.pose(7.16,sw(GD),bl=.08);me.go(7.18,7.24,'out',y=-.6);me.go(7.24,7.34,'io',y=0);WET.append((7.20,1.9,0,.7,'ring'))
me.go(7.20,7.40,'io',x=5.0);foe.pose(7.24,GD,bl=.12);foe.go(7.28,7.42,'io',x=8.15)
# faster and faster: fists and forearms
FL=[(7.42,me,'Left'),(7.55,foe,'Right'),(7.68,me,'Right'),(7.80,foe,'Left'),(7.91,me,'Left'),(8.01,foe,'Right'),(8.10,me,'Right'),(8.19,foe,'Left')]
for k,(tb,who,sd) in enumerate(FL):
    o=foe if who is me else me;ot='Right' if o is foe else 'Left';s_=1 if who is me else -1;z={'Left':-.42,'Right':.42}[sd]*s_;h=[.15,-.35,.35][k%3]
    L_=STR if sd=='Right' else sw(STR);L0=STR0 if sd=='Right' else sw(STR0);who.pose(tb-.12,L0,bl=.05);who.pose(tb-.065,L_,bl=.055);o.pose(tb-.06,GD if o is foe else sw(GD),bl=.06)
    mid=lambda t,tb=tb,z=z,h=h,s=s_:np.array([(P(me,0,tb)[0]+P(foe,0,tb)[0])/2+.25*s,4.25+h,z])
    who.hand(tb-.08,tb+.06,sd,lambda t,m=mid,s=s_:m(t)-np.array([.22*s,0,0]),up=.07,dn=.06);o.hand(tb-.08,tb+.07,ot,lambda t,m=mid,s=s_:m(t)+np.array([.36*s,.05,0]),up=.075,dn=.07);blow(tb,who,sd,'flurry',.6)
    who.go(tb-.09,tb,'out',tw=0)
me.go(7.44,8.22,'lin',x=5.7);foe.go(7.44,8.22,'lin',x=8.85)
# two fists meet
FISTS=8.49;MX=7.3
WI=dict(Root=(4,0,0),Waist=(8,-34,0),Neck=(-4,30,0),Right=(-6,-20,62),RightElbow=(104,0,0),Left=(72,0,-8),LeftElbow=(36,0,0),y=-.55)
for a_,f_ in((me,sw),(foe,dict)):a_.pose(8.26,f_(WI),bl=.10);a_.pose(8.43,f_(u(STR,y=-.80,Root=(-12,0,0))),bl=.055)
me.go(8.24,8.37,'io',x=MX-3.4);foe.go(8.24,8.37,'io',x=MX+3.4);me.go(8.38,8.48,'out',x=MX-2.62);foe.go(8.38,8.48,'out',x=MX+2.62);mdl=lambda t:np.array([MX,4.15,-.35])
me.hand(8.39,8.62,'Left',lambda t:mdl(t)+np.array([-.27,0,.0]),up=.08,dn=.08);foe.hand(8.39,8.62,'Right',lambda t:mdl(t)+np.array([.27,0,-.0]),up=.08,dn=.08);blow(FISTS,me,'LH','fist on fist',2.);WET.append((FISTS,MX,0,1.8,'ring'))
# he takes his wrist, pulls, and the knee goes in
foe.pose(8.66,dict(Waist=(2,-14,0),Neck=(4,10,0),Right=(60,0,30),RightElbow=(50,0,0),Left=(76,0,-4),LeftElbow=(16,0,0),y=-.35),bl=.09);foe.hand(8.60,9.00,'Left',lambda t:me.bare(t)[6][1]+np.array([.30,.25,.05]),up=.09,dn=.10);foe.go(8.62,8.78,'io',x=9.6)
me.pose(8.66,sw(u(STR,Waist=(-34,40,0),Root=(-16,0,0),y=-.4)),bl=.09);me.go(8.70,8.90,'in',x=7.05)
C9=8.93;foe.pose(8.80,KNE,bl=.10,ik=0);foe.foot(8.76,9.10,'Left',under(foe,0,.1),.08,.10);foe.go(8.78,8.92,'out',x=9.15,y=.02);blow(C9,foe,'RLL','knee in the stomach',1.6)
me.pose(C9,sw(u(FOLD,Waist=(-50,-10,0),Neck=(-6,0,0),Right=(64,0,20),Left=(60,0,-16))),bl=.045,ik=0);me.go(C9,C9+.15,'out',y=1.0,x=6.0);me.go(C9+.15,C9+.38,'in',y=.45,x=5.75)
# he turns: the heel
C10=9.33;foe.pose(9.03,u(CHAM,RightHip=(40,0,20)),bl=.09,ik=0);foe.foot(9.06,9.52,'Left',under(foe,0,.35),.06,.10);foe.go(9.02,C10-.03,'io',face=-176);foe.pose(9.22,SIDE,bl=.10,ik=0);foe.go(9.14,C10,'in',rol=24,x=9.35,y=-.05);blow(C10,foe,'RF','the heel',2.2)
me.pose(C10,FLUNG,bl=.045,ik=0);HX=5.6;X0=-21.
def fly(t):
    # thrown over the water like a flat stone: three bounces, then a long slide
    T=[(C10,HX,1.3),(C10+.36,-3.2,0),(C10+.66,-10.4,0),(C10+.90,-16.0,0),(C10+1.42,X0,0)];H=[1.6,1.7,.9,0]
    for k in range(4):
        a,b=T[k],T[k+1]
        if t<b[0]:
            v=(t-a[0])/(b[0]-a[0]);e=v if k<3 else 1-(1-v)**2.4;x=a[1]+(b[1]-a[1])*e;y=a[2]*(1-v)+4*H[k]*v*(1-v);r=[-40-300*v,-340-330*v,-670-50*v,-720][k];return dict(x=x,y=y-1.9*min(1,(t-C10)/.2)-.1*(k==3),z=-.4*v if k==0 else -.4,face=ME,pit=r+720)
    return dict(x=X0,y=-2.0,z=-.4,face=ME,pit=0)
for k,(dt,x) in enumerate(((.36,-3.2),(.66,-10.4),(.90,-16.))):WET.append((C10+dt,x,-.4,1.5-.25*k,'skip'))
me.path(C10,C10+1.46,fly);me.pose(C10+.42,SPRAWL,bl=.10,ik=0);me.pose(C10+.70,FLUNG,bl=.10,ik=0);SL=C10+.90;me.pose(SL,u(KNEEL,Left=(96,0,-20),LeftElbow=(10,0,0),Waist=(-34,0,0)),bl=.10,ik=0)
me.at(C10+1.46,x=X0,y=-1.02,z=-.4,face=ME,pit=0);me.pose(C10+1.28,KNEEL,bl=.22,ik=0)
foe.go(9.46,9.64,'io',y=0,rol=0,face=FO-360);foe.at(9.66,face=FO);foe.pose(9.52,GD,bl=.14);foe.pose(9.90,u(STAND,Neck=(6,0,8)),bl=.28)
# ---------------------------------------------------------------- D. he comes; the other one is down
D0=10.95;me.at(D0,y=-1.02);foe.at(D0-.36,x=-1.2,z=0,y=0);foe.clip(D0-.35,'Lion.Walk.F',at=0,sp=.72,bl=.02);foe.go(D0-.35,13.1,'lin',x=-7.4);foe.add(D0-.3,13.0,WALKC,.3,.3);foe.pose(13.02,u(STAND,Waist=(4,0,0),Neck=(2,0,-6)),bl=.22)
for k in range(5):me.add(D0+k*.55,D0+k*.55+.5,dict(Waist=(6,0,0),Neck=(-3,0,0)),.24,.24)
PALM0=dict(Root=(-4,0,0),Waist=(6,30,0),Neck=(4,-26,0),Right=(28,0,-14),RightElbow=(50,0,0),Left=(150,0,-26),LeftElbow=(50,0,0),RightHip=(-6,0,4),RightKnee=(-92,0,0),RightAnkle=(-30,0,0),LeftHip=(96,0,-6),LeftKnee=(-92,0,0))
PALM1=dict(Root=(-14,0,0),Waist=(-40,-18,0),Neck=(38,16,0),Right=(-30,0,36),RightElbow=(40,0,0),Left=(64,0,-4),LeftElbow=(4,0,0),RightHip=(-6,0,4),RightKnee=(-92,0,0),RightAnkle=(-30,0,0),LeftHip=(96,0,-14),LeftKnee=(-92,0,0))
me.pose(12.40,u(KNEEL,Waist=(-10,0,0),Neck=(12,0,0)),bl=.40,ik=0);BURST=13.40;me.pose(12.98,PALM0,bl=.20,ik=0);me.pose(BURST-.10,PALM1,bl=.09,ik=0);me.hand(BURST-.09,BURST+3,'Left',lambda t:np.array([X0+1.9,.12,-.75]),up=.085,dn=.1);blow(BURST,me,'LH','the palm on the water',0.);WET.append((BURST,X0+1.9,-.75,1.6,'ring'))
# ---------------------------------------------------------------- E. his reflections stand up out of the lake: ten, and none has a shadow
CL_=[];rs=np.random.RandomState(11);LANES=[(-20.2,1.9),(-21.0,-2.9),(-21.8,4.5),(-22.4,-5.6),(-23.2,.6),(-24.0,6.6),(-24.2,-2.4),(-25.0,3.4),(-25.6,-5.0),(-26.4,.9)]
RUNT=BURST+.50
for i,(x0,z0) in enumerate(LANES):
    c=Actor('c%d'%i,x0,z0,ME);d=.05+.016*math.hypot(x0-X0-1.9,z0+.75)*2.2;t0=RUNT+rs.uniform(0,.10);v=rs.uniform(10.0,11.0);cn=['Copycat.Sprint','Lion.Sprint','Trained.Sprint'][i%3]
    c.pose(-9,u(STAND,Waist=(-30,0,0),Neck=(-26,0,0),y=-.1,Right=(8,0,14),Left=(8,0,-14)),bl=0,ik=0);c.pose(BURST+d+.24,sw(u(GD,y=-.5)),bl=.20,ik=0);c.clip(t0,cn,at=rs.uniform(0,.5),sp=rs.uniform(1.15,1.4),bl=.12,ik=0);c.v,c.t0,c.x0,c.z0,c.d0=v,t0,x0,z0,BURST+d
    c.jump=i in(0,2,4);tj=BURST+1.62+.08*(i==4)
    def run(t,c=c,tj=tj):
        s=max(0,t-c.t0);x=c.x0+c.v*(s-.34*(1-math.exp(-s/.34)));z=c.z0*(1-.40*cl(s/1.5));up=EZ['out'](cl((t-c.d0)/.34));y=-6.2*(1-up)
        if c.jump and t>tj:w=t-tj;y=max(0,11.*w-12.*w*w)
        return dict(x=x,y=y-.12*(up>=1),z=z,face=ME,pit=-8*cl(s/.2))
    c.path(-9,30,run)
    if c.jump:c.pose(tj,u(COCK,Waist=(4,-30,0)),bl=.12,ik=0)
    CL_.append(c)
foe.pose(BURST+.12,u(STAND,Waist=(12,0,0),Neck=(-6,0,0),Right=(40,0,40),RightElbow=(50,0,0),Left=(44,0,-40),LeftElbow=(50,0,0),y=-.35),bl=.10);foe.at(BURST-.2,x=-4.2);foe.go(BURST+.45,BURST+.72,'out',x=-2.4)
# both hands in the lake, and he tears something out of it
PLUNGE=dict(Root=(-16,0,0),Waist=(-58,0,0),Neck=(34,0,0),Right=(62,0,14),RightElbow=(8,0,0),Left=(62,0,-14),LeftElbow=(8,0,0),y=-1.25);LIFT=dict(Root=(4,0,0),Waist=(24,0,0),Neck=(-2,0,0),Right=(168,0,34),RightElbow=(20,0,0),Left=(168,0,-34),LeftElbow=(20,0,0),y=-.2);THROW=dict(Root=(-6,0,0),Waist=(-22,0,0),Neck=(12,0,0),Right=(96,0,16),RightElbow=(4,0,0),Left=(96,0,-16),LeftElbow=(4,0,0),y=-.65)
S0=BURST+.80;foe.pose(S0,PLUNGE,bl=.13);RISE=S0+.34;foe.pose(RISE-.05,LIFT,bl=.12);foe.pose(RISE+.52,THROW,bl=.12);foe.go(RISE+.48,RISE+.64,'out',x=-2.0);WET.append((S0+.12,-3.6,0,.7,'spray'))
CRASH=RISE+1.12
# ---------------------------------------------------------------- F. alone; he laughs; then the water goes dark
foe.pose(CRASH+.35,u(TIRED,Waist=(-24,0,0),Neck=(6,0,0),y=-.4),bl=.35);foe.pose(CRASH+1.05,LAUGH,bl=.22)
for k in range(4):foe.add(CRASH+1.15+k*.17,CRASH+1.15+k*.17+.15,dict(Waist=(-8,0,0),Neck=(-6,0,0),Right=(0,0,6),Left=(0,0,-6)),.06,.08)
SHD=CRASH+1.95;foe.pose(SHD,u(STAND,Waist=(-6,0,0),Neck=(-26,0,0)),bl=.16);foe.pose(SHD+.58,LOOKUP,bl=.16);foe.go(SHD+.42,SHD+.66,'io',face=FO-45)
HIT=SHD+1.42;foe.pose(HIT-.30,SHIELD,bl=.14)
# ---------------------------------------------------------------- G. out of the sun
SUN=np.array([-.62,.40,-.68]);SUN/=np.linalg.norm(SUN);FX=-2.0
SPREAD=dict(Waist=(10,0,0),Neck=(-6,0,0),Right=(20,0,128),RightElbow=(12,0,0),Left=(20,0,-128),LeftElbow=(12,0,0),RightHip=(30,0,40),RightKnee=(-50,0,0),LeftHip=(6,0,-40),LeftKnee=(-14,0,0));HS=np.array([-SUN[0],0,-SUN[2]]);HS/=np.linalg.norm(HS);SF=math.degrees(math.atan2(SUN[0],SUN[2]));EYE=np.array([14.6,2.0,18.4]);REACH=2.75
def dive(t):
    """first his shadow alone, sliding on the water; then he falls along the light, straight at us"""
    if t<SHD+.86:
        k=EZ['io'](cl((t-(SHD-.10))/.86));s=np.array([lp_(FX-9.5,FX-2.2,k),0,lp_(1.8,-1.2,k)]);e_=np.array([FX,4.35,0.])-HS*REACH;e_=e_-SUN*(e_[1]/SUN[1]);s=lp_(s,e_,EZ['io'](cl((t-SHD-.73)/.13)));c=s+SUN*52;return dict(x=c[0],y=c[1]-3,z=c[2],face=SF,pit=-20)
    w=max(0,HIT-t);d=48*w*(1+.35*w);c=np.array([FX,1.35,0.])-HS*REACH+SUN*d;return dict(x=c[0],z=c[2],y=c[1]+3.*w*w,face=SF,pit=-26-10*cl(1-w/.5))
def lp_(a,b,x):return a+(b-a)*x
me.path(BURST+.35,HIT-.0001,lambda t:dive(max(t,SHD-.12)) if t>SHD-.12 else (dict(zip('xyz',(EYE+SUN*150+np.array([0,-3-19+21*EZ['out'](cl((t-RISE-.10)/(CRASH+.3-RISE))),0])))) if RISE+.10<t<CRASH+.38 else dict(x=-60,y=-80,z=-60))|dict(face=SF));me.pose(BURST+.36,SPREAD,bl=.01,ik=0);me.pose(SHD+.88,sw(COCK),bl=.13,ik=0);me.pose(HIT-.085,sw(SMASH),bl=.075,ik=0)
me.hand(HIT-.07,HIT+.45,'Left',lambda t:foe.bare(HIT-.001)[2][1]-HS*.75+np.array([0,.05,0]) if t<HIT+.06 else None,up=.06,dn=.1);blow(HIT,me,'LH','out of the sun',3.)
e=dive(HIT-.0002);me.at(HIT,x=e['x'],y=e['y'],z=e['z'],face=e['face'],pit=e['pit'],rol=0,tw=0);me.go(HIT+.03,HIT+.30,'in',y=-3.55);me.go(HIT+.03,HIT+.30,'io',pit=-6,x=FX-.4,z=-.5);me.pose(HIT+.22,u(PALM1,Neck=(10,0,0)),bl=.14,ik=0)
foe.pose(HIT,u(FOLD,Waist=(30,0,0),Neck=(40,0,0),Right=(60,0,70),Left=(60,0,-70)),bl=.045,ik=0);foe.go(HIT+.02,HIT+.20,'in',y=-4.7,pit=74,x=FX+1.5,z=1.4)
FLO=HIT+1.9;foe.at(FLO-.6,face=20,rol=0);foe.at(FLO-.55,x=1.6,z=2.6,y=-5,pit=88);foe.pose(FLO-.5,FLOAT,bl=.05,ik=0);foe.go(FLO-.3,FLO+.5,'out',y=-2.42)
# ---------------------------------------------------------------- I. quiet
E0=HIT+1.7;me.at(E0-.02,x=-2.9,z=.2,y=-.0,pit=0,rol=0,face=-150);me.pose(E0-.02,TIRED,bl=.01);me.pose(E0+.55,STAND,bl=.45)
for k in range(11):me.add(E0+.1+k*.52,E0+.1+k*.52+.5,dict(Waist=(5,0,0),Neck=(-4,0,0),Right=(0,0,4),Left=(0,0,-4)),.24,.25)
me.go(E0+.7,E0+1.05,'io',face=-176);me.pose(E0+1.15,FIST,bl=.22);END=E0+5.0
for k in range(2):me.add(E0+3.36+k*.56,E0+3.84+k*.56,dict(RightElbow=(58,0,0),Right=(-16,0,0)),.18,.22)           # come here
ACT=[me,foe]+CL_
def ready():
    for a in ACT:a.walk(END)
    for a in ACT:a.floor(END)
    n=len(foe.lift);T_=np.arange(n)/HZ;foe.lift[T_>HIT-.05]*=0;me.lift[T_>BURST]*=0     # under the water, up in the sky: nothing lifts them
if __name__=='__main__':
    ready()
    print('KICK',KICK,'C10',C10,'BURST',BURST,'RISE',RISE,'CRASH',CRASH,'SHD',SHD,'HIT',HIT,'E0',E0,'END',END)
    for t,w,p,n,f in BLOWS:
        a,b=(me,foe) if w=='me' else (foe,me);pi=PN.get({'Right':'RH','Left':'LH'}.get(p,p));q=near(a.parts(t),pi,b.parts(t));print('%.2f %-4s %-4s %-24s gap %.2f to %s   dist x %.2f'%(t,w,p,n,q[0],q[1],b.root(t)[0][0]-a.root(t)[0][0]))
