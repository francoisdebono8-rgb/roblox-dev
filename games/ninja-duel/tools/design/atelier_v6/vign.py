# The menu's five drawings (what each door opens on), cel over Cycles then brushed as the gestures are: own/<name>.png (alpha)
import sys;sys.path.insert(0,"/tmp/dz/v5");sys.path.insert(0,"/tmp/dz")
from thumbs import *
import ink,cv2,os
V=Vector
# (Roblox frame of pose.py: x right as he sees it, y up, -z towards the reader)
W_=(238,234,224);D_=(40,42,52);N_=(46,66,126);WD=(214,198,170)
def box(n,c,s,m,R=None,bev=.0,taper=1.):
    vs=[];R=R or Matrix.Identity(3)
    for y in (-1,1):
        k=taper if y>0 else 1
        for x,z in ((-1,-1),(1,-1),(1,1),(-1,1)): vs.append(V(c)+R@V((x*s[0]/2*k,y*s[1]/2,z*s[2]/2*k)))
    o=PZ.obj(n,vs,[(0,1,2,3),(7,6,5,4),(0,4,5,1),(1,5,6,2),(2,6,7,3),(3,7,4,0)],m,smooth=False)
    if bev: b=o.modifiers.new("b","BEVEL");b.width=bev;b.segments=2
    return o
def rod(n,a,b,r,m,seg=16,r2=None,cap=True):
    a,b=V(a),V(b);d=(b-a).normalized();u=d.orthogonal().normalized();w=d.cross(u);r2=r if r2 is None else r2
    return PZ.tube(n,[[a.lerp(b,t)+(u*math.cos(q)+w*math.sin(q))*(r+(r2-r)*t) for q in [k/seg*math.tau for k in range(seg)]] for t in (0,.02,.5,.98,1)],lambda v:v,m,True,seg)
def torus(n,c,R,r,m,ax,seg=36,s2=12):
    c=V(c);ax=V(ax).normalized();u=ax.orthogonal().normalized();w=ax.cross(u);L=[]
    for i in range(seg+1):
        a=i/seg*math.tau;e=u*math.cos(a)+w*math.sin(a);L.append([c+e*(R+r*math.cos(b))+ax*r*math.sin(b) for b in [k/s2*math.tau for k in range(s2)]])
    return PZ.tube(n,L,lambda v:v,m,False,s2)
def kunai(at,R,M):
    T=lambda v:V(at)+R@V(v)
    st,dk,wr=M
    # the blade: a diamond, its spine raised
    P=[(0,3.1,0),(.52,.92,0),(.16,.42,0),(-.16,.42,0),(-.52,.92,0)]
    vs=[T(p) for p in P]+[T((0,1.0,-.17)),T((0,1.0,.17))]
    PZ.obj("bl",vs,[(0,1,5),(1,2,5),(2,3,5),(3,4,5),(4,0,5),(1,0,6),(2,1,6),(3,2,6),(4,3,6),(0,4,6)],st,smooth=False)
    rod("ha",T((0,-1.15,0)),T((0,.5,0)),.13,wr)
    for i in range(7): y=-1.0+i*.21;torus("w",T((0,y,0)),.135,.045,wr if i%2 else dk,R@V((.18,1,0)),20,8)
    torus("ri",T((0,-1.52,0)),.33,.075,st,R@V((0,0,1)))
def go(name,cam,at,lens,sun,size=(900,900),w=2,out=5):
    PZ.shoot("x",cam,at,lens,size[0],sun);im=ink.ink_style("/tmp/dz/p/x.exr",w,out)
    # his piping's red is the night blue here: red is for what is pressed
    r=im[...,2].astype(int)-im[...,1];m=np.clip((r-40)/70,0,1)[...,None];im[...,:3]=(im[...,:3]*(1-m)+np.array([132,62,44])*m).astype(np.uint8)
    os.makedirs("own",exist_ok=True);cv2.imwrite(f"own/{name}.png",im);print("OK",name,im.shape,flush=True)
