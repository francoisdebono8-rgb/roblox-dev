AIR=[('Copycat.Air1',.16),('Lion.FlyingKick',.22),('Leaf.FlyingKick',.2),('Copycat.AirSpike',.12),('Lion.AirDrive',.15),('Copycat.Jump.Leap',.25),('Lion.Jump.Air',.2),('Copycat.AirJump',.2),('Lion.AirSpike',.14),('Leaf.Air2',.16)]
SW=lambda pts,i=7,tilt=0:sword(pts[i][1]+pts[i][0]@np.array([0,-.12,0]),pts[i][0]@qmat(qrot(-90+tilt,0,0))@yawR(90))
flat=lambda yaw:yawR(yaw)@qmat(qrot(90,0,0))                              # a sheet lying on the ground
@shot
def k1():
    """the wave: thirty of him come down on one man"""
    dusk(20,-10,7,4.6);L=((86.8,1.5,1.6),(100,7.6,-.1),64)
    p=cast('storm','Copycat.Blade.Light1',(99.0,.05,.3),84,.02,ground=True,skip=('F_Blade',));SW(p)
    W=[(-.66,.46,13.5),(.60,.56,15),(-.02,.82,18),(.84,.10,19),(-.92,.10,20),(.20,.42,22),(-.34,.24,25),(.66,.92,23),(-.52,.88,23),(-.94,.70,27),(.94,.44,27),(.42,.14,30),(-.12,.54,31),(.00,.20,37),(-.66,.04,33),(.70,-.03,34),(.26,.70,33),(-.28,.68,34),(.46,.36,38),(-.20,.96,32),(.34,.95,36),(-.70,.30,40),(.80,.70,40),(.14,.06,46),(-.42,.06,44),(.56,.20,47),(-.10,.36,48),(.28,.26,50),(-.48,.50,46),(.62,.44,50),(-.26,.42,55),(.10,.56,55),(-.02,.68,52),(.44,.58,54)]
    r=random.Random(5)
    for i,(sx,sy,d) in enumerate(W):
        q=onscreen(*L,sx,sy,d);c,t=AIR[i%len(AIR)];cast('me',c,q,90+r.uniform(-20,20)-sx*14,t,pit=-r.uniform(14,46),rol=r.uniform(-22,22),mir=i%2==0)
    lens(*L,-3)
@shot
def k2():
    """he takes them all at once: a boot, an elbow, a fist caught"""
    dusk(24,-62,5,2.4);L=((100.6,2.3,18.2),(100.8,5.3,0),46)
    cast('storm','Lion.Heavy',(100.0,.05,.6),-88,.30,ground=True)
    cast('me','Lion.Knockback.Flung',(104.6,6.0,.2),96,.12,pit=30,rol=10);cloud((106.0,7.4,-1.6),1.5,7,seed=3)
    cast('me','Copycat.Light1',(96.2,.05,-.6),-84,.11,ground=True);cast('me','Lion.FlyingKick',(96.8,8.6,-1.0),-74,.22,pit=-8,rol=-8);cast('me','Copycat.Air1',(101.0,11.6,-1.6),-150,.16,pit=-20)
    cast('me','Copycat.Sprint',(97.6,.05,-5.4),-70,.16,ground=True);cast('me','Copycat.Sprint',(105.4,.05,-4.6),70,.3,ground=True)
    for i,(x,y,z,s) in enumerate(((95.6,.6,2.8,.9),(105.8,.8,2.2,1.2),(103.0,3.4,-4.6,1.7))):cloud((x,y,z),s,6,seed=i+9)
    lens(*L,4,near=1)
@shot
def k3():
    """one turn of the blade, four of them burst"""
    dusk(20,-24,7,3.8);L=((87.8,2.0,2.6),(100,5.0,-.2),50)
    p=cast('storm','Copycat.Blade.Light2',(98.8,.05,0),84,.16,ground=True,skip=('F_Blade',));SW(p)
    for i,(x,y,z,s) in enumerate(((102.6,4.4,3.0,2.1),(103.8,5.6,-3.6,2.3),(100.4,7.8,.4,1.9),(97.6,2.2,-3.4,1.3))):cloud((x,y,z),s,11,seed=i+2)
    cast('me','Lion.AirDrive',(105.6,9.6,2.0),80,.15,pit=-24);cast('me','Copycat.Knockback.Flung',(103.6,5.2,-3.0),70,.14,pit=40,rol=-24);cast('me','Copycat.Air1',(101.6,8.2,1.0),96,.16,pit=22,rol=16);cast('me','Lion.Jump.Air',(108,8.6,-4.6),90,.2,pit=-18)
    lens(*L,-5)
