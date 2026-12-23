"""« COUNT THE KUNAI. »: fight 2, against the ninja of the sand, for the rank of JONIN. X = along the street, Z = toward the lens of a profile.
His sand stops whatever comes at him, never what comes from behind (the game's own rule). He stops nine kunai. Ten were thrown."""
from act import *
import random
RT,LT=-90,90                                                            # looking to +x, to -x
def u(a,b):o=dict(a);o.update(b);return o
def kp(*k):                                                              # a place given by its moments
    T=[q[0] for q in k];P_=[np.array(q[1],float) for q in k];E_=[q[2] if len(q)>2 else 'io' for q in k]
    def f(t):
        if t<=T[0]:return P_[0]
        for i in range(len(T)-1):
            if t<T[i+1]:return P_[i]+(P_[i+1]-P_[i])*EZ[E_[i+1]]((t-T[i])/(T[i+1]-T[i]))
        return P_[-1]
    return f
me=Actor('me',0,0,RT);foe=Actor('foe',0,0,LT);CL_=[];BURST=[];DUST=[];HITS=[]
class Clone:
    """one of his clones: its own clock starts at T0"""
    def __init__(s,T0,T1,x,z,face,y=0,air=False):s.a=Actor('c%d'%len(CL_),x,z,face);s.a.start['y']=y;s.T0,s.T1,s.air=T0,T1,air;CL_.append(s)
    def __getattr__(s,n):
        f=getattr(s.a,n)
        if n in('clip','pose','at','stand'):return lambda t,*k,**w:(f(t-s.T0,*k,**w),s)[1]
        if n in('go','hop','add'):return lambda a,b,*k,**w:(f(a-s.T0,b-s.T0,*k,**w),s)[1]
        if n in('hand','foot'):return lambda a,b,sd,fn,*k,**w:(f(a-s.T0,b-s.T0,sd,(lambda t,*q:fn(t+s.T0,*q)),*k,**w),s)[1]
        return f
    def fin(s):
        L=s.T1-s.T0+.05;s.a.walk(L)
        if s.air:s.a.lift=np.zeros(int(L*HZ)+3)
        else:s.a.floor(L)
    def on(s,T):return s.T0<=T<s.T1
    def parts(s,T):return s.a.parts(T-s.T0)
POPS=[]
def dies(c,T,s=1.5):c.T1=T;POPS.append((c,T,s))
def sm3(t,a,b):return EZ['io'](cl((t-a)/(b-a)))
def back(x):x=cl(x);return 1+2.2*(x-1)**3+1.2*(x-1)**2
# ---------------------------------------------------------------- things: a model, and where it is at each instant (turn, place, size)
PROPS=[]
def prop(mesh,fn,a,b):PROPS.append((mesh,fn,a,b));return fn
def aim(d,ref=(0,0,1)):                                                  # the turn that puts +Y along d, +Z as near as possible to ref
    d=np.array(d,float);d/=np.linalg.norm(d);r=np.array(ref,float);r=r-d*(r@d)
    if np.linalg.norm(r)<1e-3:r=np.array([1.,0,0])-d*d[0]
    r/=np.linalg.norm(r);return np.stack([np.cross(d,r),d,r],1)
def bez(P,u):P=np.asarray(P,float);v=1-u;return v**3*P[0]+3*v*v*u*P[1]+3*v*u*u*P[2]+u**3*P[3]
def bezt(P,u):P=np.asarray(P,float);v=1-u;return 3*v*v*(P[1]-P[0])+6*v*u*(P[2]-P[1])+3*u*u*(P[3]-P[2])
def sandarm(a,b,curve,grow,rad,n,hand,hs,ref=(0,0,1),gone=None,hdir=None):
    """an arm of sand: rings along a curve that grows, a hand at its end. grow(t): how much of the curve is out; gone(t): it crumbles from its foot"""
    def seg(i):
        def f(t):
            L=grow(t);g=gone(t) if gone else 0
            if L<.03:return None
            u=L*(i+.5)/n
            if u<g*L:return None
            P=curve(t);p=bez(P,u);d=bezt(P,u);ln=np.linalg.norm(d)*L/n;r=rad(u/max(L,1e-3))*min(1,L*2.2+.25)*(1-.0*g);return aim(d,ref),p,(r,ln*1.75,r)
        return f
    for i in range(n):prop('X_Seg%d'%(i%2),seg(i),a,b)
    def h(t):
        L=grow(t)
        if L<.05 or gone and gone(t)>=.97:return None
        P=curve(t);k=hs*min(1,.35+L*1.0);d=bezt(P,L);d=d/np.linalg.norm(d);d=hdir(t,d) if hdir else d;return aim(d,(-d[1],d[0],0) if hdir else ref),bez(P,L),(k,k,k)
    prop(hand,h,a,b)
def plate(t0,t1,c,n,s=1.15,brk=None):
    """a plate of sand that comes between him and a blow, gone as fast"""
    n=np.array(n,float);c=np.array(c,float)
    def f(t):
        if not t0-.07<=t<(brk or t1):return None
        k=back((t-t0+.07)/.09)*(1-EZ['in'](cl((t-t1+.12)/.12)) if brk is None else 1);j=math.exp(-max(0,t-t0)*16)*.10 if t>t0 else 0
        return aim((0,1,0) if abs(n[1])<.9 else (1,0,0),n),c-n*j,(s*k,s*k,s*k)
    prop('X_Plate',f,t0-.08,(brk or t1)+.01)
CHUNKS=[]                                                                 # sand that breaks: (time, place, push, size of the cloud, how many)
# ================================================================= A 0.00 ten of him, ten kunai
LA=((-3.2,1.5,.7),(-22,9.0,-.3),62)
def onscreen(eye,at,fov,sx,sy,d):e,R,f=camera(eye,at,fov);k=math.tan(math.radians(f)/2);return e+R@np.array([sx*k*9/16,sy*k,-1.])*d
W_=[(.02,.16,11.5),(-.60,.34,14.5),(.62,.40,14.5),(-.30,.72,18),(.34,.76,18.5),(-.80,-.02,20),(.80,.02,20),(-.02,.96,25),(-.74,.86,26),(.76,.90,26)]
WIND=dict(Waist=(10,-34,0),Neck=(0,30,0),Right=(168,0,30),RightElbow=(78,0,0),Left=(74,0,-20),LeftElbow=(16,0,0),RightHip=(-10,0,12),RightKnee=(-84,0,0),LeftHip=(74,0,-12),LeftKnee=(-96,0,0))
RELS=dict(Waist=(-26,34,0),Neck=(16,-28,0),Right=(84,0,-6),RightElbow=(8,0,0),Left=(-34,0,-46),LeftElbow=(44,0,0),RightHip=(-34,0,10),RightKnee=(-50,0,0),LeftHip=(58,0,-12),LeftKnee=(-70,0,0))
mirp=lambda d:{(k.replace('Right','@').replace('Left','Right').replace('@','Left')):(v[0],-v[1],-v[2]) for k,v in d.items()}
r_=random.Random(3);THROW=[.46,.50,.53,.57,.60,.63,.66,.69,.72,.75];TEN=[]
for i,(sx,sy,d) in enumerate(W_):
    p=onscreen(*LA,sx,sy,d);c=Clone(0,1.30,p[0],p[2],RT,air=True);m=i%2==1;c.pose(0,mirp(WIND) if m else WIND,bl=0,ik=0);c.pose(THROW[i]-.07,mirp(RELS) if m else RELS,bl=.10,ik=0)
    f0=RT-sx*16+r_.uniform(-8,8);rl=r_.uniform(-14,14)+(-10 if m else 10);v=np.array([4.2,2.4,-p[2]*.12]);pt=-r_.uniform(0,12)
    c.a.path(-1,9,lambda t,p=p,v=v,f0=f0,rl=rl,pt=pt:dict(x=p[0]+v[0]*(t-.45),y=p[1]-3+v[1]*(t-.45)-5.2*(t-.45)**2*(1 if t>.45 else .8),z=p[2]+v[2]*(t-.45),face=f0,rol=rl*(1-.4*t),pit=pt-14*sm3(t,.35,.8)));TEN.append((c,'Left' if m else 'Right'))