def rot(z,y=0,x=0): return Matrix.Rotation(math.radians(z),3,"Z")@Matrix.Rotation(math.radians(y),3,"Y")@Matrix.Rotation(math.radians(x),3,"X")
def duels():
    wipe();S=lambda n,c:M_(n,c,.6,ao=False)
    kunai((-1.45,-.55,-.22),rot(-50,14),(S("a",W_),S("b",D_),S("c",(70,72,84))));kunai((1.45,-.55,.22),rot(50,-14),(S("d",(52,56,70)),S("e",N_),S("f",W_)))
    go("duels",(0,12,.5),(0,0,.35),60,(.5,.7,.7))
def scroll():
    wipe();S=lambda n,c:M_(n,c,.7,ao=False);pa,dk,na,wd=S("p",W_),S("k",D_),S("n",N_),S("w",WD)
    # the sheet falls from its roll, curls at its foot
    n=30;vs=[];fs=[]
    for i in range(n+1):
        t=i/n;y=1.9-3.3*t;z=-.28+.10*math.sin(t*5);
        if t>.86: a=(t-.86)/.14*2.6;y=1.9-3.3*.86-.34*math.sin(a);z=-.28+.10*math.sin(.86*5)-.34*(1-math.cos(a))
        for x in (-1.22,-1.08,1.08,1.22): vs.append((x,y,z))
    A=[];B=[]
    for i in range(n):
        for k in range(3): (B if k!=1 else A).append((i*4+k,i*4+k+1,i*4+5+k,i*4+4+k))
    PZ.obj("sh",[V(v) for v in vs],A,pa);PZ.obj("sb",[V(v) for v in vs],B,na)
    rod("ro",(-1.24,2.02,0),(1.24,2.02,0),.36,na,28);rod("ri",(-1.10,2.02,0),(1.10,2.02,0),.375,pa,28)
    for s in (-1,1): rod("e",(s*1.24,2.02,0),(s*1.72,2.02,0),.17,dk,20);rod("e2",(s*1.62,2.02,0),(s*1.80,2.02,0),.24,dk,20)
    # what is written on it: a flame, a drop, a wind (ours: plain shapes)
    def flat(P,y0,k=1.): 
        m=len(P);zz=lambda y:-.28+.10*math.sin((1.9-y)/3.3*5)-.035
        PZ.obj("g",[V((x*k,y0+y*k,zz(y0+y*k))) for x,y in P]+[V((0,y0-.1*k,zz(y0-.1*k)))],[(i,(i+1)%m,m) for i in range(m)],dk)
    from lang import cr
    fl=[(x,y) for g in ([(0,-.50),(-.36,-.36),(-.46,-.02),(-.30,.34)],[(-.30,.34),(-.24,.16),(-.12,.10)],[(-.12,.10),(-.10,.42),(.10,.76)],[(.10,.76),(.12,.46),(.24,.26)],[(.24,.26),(.32,.36),(.33,.48)],[(.33,.48),(.50,.10),(.42,-.28),(0,-.50)]) for x,y in cr(g,7)[:-1]]
    flat(fl,.70,1.1)
    dr=[(x,y) for g in ([(0,.66),(-.14,.30),(-.34,-.02),(-.30,-.34),(0,-.48)],[(0,-.48),(.30,-.34),(.34,-.02),(.14,.30),(0,.66)]) for x,y in cr(g,7)[:-1]]
    flat(dr,-.66,1.0)
    go("techniques",(3.4,11.5,1.6),(0,0,.52),74,(.7,.6,.6))
COAT="tunic"
def coat():
    wipe();M=mats(None,0,dict(Right=(0,0,11),Left=(0,0,-11),RightElbow=(0,0,-4),LeftElbow=(0,0,4)))
    for s,q in (("Right",-1),("Left",1)):
        T=Matrix.Translation(V((q*.24,-.07,0)))
        for k in (s,s+"Elbow",s+"Wrist"):
            if k in M: M[k]=T@M[k]
    dress(COAT,M,None);hanger();go("dressing",(4.4,12.4,1.5),(0,0,.62),76,(.5,.75,.6))
