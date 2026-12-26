# The village seen from the lookout's rock, painted: the game's own plan (src/Shared/RoundMap.luau, KonohaV2's places) in wash, ink and a little colour. map.png (1 px = 1/S stud), map.json
import re,math,json,numpy as np,cv2,sys
sys.path.insert(0,"/tmp/dz/v5");from wash import noise,sm
import cairocffi as cairo
SRC=open("/home/claude/roblox-dev/games/ninja-duel/src/Shared/RoundMap.luau").read()
def tab(n): 
    b=re.search(r"^R\."+n+r"=\{(.*?)^\}",SRC,re.S|re.M).group(1);return [[float(v) for v in t.split(",")] for t in re.findall(r"\{([-\d.,]+)\}",b)]
T={n:tab(n) for n in ("Colors","Roofs","Halls","Streets","Rings","River","Ponds","Woods")};WALL=857;CZ=-2898
print({k:len(v) for k,v in T.items()})
N=1024;HALF=900;SS=2;K=N*SS/(2*HALF)         # studs -> px
P=lambda x,z:((x+HALF)*K,(z-CZ+HALF)*K)
q=np.random.RandomState(4)
s=cairo.ImageSurface(cairo.FORMAT_ARGB32,N*SS,N*SS);c=cairo.Context(s)
INK=(.13,.125,.14);LINEN=(.945,.905,.815);EARTH=(.905,.835,.69);ROAD=(.972,.935,.85);PAVE=(.86,.835,.78)
def col(r,a=1): c.set_source_rgba(*r,a)
def poly(pts,close=True):
    c.new_path()
    for i,p in enumerate(pts): (c.line_to if i else c.move_to)(*p)
    if close: c.close_path()
def wob(pts,a=1.6,step=16):
    o=[]
    for (x0,y0),(x1,y1) in zip(pts,pts[1:]+pts[:1]):
        n=max(1,int(math.hypot(x1-x0,y1-y0)/step))
        for i in range(n): t=i/n;o.append((x0+(x1-x0)*t+q.normal()*a*.5,y0+(y1-y0)*t+q.normal()*a*.5))
    return o
def rect(x,z,w,d,turn,g=0):
    a=math.radians(turn);ca,sa=math.cos(a),math.sin(a);o=[]
    for u,v in ((-1,-1),(1,-1),(1,1),(-1,1)): dx,dz=u*(w/2+g),v*(d/2+g);o.append(P(x+dx*ca-dz*sa,z+dx*sa+dz*ca))
    return o
def disc(x,z,r): 
    X,Y=P(x,z);return [(X+r*K*math.cos(t)*(1+.03*q.normal()),Y+r*K*math.sin(t)*(1+.03*q.normal())) for t in np.linspace(0,math.tau,max(14,int(r*K/3)),endpoint=False)]
col(LINEN);c.paint()
# the ground in the wall
poly(disc(0,CZ,WALL));col(EARTH);c.fill()
# water: a wash with its darker bank
for w in T["River"]: poly(rect(*w[:5],g=3));col((.36,.50,.62));c.fill()
for w in T["River"]: poly(rect(*w[:5],g=-2));col((.60,.745,.80));c.fill()
for w in T["Ponds"]: poly(disc(w[0],w[1],w[2]+2));col((.36,.50,.62));c.fill();poly(disc(w[0],w[1],w[2]-2));col((.60,.745,.80));c.fill()
# the streets: their ink edge, then their dust
def streets(g,cl,pv):
    for r in T["Rings"]:
        X,Y=P(r[0],r[1]);c.new_path();c.arc(X,Y,r[2]*K,0,math.tau);c.set_line_width((r[3]+g)*K);col(pv if len(r)>4 and r[4]==1 else cl);c.stroke()
    for r in T["Streets"]: poly(wob(rect(r[0],r[1],r[2]+4,r[3]+g,r[4]),1.0));col(pv if len(r)>5 and r[5]==1 else cl);c.fill()