KS=1.7
def knifeR(d,roll=0):return aim(d)@qmat(qrot(90,0,0))@qmat(qrot(0,0,roll))     # the kunai's point is its -Z
def flying(i):
    c,sd=TEN[i];T=THROW[i];hi=7 if sd=='Right' else 8
    def f(t):
        if t<T:R,p=c.parts(t)[hi];return R@qmat(qrot(18,0,0)),p+R@np.array([0,-.1,-.7]),(KS,)*3
        q=onscreen(*LA,W_[i][0]*(.50 if i else .9)+(.12 if i==0 else 0),W_[i][1]*.35-.10+(-.12 if i==0 else 0),1.0) if True else 0
        R,p0=c.parts(T)[hi];w=(t-T)/.42
        if w>1:return None
        d=np.array(q)-p0;return knifeR(d,t*900),p0+d*w,(KS,)*3
    return f
for i in range(10):prop('X_Kunai',flying(i),0,1.3)
# ================================================================= B 1.30 the sand gets up by itself: nine stop in it, one goes over
CROSS_=None
def fold(o=0.):
    a,_=reach(np.array((-.52,.10,-.86)),'Right',(56,-34,-6,96));b,_=reach(np.array((.52,-.08,-.98)),'Left',(50,34,6,96));return dict(Waist=(3,0,0),Neck=(-3,0,0),Right=a[:3],RightElbow=(a[3],0,0),Left=b[:3],LeftElbow=(b[3],0,0),RightHip=(4,0,8),LeftHip=(4,0,-8),RightKnee=(-6,0,0),LeftKnee=(-6,0,0))
CROSS=fold();POST=np.array([9.6,0,4.3]);WX=-3.5;B0=1.3
foe.at(-1,x=0,y=0,z=0,face=LT);foe.pose(-1,CROSS,bl=0);foe.stand(-1,(-.72,.08),(.72,-.08))
for i in range(12):foe.add(-.6+i*1.1,.5+i*1.1,dict(Waist=(2.2,0,0),Neck=(-1.4,0,0)),.5,.5)
UPW=(B0+.12,B0+.32);DNW=B0+1.62
def wall(t):
    if not UPW[0]-.02<t<DNW+.34:return None
    k=back((t-UPW[0])/(UPW[1]-UPW[0]))-EZ['in'](cl((t-DNW)/.32));j=sum(.07*math.exp(-(t-x)*22) for x in STOP if t>=x)
    return yawR(90),np.array([WX+j,3.3*(min(k,1.12)-1)-.05,0]),(1.,1.,1.)
STOP=[B0+.46+.075*i for i in range(9)];PASS=B0+1.24;TGT=[(0.75, 0.05), (2.45, -1.3), (1.6, 1.3), (2.65, 0.25), (0.7, -1.4), (1.75, -0.2), (1.6, -1.55), (0.6, 1.2), (2.4, 1.4)]
prop('X_Wall',wall,B0,DNW+.4)
def stuck(i):
    y,z=TGT[i];T=STOP[i];e=np.array([WX-.52+.10*(z/2.6)**2,y,z]);d=np.array([1.,-.10-.05*(y-1.6),-z*.05]);d/=np.linalg.norm(d)
    def f(t):
        if t<T-.22:return None
        if t<T:return knifeR(d,(t-T)*900),e-d*((T-t)*52+.5),(KS,)*3
        w=wall(t);dx=0 if w is None else w[1][0]-WX;fall=cl((t-DNW)/.34);s=.6*math.exp(-(t-T)*12)*math.sin((t-T)*70)
        if w is None:fall=1
        y_=max(.14,e[1]-(e[1]-.1)*fall**2);return knifeR(d+np.array([0,.12*s-.5*fall,0])),np.array([e[0]+dx-d[0]*.5-.5*fall,y_,z]),(KS,)*3
    return f
for i in range(9):prop('X_Kunai',stuck(i),B0,DNW+.6)
TK=np.array([POST[0]-.42,6.85,POST[2]-.05]);TD=TK-np.array([-15,4.9,.1]);TD/=np.linalg.norm(TD)
def tenth(t):                                                            # over the sand, past his ear, into the post behind him
    a=np.array([-15,4.0,.9]);b=np.array([0,5.75,1.45]);T1=PASS+.17
    if t<PASS-.26:return None
    if t<PASS:w=(t-PASS+.26)/.26;p=a+(b-a)*w;d=b-a
    elif t<T1:w=(t-PASS)/(T1-PASS);p=b+(TK-b)*w;d=TK-b
    else:d=TK-b;d/=np.linalg.norm(d);s=.10*math.exp(-(t-T1)*9)*math.sin((t-T1)*64);return knifeR(d+np.array([0,s,0])),TK-d*.45,(KS,)*3
    return knifeR(d,t*700),p,(KS,)*3
def tag10(t):                                                            # the paper tied to it
    q=tenth(t)
    if q is None:return None
    R,p,_=q;fl=t<PASS+.17;b=p+R@np.array([0,0,.95]);d=R@np.array([0,0,1.]);w=(d+np.array([0,-.25,0]) if fl else np.array([-.25+.10*math.sin(t*5),-1.,.10*math.sin(t*3.7)]));w/=np.linalg.norm(w);return aim(-w,(-1,0,.35)),b+w*.62,(.72,.72,.72)
SEEN10=((B0,4.0),(29.0,33.0));[prop('X_Kunai',tenth,a,b) for a,b in SEEN10];[prop('PAPER',tag10,a,b) for a,b in SEEN10];[prop('X_Post',lambda t:(yawR(20),POST+np.array([0,0,0]),(1,1,1)),a,b) for a,b in((B0,9.0),(29.0,33.0))]
foe.add(PASS-.04,PASS+.62,dict(Neck=(2,16,-9)),.07,.25)                      # it passes: he does not even blink
DUST+=[(UPW[0]+.04,(WX,.2,z),1.0,5) for z in(-2.4,0,2.4)]+[(DNW+.2,(WX,.2,z),1.3,6) for z in(-2.2,0,2.2)]
# ================================================================= C 4.00 they come from everywhere: his arms stay crossed
C0=4.0;foe.go(3.5,3.6,'io',face=LT+60)
def rod(t0,t1,x,z,top,s=.62,dx=0):                                         # a fist of sand out of the ground
    P=lambda t:[(x,-1.2,z),(x,top*.35,z),(x+dx*.6,top*.75,z),(x+dx,top,z)];g=lambda t:EZ['out'](cl((t-t0+.06)/.13))*(1-EZ['in'](cl((t-t1)/.18)));sandarm(t0-.1,t1+.2,P,g,lambda u:s*(1.15-.35*u),5,'X_HandF',s*1.15)
