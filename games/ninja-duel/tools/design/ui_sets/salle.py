"""The scroll room (DESIGN 25/12, François: « ca fait fake le dojo ... ce st plus des parchemins »). Tatami, doors open on a garden, a wall of
pigeonholes full of rolls, a low table. Pieces by material: name -> (parts, ink, Roblox material)."""
from props import *
DW=(96,66,48);DW2=(70,48,38);MW=(136,94,62);STRAW=(196,190,142);STRAW2=(184,180,132);HEM=(44,58,56);WALLC=(222,204,170);SHOJI=(255,240,208);LACQ=(58,34,32)
CREAM2=(238,224,194);CORE=(92,60,44)
def ring(x,y,z0,z1,r,c,n=10,cap=None,core=None):                           # a roll seen from its end (axis z)
    a=np.linspace(0,2*math.pi,n,endpoint=False);C=np.c_[x+r*np.cos(a),y+r*np.sin(a)];L=[(np.r_[np.c_[C,np.full(n,z0)],np.c_[C,np.full(n,z1)]],[((j+1)%n,j,n+j,n+(j+1)%n) for j in range(n)],c),(np.c_[C,np.full(n,z0)],[tuple(range(n))[::-1]],CREAM2 if cap is None else cap)]
    if core:k=6;b=np.linspace(0,2*math.pi,k,endpoint=False);L.append((np.c_[x+r*.36*np.cos(b),y+r*.36*np.sin(b),np.full(k,z0-.03)],[tuple(range(k))[::-1]],core))
    return L