streets(7,(.62,.55,.44),(.50,.47,.43));streets(0,ROAD,PAVE)
# trees: a blot of green, its shade, its ink
def tree(x,z,r):
    X,Y=P(x,z);R=r*K
    for i in range(3 if R>16 else 1):
        a=q.uniform(0,math.tau);d=R*.42 if R>16 else 0;xx,yy=X+d*math.cos(a+i*2.1),Y+d*math.sin(a+i*2.1);rr=R*(.62 if R>16 else 1)
        bl=[(xx+rr*(1+.07*math.sin(6*t+a))*math.cos(t),yy+rr*(1+.07*math.sin(6*t+a))*math.sin(t)) for t in np.linspace(0,math.tau,48,endpoint=False)]
        poly([(p+2.5,r_+3.5) for p,r_ in bl]);col(INK,.20);c.fill();poly(bl);col((.42+q.normal()*.02,.56+q.normal()*.02,.36));c.fill_preserve();col((.16,.24,.17));c.set_line_width(1.7);c.stroke()
        c.arc(xx-rr*.25,yy-rr*.3,rr*.42,0,math.tau);col((.60,.71,.46),.8);c.fill()
for w in T["Woods"]: tree(w[0],w[1],w[2])
# roofs, seen from above and a little from the south: hips, tiles, a lit side and a shaded one
def roof(x,z,w,d,turn,rgb,round_=False,big=1.):
    rgb=np.array(rgb)/255.;rgb=rgb*.90+.04
    if round_:
        r=max(w,d)/2;X,Y=P(x,z);R=r*K;c.arc(X+3,Y+4,R,0,math.tau);col(INK,.28);c.fill();n=12
        for i in range(n):
            a,b=i/n*math.tau,(i+1)/n*math.tau;l=.82+.30*max(0,math.cos((a+b)/2+2.4));poly([(X,Y-R*.10),(X+R*math.cos(a),Y+R*math.sin(a)),(X+R*math.cos(b),Y+R*math.sin(b))]);col(tuple(np.clip(rgb*l,0,1)));c.fill_preserve();col(INK,.45);c.set_line_width(1.0);c.stroke()
        c.arc(X,Y,R,0,math.tau);col(INK);c.set_line_width(2.1*big);c.stroke();c.arc(X,Y-R*.10,R*.15,0,math.tau);col(INK);c.fill();return
    A=rect(x,z,w,d,turn);poly([(p+3.2,r+4.4) for p,r in A]);col(INK,.28);c.fill()
    A=wob(A,.9,30) if False else A
    long=w>=d;L=max(w,d);S=min(w,d);a=math.radians(turn);ca,sa=math.cos(a),math.sin(a);k=(L-S*.92)/2+S*.05
    r0,r1=[P(x+(t*ca if long else -t*sa),z+(t*sa if long else t*ca)) for t in (-k,k)]
    if long: F=[(A[0],A[1],r1,r0),(A[1],A[2],r1),(A[2],A[3],r0,r1),(A[3],A[0],r0)]
    else: F=[(A[0],A[1],r0),(A[1],A[2],r1,r0),(A[2],A[3],r1),(A[3],A[0],r0,r1)]
    for f in F:
        mx=(f[0][0]+f[1][0])/2-P(x,z)[0];my=(f[0][1]+f[1][1])/2-P(x,z)[1];m=math.hypot(mx,my)+1e-6;l=.92+.17*(-mx*.6-my*.8)/m
        poly(f);col(tuple(np.clip(rgb*l,0,1)));c.fill_preserve();col(INK,.55);c.set_line_width(1.1);c.stroke()
        # its tiles: three strokes along the eave
        for t in (.30,.58):
            p0=[f[0][i]+(f[-1][i]-f[0][i])*t for i in (0,1)];p1=[f[1][i]+(f[2][i]-f[1][i])*t for i in (0,1)];c.move_to(*p0);c.line_to(*p1);col(INK,.22);c.set_line_width(1.0);c.stroke()
    poly(A);col(INK);c.set_line_width(2.0*big);c.stroke()
