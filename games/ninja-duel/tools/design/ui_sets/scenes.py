from lib import *
WOOD=(122,82,58);WOOD2=(94,64,50);PLA=(240,222,186);PLA2=(226,190,150);ROCH=(214,196,170)
TB=(74,104,140);TB2=(58,82,116);TR=(196,92,62);TR2=(160,68,50);TG=(84,128,116);TG2=(62,100,92)
SAND=(228,198,152)
def ground(c=SAND,x=60,z0=-30,z1=120,stones=True,seed=1):
    solid('ground',[bx((-x,-.5,z0),(x,0,z1),c,.01)],0)
    q=np.random.RandomState(seed);L=[]
    if stones:
        for i in range(90):
            a,b=q.uniform(-8,8),q.uniform(-10,50);r=q.uniform(.06,.17);L.append(blob((a,.0,b),r,(206,176,134) if i%2 else (196,166,126),i,.5))
        for i in range(34):                                            # worn patches, drawn flat
            a,b=q.uniform(-8,8),q.uniform(-9,46);n=18;t=np.linspace(0,2*math.pi,n,endpoint=False);rx,rz=q.uniform(.6,2.6),q.uniform(.2,.7);L.append((np.c_[a+rx*np.cos(t)*(1+.2*np.sin(3*t+i)),0*t+.012,b+rz*np.sin(t)*(1+.2*np.cos(2*t+i))],[tuple(range(n))[::-1]],(214,180,132)))
        solid('grit',L,0)
def pole(x,z,h=11):return [bx((x-.16,0,z-.16),(x+.16,h,z+.16),WOOD2,.03),bx((x-1.1,h-1.1,z-.1),(x+1.1,h-.85,z+.1),WOOD2,.03)]
def street():
    look(LATE,(.62,.62,-.50),SKYDAY);ground()
    L=[];z=-6
    for i,(w,f,wl,rf) in enumerate([(12,1,PLA,(TB,TB2)),(9,2,PLA2,(TR,TR2)),(13,1,PLA,(TG,TG2)),(11,2,PLA,(TB,TB2)),(12,1,PLA2,(TR,TR2)),(12,2,PLA,(TG,TG2))]):
        L=house(w,10,7.2,wl,WOOD if i%2 else WOOD2,*rf,floors=f,seed=i,glow=True);solid('hl%d'%i,yawed(L,(8.6,z+w),90),.05);z+=w+1.2
    z=-3
    for i,(w,f,wl,rf) in enumerate([(10,1,PLA2,(TR,TR2)),(12,2,PLA,(TG,TG2)),(10,1,PLA,(TB,TB2)),(12,2,PLA2,(TR,TR2)),(12,1,PLA,(TB,TB2)),(12,2,PLA,(TR,TR2))]):
        L=house(w,10,7.2,wl,WOOD2 if i%2 else WOOD,*rf,floors=f,seed=20+i);solid('hr%d'%i,yawed(L,(-8.6,z),-90),.05);z+=w+1.2
    L=[]
    for z in(3,19,35):L+=garland((8.3,8.2,z),(-8.3,8.2,z+3),7,1.5,.46)
    L+=pole(-7.4,9)+pole(7.3,25)+pole(-7.4,40);solid('gar',L,.035,smooth=True)
    solid('trees',tree((-13,16),19,3)+tree((14,34),20,5)+tree((-15,46),22,8)+tree((3,82),20,9)+tree((-7,80),18,12),.06,smooth=True)
    # the end of the street: our gate, two leaning pillars, a wave of a beam, a lantern
    G=[];v,f=tube(np.array([[7,0,66],[5.6,9,66],[5.1,15,66]]),[1.,.85,.75],8);G.append((v,f,(176,58,46)));v,f=tube(np.array([[-7,0,66],[-5.6,9,66],[-5.1,15,66]]),[1.,.85,.75],8);G.append((v,f,(176,58,46)))
    u=np.linspace(-1,1,17);v,f=tube(np.c_[u*10,15.5+1.1*np.sin(u*4.2)+.5*u**2,0*u+66],[.55+.35*(1-abs(a)) for a in u],8);G.append((v,f,(150,46,40)));G+=lantern((0,12.6,66),1.2,(255,196,96));solid('gate',G,.08,smooth=True)
    M_=[]
    for z,h,c in((190,30,(150,186,176)),(150,20,(120,166,150))):
        x=np.arange(-160,161,8);y=h*(.6+.3*np.sin(x*.03+z)+.15*np.sin(x*.09));n=len(x);M_.append((np.r_[np.c_[x,0*x-2,0*x+z],np.c_[x,y,0*x+z]],[(i+1,i,n+i,n+i+1) for i in range(n-1)],c))
    solid('hills',M_,0,'Flat')