def salle():
    q=np.random.RandomState(7);P={}
    T,H=[],[]                                                              # mats, half a mat out of step, their cloth hems
    for j,z in enumerate(np.arange(-6,12,3.0)):
        for i in range(-5,5):
            x=i*6+(3 if j%2 else 0);c=np.array(STRAW if (i+j)%2 else STRAW2)*q.uniform(.97,1.03);T.append(bx((x+.03,-.3,z+.22),(x+5.97,0,z+2.78),c,.03));H+=[bx((x+.03,-.3,z+.02),(x+5.97,.015,z+.24),HEM,.02),bx((x+.03,-.3,z+2.76),(x+5.97,.015,z+2.98),HEM,.02)]
    P['Mats']=(T,0,'Fabric');P['Hems']=(H,0,'Fabric')
    F=[bx((x*1.5+.02,-.34,-18),(x*1.5+1.48,-.02,-6),np.array(MW)*q.uniform(.92,1.05),.03) for x in range(-16,16)]
    F+=[bx((-24,-.4,-6.1),(24,.02,-5.8),DW2,.03)]
    for i in range(12):F.append(bx((-2+i*1.6,-.55,12.7),(-2+i*1.6+1.56,-.12,16.6),np.array(MW)*q.uniform(.9,1.06),.03))    # the veranda
    P['Planks']=(F,.02,'Wood')
    W=[]                                                                   # the frame of the room: posts, lintels, beams
    for x in(15.2,.3,-18.4):W.append(bx((x-.42,-.1,11.7),(x+.42,13.6,12.7),DW,.06))
    W+=[bx((-19,9.7,11.8),(20,10.4,12.6),DW,.05),bx((-19,12.5,11.8),(20,13.2,12.6),DW,.05),bx((.3,-.12,11.8),(15.2,.10,12.7),DW2,.03)]
    for z in(-9,-2,5):W.append(bx((-24,12.3,z-.5),(24,13.5,z+.5),DW,.07))
    for x in(-12,0,12):W.append(bx((x-.35,13.3,-16),(x+.35,13.9,12),DW2,.05))
    for i in range(17):x=.95+i*.86;W.append(bx((x-.07,10.4,12.0),(x+.07,12.5,12.2),DW2,.01))
    for y in(11.1,11.8):W.append(bx((.7,y-.06,12.0),(14.8,y+.06,12.2),DW2,.01))
    for x0,x1 in((11.2,14.8),(.7,3.7)):                                     # two paper doors, slid half open
        z=12.05;W+=[bx((x0,.1,z-.09),(x0+.22,9.7,z+.09),MW,.02),bx((x1-.22,.1,z-.09),(x1,9.7,z+.09),MW,.02),bx((x0,.1,z-.09),(x1,2.0,z+.09),MW,.02),bx((x0,9.35,z-.09),(x1,9.7,z+.09),MW,.02)]
        for k in range(1,4):x=x0+(x1-x0)*k/4;W.append(bx((x-.05,2,z-.07),(x+.05,9.4,z+.05),MW,.01))
        for k in range(1,6):y=2+7.4*k/6;W.append(bx((x0,y-.05,z-.07),(x1,y+.05,z+.05),MW,.01))
    W+=[bx((x,-.6,15.9),(x+.5,10.4,16.4),DW,.05) for x in(15,)]
    P['Frame']=(W,.045,'Wood')
    P['Shoji']=([bx((11.3,2,12.03),(14.7,9.4,12.09),SHOJI,.005),bx((.8,2,12.03),(3.6,9.4,12.09),SHOJI,.005)],0,'SmoothPlastic')
    P['Plaster']=([bx((-18.4,9.9,12.0),(.3,13.4,12.45),WALLC,.02),bx((-19,13.0,12.1),(20,14.4,12.5),WALLC,.02),bx((19.6,-.3,-18),(20.2,14.4,13),WALLC,.02),bx((-20.2,-.3,-18),(-19.0,14.4,13),WALLC,.02),bx((15.6,0,12.1),(20,9.8,12.5),WALLC,.02)],0,'Concrete')
    P['Ceiling']=([bx((-24,13.9,-18),(24,14.4,13),(104,76,56),.02)],0,'Wood')
    A=[];R=[];x0,x1,y0=-18.0,0.0,1.7;cols,rows=10,6;cw,rh=(x1-x0)/cols,1.42   # the pigeonholes
    A+=[bx((x0-.1,0,10.2),(x1+.1,1.55,12.1),DW,.05),bx((x0-.25,1.5,10.0),(x1+.25,1.72,12.1),MW,.04),bx((x0-.3,y0+rows*rh,9.95),(x1+.3,y0+rows*rh+.45,12.1),DW,.05),bx((x0,1.6,11.9),(x1,y0+rows*rh,12.1),(46,34,30),.01)]
    for i in range(cols+1):x=x0+i*cw;A.append(bx((x-.09,1.6,10.15),(x+.09,y0+rows*rh,12.0),DW,.02))
    for j in range(rows):y=y0+j*rh;A.append(bx((x0,y-.08,10.15),(x1,y+.08,12.0),MW,.02))
    for i in range(cols):A.append(bx((x0+i*cw+.18,.22,10.08),(x0+(i+1)*cw-.18,1.36,10.25),MW,.03))
    cs=[(232,216,182),(226,206,168),(70,92,128),(158,58,50),(92,116,96),(214,170,96),(238,228,204)]
    for i in range(cols):
        for j in range(rows):
            if q.rand()<.10:continue
            bxs=[(-.52,.36,.33),(.18,.36,.35),(.66,.30,.26),(-.18,.93,.28),(.42,.90,.27)][:q.randint(3,6)]
            for dx,dy,r in bxs:
                c=np.array(cs[q.choice(7,p=[.3,.22,.12,.1,.08,.08,.1])])*q.uniform(.92,1.04);R+=ring(x0+(i+.5)*cw+dx,y0+j*rh+dy+.08,10.1+q.uniform(.05,.45),11.6,r,c,9,np.array(CREAM2)*q.uniform(.88,1.),CORE)
    P['Archive']=(A,.035,'Wood');P['Rolls']=(R,.022,'SmoothPlastic')
    B=[bx((13.0,.78,-3.2),(-5.2,1.1,-.6),LACQ,.05),bx((12.8,.26,-3.12),(-5.0,.84,-2.92),(76,44,38),.03)]
    for x in(12.4,-4.6):B+=[bx((x-.2,0,-3.0),(x+.2,.8,-2.6),LACQ,.04),bx((x-.2,0,-1.2),(x+.2,.8,-.8),LACQ,.04)]
    P['Table']=(B,.03,'Wood')
    # the garden, late light on it
    P['Ground']=([bx((-30,-1.6,16.4),(44,-1.2,70),(206,190,150),.01)],0,'Sand')
    G=[]
    for i in range(16):a,b=q.uniform(-4,20),q.uniform(19,40);r=q.uniform(.5,1.5);G.append(blob((a,-1.2+r*.2,b),r,(146,144,136) if i%2 else (124,126,122),i,.6))
    for a,b in((8.6,17.8),(7.8,20.2),(8.9,22.8),(7.9,25.6)):G.append(blob((a,-1.2,b),1.0,(168,164,152),int(a*9),.22))
    x,z=4.6,24.0
    for a,b,h0,h1 in((.9,.9,-1.3,-.8),(.38,.38,-.8,1.5),(.82,.82,1.5,1.85),(.58,.58,1.85,3.0)):G.append(bx((x-a,h0,z-b),(x+a,h1,z+b),(160,158,150),.07))
    n=6;t=np.linspace(0,2*math.pi,n,endpoint=False)+.5;G.append((np.r_[np.c_[x+1.35*np.cos(t),0*t+3.0,z+1.35*np.sin(t)],[[x,4.1,z]]],[((j+1)%n,j,n) for j in range(n)]+[tuple(range(n))],(142,140,134)))
    P['Stones']=(G,.04,'Slate')
    N=[]
    for i in range(46):x=-10+i*.78;h=q.uniform(5.2,5.9);v,f=tube(np.array([[x,-1.4,36],[x,h-1.4,36]]),[.30,.28],7);N.append((v,f,np.array((156,160,96))*q.uniform(.86,1.05)))
    for y in(.6,3.0):N.append(bx((-10,y-.14,35.6),(26,y+.14,35.8),(120,116,70),.03))
    P['Fence']=(N,.04,'Wood')
    P['Leaves']=(tree((11,29),15,4,((206,96,52),(226,128,66)))+tree((1,33),18,6)+tree((19,34),19,7)+tree((-7,40),20,9)+tree((8,46),24,12)+[blob((13.4,-.4,20.5),1.4,(88,140,80),3,.8),blob((2.2,-.5,20.0),1.2,(102,152,86),5,.8)],.06,'SmoothPlastic')
    return P
