"""« JUST ONE HIT. »: the fight. X = right of the picture, Z = toward the camera; walls at X = -14.2 and 14.2.
He dodges with his hands behind his back, leaning BACK every time. The avatar sees it, feints high, and hits him while he leans."""
from act import *
BACK=dict(Right=(-54,56,-10),RightElbow=(66,0,0),Left=(-54,-56,10),LeftElbow=(66,0,0),Waist=(2,0,0))      # hands behind the back
TUCK=dict(RightHip=(78,0,6),RightKnee=(-96,0,0),LeftHip=(92,0,-6),LeftKnee=(-104,0,0))
def u(a,b):o=dict(a);o.update(b);return o
me=Actor('me',-6.4,0,-90);foe=Actor('foe',1.8,0,90)
LEFT,RIGHT=-90,90                                                      # me faces the right of the picture, the foe its left
BLOWS=[]                                                               # (time, who, part, name)
def blow(t,a,part,name):BLOWS.append((t,a,part,name))
CALM=((-.5,-.12),(.5,.12))
# ------------------------------------------------ 0 the bet
me.clip(-9,'Copycat.Rest',bl=0).clip(.55,'Lion.Guard',bl=.22);me.add(-9,.66,dict(Neck=(20,0,0)),.1,.2)
foe.pose(-9,BACK,bl=0);foe.stand(-9,*CALM)
foe.add(.10,.92,dict(Neck=(-6,0,14),Waist=(-9,0,0)),.18,.2)            # he offers his cheek
me.go(.80,1.06,'io',y=-.6,pit=-15)                                     # he gathers himself
# ------------------------------------------------ 1 he runs in: jab, cross, high kick, sweep, big right
me.clip(1.06,'Copycat.Sprint',at=.08,sp=1.45,bl=.08,ik=0);me.go(1.04,1.16,'out',y=0,pit=-4);me.go(1.06,1.42,'in',x=-2.1)
me.clip(1.40,'Copycat.Light1',at=0,sp=1,bl=.05);me.go(1.42,1.50,'out',x=-1.62,pit=0);blow(1.52,me,'LH','jab')
foe.go(1.37,1.50,'out',pit=17,x=2.12,y=-.22);foe.add(1.37,1.70,dict(Waist=(20,0,0),Neck=(-22,0,0)),.12,.12)
me.clip(1.62,'Leaf.Light5',at=.0,sp=.75,bl=.06);me.go(1.62,1.80,'io',x=-.42);blow(1.80,me,'RH','cross');me.add(1.66,2.02,dict(Waist=(0,26,0),Neck=(0,-22,0)),.12,.12)
foe.go(1.60,1.70,'io',pit=6);foe.go(1.60,1.79,'io',x=3.3);foe.go(1.67,1.80,'out',pit=22,y=-.35);foe.add(1.65,2.04,dict(Waist=(24,0,0),Neck=(-30,0,0)),.13,.14)
me.clip(2.00,'Lion.Heavy',at=.02,sp=.88,bl=.07,ik=0);me.go(1.98,2.28,'io',x=.5);me.go(2.08,2.30,'out',y=1.2);me.go(2.46,2.52,'in',y=.6);blow(2.33,me,'RF','high kick')
foe.go(1.98,2.10,'io',pit=0,y=0);foe.go(1.96,2.30,'io',x=4.75);foe.go(2.08,2.28,'out',y=-1.78,pit=-8);foe.add(2.08,2.58,dict(Waist=(-26,0,0),Neck=(8,0,0)),.18,.12)
# the kick goes on into a turn, low: the leg goes round under him
SW=dict(Waist=(12,-10,0),Neck=(-12,14,0),Right=(30,0,18),RightElbow=(96,0,0),Left=(-34,0,-34),LeftElbow=(12,0,0))
me.pose(2.48,SW,bl=.13,ik=1);me.go(2.52,2.68,'io',y=-1.66,pit=10);me.go(2.62,2.80,'io',x=1.95);me.go(2.36,2.90,'lin',face=LEFT+360);me.go(2.90,2.98,'lin',face=LEFT+400);me.at(2.985,face=LEFT+40);me.go(2.99,3.12,'io',face=LEFT)
def swp(t,P,f):
    R=yawR(f-6);p=P+R@np.array([.45,0,-2.75]);return (p[0],.12,p[2]),f-70,0
