# What a technique does, drawn: him in the gesture of it (cel, his own body and clothes) and the power itself in ink. pow/<name>.png (900 x 900, alpha)
#   fire keeps the warm ochres, lightning and chakra the pale blues, sand its own; nothing else is coloured
import sys;sys.path.insert(0,"/tmp/dz/v5");sys.path.insert(0,"/tmp/dz/v6")
import numpy as np,cv2,math,os,cairocffi as cairo
from lang import cr
from wash import brushed,sweep,noise,sm,drops
R=np.random.RandomState;N=900
INK=(23,24,28);IV=(250,246,236)
FIRE=((226,96,46),(244,166,70),(252,226,164));BOLT=((86,126,226),(168,204,250),(255,255,255));SAND=((168,128,78),(212,176,120),(238,214,168));CHK=((62,104,214),(130,178,248),(240,248,255));CURSE=((44,32,64),(98,70,140),(170,140,206))
class L:
    def __init__(s): s.s=cairo.ImageSurface(cairo.FORMAT_ARGB32,N,N);s.c=cairo.Context(s.s);s.c.set_line_join(cairo.LINE_JOIN_ROUND);s.c.set_line_cap(cairo.LINE_CAP_ROUND)
    def poly(s,P,f=None,line=0,a=1,lc=INK):
        s.c.new_path();s.c.move_to(*P[0]);[s.c.line_to(*p) for p in P[1:]];s.c.close_path()
        if line: s.c.set_source_rgba(*[v/255 for v in lc],1);s.c.set_line_width(line*2);s.c.stroke_preserve()
        if f: s.c.set_source_rgba(*[v/255 for v in f],a);s.c.fill()
        s.c.new_path()
    def im(s): s.s.flush();a=np.frombuffer(bytes(s.s.get_data()),np.uint8).reshape(N,N,4).astype(np.float32);al=np.maximum(a[...,3:]/255,1e-3);a[...,:3]=np.clip(a[...,:3]/al,0,255);return a.astype(np.uint8)
def over(b,t):
    b=b.astype(np.float32);t=t.astype(np.float32);A=t[...,3:]/255;B=b[...,3:]/255;o=A+B*(1-A);c=(t[...,:3]*A+b[...,:3]*B*(1-A))/np.maximum(o,1e-3);return np.dstack([c,o*255]).clip(0,255).astype(np.uint8)
def tongue(P,w,seed=0,tip=.0):
    """a stroke along P, full in its middle, a point at its end"""
    q=cr(P,16);d=np.gradient(q,axis=0);d/=np.linalg.norm(d,axis=1)[:,None]+1e-9;n=np.c_[-d[:,1],d[:,0]];t=np.linspace(0,1,len(q));h=w/2*np.sin(np.clip((t*.86+.14)*math.pi,0,math.pi))**.75*(1-.25*t);h[-1]=0
    return np.r_[q+n*h[:,None],(q-n*h[:,None])[::-1]].tolist()
def blob(cx,cy,r,seed,n=11,am=.16,lick=None,sq=1.):
    """a mass of fire or sand: its edge licks on the side `lick` (degrees)"""
    q=R(seed);P=[]
    for i in range(n*2):
        a=i/(n*2)*math.tau;k=1+q.uniform(-am,am)*.6
        if lick is not None: k+=max(0,math.cos(a-math.radians(lick)))**1.5*(.62 if i%2 else .10)*q.uniform(.7,1.25)
        elif i%2: k+=am
        P.append((cx+r*k*math.cos(a),cy+r*k*math.sin(a)*sq))
    P.append(P[0]);return cr(P,8).tolist()
def layers(l,mk,C,line=13):
    l.poly(mk(1.),INK,line);l.poly(mk(1.),C[0]);l.poly(mk(.74),C[1]);l.poly(mk(.46),C[2])
def bolt(a,b,seed,w=16,n=7,amp=.16):
    q=R(seed);a,b=np.array(a,float),np.array(b,float);d=b-a;ln=np.linalg.norm(d);u=d/ln;v=np.array([-u[1],u[0]]);T=[0]+sorted((np.arange(1,n)+q.uniform(-.25,.25,n-1))/n)+[1];S=[0]+[(1 if i%2 else -1)*q.uniform(.4,1)*amp*ln for i in range(n-1)]+[0]
    M=[a+d*t+v*s for t,s in zip(T,S)];W=[w*(1-.8*t)/2 for t in T];E=[]
    nn=[]
    for i in range(len(M)):
        e=M[min(i+1,len(M)-1)]-M[max(i-1,0)];e/=np.linalg.norm(e);nn.append(np.array([-e[1],e[0]]))
    A=[m+k*h for m,k,h in zip(M,nn,W)];B=[m-k*h for m,k,h in zip(M,nn,W)];return [tuple(p) for p in A+B[::-1]]