def gate():
    wipe();S=lambda n,c:M_(n,c,.8,ao=False);w,d,n,wd=S("w",W_),S("d",D_),S("n",N_),S("t",WD)
    # La Porte over the great street, the village behind
    for s in (-1,1): rod("p",(s*2.35,-2.2,0),(s*1.75,2.3,0),.27,d,20,.22);rod("b",(s*2.38,-2.2,0),(s*2.32,-1.75,0),.36,n,20)
    P=[(x,2.62+.20*math.sin(x*1.05)-.10*(x/3)**4,0) for x in np.linspace(-3.1,3.1,30)]
    PZ.tube("beam",[[V((x,y+a*.27,b*.42)) for a,b in ((1,-1),(1,1),(-1,.8),(-1,-.8))] for x,y,z in P],lambda v:v,d,True,4)
    rod("b2",(-2.25,1.72,0),(2.25,1.72,0),.13,n,16)
    # the lantern in its middle
    PZ.tube("la",[[V((r*math.cos(a),1.28+y,r*math.sin(a))) for a in [k/24*math.tau for k in range(24)]] for y,r in ((.42,.10),(.40,.24),(.2,.36),(0,.40),(-.2,.36),(-.40,.24),(-.42,.10))],lambda v:v,w,True,24)
    def house(x,z,wx,h,roof,turn=0,round_=False):
        R=rot(0,turn)
        if round_:
            rod("h",(x,-2.2,z),(x,-2.2+h,z),wx/2,w,28);PZ.tube("r",[[V((x+r*math.cos(a),y,z+r*math.sin(a))) for a in [k/28*math.tau for k in range(28)]] for y,r in ((-2.2+h-.06,wx*.68),(-2.2+h+.05,wx*.70),(-2.2+h+.75,wx*.30),(-2.2+h+1.25,.05))],lambda v:v,roof,True,28)
        else:
            box("h",(x,-2.2+h/2,z),(wx,h,wx*.9),w,R);y=-2.2+h
            vs=[V((x,y,z))+R@V(p) for p in ((-wx*.62,-.05,-wx*.58),(wx*.62,-.05,-wx*.58),(wx*.62,-.05,wx*.58),(-wx*.62,-.05,wx*.58),(-wx*.34,wx*.36,0),(wx*.34,wx*.36,0))]
            PZ.obj("r",vs,[(0,1,5,4),(1,2,5),(2,3,4,5),(3,0,4),(3,2,1,0)],roof,smooth=False)
        f=R@V((0,0,-1))
        for yy in np.arange(-1.7,-2.2+h-.4,.72):
            for xx in ((-.26,.26) if not round_ else (0,)): 
                c=V((x,yy+.25,z))+R@V((xx*wx,0,-wx*(.46 if not round_ else .5)));box("wi",c,(.26,.34,.05),d,R)
    house(-3.5,3.2,2.0,2.3,n,18);house(3.6,3.4,2.1,2.7,d,-20);house(-1.55,7,1.7,2.9,d,8,True);house(1.6,7.6,1.9,2.4,n,-6);house(0.1,11,2.4,3.9,d,0,True);house(-4.6,8,2,3.3,n,10);house(4.7,9,2.2,3.6,n,-10)
    go("map",(.9,17,-.9),(0,0,.35),68,(.55,.7,.6))