def court():
    look(LATE,(.55,.72,-.55),SKYDAY)
    L=[]                                                                # the deck he stands on, boards across
    q=np.random.RandomState(2)
    for i in range(26):
        x=13-i*1.05;c=np.array((176,126,84))*q.uniform(.92,1.06);L.append(bx((x-.50,-.35,-9),(x+.50,0,6.4),c,.03))
    L.append(bx((14,-1.4,6.4),(-14,-.05,6.9),WOOD2,.04));solid('deck',L,.03)
    solid('gravel',[bx((-60,-1.6,-30),(60,-1.3,60),(222,206,176),.01)],0)
    G=[]
    for i in range(16):z=7.6+i*.42;G.append(bx((-30,-1.3,z),(30,-1.22,z+.16),(206,188,156),.02))
    solid('rake',G,0)
    W=[bx((-40,-1.3,15),(40,6.2,16),PLA,.05),bx((-40,-1.3,14.7),(40,.6,16.2),(150,140,132),.06),bx((-40,3.2,14.85),(40,3.55,15),WOOD,.03)]
    for x in range(-36,40,8):W.append(bx((x-.25,-1.3,14.7),(x+.25,6.2,15.2),WOOD,.04))
    W+=roof(-40,40,14.2,16.8,6.1,1.0,.6,TB,TB2);solid('wall',W,.05)
    solid('house',yawed(house(16,11,7.4,PLA2,WOOD,TR,TR2,floors=2,seed=5,glow=True),(20,20),0),.05)
    solid('trees',tree((2.5,24),17,4,((214,120,70),(232,150,84)))+tree((-13,28),19,6)+tree((-24,24),16,7),.06,smooth=True)
    S=[];x,z=-1.0,9.4                                                    # a stone lantern, the one detail
    for a,b,h0,h1 in((.8,.8,-1.3,-.9),(.34,.34,-.9,1.1),(.72,.72,1.1,1.4),(.52,.52,1.4,2.4)):S.append(bx((x-a,h0,z-b),(x+a,h1,z+b),(168,164,156),.06))
    S.append(bx((x-.3,1.6,z-.56),(x+.3,2.2,z-.4),(255,206,120),.02));n=6;t=np.linspace(0,2*math.pi,n,endpoint=False)+.5;S.append((np.r_[np.c_[x+1.15*np.cos(t),0*t+2.4,z+1.15*np.sin(t)],[[x,3.35,z]]],[((j+1)%n,j,n) for j in range(n)]+[tuple(range(n))],(150,146,140)));solid('stone',S,.05)
    # the clothes stand: two tunics and a sash wait on it
    K=[bx((10.6,0,3.3),(10.9,5.4,3.6),WOOD2,.05),bx((4.4,0,3.3),(4.7,5.4,3.6),WOOD2,.05),bx((3.9,5.0,3.25),(11.4,5.3,3.65),WOOD2,.05),bx((10.2,0,2.5),(11.3,.3,4.4),WOOD2,.05),bx((4.0,0,2.5),(5.1,.3,4.4),WOOD2,.05)]
    for cx,c,c2 in((9.2,(196,68,58),(240,226,200)),(6.3,(76,128,108),(240,226,200))):
        K+=[bx((cx-.95,2.0,3.1),(cx+.95,4.95,3.8),c,.12),bx((cx-1.55,3.7,3.15),(cx+1.55,4.95,3.75),c,.12),bx((cx-.97,1.9,3.05),(cx+.97,2.15,3.85),c2,.04)]
        v,f=tube(np.array([[cx-.4,4.95,3.04],[cx,3.9,3.02],[cx+.5,2.1,3.02]]),[.09]*3,6,.5,(0,0,1));K.append((v,f,c2))
    solid('stand',K,.045)
def shuriken(p,s,rot,tilt=(.3,.2)):
    n=8;V=[]
    for zz in(-.04,.04):
        for j in range(n):a=2*math.pi*j/n+rot;r=s*(1 if j%2==0 else .34);V.append((r*math.cos(a),r*math.sin(a),zz*s*2))
    V=np.array(V)@(yawR(90+math.degrees(tilt[0])).T);V=V+np.array(p);F=[tuple(range(n))[::-1],tuple(range(n,2*n))]+[(j,(j+1)%n,n+(j+1)%n,n+j) for j in range(n)];return [(V,F,(206,214,226))]
def dummy(x,z):
    L=[];v,f=tube(np.array([[x,0,z],[x,5.6,z]]),[.34,.34],10);L.append((v,f,WOOD));v,f=tube(np.array([[x,1.7,z],[x,2.4,z],[x,3.6,z],[x,4.3,z]]),[.72,.86,.86,.70],14);L.append((v,f,(222,188,122)))
    for y in(1.95,3.0,4.05):a=np.linspace(0,2*math.pi,19);v,f=tube(np.c_[x+.88*np.cos(a),0*a+y,z+.88*np.sin(a)],[.07]*19,5,cap=False);L.append((v,f,(150,60,48)))
    v,f=tube(np.array([[x,3.6,z-1.7],[x,3.6,z+1.7]]),[.17,.17],8);L.append((v,f,WOOD));L.append(blob((x,5.2,z),.66,(222,188,122),3,1.));L.append(bx((x-1,-.02,z-.2),(x+1,.24,z+.2),WOOD2,.04));L.append(bx((x-.2,-.02,z-1),(x+.2,.24,z+1),WOOD2,.04));return L