def post(x=0,z=0):                                                         # the thing he strikes: a trunk, straw rope wound round it, two arms
    A=[];v,f=tube(np.array([[x,-.05,z],[x+.02,2.6,z],[x,5.5,z]]),[.52,.47,.44],10);A.append((v,f,(142,98,64)));A+=[bx((x-1.3,-.02,z-.24),(x+1.3,.34,z+.24),DW,.05),bx((x-.24,-.02,z-1.3),(x+.24,.34,z+1.3),DW,.05)]
    for y,dx in((4.35,1.5),(2.2,1.35)):v,f=tube(np.array([[x+dx,y,z-.25],[x+.2,y,z-.1]]),[.12,.17],7);A.append((v,f,(158,112,74)))
    v,f=tube(np.array([[x,5.45,z],[x,5.62,z]]),[.50,.40],10);A.append((v,f,DW))
    S=[]
    for k in range(13):y=2.75+k*.115;a=np.linspace(0,2*math.pi,17);v,f=tube(np.c_[x+.56*np.cos(a),y+.05*a/6.28,z+.56*np.sin(a)],[.075]*17,5,cap=False);S.append((v,f,np.array((206,176,112))*(1 if k%2 else .9)))
    for k in range(5):y=4.7+k*.115;a=np.linspace(0,2*math.pi,17);v,f=tube(np.c_[x+.52*np.cos(a),y+.05*a/6.28,z+.52*np.sin(a)],[.075]*17,5,cap=False);S.append((v,f,np.array((178,58,48))*(1 if k%2 else .9)))
    return {'Post':(A,.04,'Wood'),'Straw':(S,.02,'Fabric')}
def lampion(p=(0,0,0)):                                                    # a paper lantern in its frame, from its cord
    x,y,z=p;F=[bx((x-.75,y-.12,z-.75),(x+.75,y+.02,z+.75),DW2,.03),bx((x-.75,y-2.02,z-.75),(x+.75,y-1.9,z+.75),DW2,.03),bx((x-.03,y,z-.03),(x+.03,y+4,z+.03),DW2,.01)]
    for a in(-.68,.68):
        for b in(-.68,.68):F.append(bx((x+a-.05,y-2,z+b-.05),(x+a+.05,y,z+b+.05),DW2,.01))
    for h in(-.7,-1.32):F+=[bx((x-.70,y+h-.03,z-.72),(x+.70,y+h+.03,z-.66),DW2,.005),bx((x-.72,y+h-.03,z-.70),(x-.66,y+h+.03,z+.70),DW2,.005),bx((x+.66,y+h-.03,z-.70),(x+.72,y+h+.03,z+.70),DW2,.005)]
    return {'Cage':(F,.02,'Wood'),'Glow':([bx((x-.64,y-1.92,z-.64),(x+.64,y-.1,z+.64),(255,214,142),.02)],0,'Neon')}
def rolled(own=True,l=3.5,r=.62):                                          # a technique, rolled: its axis along x; bands of colour, a label, the rod in its ends
    k=18;L=[];body,band=((240,228,200),(176,54,46)) if own else ((46,62,86),(34,44,62))
    def seg(x0,x1,rr,c):v,f=tube(np.array([[x0,0,0],[x1,0,0]]),[rr,rr],k,up=(0,1,0),cap=False);L.append((v,f,c))
    b=l/2;seg(-b,b,r,body)
    for s in(-1,1):
        seg(*sorted((s*b*.98,s*b*.60)),r+.012,band)
        for j,q_ in enumerate((1.,.80,.62,.46)):                            # the paper's turns, seen from the end
            v,f=tube(np.array([[s*(b-.02+j*.006),0,0],[s*(b+j*.006),0,0]]),[r*q_]*2,k);L.append((v,f,(214,198,164) if j%2 else (240,226,196)))
        v,f=tube(np.array([[s*(b-.1),0,0],[s*(b+.15),0,0]]),[r*.30,r*.28],10);L.append((v,f,CORE))
    seg(-b*.50,b*.50,r+.02,(246,236,212) if own else (226,212,180))
    for s in(-1,1):seg(*sorted((s*b*.50,s*b*.55)),r+.03,GOLDC)
    return {'All':(L,.03,'SmoothPlastic')}
def tie(l=3.5,r=.64):                                                      # the cord round one that is still shut, a bead of wax
    L=[]
    for x in(-l*.40,l*.40):
        a=np.linspace(0,2*math.pi,19);v,f=tube(np.c_[0*a+x,(r+.05)*np.cos(a),(r+.05)*np.sin(a)],[.055]*19,5,cap=False,up=(1,0,0));L.append((v,f,(196,156,86)))
        L.append(bx((x-.12,-.13,-r-.16),(x+.12,.13,-r-.02),(196,156,86),.05))
    return {'All':(L,.025,'Fabric')}