def bolts(l,L_,C=BOLT):
    for P in L_: l.poly(P,INK,9)
    for P in L_: l.poly(P,C[0],3.5,lc=C[0])
    for P in L_: l.poly(P,C[2])
# ---------------------------------------------------------------- him
def man(name,j,face,cam,at,sun,lens=58,top="highcollar",hair="HairSwept",hc=(46,48,66),root=None):
    f=f"pow/m_{name}.png"
    if os.path.exists(f) and "-f" not in sys.argv: return cv2.imread(f,-1)
    from poses3 import wipe,mats,R0,person,cel
    wipe();M=mats(None,0,{**R0,**j});person(M,face,hair,top,None,True,hc);cel("pw",cam,at,lens,sun,N,f);print("man",name,flush=True);return cv2.imread(f,-1)
def put(im,k,x,y,flip=False):
    if flip: im=im[:,::-1]
    M=np.float32([[k,0,x],[0,k,y]]);return cv2.warpAffine(im,M,(N,N),flags=cv2.INTER_AREA if k<1 else cv2.INTER_CUBIC,borderValue=(0,0,0,0))
def done(name,*lay,seed=5):
    o=np.zeros((N,N,4),np.uint8)
    for a in lay: o=over(o,a.im() if isinstance(a,L) else a)
    cv2.imwrite(f"pow/{name}.png",brushed(o,seed));print("OK",name,flush=True)
BLOW=dict(Waist=(-14,-16,2),Neck=(4,6,0),Right=(70,24,-26),RightElbow=(84,0,-20),Left=(-24,0,-12),LeftElbow=(40,0,10),RightHip=(38,-6,6),LeftHip=(-24,8,-8),RightKnee=(-44,0,0),LeftKnee=(-24,0,0),RightAnkle=(8,0,-4),LeftAnkle=(28,0,6))
THRUST=dict(Waist=(-22,30,0),Neck=(16,-22,2),Right=(94,0,-10),RightElbow=(6,0,0),Left=(-46,0,-24),LeftElbow=(30,0,10),RightHip=(62,0,4),LeftHip=(-46,0,-8),RightKnee=(-66,0,0),LeftKnee=(-14,0,0),RightAnkle=(6,0,0),LeftAnkle=(46,0,0))
PULL=dict(Waist=(8,14,4),Neck=(-4,-10,-4),Right=(58,30,-20),RightElbow=(86,0,-10),Left=(66,-20,14),LeftElbow=(70,0,10),RightHip=(30,-6,8),LeftHip=(18,8,-12),RightKnee=(-42,0,0),LeftKnee=(-38,0,0),RightAnkle=(12,0,-4),LeftAnkle=(20,0,6))
FANS=dict(Waist=(4,-8,2),Neck=(8,6,-2),Right=(70,24,-26),RightElbow=(84,0,-20),Left=(40,-10,12),LeftElbow=(100,0,14),RightHip=(26,-6,8),LeftHip=(24,8,-10),RightKnee=(-44,0,0),LeftKnee=(-44,0,0),RightAnkle=(18,0,-4),LeftAnkle=(20,0,6))
MARK=dict(Waist=(-18,-6,8),Neck=(-8,8,12),Right=(24,0,30),RightElbow=(70,0,0),Left=(96,-40,30),LeftElbow=(112,0,20),RightHip=(34,-6,10),LeftHip=(28,8,-14),RightKnee=(-56,0,0),LeftKnee=(-54,0,0),RightAnkle=(22,0,-6),LeftAnkle=(26,0,8))
STAND=dict(Waist=(-14,20,2),Neck=(6,-10,-2),Right=(88,6,-14),RightElbow=(26,0,-6),Left=(-34,0,-20),LeftElbow=(60,0,14),RightHip=(52,-4,8),LeftHip=(-34,6,-12),RightKnee=(-62,0,0),LeftKnee=(-22,0,0),RightAnkle=(10,0,-4),LeftAnkle=(40,0,8))
SIDE=(-9.6,5.4,.6);S3=(.5,.75,.55)
def great_fireball():
    m=put(man("blow",BLOW,"focus",SIDE,(0,0,.1),S3),.72,-60,215,True);b=L();f=L()
    for i,(P,w) in enumerate(((([(330,400),(420,330),(560,200),(700,90)]),46),(([(340,470),(470,560),(600,700),(700,820)]),44))): layers(b,lambda k,P=P,w=w:tongue(P,w*k),FIRE,10)
    layers(b,lambda k:blob(668+20*(1-k),420,214*k,7,11,.10,lick=196),FIRE,14)
    q=R(3)
    for i in range(5): a=math.radians(q.uniform(120,240));x,y=636+300*math.cos(a)*.95,420+300*math.sin(a);layers(b,lambda k:blob(x,y,q.uniform(16,17)*k*(1+i%3*.5),i+20,6,.2),FIRE,7)
    for i,y in enumerate((392,424,452)): f.poly(tongue([(398,322+i*7),(440,y-74),(500,y-70+(i-1)*18)],24-4*i),IV,5)
    done("great_fireball",b,m,f,seed=11)