def dojo():
    P=dict(LATE);P.update(cool=(.46,.42,.58),cool2=(.76,.70,.78),warm=(1.12,1.0,.84));look(P,(.55,.75,-.75),SKYDAY)
    q=np.random.RandomState(4);L=[]
    for i in range(34):x=19-i*1.15;c=np.array((190,136,88))*q.uniform(.93,1.05);L.append(bx((x-.55,-.3,-12),(x+.55,0,13),c,.02))
    solid('floor',L,.02)
    W=[bx((-24,0,13),(24,16,14),(232,212,178),.03),bx((-24,0,12.7),(24,2.3,13.1),WOOD,.04),bx((-24,2.2,12.6),(24,2.6,13.1),WOOD2,.04),bx((-24,10.6,12.5),(24,11.1,13.1),WOOD2,.04)]
    for x in range(-20,21,8):W.append(bx((x-.35,0,12.4),(x+.35,16,13.2),WOOD2,.05))
    for i,x in enumerate(range(-20,20,8)):                                # paper windows high on the wall
        W.append(bx((x+.5,11.3,12.75),(x+7.5,15.4,13.05),(255,240,206),.02))
        for k in range(1,6):W.append(bx((x+.5+k*7/6-.05,11.3,12.6),(x+.5+k*7/6+.05,15.4,12.9),WOOD2,.01))
        W.append(bx((x+.5,13.3,12.6),(x+7.5,13.4,12.9),WOOD2,.01))
    solid('wall',W,.04)
    # a rack of wooden arms at the side
    R=[bx((17.6,0,9),(18,6,9.4),WOOD2,.04),bx((13.2,0,9),(13.6,6,9.4),WOOD2,.04)]
    for y in(1.6,3.0,4.4):v,f=tube(np.array([[18.6,y,8.8],[12.6,y,8.8]]),[.12,.12],7);R.append((v,f,(206,160,104)));R+= [bx((17.5,y-.3,8.6),(18.1,y-.05,9.2),WOOD2,.03),bx((13.1,y-.3,8.6),(13.7,y-.05,9.2),WOOD2,.03)]
    solid('rack',R,.04)
def plaza():
    P=dict(LATE);look(P,(.7,.5,-.45),[(0,(255,214,158)),(.07,(250,190,140)),(.22,(214,176,170)),(.45,(126,152,190)),(1,(78,104,164))])
    solid('base',[bx((-60,-.5,-30),(60,-.02,90),(214,190,154),.01)],0);q=np.random.RandomState(8);L=[]
    for i in range(-14,15):                                               # paving, uneven stones
        for j in range(-5,14):
            x=i*2.1+(j%2)*1.05+q.uniform(-.1,.1);z=j*1.7;w,d=q.uniform(.86,.98),q.uniform(.70,.79);n=8;t=np.linspace(0,2*math.pi,n,endpoint=False)+.39;k=np.array([w*np.sign(np.cos(t))*abs(np.cos(t))**.5,d*np.sign(np.sin(t))*abs(np.sin(t))**.5]);c=np.array((196,186,172))*q.uniform(.92,1.05);L.append((np.r_[np.c_[x+k[0],0*t-.02,z+k[1]],np.c_[x+k[0]*.94,0*t+.05,z+k[1]*.94]],[(m,(m+1)%n,n+(m+1)%n,n+m)[::-1] for m in range(n)]+[tuple(range(n,2*n))[::-1]],c))
    solid('stones',L,0)
    X=22
    for i,(w,f,wl,rf) in enumerate([(12,2,PLA,(TB,TB2)),(11,1,PLA2,(TR,TR2)),(12,2,PLA,(TG,TG2)),(11,1,PLA,(TB,TB2))]):
        solid('h%d'%i,[(v+np.array([X-w,0,26]),f_,c) for v,f_,c in house(w,10,7.2,wl,WOOD,*rf,floors=f,seed=40+i,glow=True)],.05);X-=w+1.4
    solid('gar',garland((22,9.6,20),(2,9.2,22),8,1.6,.5)+garland((2,9.2,22),(-22,9.8,20),8,1.6,.5)+pole(2,22,10),.035,smooth=True)
    solid('tr',tree((26,22),18,3)+tree((-25,23),19,4)+tree((9,42),22,5)+tree((-11,42),22,6),.06,smooth=True)
    a=np.linspace(math.pi*.02,math.pi*1.98,60);v,f=tube(np.c_[11.5*np.cos(a),0*a+.10,4+9.6*np.sin(a)],[.12]*60,6,cap=False);solid('rope',[(v,f,(196,52,44))],0)