me.foot(2.56,2.99,'Right',swp,.12,.10);blow(2.88,me,'RF','sweep')
foe.go(2.50,2.62,'io',y=-.55,pit=-6);foe.pose(2.64,u(BACK,TUCK),bl=.09,ik=0);foe.go(2.60,2.68,'out',y=0,pit=0);foe.hop(2.63,3.08,2.4);foe.pose(3.00,BACK,bl=.09,ik=1);foe.go(2.62,3.06,'lin',x=5.1)
foe.go(3.06,3.11,'out',y=-.45);foe.go(3.11,3.22,'io',y=0)
me.clip(3.02,'Leaf.Heavy',at=.02,sp=.80,bl=.10);me.go(2.98,3.12,'io',y=-.1,pit=0,x=1.6);me.go(3.12,3.32,'in',x=2.0);me.go(3.32,3.60,'out',x=8.6);me.go(3.04,3.28,'io',z=-1.5);blow(3.35,me,'RH','big right')
foe.go(3.08,3.36,'io',z=2.0);foe.go(3.15,3.48,'io',face=RIGHT+180);foe.go(3.14,3.36,'io',x=5.2);foe.go(3.55,3.95,'io',z=.5)
me.clip(3.50,'Lion.Brake',at=0,sp=.9,bl=.10);me.go(3.60,3.84,'out',x=9.9,z=-.2);me.go(3.64,3.94,'io',face=LEFT-180);me.clip(3.90,'Lion.Guard',bl=.14);me.add(3.80,4.12,dict(Neck=(16,0,0)),.1,.1)
foe.add(3.62,4.30,dict(Neck=(-4,0,-15)),.14,.16)
# ------------------------------------------------ 2 off the wall
me.go(4.02,4.18,'io',face=LEFT);me.clip(4.06,'Copycat.Sprint',at=.1,sp=1.5,bl=.08,ik=0);me.go(4.06,4.26,'in',x=11.2)
me.clip(4.24,'Lion.Parkour.WallRun',at=0,sp=1.7,bl=.06,ik=0);me.go(4.20,4.34,'io',pit=90);me.go(4.22,4.34,'out',y=1.5);me.go(4.34,4.62,'lin',y=4.9)
me.pose(4.62,dict(TUCK,Right=(70,0,14),RightElbow=(70,0,0),Left=(70,0,-14),LeftElbow=(70,0,0),Waist=(-18,0,0)),bl=.10,ik=0)
me.go(4.60,5.08,'lin',x=7.0);me.go(4.60,4.72,'out',y=5.7);me.go(4.72,5.10,'in',y=-.1);me.go(4.60,5.02,'io',pit=360);me.go(4.66,5.00,'io',tw=180)
AXE=dict(Right=(-20,0,46),RightElbow=(30,0,0),Left=(60,0,-40),LeftElbow=(30,0,0),Waist=(8,0,0),RightHip=(128,0,0),RightKnee=(-10,0,0),LeftHip=(-6,0,0),LeftKnee=(-30,0,0))
CHOP=u(AXE,dict(Waist=(-20,0,0),RightHip=(52,0,0),RightKnee=(-4,0,0),LeftHip=(10,0,0),LeftKnee=(-60,0,0)))
me.pose(4.84,AXE,bl=.10,ik=0);me.pose(5.02,CHOP,bl=.07,ik=0);me.at(5.085,pit=0,tw=0,face=RIGHT)
me.clip(5.11,'Lion.Parkour.LandHard',at=.06,sp=1,bl=.07);me.go(5.08,5.16,'out',y=-.25,x=6.7);me.stand(5.0,(-.6,.55),(.4,-1.5))
blow(5.10,me,'RF','axe kick')
foe.go(4.76,5.06,'io',x=2.95,z=0);foe.go(4.90,5.06,'out',pit=20,y=-.3);foe.add(4.88,5.30,dict(Waist=(20,0,0),Neck=(-12,0,0)),.16,.14)
# the closest one: a turning kick over his face
me.go(5.24,5.60,'io',y=.42);me.clip(5.30,'Lion.Heavy',at=.02,sp=.80,bl=.09,ik=0,mir=True);me.go(5.26,5.62,'io',face=RIGHT-360+17);me.at(5.9,face=RIGHT+17);me.go(5.92,6.04,'io',face=RIGHT);me.go(5.22,5.44,'io',z=-1.5);me.go(5.36,5.60,'io',x=3.95);blow(5.66,me,'LF','over his face')
foe.go(5.12,5.36,'io',pit=10,y=0,x=2.0,z=.4);foe.go(5.36,5.58,'out',pit=52,y=-.95);foe.go(5.36,5.60,'out',x=2.2);foe.add(5.38,6.12,dict(Waist=(20,0,0),Neck=(-20,0,0)),.22,.2)
me.go(5.78,6.04,'io',y=0,x=5.9,z=0);me.clip(5.98,'Lion.Guard',bl=.14);me.stand(5.7)
# ------------------------------------------------ 3 now he hits back: lean, lean, duck, over, under
foe.go(5.92,6.14,'io',pit=0,y=-.1,x=2.4,z=0);foe.clip(6.06,'GentleFist.Guard',bl=.14);foe.stand(6.0)
foe.go(6.18,6.36,'io',x=2.75);foe.clip(6.26,'GentleFist.Light1',at=0,sp=.9,bl=.06);blow(6.39,foe,'LH','palm 1')
me.go(6.10,6.36,'io',x=6.75);me.go(6.24,6.38,'out',pit=18,y=-.25);me.add(6.22,6.58,dict(Waist=(20,0,0),Neck=(-14,0,0),Right=(-30,0,14),Left=(-34,0,-14)),.13,.12)
foe.clip(6.52,'GentleFist.Light2',at=0,sp=.85,bl=.06);foe.go(6.50,6.66,'io',x=3.95);blow(6.67,foe,'RH','palm 2')
me.go(6.50,6.60,'io',pit=6);me.go(6.48,6.66,'io',x=8.05);me.go(6.55,6.67,'out',pit=20);me.add(6.54,6.88,dict(Waist=(22,14,0),Neck=(-14,-8,0),Right=(-30,0,14),Left=(-34,0,-14)),.12,.13)
foe.clip(6.80,'GentleFist.Heavy',at=.06,sp=.95,bl=.07);foe.go(6.80,7.04,'io',x=4.75);blow(7.07,foe,'RH','hook')
me.go(6.80,7.01,'out',y=-1.78,pit=-8,x=9.6);me.add(6.80,7.24,dict(Waist=(-24,0,0),Neck=(18,0,0)),.18,.14)
foe.clip(7.20,'GentleFist.Sweep',at=0,sp=.8,bl=.07);foe.go(7.20,7.36,'io',x=5.4,y=-.45);blow(7.38,foe,'RF','low kick')
HS=dict(Right=(172,0,8),RightElbow=(4,0,0),Left=(172,0,-8),LeftElbow=(4,0,0),Waist=(12,0,0),Neck=(18,0,0),RightHip=(20,0,4),RightKnee=(-34,0,0),LeftHip=(-6,0,-4),LeftKnee=(-16,0,0))
me.pose(7.19,HS,bl=.11,ik=0);me.go(7.18,7.26,'out',y=-.2);me.go(7.18,7.68,'out',x=12.3);me.go(7.21,7.70,'io',pit=360);me.go(7.26,7.42,'out',y=.6);me.go(7.44,7.66,'in',y=-.35);me.at(7.705,pit=0)
me.clip(7.64,'Lion.Guard.Skid',bl=.10);me.go(7.68,7.90,'out',x=12.6)
foe.go(7.46,7.56,'io',y=0);foe.clip(7.56,'Copycat.Sprint',at=.1,sp=1.45,bl=.08,ik=0);foe.go(7.56,7.82,'in',x=6.8)
FLY=dict(Waist=(6,30,0),Neck=(-6,-26,0),Right=(10,0,60),RightElbow=(40,0,0),Left=(70,0,-30),LeftElbow=(60,0,0),RightHip=(88,0,10),RightKnee=(-4,0,0),LeftHip=(40,0,-8),LeftKnee=(-110,0,0))
foe.clip(7.84,'Leaf.FlyingKick',at=.0,sp=.5,bl=.06,ik=0);foe.pose(7.92,FLY,bl=.09,ik=0);foe.go(7.82,8.36,'lin',x=12.2);foe.hop(7.80,8.38,4.5);foe.go(7.88,8.02,'io',pit=12);foe.go(8.20,8.34,'io',pit=0);blow(8.08,foe,'RF','flying kick')
me.clip(7.90,'Lion.Parkour.LandRoll',at=.03,sp=1.0,bl=.08,ik=0);me.go(7.94,8.46,'io',x=4.2,z=.35)
foe.clip(8.32,'Lion.Brake',at=0,sp=.8,bl=.08);foe.go(8.34,8.48,'out',x=12.5);foe.go(8.36,8.76,'io',face=RIGHT);foe.pose(8.66,BACK,bl=.18);foe.stand(8.6,*CALM)
me.go(8.46,8.86,'io',face=LEFT);me.clip(8.56,'Lion.Guard',bl=.16);me.go(8.4,8.9,'io',x=.4,z=0)
# ------------------------------------------------ 4 he has seen it. The other walks back, hands behind his back again
foe.go(8.80,9.75,'io',x=7.0,z=0)
me.add(8.7,9.95,dict(Neck=(17,0,0)),.16,.2);me.add(9.15,9.95,dict(Neck=(0,0,9)),.14,.2)
foe.add(9.6,10.3,dict(Neck=(-3,0,-14),Waist=(-6,0,0)),.14,.2)
me.go(9.76,9.98,'io',y=-.6,pit=-16)
me.clip(9.98,'Copycat.Sprint',at=.08,sp=1.45,bl=.08,ik=0);me.go(9.97,10.08,'out',y=0,pit=-4);me.go(9.98,10.34,'in',x=3.0)
# the feint: the same big right as before... it stops half way
WIND=dict(Waist=(6,-46,0),Neck=(-4,40,0),Right=(38,-40,58),RightElbow=(112,0,0),Left=(70,0,-10),LeftElbow=(40,0,0),y=-.35)
HALF=dict(Waist=(-4,10,0),Neck=(2,-8,0),Right=(92,0,6),RightElbow=(34,0,0),Left=(10,0,-14),LeftElbow=(112,0,0),y=-.35)
me.pose(10.30,WIND,bl=.12);me.go(10.34,10.48,'out',x=3.7,pit=0);me.pose(10.45,HALF,bl=.08);blow(10.54,me,'RH','feint')
foe.go(10.36,10.58,'out',pit=42,y=-.95);foe.go(10.36,10.58,'out',x=7.3);foe.add(10.36,11.02,dict(Waist=(22,0,0),Neck=(-22,0,0)),.20,.05)
# and now, while he leans: one step in, one straight left
LOAD=dict(Waist=(-14,34,0),Neck=(6,-28,0),Left=(-22,0,-16),LeftElbow=(118,0,0),Right=(64,0,0),RightElbow=(84,0,0),y=-.9)
STR=dict(Waist=(-8,-42,0),Neck=(4,38,0),Left=(86,30,-10),LeftElbow=(3,0,0),Right=(2,0,26),RightElbow=(116,0,0),y=-.85)
me.pose(10.78,LOAD,bl=.11);me.go(10.79,10.95,'io',x=4.55,pit=-10);me.pose(10.93,STR,bl=.06);me.go(10.93,11.00,'out',x=4.75,pit=-12);blow(11.00,me,'LH','THE HIT')
HIT=11.00
FOLD=dict(Waist=(-48,0,0),Neck=(-22,0,0),Right=(80,0,16),RightElbow=(12,0,0),Left=(80,0,-16),LeftElbow=(12,0,0),RightHip=(62,0,8),RightKnee=(-18,0,0),LeftHip=(72,0,-8),LeftKnee=(-10,0,0))
foe.pose(HIT,FOLD,bl=.05,ik=0);foe.go(HIT,HIT+.04,'out',pit=8,y=-.45);foe.go(HIT+.04,HIT+.36,'lin',x=13.5);foe.go(HIT+.04,HIT+.36,'out',y=.75)
SPLAT=dict(Waist=(6,0,0),Neck=(24,0,0),Right=(24,0,74),RightElbow=(26,0,0),Left=(24,0,-74),LeftElbow=(26,0,0),RightHip=(6,0,18),RightKnee=(-20,0,0),LeftHip=(12,0,-18),LeftKnee=(-14,0,0))
SITS=dict(Waist=(-10,0,0),Neck=(-14,0,12),Right=(6,0,22),RightElbow=(14,0,0),Left=(6,0,-22),LeftElbow=(14,0,0),RightHip=(90,0,14),RightKnee=(-4,0,0),LeftHip=(104,0,-16),LeftKnee=(-38,0,0))
foe.pose(HIT+.35,SPLAT,bl=.04,ik=0);foe.go(HIT+.35,HIT+.40,'out',pit=0);foe.go(HIT+.55,HIT+.95,'in',y=-2.28,x=13.2);foe.pose(HIT+.66,SITS,bl=.28,ik=0)
PROUD=dict(Waist=(4,0,0),Neck=(4,0,0),Right=(20,0,44),RightElbow=(100,-60,0),Left=(-4,0,-10),LeftElbow=(18,0,0))
me.pose(HIT+.62,PROUD,bl=.30);me.go(HIT+.55,HIT+.95,'io',y=0,pit=0);me.go(HIT+.66,HIT+1.14,'io',x=6.5);me.go(HIT+.62,HIT+1.12,'io',face=LEFT-143);me.stand(HIT+.6,(-.6,-.1),(.6,.1))
TIP_,_=reach(np.array([.98,1.42,-.62]),'Right',(140,0,20,60))
TIP=dict(Waist=(3,0,0),Neck=(-3,0,-7),Right=TIP_[:3],RightElbow=(TIP_[3],0,0),Left=(-8,0,-12),LeftElbow=(24,0,0))
REST=dict(Waist=(2,0,0),Neck=(5,0,0),Right=(-4,0,12),RightElbow=(22,0,0),Left=(-4,0,-12),LeftElbow=(22,0,0))
me.pose(HIT+.98,REST,bl=.22);me.pose(HIT+1.52,TIP,bl=.24)
END=13.9
# his hat: up at the blow, a long turn in the air, then down on the other's head
HATC=np.array([0,.0,0.]);CATCH=HIT+1.30
def hat(t):
    """-> rotation, place of the head it sits on (as the head's own frame), or None while it is on him"""
    if t<HIT+.03:R,c=foe.parts(t)[2];return R,c
    a=foe.parts(HIT+.03)[2]
    if t<CATCH:
        w=(t-HIT-.03)/(CATCH-HIT-.03);b=me.parts(CATCH)[2];p=a[1]+(b[1]+np.array([0,.35,0])-a[1])*w+np.array([0,4*5.2*w*(1-w),0]);return yawR(-760*w)@qmat(qrot(0,0,(1-w)*-70*math.sin(w*5)))@qmat(slerp(matq(yawR(90)),matq(b[0]),EZ['io'](w))),p
    R,c=me.parts(t)[2];k=math.exp(-(t-CATCH)*9);return R@qmat(qrot(-7+10*k*math.sin((t-CATCH)*30),0,9)),c+R@np.array([0,.22+.13*k,0])
# dust: (time, place, size, puffs)
DUST=[(1.10,(-6.2,.2,0),.9,5),(2.56,(1.9,.2,.3),.7,4),(3.62,(9.0,.2,-.6),1.2,7),(4.36,(13.9,3.3,-.2),.8,5),(4.60,(13.9,5.6,-.2),.9,5),(5.10,(4.6,.2,0),1.5,9),(7.70,(12.2,.2,0),1.0,6),(8.38,(12.4,.2,0),1.2,7),(10.06,(.6,.2,0),.9,5),(HIT+.02,(7.4,2.6,.2),1.3,8),(HIT+.36,(13.9,3.6,.2),2.1,14),(HIT+.93,(12.6,.2,.4),1.2,7)]
for a in(me,foe):a.walk(END);a.floor(END)