@shot
def k4():
    """the last one is smoke. He stands alone, he thinks it is over"""
    dusk(16,-8,5.5,1.9);L=((87.0,2.4,.9),(100,4.6,0),42)
    p=cast('storm','Copycat.Rest',(99.2,.05,0),86,.3,ground=True,skip=('F_Blade',),add=dict(Neck=(4,-6,0)),fix=dict(Right=(16,0,22),RightElbow=(22,0,0),Left=(-6,0,-16),LeftElbow=(30,0,0)));SW(p,tilt=-50)
    r=np.random.RandomState(4)
    for i in range(16):a=r.uniform(-1.7,1.7);d=r.uniform(4,10);cloud((100+d*math.cos(a)*1.3,r.uniform(.2,2.2),d*math.sin(a)),r.uniform(1.5,2.7),7,seed=i+30,flat=.6)
    for i in range(6):cloud((95+i*.6,-.3,(-1)**i*r.uniform(3.4,5)),1.0,6,seed=i+70,flat=.4)
    lens(*L)
TAGS=[]
def field(lit,n=70,rmin=2.1,rmax=10.5,seed=2):
    r=np.random.RandomState(seed);P_=[]
    while len(P_)<n:
        a=r.uniform(0,6.28);d=r.uniform(rmin,rmax);p=np.array([100+d*math.cos(a),0,d*math.sin(a)])
        if abs(p[2])<9.5 and all(np.linalg.norm(p-q)>1.7 for q in P_):P_.append(p)
        elif r.rand()<.002:break
    for i,p in enumerate(P_):tag((p[0],.30+.03*(i%3),p[2]),flat(r.uniform(0,360))@yawR(0),(.80,.76,.80),lit,.14)
    return P_
@shot
def k5():
    """the smoke falls: every clone has left its paper. He is standing in the middle"""
    dusk(34,-40,2.0,.75);L=((92.6,16.5,3.2),(100.6,.6,-.2),50)
    p=cast('storm','Copycat.Guard',(100,.05,0),74,.1,ground=True,skip=('F_Blade',),add=dict(Neck=(-30,14,0)));SW(p)
    field(.55,84);R,c=p[1];tag(c+R@np.array([.1,.05,-.62]),R@qmat(qrot(0,0,14)),.42,.55,.03)
    r=np.random.RandomState(8)
    for i in range(13):a=r.uniform(0,6.28);d=r.uniform(8.5,13);cloud((100+d*math.cos(a),.3,d*math.sin(a)),r.uniform(1.3,2.2),6,seed=i+100,flat=.4)
    for i in range(16):a=r.uniform(0,6.28);d=r.uniform(1.6,6);light('t%d'%i,'POINT',34,(1,.45,.12),(100+d*math.cos(a),1.0,d*math.sin(a)),size=.3)
    lens(*L,-6)
SEAL=dict(Waist=(3,0,0),Neck=(3,0,0),RightHip=(8,0,6),LeftHip=(-6,0,-6),RightKnee=(-10,0,0),LeftKnee=(-6,0,0))
def seal_arms(d):
    a,_=reach(np.array([.17,.62,-1.12]),'Right',(60,-30,-10,90));b,_=reach(np.array([-.17,.40,-1.06]),'Left',(50,30,10,90));o=dict(d);o.update(Right=a[:3],RightElbow=(a[3],0,0),Left=b[:3],LeftElbow=(b[3],0,0));return o
@shot
def k6():
    """the real one was on the roof all along. One sign"""
    dusk(13,-18,7.5,2.6);L=((100.4,25.0,1.8),(110,26.0,0),42)
    cast('me',seal_arms(SEAL),(110,22.2,0),88,0,ground=True)
    put(bx('beam',(-9,-.5,-9),(9,0,9),(92,62,46)),np.eye(3),(114.0,22.15,0))
    for i,(y,z,s) in enumerate(((25.2,-1.9,.5),(27.6,1.7,.42),(28.6,-1.2,.34),(24.8,1.9,.36))):tag((107.4-i*.3,y,z),yawR(90+i*23)@qmat(qrot(20*i-30,0,25*i-40)),s*.62,.5,.16)
    light('under','POINT',150,(1,.42,.10),(106.4,22.6,.4),size=.6);light('face','POINT',46,(1,.80,.62),(103.6,28.2,2.6),size=.8);lens(*L,2)