R_=sorted(T["Roofs"],key=lambda r:r[1])
for r in R_: roof(r[0],r[1],r[2],r[3],r[4],T["Colors"][int(r[5])-1],r[6]==1)
for h in T["Halls"]:
    x,z,w,d,t,k=h[:6]
    if k==2:
        poly(rect(x,z,w,d,t));col((.80,.80,.60));c.fill_preserve();col(INK);c.set_line_width(4);c.stroke();poly(rect(x,z,w,d,t,-5));col((.72,.76,.54));c.fill()
for h in T["Halls"]:
    x,z,w,d,t,k=h[:6]
    if k!=2: roof(x,z,w,d,t,(196,74,58) if w>120 and k==1 else (74,82,112),k==1,1.7)
# the wall: a double stroke with its towers; the wood and the rock outside
X,Y=P(0,CZ)
s.flush();a=np.frombuffer(s.get_data(),np.uint8).reshape(N*SS,N*SS,4)[...,:3].copy().astype(np.float32)
yy,xx=np.mgrid[0:N*SS,0:N*SS].astype(np.float32);rr=np.hypot(xx-X,yy-Y)/K
out=sm(rr,WALL-1,WALL+3);w1=noise(N*SS,N*SS,90,90,3);w2=noise(N*SS,N*SS,22,22,5)
forest=np.array([92,132,112],np.float32)[None,None]*(.82+.34*w1[...,None])*(.90+.2*w2[...,None])
north=sm(-(yy-Y)/K,430,640);rock=np.array([132,150,168],np.float32)*(.78+.42*cv2.resize(noise(N,N*SS,9,170,8),(N*SS,N*SS))[...,None])
gr=forest*(1-north[...,None])+rock*north[...,None];a=a*(1-out[...,None])+gr*out[...,None]
s2=cairo.ImageSurface.create_for_data(bytearray(np.dstack([a.clip(0,255).astype(np.uint8),np.full((N*SS,N*SS,1),255,np.uint8)]).tobytes()),cairo.FORMAT_ARGB32,N*SS,N*SS);c=cairo.Context(s2)
for i in range(560):
    t=q.uniform(0,math.tau);r=q.uniform(WALL+14,HALF*1.40);x,z=r*math.cos(t),r*math.sin(t)
    if abs(x)>HALF+10 or abs(z)>HALF+10: continue
    if z<-520: continue
    tree(x,CZ+z,q.uniform(9,17))
# the rock of the north: crests in ink
for i in range(5):
    r=WALL+12+i*15;pts=[]
    for t in np.linspace(math.pi*1.22,math.pi*1.78,60): rj=r+q.normal()*4;pts.append((X+rj*K*math.cos(t),Y+rj*K*math.sin(t)))
    poly(pts,False);col(INK,.5-.07*i);c.set_line_width(2.4-.3*i);c.stroke()
for W_,cl,al in ((17,INK,1),(11,(.80,.76,.70),1),(2,INK,.6)): c.arc(X,Y,WALL*K,0,math.tau);c.set_line_width(W_*K*.9);col(cl,al);c.stroke()
for i in range(24):
    t=(i+.5)/24*math.tau;xx_,yy_=X+WALL*K*math.cos(t),Y+WALL*K*math.sin(t);c.arc(xx_,yy_,12*K,0,math.tau);col((.72,.30,.24) if False else (.42,.44,.52));c.fill_preserve();col(INK);c.set_line_width(2.4);c.stroke()
s2.flush();a=np.frombuffer(s2.get_data(),np.uint8).reshape(N*SS,N*SS,4)[...,:3].astype(np.float32)
# the paper: its grain, its wash that pools
g=.955+.06*noise(N*SS,N*SS,240,240,11)+.035*noise(N*SS,N*SS,3,3,12)-.02;a=(a*g[...,None]).clip(0,255).astype(np.uint8)
a=cv2.resize(a,(N,N),interpolation=cv2.INTER_AREA);cv2.imwrite("map.png",a)
json.dump(dict(n=N,half=HALF,cz=CZ),open("map.json","w"));cv2.imwrite("mapz.jpg",np.hstack([cv2.resize(a,(900,900),interpolation=cv2.INTER_AREA),cv2.resize(a[620:850,430:660],(900,900),interpolation=cv2.INTER_CUBIC)]))