c1=Clone(C0-.1,9,-11.0,.1,RT);c1.clip(C0-.1,'Copycat.Sprint',sp=1.4,bl=0,ik=0).go(C0-.1,C0+.26,'lin',x=-3.6).clip(C0+.22,'Copycat.Light1',sp=1,bl=.06).go(C0+.26,C0+.35,'out',x=-2.95);c1.hand(C0+.27,C0+.50,'Right',lambda t:np.array([-1.98,4.45,.1]),up=.07,dn=.06)
plate(C0+.34,C0+.62,(-1.68,4.45,.1),(-1,0,.12));HITS.append((C0+.34,(-1.8,4.4,.3),.8));K1=C0+.52;rod(K1,K1+.26,-3.0,.05,4.2,.60,.25);c1.go(K1-.02,K1+.12,'out',y=2.6);c1.pose(K1-.02,dict(Waist=(24,0,0),Neck=(-30,0,0),Right=(120,0,40),Left=(120,0,-40),RightHip=(30,0,10),LeftHip=(20,0,-10),RightKnee=(-40,0,0),LeftKnee=(-30,0,0)),bl=.06,ik=0);dies(c1,K1+.10)
c2=Clone(C0+.42,9,11.5,.0,LT,air=True);c2.clip(C0+.42,'Lion.FlyingKick',at=.10,sp=.25,bl=0,ik=0);T2=C0+.88
def c2p(t):T=t+C0+.42;w=cl((T-C0-.42)/(T2-C0-.42));return dict(x=11.5-8.6*w,y=2.0+4*1.3*w*(1-w)-.9*w,z=.0,face=LT,pit=-6)
c2.a.paths[:]=[(-1,9,c2p)];plate(T2,T2+.22,(1.72,3.5,.0),(1,0,.12));HITS.append((T2,(1.85,3.5,.2),.8));K2=T2+.20
def slap(t):                                                             # a hand comes down flat on the second one
    if not K2-.20<t<K2+.40:return None
    y=10.5-9.6*EZ['in'](cl((t-K2+.20)/.20))-2.6*EZ['in'](cl((t-K2-.16)/.24));return aim((-1,-.12,0),(0,-1,0)),np.array([4.5,y,.1]),(1.25,)*3
prop('X_HandO',slap,K2-.2,K2+.4);dies(c2,K2+.01,1.6);DUST.append((K2+.01,(3.2,.2,.2),1.5,9))
TR=C0+1.62;c3=Clone(C0+1.0,9,-12.6,-.1,RT);c3.clip(C0+1.0,'Copycat.Sprint',at=.1,sp=1.45,bl=0,ik=0).go(C0+1.0,TR-.10,'lin',x=-3.7).clip(TR-.13,'Copycat.Light3',bl=.06).go(TR-.10,TR,'out',x=-2.95);c3.hand(TR-.07,9,'Right',lambda t:np.array([-1.98,4.3,.1]),up=.06,dn=.06)
c4=Clone(C0+1.05,9,12.4,.1,LT);c4.clip(C0+1.05,'Lion.Sprint',at=.1,sp=1.45,bl=0,ik=0).go(C0+1.05,TR-.10,'lin',x=3.7).clip(TR-.13,'Copycat.Light2',bl=.06).go(TR-.10,TR,'out',x=2.95);c4.hand(TR-.07,9,'Left',lambda t:np.array([1.98,4.0,.15]),up=.06,dn=.06)
c5=Clone(C0+1.15,9,-1.5,.0,RT,air=True);STOMP=dict(Waist=(-14,0,0),Neck=(-20,0,0),Right=(130,0,50),RightElbow=(20,0,0),Left=(130,0,-50),LeftElbow=(20,0,0),RightHip=(34,0,4),RightKnee=(-40,0,0),LeftHip=(70,0,-6),LeftKnee=(-96,0,0));c5.pose(C0+1.15,STOMP,bl=0,ik=0)
c5.a.paths[:]=[(-1,9,lambda t:(lambda w:dict(x=-1.6+1.5*w,y=13.0-7.35*w**1.5,z=0,face=RT+30,pit=0))(cl((t+C0+1.15-(C0+1.15))/(TR+.03-C0-1.15))))]
plate(TR,TR+.5,(-1.68,4.3,.1),(-1,0,.12));plate(TR,TR+.5,(1.68,4.0,.12),(1,0,.12));plate(TR+.03,TR+.5,(-.05,6.85,.05),(0,1,.0),1.25);HITS+=[(TR,(-1.8,4.3,.3),.9),(TR+.03,(1.8,4.1,.3),.9)]
SPK=TR+.42
def spike(i):
    a=i/11*2*math.pi+.2;d=np.array([math.cos(a),0,math.sin(a)*.8]);d/=np.linalg.norm(d);L=3.7 if i%2 else 4.7
    def f(t):
        if not SPK-.05<t<SPK+.5:return None
        k=back((t-SPK+.05)/.09)*(1-EZ['in'](cl((t-SPK-.24)/.22)));return aim(d*.85+np.array([0,.62,0])),d*1.35+np.array([0,-.3,0]),(.62,L*max(.02,k),.62)
    return f
for i in range(11):prop('X_Spike',spike(i),SPK-.05,SPK+.5)
for c in(c3,c4,c5):dies(c,SPK+.02,1.7)
DUST+=[(SPK,(0,.2,0),2.0,12)]
# ================================================================= D 7.00 one hand opens
D0=7.0;foe.go(6.5,6.6,'io',face=LT);OPENR=u(CROSS,dict(Waist=(-2,22,0),Neck=(0,-18,0),Right=(84,-4,8),RightElbow=(6,0,0)));foe.pose(D0+.10,OPENR,bl=.20);FIRE6=D0+.58;foe.add(FIRE6-.04,FIRE6+.4,dict(Right=(8,0,0),Waist=(-7,6,0)),.05,.2)
BL6=[(-1.9,7.5),(1.9,7.5),(-2.6,5.4),(2.6,5.4),(-2.2,3.1),(2.2,3.1)]
def blade6(i):
    z,y=BL6[i];T=FIRE6+.03*i
    def f(t):
        if t<D0+.08+.03*i or t>T+.30:return None
        k=back((t-D0-.08-.03*i)/.16);w=max(0,t-T);p=np.array([-.8,y-1.5*(1-k)*0+.12*math.sin(t*9+i),z]);q=p+np.array([-52*w,-3.*w*(y-3)*.4,z*1.5*w]);return aim((0,1,0),(-1,0,0))@qmat(qrot(0,0,t*1100+i*40)),q,(.62*max(.05,k),)*3
    return f