def blast(c,s,seed=0,k=1.):
    r=np.random.RandomState(seed);c=np.array(c,float)
    for i in range(int(16*k)):d=r.normal(size=3);d/=np.linalg.norm(d);d[1]=abs(d[1]);puff(c+d*s*r.uniform(.1,.75),s*r.uniform(.30,.52),'fire',seed*99+i)
    for i in range(int(18*k)):d=r.normal(size=3);d/=np.linalg.norm(d);d[1]=abs(d[1])*1.2;puff(c+d*s*r.uniform(.72,1.25)+np.array([1.2,s*.30,0]),s*r.uniform(.26,.46),'dark',seed*77+i)
def embers(L,n,seed=1,d0=5,d1=22):
    r=np.random.RandomState(seed);m=emis('spark',(255,176,70),16)
    for i in range(n):q=onscreen(*L,r.uniform(-1,1),r.uniform(-.8,1),r.uniform(d0,d1));put(bx('sp',(-1,-.25,-.25),(1,.25,.25),(255,170,60),m),qmat(qrot(*r.uniform(0,360,3))),q,r.uniform(.015,.05),False)
@shot
def k7():
    """the whole street goes up behind him"""
    dusk(16,-10,3,1.0,sky=.7);L=((85.4,1.5,1.0),(98,6.6,0),56)
    cast('me','Copycat.Walk.F',(95.0,.05,-.1),86,.2,ground=True,add=dict(Neck=(-6,0,0)))
    for i,(x,z,s) in enumerate(((108,0,8.5),(112,8,7),(112,-8,7.4),(120,2,12),(105,-6.4,4.4),(105.4,6.6,4.2))):blast((x,1.2,z),s,i+1)
    light('boom','POINT',9000,(1,.48,.16),(101.5,6,1),size=3);light('key','POINT',300,(1,.76,.56),(88.6,5.4,4.4),size=1.2);embers(L,150,3)
    r=np.random.RandomState(6)
    for i in range(20):q=onscreen(*L,r.uniform(-.95,.95),r.uniform(.0,.95),r.uniform(10,20));put(bx('plank',(-1.2,-.1,-.22),(1.2,.1,.22),(64,42,30)),qmat(qrot(*r.uniform(0,360,3))),q,r.uniform(.3,.8))
    lens(*L,-2)
@shot
def k8():
    """he walks out of the fire"""
    dusk(16,-10,2.6,1.1,sky=.6);L=((87.0,1.8,.9),(100,4.6,0),44)
    p=cast('storm','Copycat.Walk.F',(98.6,.05,0),88,.22,ground=True,skip=('F_Blade','F_ArmLeft'),add=dict(Waist=(-6,0,0)),fix=dict(Right=(16,0,22),RightElbow=(22,0,0),Left=(-6,0,-16),LeftElbow=(30,0,0)));SW(p,tilt=-50)
    for i,(x,z,s) in enumerate(((109,0,7),(106,6.6,4.6),(106,-6.8,4.8),(116,3,9))):blast((x,.6,z),s,i+11,.9)
    for i in range(5):cloud((102+i*.6,.2,(-1)**i*(2.8+i*.4)),1.1,6,'dark',seed=i+40,flat=.6)
    light('b1','POINT',5200,(1,.44,.14),(103.4,5.6,-1),size=2.4);light('b2','POINT',240,(1,.60,.36),(93.4,3.6,3.6),size=1);embers(L,130,5);lens(*L,3)
@shot
def k9():
    """they meet in the air under the lanterns"""
    dusk(15,-74,6,2.2);L=((101.2,10.2,18.4),(100.1,13.0,0),42)
    a=cast('storm',dict(Waist=(-12,22,0),Neck=(8,-10,0),Right=(120,20,-8),RightElbow=(34,0,0),Left=(30,0,-50),LeftElbow=(50,0,0),RightHip=(70,0,8),RightKnee=(-96,0,0),LeftHip=(-34,0,-8),LeftKnee=(-40,0,0)),(103.1,12.0,0),96,0,pit=-14,skip=('F_Blade',));SW(a,tilt=62)
    b=cast('me',dict(Waist=(-12,24,0),Neck=(8,-14,0),Right=(118,26,-6),RightElbow=(26,0,0),Left=(-30,0,-44),LeftElbow=(60,0,0),RightHip=(-36,0,6),RightKnee=(-36,0,0),LeftHip=(74,0,-8),LeftKnee=(-100,0,0)),(96.9,12.0,.2),-96,0,pit=-14);R,c=b[7];kunai(c+R@np.array([0,-.1,-.75]),R@qmat(qrot(28,0,0)),1.15)
    m=emis('flash',(255,226,170),16);X_=np.array([100.0,14.4,.2]);r=np.random.RandomState(3);put(ball('core',m,3),np.eye(3),X_,.17,False)
    for i in range(46):d=r.normal(size=3);d[2]*=.5;d/=np.linalg.norm(d);z=d;x=np.cross([.3,1,.2],z);x/=np.linalg.norm(x);put(bx('ray',(-.014,-.014,-.5),(.014,.014,.5),(255,220,150),m),np.stack([x,np.cross(z,x),z],1),X_+d*r.uniform(.4,2.6),(1,1,r.uniform(.3,1.2)),False)
    light('x','POINT',520,(1,.82,.56),X_+np.array([0,0,1.4]),size=.2);lens(*L,-6,near=1)