def star(l,x,y,r,a):
    P=[];
    for i in range(8): t=a+i*math.pi/4;k=r if i%2==0 else r*.30;P.append((x+k*math.cos(t),y+k*math.sin(t)))
    l.poly(P,(214,218,228),7);l.poly([(x+4.5*math.cos(t),y+4.5*math.sin(t)) for t in np.linspace(0,math.tau,16)],INK)
def phoenix_flower():
    m=put(man("fans",FANS,"focus",SIDE,(0,0,.1),S3),.70,-90,230,True);b=L()
    F=[(440,200,52,205),(590,150,64,200),(560,370,60,190),(730,300,84,195),(660,540,64,170),(800,520,66,180),(530,610,46,160)]
    for i,(x,y,r,a) in enumerate(F):
        c=math.radians(a)
        layers(b,lambda k:tongue([(x+r*.3,y),(x+r*1.0*math.cos(c),y-r*1.0*math.sin(c)*-1),(x+r*2.7*math.cos(c),y+r*2.7*math.sin(c)+10)],r*1.5*k),FIRE,10)
        layers(b,lambda k:blob(x,y,r*k,i+3,7,.10,lick=a),FIRE,10)
        if i in (1,3,5): star(b,x+4,y,r*.62,.3+i)
    done("phoenix_flower",b,m,seed=23)
def chidori():
    m=put(man("thrust",THRUST,"rage",SIDE,(0,0,.1),S3),.80,-90,150,True);h=(560,432)
    b=L();q=R(4)
    for i in range(9):
        a=-1.35+2.7*i/8+q.uniform(-.1,.1);r=q.uniform(200,330);bolts(b,[bolt(h,(h[0]+r*math.cos(a),h[1]+r*math.sin(a)),i+1,24)])
    for i,(x,y) in enumerate(((60,300),(20,430),(70,560))): b.poly(tongue([(x+230,y+(300-y)*.1),(x+90,y),(x-60,y+6)],15),IV,5)
    f=L();layers(f,lambda k:blob(h[0]+18,h[1],84*k,9,9,.30),BOLT,11);bolts(f,[bolt((h[0]+10,h[1]),(h[0]+10+190*math.cos(a),h[1]+190*math.sin(a)),31+i,20,5) for i,a in enumerate((-2.5,-1.9,-.9,.2,.9,1.9,2.7))])
    bolts(f,[bolt((330,770),(420,860),50,14,4),bolt((560,640),(690,730),51,14,4)])
    done("chidori",b,m,f,seed=31)