for i in range(6):prop('X_Star',blade6(i),D0,FIRE6+.55)
# ================================================================= E 8.00 he runs through them
E0=8.0;VX=17.5;X0=-37.0;me.at(7.6,x=X0-VX*.4,y=0,z=0,face=RT,pit=0);me.clip(7.6,'Copycat.Sprint',at=.1,sp=1.55,bl=0,ik=0);me.go(7.6,E0+1.45,'lin',x=X0+VX*1.45)
def runx(t):return X0+VX*(t-E0)
me.go(E0+.14,E0+.26,'out',rol=-24,z=-1.0);me.go(E0+.34,E0+.50,'io',rol=26,z=1.0);me.go(E0+.60,E0+.72,'io',rol=0,z=0)
SLID=dict(Waist=(24,0,0),Neck=(-30,0,0),Right=(-30,0,60),RightElbow=(20,0,0),Left=(20,0,-60),LeftElbow=(30,0,0),RightHip=(84,0,8),RightKnee=(-14,0,0),LeftHip=(60,0,-14),LeftKnee=(-110,0,0))
me.pose(E0+.64,SLID,bl=.09,ik=0);me.go(E0+.62,E0+.70,'out',y=-1.75,pit=24);me.go(E0+.92,E0+1.0,'io',y=0,pit=0);me.clip(E0+.92,'Copycat.Jump.Leap',at=.05,sp=.9,bl=.08,ik=0);me.hop(E0+.98,E0+1.46,3.2);me.go(E0+1.0,E0+1.40,'lin',tw=0,rol=-360);me.at(E0+1.41,rol=0)
MISS=[(E0+.20,1.25,4.6),(E0+.42,-1.35,4.6),(E0+.70,.25,5.6),(E0+.80,-.6,5.9),(E0+1.10,.6,1.5),(E0+1.22,-.7,1.9)]
def star(i):
    T,z,y=MISS[i]
    def f(t):
        w=t-T
        if not -.30<w<.24:return None
        return aim((0,1,0),(-1,0,0))@qmat(qrot(0,0,t*1100+i*40)),np.array([runx(T)-46*w,y+.6*w,z*(1+.4*w)]),(.70,)*3
    return f
for i in range(6):prop('X_Star',star(i),E0-.1,E0+1.6)
# ================================================================= F 10.00 hand to hand: once, twice, three times the sand
F0=10.0;foe.at(9.6,x=0,y=0,z=0,face=LT+24);foe.pose(9.6,CROSS,bl=0);J1,J2,J3,J4=F0+.32,F0+.66,F0+1.12,F0+1.62;REL=F0+2.36
FM=RT-18;me.at(9.6,x=-13.4,y=0,z=.15,face=FM,pit=0,rol=0);me.clip(9.6,'Copycat.Sprint',at=.1,sp=1.55,bl=0,ik=0);me.go(9.6,J1-.10,'lin',x=-5.8);me.clip(J1-.12,'Copycat.Light1',bl=.06);me.go(J1-.10,J1,'out',x=-4.85)
PX=-1.80;me.hand(J1-.07,J1+.12,'Left',lambda t:np.array([PX-.32,4.75,.15]),up=.06,dn=.09)
me.clip(J2-.16,'Copycat.Light2',bl=.09);me.go(J2-.14,J2,'io',x=-4.70,y=-.5);me.hand(J2-.08,J2+.12,'Right',lambda t:np.array([PX-.32,3.05,.3]),up=.07,dn=.09)
SPIN=dict(Waist=(16,-30,0),Neck=(-6,34,0),Right=(20,0,50),RightElbow=(60,0,0),Left=(50,0,-50),LeftElbow=(70,0,0),RightHip=(96,0,34),RightKnee=(-14,0,0),LeftHip=(-4,0,-10),LeftKnee=(-16,0,0))
PRE=dict(Waist=(-10,60,0),Neck=(4,-50,0),Right=(40,0,20),RightElbow=(90,0,0),Left=(50,0,-30),LeftElbow=(90,0,0),RightHip=(30,0,14),RightKnee=(-80,0,0),LeftHip=(10,0,-8),LeftKnee=(-30,0,0))
me.pose(J3-.30,PRE,bl=.12);me.go(J3-.30,J3-.04,'io',face=FM-360,x=-3.95,y=.85);me.pose(J3-.09,SPIN,bl=.08,ik=0);me.at(J3+.2,face=FM);me.go(J3+.10,J3+.26,'in',y=0)
def kick3(t,P,f):return (PX-.40,4.95,.15),RT,78
me.foot(J3-.10,J3+.14,'Right',kick3,up=.07,dn=.12)
JAB=dict(Waist=(-8,36,0),Neck=(6,-32,0),Right=(90,20,0),RightElbow=(6,0,0),Left=(20,0,-30),LeftElbow=(110,0,0),RightHip=(-34,0,8),RightKnee=(-14,0,0),LeftHip=(56,0,-8),LeftKnee=(-58,0,0));PREJ=dict(Waist=(0,-40,0),Neck=(0,36,0),Right=(-40,0,26),RightElbow=(120,0,0),Left=(70,0,-10),LeftElbow=(50,0,0),RightHip=(-20,0,10),RightKnee=(-34,0,0),LeftHip=(44,0,-8),LeftKnee=(-56,0,0))
me.pose(J4-.32,PREJ,bl=.14);me.go(J4-.30,J4-.10,'io',y=-.25,x=-3.9);me.pose(J4-.07,JAB,bl=.07);me.go(J4-.09,J4,'out',x=-3.28)
def fist4(t):k=.035*math.sin(t*77)*(J4<t<REL);return np.array([-1.52-.10*sm3(t,J4+.1,REL-.1),4.85+k,.12+k])
me.hand(J4-.08,REL+.02,'Right',fist4,up=.06,dn=.05)
plate(J1,J1+.24,(PX,4.75,.15),(-1,0,.15));plate(J2,J2+.24,(PX,3.05,.3),(-1,-.1,.2));plate(J3,J3,(PX,4.95,.15),(-1,.1,.15),1.3,brk=J3+.012);CHUNKS.append((J3+.01,(PX,4.95,.15),(5.5,1.5,1.5),1.0,14))
HITS+=[(J1,(PX-.25,4.75,.4),1.0),(J2,(PX-.25,3.05,.55),1.0),(J3,(PX-.25,4.95,.4),1.4),(J4,(-1.4,4.85,.5),1.2)]
CATCH=dict(Waist=(-4,24,0),Neck=(4,-20,0),Right=(86,20,0),RightElbow=(40,0,0),Left=(30,0,-20),LeftElbow=(70,0,0),RightHip=(-22,0,10),RightKnee=(-16,0,0),LeftHip=(28,0,-10),LeftKnee=(-34,0,0))
foe.pose(J4-.09,CATCH,bl=.08);foe.go(J4-.03,J4+.06,'out',x=.18,y=-.12);foe.hand(J4-.10,REL+.06,'Right',lambda t:fist4(t)+np.array([.44,.0,.02]),up=.08,dn=.08)
PALM=dict(Waist=(-8,-26,0),Neck=(4,22,0),Right=(20,0,30),RightElbow=(70,0,0),Left=(78,0,0),LeftElbow=(8,0,0),RightHip=(24,0,10),RightKnee=(-30,0,0),LeftHip=(-26,0,-10),LeftKnee=(-16,0,0))
foe.pose(REL-.06,PALM,bl=.10);HG=REL+.05
P5=lambda t:[(-.4,-1.4,.2),(-1.1,.6,.2),(-1.9,1.9,.2),(-3.4,3.35,.2)];sandarm(REL-.1,REL+.7,P5,lambda t:EZ['out'](cl((t-REL+.05)/.10))*(1-EZ['in'](cl((t-REL-.34)/.24))),lambda u:.95-.25*u,6,'X_HandF',.95);HITS.append((HG,(-3.1,3.4,.7),1.9))
FOLD=dict(Waist=(-46,0,0),Neck=(26,0,10),Right=(70,0,26),RightElbow=(14,0,0),Left=(66,0,-30),LeftElbow=(18,0,0),RightHip=(62,0,8),RightKnee=(-24,0,0),LeftHip=(74,0,-10),LeftKnee=(-18,0,0))
me.pose(HG,FOLD,bl=.05,ik=0);me.go(HG,HG+.05,'out',x=-4.0,y=.4);me.go(HG+.05,HG+.75,'lin',x=-22);me.go(HG+.05,HG+.36,'out',y=3.0)
me.go(HG,HG+.1,'out',face=RT);DUST+=[(HG,(-2.2,.2,.2),1.5,8),(J1-.1,(-3,.2,.2),.7,4)]
# ================================================================= G 13.00 thrown far: he lands, slides, looks up
G0=13.0;SKID=dict(Waist=(-30,10,0),Neck=(34,-8,0),Right=(40,0,24),RightElbow=(20,0,0),Left=(-50,0,-44),LeftElbow=(40,0,0),RightHip=(84,0,22),RightKnee=(-112,0,0),LeftHip=(-46,0,-16),LeftKnee=(-30,0,0));FALL=dict(Waist=(-8,0,0),Neck=(8,0,0),Right=(60,0,64),RightElbow=(30,0,0),Left=(60,0,-64),LeftElbow=(30,0,0),RightHip=(64,0,10),RightKnee=(-84,0,0),LeftHip=(24,0,-10),LeftKnee=(-60,0,0))
LX=-23.0;me.at(12.8,x=-13,y=5.6,z=.1,face=RT,pit=0);me.pose(12.8,FALL,bl=0,ik=0);me.go(12.8,G0+.18,'in',y=0);me.go(12.8,G0+.18,'lin',x=-17.6);me.pose(G0+.14,SKID,bl=.07);me.go(G0+.16,G0+.24,'out',y=-1.15);me.go(G0+.18,G0+.72,'out',x=LX);me.stand(12.8,(-.8,1.0),(.8,-.9))
me.hand(G0+.16,G0+.86,'Right',lambda t:np.array([me.ch('x',t)+1.25,.42,1.05]),up=.06,dn=.16);me.pose(G0+.80,u(SKID,dict(Waist=(-8,6,0),Neck=(-16,-4,0),Right=(24,0,20),RightElbow=(40,0,0))),bl=.18);me.go(G0+.76,G0+.95,'io',y=-.8)
DUST+=[(G0+.18,(-18.0,.1,.2),1.1,7)]+[(G0+.24+.07*i,(-19-.8*i,.05,1.25*(-1)**i),.55,4) for i in range(5)]
# ================================================================= H 15.00 higher than the houses
H0=15.0;foe.at(14.6,x=0,y=0,z=0,face=LT);RISE0=u(CROSS,dict(Waist=(-14,0,0),Neck=(10,0,0),Right=(10,0,30),RightElbow=(40,0,0),Left=(10,0,-30),LeftElbow=(40,0,0),RightHip=(20,0,14),RightKnee=(-36,0,0),LeftHip=(20,0,-14),LeftKnee=(-36,0,0)));RISE1=dict(Waist=(12,0,0),Neck=(-10,0,0),Right=(150,0,34),RightElbow=(26,0,0),Left=(150,0,-34),LeftElbow=(26,0,0),RightHip=(4,0,14),RightKnee=(-10,0,0),LeftHip=(4,0,-14),LeftKnee=(-10,0,0))
foe.pose(14.6,RISE0,bl=0);foe.stand(14.6,(-.95,.05),(.95,-.05));foe.pose(H0+.12,RISE1,bl=.55);foe.go(14.6,14.61,'lin',y=-.35);foe.go(H0+.1,H0+.6,'io',y=0)
def giant(t):
    if t<16.6:w=EZ['io'](cl((t-H0-.05)/1.0));s=.4*math.sin(t*3);return [(10,-3,0),(13.0,5,0),(12.5+s,11*w+2,0),(9.0+s,16.0*w+1,.0)]
    w=EZ['in3'](cl((t-I0-.02)/(SLAM-I0-.02)));A_=np.array([(10,-3,0),(13.0,8,0),(11.0,17,0),(5.0,21,0)],float);B_=np.array([(9.5,-3,0),(9,21,0),(-6.5,11.0,0),(-16.5,3.0,0)],float);k=math.exp(-max(0,t-SLAM)*9)*.5*math.sin(max(0,t-SLAM)*40) if t>SLAM else 0
    return A_+(B_-A_)*w+np.array([(0,0,0),(0,0,0),(0,k,0),(0,k*.4,0)])