def coins():
    wipe();S=lambda n,c:M_(n,c,.6,ao=False);w,d,n,wd=S("w",W_),S("d",D_),S("n",N_),S("t",WD)
    def coin(c,R,m,r=.86,h=.18):
        c=V(c);seg=40
        # a ring with a square eye
        def pt(rr,y,a): return c+R@V((rr*math.cos(a),y,rr*math.sin(a)))
        A=[k/seg*math.tau for k in range(seg+1)];sq=lambda a:.25/max(abs(math.cos(a)),abs(math.sin(a)))
        prof=[(lambda a:sq(a),h/2),(lambda a:sq(a)+.07,h/2+.03),(lambda a:.66,h/2+.03-.03),(lambda a:.70,h/2+.05),(lambda a:r-.03,h/2+.05),(lambda a:r,h/2),(lambda a:r,-h/2),(lambda a:sq(a),-h/2),(lambda a:sq(a),h/2)]
        vs=[pt(f(a),y,a) for a in A for f,y in prof];k=len(prof);fs=[(i*k+j,i*k+j+1,(i+1)*k+j+1,(i+1)*k+j) for i in range(seg) for j in range(k-1)]
        PZ.obj("c",vs,fs,m)
    for i in range(6): coin((-.95+.05*(-1)**i,-1.5+i*.24,.5),rot(2*(-1)**i,i*17),w if i%3 else wd)
    for i in range(3): coin((1.25,-1.5+i*.24,.9),rot(0,i*23),w if i%2 else wd)
    coin((.42,-.70,-.75),rot(12,0,-74),w,1.12,.22)
    # the cord through them, its knot
    P=[(-.95,-.2,.5),(-.95,.35,.5),(-.75,1.05,.35),(-.2,1.45,.1),(.35,1.25,-.1),(.5,.7,-.3),(.42,.1,-.55)]
    from lang import cr
    for a,b in zip(range(20),range(1,21)): pass
    q=cr([(x,y) for x,y,z in P],8);zz=np.interp(np.linspace(0,1,len(q)),np.linspace(0,1,len(P)),[p[2] for p in P])
    for i in range(len(q)-1): rod("r",(q[i][0],q[i][1],zz[i]),(q[i+1][0],q[i+1][1],zz[i+1]),.075,n,10)
    go("shop",(1.8,12,3.2),(.05,0,-.28),76,(.5,.65,.75))
def bell():
    """the settings: what is heard. A bell of the terrace, its cord, its striker"""
    wipe();S=lambda n,c:M_(n,c,.55,ao=False);w,d,n,wd=S("w",W_),S("d",D_),S("n",N_),S("t",WD)
    T=lambda p:rot(9)@V(p)
    prof=[(1.62,.05),(1.58,.42),(1.40,.78),(1.05,.98),(.5,1.08),(-.2,1.14),(-.75,1.24),(-1.05,1.42),(-1.20,1.46),(-1.30,1.40),(-1.28,1.22),(-1.0,1.16)]
    PZ.tube("bell",[[T((r*math.cos(a),y,r*math.sin(a))) for a in [k/48*math.tau for k in range(48)]] for y,r in prof],lambda v:v,n,False,48)
    for y,r in ((1.12,.97),(.98,1.01),(-.86,1.30)): torus("b",T((0,y,0)),r,.045,w,rot(9)@V((0,1,0)),48,8)
    for a in np.linspace(0,math.tau,9)[:-1]:
        for y,r in ((.72,1.07),(.46,1.10)): rod("k",T((r*math.cos(a+.2),y,r*math.sin(a+.2))),T(((r+.12)*math.cos(a+.2),y,(r+.12)*math.sin(a+.2))),.075,w,12)
    torus("h",T((0,1.86,0)),.24,.085,d,rot(9)@V((0,0,1)))
    # the cord it hangs by, tied once
    P=[(-.05,3.2,0),(.02,2.6,.02),(0,2.05,0)]
    for a_,b_ in zip(P,P[1:]): rod("c",T(a_),T(b_),.09,wd,12)
    for s_ in (-1,1): torus("kn",T((s_*.13,2.42,-.02)),.16,.07,wd,V((.3*s_,.2,1)),24,8)
    # the clapper, its strip of linen that the wind takes
    rod("cl",T((0,-1.0,0)),T((0,-1.62,0)),.05,d,10);rod("cl2",T((0,-1.56,0)),T((0,-1.80,0)),.20,d,20)
    nn=14;vs=[];
    for i in range(nn+1):
        t=i/nn;y=-1.82-1.15*t;x=.10*t+.28*math.sin(t*3.2)*t;z=.18*math.sin(t*4)
        vs+=[T((x-.30,y,z)),T((x+.30,y+.05,z))]
    PZ.obj("li",vs,[(i*2,i*2+1,i*2+3,i*2+2) for i in range(nn)],w)
    go("settings",(1.6,12.6,.6),(0,0,.12),68,(.5,.7,.7))
A=dict(settings=bell,duels=duels,techniques=scroll,dressing=coat,map=gate,shop=coins)
for k in (sys.argv[1].split(",") if len(sys.argv)>1 else A): A[k]()