def wire_trap():
    m=put(man("pull",PULL,"smug",SIDE,(0,0,.1),S3),.72,-70,220,True);b=L();f=L();h=(404,350)
    ends=[(850,120),(880,330),(860,560),(800,760),(640,70)]
    for i,(x,y) in enumerate(ends):
        for l,c,w in ((b,INK,6),(b,(226,232,244),2.6)):
            P=cr([h,((h[0]+x)/2,(h[1]+y)/2+26-i*10),(x,y)],20);l.c.set_source_rgba(*[v/255 for v in c],1);l.c.set_line_width(w);l.c.move_to(*P[0]);[l.c.line_to(*p) for p in P[1:]];l.c.stroke()
    for i,(x,y) in enumerate(ends):
        a=math.atan2(y-h[1],x-h[0]);T=lambda u,v:(x+u*math.cos(a)-v*math.sin(a),y+u*math.sin(a)+v*math.cos(a))
        b.poly([T(-34,0),T(-4,19),T(66,0),T(-4,-19)],(206,212,224),7);b.poly([T(-34,0),T(-4,-19),T(66,0)],(120,128,146));b.poly([T(-34,-6),T(-76,-6),T(-76,6),T(-34,6)],(52,60,92),6)
        P=[T(-94+17*math.cos(t),17*math.sin(t)) for t in np.linspace(0,math.tau,24)];b.c.set_source_rgba(*[v/255 for v in INK],1);b.c.set_line_width(13);b.c.move_to(*P[0]);[b.c.line_to(*p) for p in P[1:]];b.c.stroke();b.c.set_source_rgba(.8,.83,.88,1);b.c.set_line_width(5);b.c.move_to(*P[0]);[b.c.line_to(*p) for p in P[1:]];b.c.stroke()
    # the web: the wires cross, a knot at each crossing
    for i in range(3):
        t=.46+.2*i;Q=[(h[0]+(x-h[0])*t,h[1]+(y-h[1])*t+(26-k*10)*4*t*(1-t)) for k,(x,y) in enumerate(ends[:4])];Q=[(h[0]+(640-h[0])*t,h[1]+(70-h[1])*t-14*4*t*(1-t))]+Q
        for c,w in ((INK,5),((226,232,244),2.2)):
            b.c.set_source_rgba(*[v/255 for v in c],1);b.c.set_line_width(w);b.c.move_to(*Q[0]);[b.c.line_to(*p) for p in Q[1:]];b.c.stroke()
        for x,y in Q: b.poly([(x+7*math.cos(a),y+7*math.sin(a)) for a in np.linspace(0,math.tau,12)],INK)
    done("wire_trap",b,m,seed=41)
def curse_mark():
    m=put(man("mark",MARK,"rage",(-3.4,10.4,.9),(0,0,.25),S3,54),.86,64,110);b=L();f=L();q=R(8)
    for i,(P,w) in enumerate((([(430,560),(250,470),(140,300),(170,90)],92),([(470,560),(640,450),(770,300),(730,80)],96),([(450,500),(380,300),(420,170),(360,20)],70),([(470,500),(560,300),(520,160),(590,24)],70),([(420,640),(210,640),(90,540),(60,380)],62),([(490,640),(700,640),(830,540),(850,400)],62))): layers(b,lambda k,P=P,w=w:tongue(P,w*k),CURSE,11)
    # the mark: three commas of ink that spread over him
    al=m[...,3]>120;g=L()
    for i in range(3):
        a=math.radians(i*120-60);cx,cy=505,330;P=[(cx+16*math.cos(a),cy+16*math.sin(a)),(cx+34*math.cos(a+.7),cy+34*math.sin(a+.7)),(cx+40*math.cos(a+1.5),cy+40*math.sin(a+1.5))];g.poly(tongue(P,22),(34,20,54))
    for i in range(26):
        x,y=q.uniform(400,620),q.uniform(300,560);a=q.uniform(-.9,.9)+1.2;g.poly(tongue([(x,y),(x+26*math.cos(a),y+26*math.sin(a)),(x+58*math.cos(a+.5),y+58*math.sin(a+.5))],q.uniform(8,15)),(34,20,54))
    s=g.im();s[...,3]=(s[...,3]*al).astype(np.uint8)
    done("curse_mark",b,m,s,seed=53)
A=dict(great_fireball=great_fireball,phoenix_flower=phoenix_flower,chidori=chidori,wire_trap=wire_trap,curse_mark=curse_mark)
def stand(): man("stand",STAND,"focus",(-6.4,8.6,.4),(0,0,.1),S3)
if __name__=="__main__":
    os.makedirs("pow",exist_ok=True);w=[a for a in sys.argv[1:] if a[0]!="-"]
    for k in (w[0].split(",") if w else A): A[k]()
    if not w: stand()
    T=[]
    for k in A:
        a=cv2.imread(f"pow/{k}.png",-1)
        if a is None: continue
        a=a.astype(float);q=a[...,3:]/255;T.append(cv2.resize(a[...,:3]*q+np.array([206,221,238])*(1-q),(520,520),interpolation=cv2.INTER_AREA))
    cv2.imwrite("pw.jpg",np.hstack(T))