I0=17.0;SLAM=I0+.40;TOPL=J0_=19.0
sandarm(H0-.1,16.4,giant,lambda t:.10+.90*EZ['out'](cl((t-H0+.05)/1.05)),lambda u:3.1-1.1*u,24,'X_HandO',4.1,hdir=lambda t,d:np.array([-.12,.99,0]))
def crumble(t):return 0
FLAT=lambda t,d:(lambda q:q/np.linalg.norm(q))(d*(1-sm3(t,SLAM-.16,SLAM))+np.array([-1,-.06,0])*sm3(t,SLAM-.16,SLAM))
sandarm(I0-.1,20.6,giant,lambda t:1.,lambda u:2.6-.8*u,26,'X_HandO',3.4,hdir=FLAT)
DUST+=[(H0+.05,(9.5,.3,z),2.4,8) for z in(-2.5,2.5)]
# ================================================================= I 17.00 it comes down: he is not there any more, he is on it
foe.at(16.7,x=0,y=0,z=0,face=LT);foe.pose(16.7,RISE1,bl=0);foe.pose(SLAM-.10,dict(Waist=(-26,0,0),Neck=(20,0,0),Right=(60,0,16),RightElbow=(10,0,0),Left=(60,0,-16),LeftElbow=(10,0,0),RightHip=(40,0,12),RightKnee=(-50,0,0),LeftHip=(-10,0,-12),LeftKnee=(-20,0,0)),bl=.12)
def onarm(u_,t):P=giant(t);d=bezt(P,u_);d/=np.linalg.norm(d);n=np.array([-d[1],d[0],0]);n=n if n[1]>0 else -n;return bez(P,u_)+n*(2.6-.8*u_)*.92,-d,n
me.at(16.7,x=-21.5,y=-.8,z=.1,face=RT,pit=0);me.pose(16.7,u(SKID,dict(Waist=(-8,6,0),Neck=(-16,-4,0))),bl=0);JMP=SLAM-.14;ONA=SLAM+.42;U1,U0_=.80,.40
def meI(t):
    if t<JMP:return None
    p1,_,_=onarm(U1,99.);w=cl((t-JMP)/(ONA-JMP));a=np.array([-21.5,0,.1]);y=a[1]+(p1[1]-a[1])*w+4*5.2*w*(1-w);return dict(x=a[0]+(p1[0]-a[0])*w,y=y,z=.1*(1-w),face=RT,pit=360*EZ['io'](cl((w-.12)/.72)))