@shot
def k10():
    """his ball of fire is cut in two... and he is right behind it"""
    dusk(15,-60,3.4,1.5,sky=.8);L=((99.8,2.4,19.4),(100.4,5.2,0),46)
    p=cast('storm',dict(Waist=(-20,-20,0),Neck=(12,16,0),Right=(70,40,-10),RightElbow=(20,0,0),Left=(64,-30,10),LeftElbow=(40,0,0),RightHip=(52,0,8),RightKnee=(-60,0,0),LeftHip=(-26,0,-8),LeftKnee=(-16,0,0)),(105.0,.05,.2),86,0,ground=True,skip=('F_Blade',));SW(p,tilt=-14)
    f=fire_mat('fireball',2.6,1.4)
    for sg in(-1,1):
        for i in range(12):r=np.random.RandomState(i+20*(sg+1));q=np.array([100.0-abs(r.normal())*1.7,5.2+sg*(3.3+abs(r.normal())*.5),.1])+r.normal(size=3)*np.array([.7,.35,.7]);puff(q,r.uniform(.9,1.7),'fire',i+50*(sg+2))
    cast('me',dict(Waist=(-10,-38,0),Neck=(6,34,0),Right=(20,-30,60),RightElbow=(118,0,0),Left=(74,0,-14),LeftElbow=(20,0,0),RightHip=(-24,0,4),RightKnee=(-50,0,0),LeftHip=(64,0,-4),LeftKnee=(-70,0,0)),(98.6,5.0,.6),-88,0,pit=-20)
    light('f1','POINT',900,(1,.46,.14),(100.2,7.6,3.4),size=1.4);light('f2','POINT',600,(1,.46,.14),(100.2,2.4,3.0),size=1.4);embers(L,110,9);lens(*L,-5,near=1)
@shot
def k11():
    """the hit"""
    dusk(17,-58,6.5,3.0);L=((98.4,1.6,15.0),(101.2,4.1,0),46)
    b=cast('me','Lion.Heavy',(98.2,.05,.1),-88,.0,ground=True) if False else cast('me',dict(Waist=(-14,44,0),Neck=(8,-40,0),Right=(92,34,8),RightElbow=(4,0,0),Left=(-10,0,-30),LeftElbow=(112,0,0),RightHip=(-36,0,4),RightKnee=(-14,0,0),LeftHip=(62,0,-6),LeftKnee=(-62,0,0)),(98.0,.05,.1),-88,0,pit=-12,ground=True)
    X_=b[7][1]+np.array([.55,.05,0]);cast('storm',dict(Waist=(-40,0,0),Neck=(24,0,12),Right=(66,0,30),RightElbow=(20,0,0),Left=(60,0,-34),LeftElbow=(24,0,0),RightHip=(50,0,8),RightKnee=(-30,0,0),LeftHip=(66,0,-10),LeftKnee=(-20,0,0)),(X_[0]+1.7,X_[1]-.6,0),88,0,pit=26,skip=('F_Blade',))
    m=emis('flash',(255,244,220),20);r=np.random.RandomState(5)
    for i in range(54):d=r.normal(size=3);d[0]*=.35;d/=np.linalg.norm(d);z=d;x=np.cross([.3,1,.2],z);x/=np.linalg.norm(x);put(bx('ray2',(-.02,-.02,-.5),(.02,.02,.5),(255,240,210),m),np.stack([x,np.cross(z,x),z],1),X_+d*r.uniform(1.0,3.4),(1,1,r.uniform(.4,1.6)),False)
    for i in range(12):a=2*math.pi*i/12;cloud(X_+np.array([-.2,3.7*math.sin(a),3.7*math.cos(a)-1.6]),.55,3,'dust',seed=i+200,flat=1)
    for i in range(7):cloud((99+i*1.5,.1,(-1)**i*2.2),1.0,6,'dust',seed=i+230,flat=.4)
    sword((106.4,6.0,-1.6),qmat(qrot(20,30,-64)));light('h','POINT',700,(1,.90,.74),X_+np.array([0,.6,1.6]),size=.3);lens(*L,-6,near=1)