me.paths.append((JMP,18.5,meI));me.pose(JMP-.02,dict(Waist=(-30,0,0),Neck=(10,0,0),Right=(110,0,30),RightElbow=(60,0,0),Left=(110,0,-30),LeftElbow=(60,0,0),RightHip=(110,0,8),RightKnee=(-124,0,0),LeftHip=(104,0,-8),LeftKnee=(-120,0,0)),bl=.10,ik=0);me.clip(ONA-.06,'Copycat.Sprint',at=.1,sp=1.5,bl=.08,ik=0)
DUST+=[(SLAM,(-20,.3,z),2.8,10) for z in(-4.5,0,4.5)]+[(SLAM+.03,(-27,.3,z),2.2,7) for z in(-2,2)];CHUNKS.append((SLAM+.01,(-20.5,1.2,0),(9,10,6),2.6,26))
# ================================================================= J 19.00 up the arm
J0=19.0;RUN=1.05
def meJ(t):
    w=(t-J0+.3)/(RUN+.3);p,d,n=onarm(U1+(U0_-U1)*w,99.);return dict(x=p[0],y=p[1],z=0,face=RT,pit=math.degrees(math.atan2(d[1],d[0])))
me.at(18.6,x=-16,y=5,face=RT,pit=0);me.clip(18.6,'Copycat.Sprint',at=.1,sp=1.6,bl=0,ik=0);me.paths.append((18.6,J0+RUN+.2,meJ))
for i in range(5):CHUNKS.append((J0+.12+.19*i,tuple(onarm(U1+(U0_-U1)*((.12+.19*i+.05)/(RUN+.3)),99.)[0]+np.array([-.5,-.2,0])),(-3,3,3),1.0,8))
# ================================================================= K 21.00 he drops on him: two hands close
K0=21.0;CLAP=K0+.60;KA=np.array([-6.5,11.0,0]);KB=np.array([-1.6,8.2,0]);DIVE=dict(Waist=(-6,-36,0),Neck=(-14,30,0),Right=(-30,0,40),RightElbow=(110,0,0),Left=(84,0,-10),LeftElbow=(20,0,0),RightHip=(-20,0,10),RightKnee=(-70,0,0),LeftHip=(76,0,-10),LeftKnee=(-94,0,0))
c6=Clone(K0-.1,9,0,0,RT,air=True);c6.pose(K0-.1,DIVE,bl=0,ik=0);c6.a.paths[:]=[(-1,9,lambda t:(lambda w:dict(x=KA[0]+(KB[0]-KA[0])*w,y=KA[1]+(KB[1]-KA[1])*w+4*1.5*w*(1-w),z=0,face=RT,pit=-26*w))(cl((t-.1+.0)/(CLAP-K0))))]
foe.at(20.7,x=0,y=0,z=0,face=LT);foe.pose(20.7,RISE0,bl=0);foe.pose(CLAP-.10,dict(Waist=(6,0,0),Neck=(-22,0,0),Right=(96,-40,0),RightElbow=(20,0,0),Left=(96,40,0),LeftElbow=(20,0,0),RightHip=(6,0,12),RightKnee=(-14,0,0),LeftHip=(6,0,-12),LeftKnee=(-14,0,0)),bl=.12)
for sg in(-1,1):
    def cur(t,sg=sg):
        w=EZ['in'](cl((t-CLAP+.22)/.22));o=1-w;z=sg*(1.05+7.5*o);return [(1.5,-3,sg*9),(-1.5,5,sg*13),(-3.5,11,sg*(9.5*o+4.2)),(-1.7,11.8,z)]
    P0=(lambda t,c=cur:c(t))
    def ref(t,sg=sg):return (0,0,-sg)
    n=13
    def seg(i,c=cur):
        def f(t):
            g=EZ['out'](cl((t-K0+.05)/.32))
            if g<.05:return None
            u_=g*(i+.5)/n;P=c(t);d=bezt(P,u_);r=1.35-.35*(i/n);return aim(d,(1,0,0)),bez(P,u_),(r,np.linalg.norm(d)*g/n*1.75,r)
        return f
    for i in range(n):prop('X_Seg%d'%(i%2),seg(i),K0-.05,K0+1.6)
    def hnd(t,c=cur,sg=sg):
        g=EZ['out'](cl((t-K0+.05)/.32))
        if g<.05:return None
        P=c(t);p=bez(P,g);j=.10*math.exp(-(t-CLAP)*8)*math.sin((t-CLAP)*60) if t>CLAP else 0;return aim((-.35,-1,0),(0,0,-sg)),p+np.array([.1,j,0]),(2.0,)*3
    prop('X_HandO',hnd,K0-.05,K0+1.6)
dies(c6,CLAP+.03,1.6);HITS.append((CLAP,(-1.6,8.2,1.6),1.8))
# ================================================================= M 24.00 the real one was never there: far away, chakra, one sign
M0=24.0;MX=-42.0;AURA=M0+.14;SIG=M0+.52
def seal(r,l,**k):
    a,_=reach(np.array(r),'Right',(60,-30,-10,90));b,_=reach(np.array(l),'Left',(50,30,10,90));o=dict(Waist=(2,0,0),Neck=(2,0,0),RightHip=(8,0,7),LeftHip=(-6,0,-7),RightKnee=(-10,0,0),LeftKnee=(-6,0,0));o.update(Right=a[:3],RightElbow=(a[3],0,0),Left=b[:3],LeftElbow=(b[3],0,0));o.update(k);return o
SA=seal((.24,.30,-1.10),(-.24,.30,-1.10));SC=seal((.10,.62,-1.10),(-.12,.18,-1.10));LOWS=lambda s:u(s,dict(Waist=(-8,0,0),Neck=(6,0,0),RightHip=(26,0,18),LeftHip=(26,0,-18),RightKnee=(-46,0,0),LeftKnee=(-46,0,0)))
me.at(23.7,x=MX,y=-.45,z=0,face=RT,pit=0,rol=0);me.pose(23.7,LOWS(SA),bl=0);me.stand(23.7,(-.95,-.1),(.95,.1));me.pose(SIG-.05,LOWS(SC),bl=.06);me.add(SIG,M0+1.4,dict(Neck=(-6,0,0),Waist=(5,0,0)),.05,.1)
# ================================================================= N 26.00 from there, the fire; and he leaves it room
N0=26.0;INH=dict(Waist=(16,0,0),Neck=(12,0,0),Right=(60,-20,24),RightElbow=(116,0,0),Left=(-30,0,-34),LeftElbow=(40,0,0),RightHip=(16,0,8),RightKnee=(-30,0,0),LeftHip=(-14,0,-8),LeftKnee=(-20,0,0));BLOW=u(INH,dict(Waist=(-20,0,0),Neck=(8,0,0),Left=(-50,0,-40)))
FIRE0=N0+.28;OFF=FIRE0+.44;me.at(25.7,x=MX,y=0,z=.1,face=RT,pit=0);me.pose(25.7,mirp(SC),bl=0);me.pose(N0+.02,mirp(INH),bl=.12);me.go(N0,N0+.22,'io',pit=9);me.pose(FIRE0-.05,mirp(BLOW),bl=.07);me.go(FIRE0-.06,FIRE0+.04,'out',pit=-8,y=-.45);me.stand(25.7,(-.7,-.75),(.7,.75))
me.hand(N0+.04,OFF+.06,'Left',lambda t:(lambda r:r[2][1]+r[2][0]@np.array([-.30,-.34,-1.22]))(me.bare(t)),pole=(.6,-.6,.2),up=.10,dn=.10);me.go(FIRE0+.04,OFF,'out',x=MX-1.5)
HOPB=dict(Waist=(-22,0,0),Neck=(20,0,0),Right=(70,0,50),RightElbow=(40,0,0),Left=(70,0,-50),LeftElbow=(40,0,0),RightHip=(70,0,10),RightKnee=(-92,0,0),LeftHip=(46,0,-10),LeftKnee=(-70,0,0))
me.pose(OFF,HOPB,bl=.12,ik=0);me.go(OFF,OFF+.06,'out',y=0,pit=6);me.hop(OFF+.02,OFF+.44,2.7);me.go(OFF+.02,OFF+.44,'lin',x=MX-6.4)
DUST+=[(FIRE0+.03,(MX-.6,.2,.4),1.0,6),(FIRE0+.22,(MX-1.6,.2,.4),.9,5),(OFF+.03,(MX-1.6,.2,.2),1.1,7)]
# ================================================================= O 28.00 all his sand in front of him
O0=28.0;FW=-6.0;UPF=O0+.02;CRASH=O0+.30
foe.at(27.7,x=0,y=0,z=0,face=LT);PUSH=dict(Waist=(-12,0,0),Neck=(10,0,0),Right=(88,-6,10),RightElbow=(12,0,0),Left=(88,6,-10),LeftElbow=(12,0,0),RightHip=(-30,0,12),RightKnee=(-20,0,0),LeftHip=(52,0,-10),LeftKnee=(-60,0,0))
foe.pose(27.7,RISE0,bl=0);foe.stand(27.7,(-.8,-.9),(.8,1.0));foe.pose(O0+.02,PUSH,bl=.12);foe.go(CRASH,CRASH+.12,'out',x=.5,y=-.35);foe.at(28.95,x=0)
def fwall(t):
    if not UPF-.05<t<BRKW:return None
    k=back((t-UPF)/.24);j=.12*math.exp(-(t-CRASH)*6)*math.sin((t-CRASH)*50) if t>CRASH else 0;return yawR(90),np.array([FW+j,9.2*(min(k,1.08)-1)-.1,0]),(2.35,2.75,1.7)
FBR=3.1
def fireball(t):
    """centre, size, how far it is spread on the wall"""
    if FIRE0<=t<N0+1.4:w=(t-FIRE0)/.95;m=me.parts(min(t,OFF))[2];x0=m[1]+m[0]@np.array([0,-.3,-1.2]);return x0+np.array([1.0+15*w**1.25,.25*w-.2,0]),.40+2.7*EZ['out'](cl(w*1.6)),0.
    if O0-.2<=t<CRASH:w=(t-O0+.2)/(CRASH-O0+.2);return np.array([-26+17.2*w,4.6,0]),FBR,0.
    if CRASH<=t<O0+1.2:w=cl((t-CRASH)/.5);return np.array([FW-2.3,4.6+.8*w,0]),FBR*(1-.25*w),5.0*EZ['out'](w)
    return None
CHARGED=29.0;Q0=32.0;BOOM=Q0+.04;BRKW=Q0+.26;prop('X_Wall',fwall,O0-.1,28.98);prop('X_Wall',fwall,31.9,BRKW)
# the close look at him: fire in front, and behind him...
foe.pose(CHARGED-.1,PUSH,bl=.01);[foe.add(CHARGED+.05*i,CHARGED+.05*i+.06,dict(Right=(2.4*(-1)**i,0,0),Left=(-2.*(-1)**i,0,0),Waist=(1.2*(-1)**i,0,0)),.02,.03) for i in range(22)]
HEAR=CHARGED+.98;foe.add(HEAR,30.0,dict(Neck=(-4,-26,0)),.12,.1)
# ================================================================= P 30.00 the tenth
P0=30.0;foe.at(29.95,x=0,y=0,z=0,face=LT,pit=0);foe.pose(29.95,PUSH,bl=0);TURN=P0+.34;foe.pose(TURN,u(PUSH,dict(Waist=(-4,-46,0),Neck=(0,-66,0),Left=(30,0,-20),LeftElbow=(50,0,0))),bl=.16);foe.go(TURN-.02,TURN+.2,'io',face=LT-52)
BURN=(CHARGED+.25,BOOM)                                                  # the paper burns from its foot up
# ================================================================= Q 32.00
foe.at(31.8,x=0,y=0,z=0,face=LT-52,pit=0);foe.pose(31.8,u(PUSH,dict(Waist=(-4,-46,0),Neck=(0,-66,0),Left=(30,0,-20),LeftElbow=(50,0,0))),bl=0);BLOWN=dict(Waist=(30,0,0),Neck=(-20,0,14),Right=(120,0,60),RightElbow=(20,0,0),Left=(110,0,-64),LeftElbow=(24,0,0),RightHip=(-20,0,14),RightKnee=(-40,0,0),LeftHip=(-34,0,-12),LeftKnee=(-20,0,0))
foe.pose(BOOM+.05,BLOWN,bl=.07,ik=0);foe.go(BOOM+.05,BOOM+.12,'out',y=1.4,face=LT);foe.go(BOOM+.05,BOOM+.90,'lin',x=-19.5);foe.go(BOOM+.05,BOOM+.8,'lin',pit=-52)
CHUNKS+=[(BRKW,(FW,y,z),(-11,3+y*.3,z*1.2),2.0,16) for y in(2,5.5) for z in(-2.6,2.6)]+[(BRKW,(FW,4.4,0),(-15,3,3),2.0,16)]
# ================================================================= R 34.00 his foot was waiting
R0=34.0;KX=-2.0;R1=R0+.40;foe.at(33.7,x=KX+13.5,y=1.2,z=0,face=LT,pit=-40);foe.pose(33.7,BLOWN,bl=0,ik=0);foe.go(33.7,R1,'lin',x=KX+1.55,y=.35,pit=-50)
me.at(33.7,x=KX-13,y=0,z=.1,face=RT,pit=0);me.clip(33.7,'Copycat.Sprint',at=.1,sp=1.55,bl=0,ik=0);me.go(33.7,R1-.12,'lin',x=KX-1.6)
UPK0=dict(Waist=(-30,0,0),Neck=(24,0,0),Right=(-40,0,40),RightElbow=(40,0,0),Left=(-30,0,-40),LeftElbow=(40,0,0),RightHip=(-40,0,6),RightKnee=(-70,0,0),LeftHip=(50,0,-8),LeftKnee=(-70,0,0));UPK=dict(Waist=(34,0,0),Neck=(-26,0,0),Right=(-30,0,50),RightElbow=(30,0,0),Left=(-20,0,-54),LeftElbow=(30,0,0),RightHip=(150,0,4),RightKnee=(-4,0,0),LeftHip=(-6,0,-8),LeftKnee=(-14,0,0))
me.pose(R1-.17,UPK0,bl=.09);me.go(R1-.14,R1-.05,'out',y=-.7,x=KX-1.05);me.pose(R1-.05,UPK,bl=.07);me.go(R1-.05,R1+.10,'out',y=.1)
me.foot(R1-.06,R1+.24,'Right',lambda t,P,f:((KX+.98-.55*sm3(t,R1,R1+.14),2.75+2.5*sm3(t,R1,R1+.14),0.1),RT,80),up=.06,dn=.10)
ARCH=dict(Waist=(38,0,0),Neck=(-44,0,0),Right=(150,0,50),RightElbow=(10,0,0),Left=(150,0,-50),LeftElbow=(10,0,0),RightHip=(-24,0,12),RightKnee=(-30,0,0),LeftHip=(-34,0,-12),LeftKnee=(-24,0,0))
foe.pose(R1,ARCH,bl=.05,ik=0);foe.go(R1,R1+.06,'out',y=1.3,pit=-10);foe.go(R1+.06,R1+.60,'lin',y=27,x=KX+1.4);foe.go(R1+.06,R1+.6,'lin',pit=60);HITS.append((R1,(KX+.9,3.5,.7),2.4));DUST+=[(R1-.1,(KX-1.2,.2,.2),1.2,7)]
me.go(R1+.24,R1+.34,'out',y=-.8);me.pose(R1+.22,u(FALL,dict(Waist=(-30,0,0))),bl=.10)
# ================================================================= S 36.00 above the roofs
S0_=36.0;SY=34.0;S1=S0_+.52;foe.at(35.7,x=.3,y=SY-3.2,z=0,face=LT,pit=74);LIMP=dict(Waist=(20,0,0),Neck=(-30,0,10),Right=(-34,0,40),RightElbow=(24,0,0),Left=(-24,0,-46),LeftElbow=(30,0,0),RightHip=(20,0,12),RightKnee=(-40,0,0),LeftHip=(4,0,-14),LeftKnee=(-20,0,0));foe.pose(35.7,LIMP,bl=0,ik=0);foe.go(35.7,S1,'out',y=SY)
foe.go(35.7,S1,'lin',pit=84)
me.at(35.7,x=-1.9,y=SY-6.5,z=.0,face=RT,pit=0);AXE0=dict(Waist=(26,0,0),Neck=(-34,0,0),Right=(-30,0,74),RightElbow=(20,0,0),Left=(-30,0,-74),LeftElbow=(20,0,0),RightHip=(134,0,2),RightKnee=(-4,0,0),LeftHip=(10,0,-8),LeftKnee=(-60,0,0));AXE1=dict(Waist=(-30,0,0),Neck=(20,0,0),Right=(-50,0,60),RightElbow=(20,0,0),Left=(-40,0,-60),LeftElbow=(20,0,0),RightHip=(40,0,2),RightKnee=(0,0,0),LeftHip=(-16,0,-8),LeftKnee=(-70,0,0))
me.pose(35.7,FALL,bl=0,ik=0);me.go(35.7,S1-.16,'out',y=SY+3.6,x=-1.7);me.go(S0_-.1,S0_+.30,'io',pit=360);me.at(S0_+.31,pit=0);me.pose(S0_+.22,AXE0,bl=.12,ik=0);me.pose(S1-.07,AXE1,bl=.07,ik=0);me.go(S1-.07,S1,'in',y=SY+2.6);HITS.append((S1,(-.2,SY+3.5,.5),2.6))
SLM=dict(Waist=(-50,0,0),Neck=(30,0,0),Right=(130,0,40),RightElbow=(10,0,0),Left=(130,0,-40),LeftElbow=(10,0,0),RightHip=(80,0,10),RightKnee=(-10,0,0),LeftHip=(90,0,-10),LeftKnee=(-14,0,0));foe.pose(S1,SLM,bl=.04,ik=0);foe.go(S1+.03,S1+.34,'in',y=SY-26)
# ================================================================= T 38.00 the street breaks
T0=38.0;DOWN=T0+.14;foe.at(37.8,x=0,y=22,z=0,face=LT,pit=84);foe.pose(37.8,SLM,bl=0,ik=0);foe.go(37.9,DOWN,'lin',y=-1.9);foe.clip(DOWN,'Sand.Down',bl=.06,ik=0);foe.at(DOWN,pit=0);foe.at(DOWN,y=-.15);foe.hop(DOWN+.02,DOWN+.40,1.6)
HITS.append((DOWN,(0,1.0,.8),3.2));DUST+=[(DOWN,(3.0*math.cos(a),.3,3.0*math.sin(a)),2.0,8) for a in np.linspace(0,5.2,6)];CHUNKS.append((DOWN,(0,.8,0),(8,12,8),2.0,26))
def slab(i):
    ring=i//11;a=(i%11)/11*2*math.pi+ring*.3;d=(3.5,5.6)[ring];o=np.array([math.cos(a),0,math.sin(a)]);L=(1.15,.95)[ring]*(.85+.3*((i*7)%5)/5)
    def f(t):
        if t<DOWN+.03*ring:return None
        k=EZ['out'](cl((t-DOWN-.03*ring)/.16));tilt=(40,24)[ring]*k;return aim(o*math.cos(math.radians(tilt))+np.array([0,math.sin(math.radians(tilt)),0]),-o*math.sin(math.radians(tilt))+np.array([0,math.cos(math.radians(tilt)),0])),o*d+np.array([0,(.55,.25)[ring]*k-.35,0]),(L,L,L)
    return f
for i in range(22):prop('X_Slab%d'%(i%3),slab(i),DOWN-.01,40.2)
me.at(37.8,x=-7.0,y=15,z=1.2,face=RT-20,pit=0);me.pose(37.8,FALL,bl=0,ik=0);LND=T0+.66;me.go(T0+.1,LND,'in',y=0);me.clip(LND-.03,'Lion.Parkour.LandHard',at=.04,sp=.95,bl=.07);me.go(LND,LND+.08,'out',y=-.1);DUST+=[(LND,(-7.0,.2,1.2),1.3,8)]
# ================================================================= U 41.00 one rank up; the last one
PROUD=dict(Waist=(4,0,0),Neck=(4,0,0),Right=(4,0,14),RightElbow=(20,0,0),Left=(-4,0,-14),LeftElbow=(20,0,0),RightHip=(2,0,6),LeftHip=(2,0,-6))
U0=41.0;me.at(40.6,x=-3.6,y=0,z=.6,face=LT,pit=0);me.pose(40.6,PROUD,bl=0);me.stand(40.6,(-.66,.12),(.66,-.12));foe.at(40.6,x=7.6,y=0,z=-1.8,face=LT+24,pit=0);foe.clip(40.6,'Sand.Down',bl=0,ik=0)
for i in range(5):me.add(40.8+i*.9,41.7+i*.9,dict(Waist=(2.4,0,0),Left=(-2,0,-1.2)),.45,.45)
GOT=U0+.62;HAND=np.array([-4.55,4.75,-1.05]);UPH=dict(Right=(74,0,30),RightElbow=(76,0,0))
me.pose(GOT-.16,u(PROUD,UPH),bl=.12);me.hand(GOT-.16,46,'Right',lambda t:HAND-np.array([0,.16*math.exp(-(t-GOT)*9)*(t>GOT),0]),up=.12,dn=.1)
def last(t):                                                             # the tenth comes back down: he takes it without a look
    if t<GOT:w=cl((GOT-t)/.45);return knifeR((0,-1,.01),t*1500*0)@qmat(qrot(0,0,0))@qmat(qrot(1080*w,0,0)),HAND+np.array([0,.75+15*w+2*w*w,0]),(KS,)*3
    p=me.parts(t)[7][1];return knifeR((.10,1,.06)),p+np.array([.0,.95,0]),(KS,)*3
prop('X_Kunai',last,U0+.1,46)
WAITT=U0+1.65;me.add(WAITT+.12,U0+4.6,dict(Neck=(3,-30,0)),.20,.2)
WAIT=[('tide',14.2,6.6,LT-6)];END=45.4
for a in(me,foe):a.walk(END);a.floor(END)
for c in CL_:c.fin()
for c,T,s in POPS:BURST.append((T,tuple(c.parts(T-.001)[1][1]+np.array([0,-.4,0])),s))
