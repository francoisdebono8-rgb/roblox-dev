"""The three rival clans, second version (22/12, François: « les costumes ne vont pas totalement »): dark clothes underneath, real layers on top,
one silhouette and one palette per clan. DUNE: striped mantle, open ochre coat, goggles. TIDE: straw cape, coral mask, glass float. STORM: lacquered plates, one big
shoulder, two copper rods. The marks are ours, sewn on cloth. Names: D_ dune, E_ tide, F_ storm, A_ avatar, P_ props."""
import pickle,numpy as np
from sand_model import *
import sand_model as SM
from sand_model import P as OLD
P={k:OLD[k] for k in(('A_Swollen','RightHand'),('A_AvDizzy','Head'),('P_Post','-'),('P_PostA','-'),('P_PostB','-'))}
def join(mm,o):v,c,t=o.out();mm.v.append(A(v));mm.c.append(A(c));mm.t.append(np.asarray(t)+mm.n);mm.n+=len(v)
e=lambda f,p:np.sign(f)*np.abs(f)**p
tri=lambda x:2*np.abs(x-np.floor(x+.5))
def shell(mm,Y,RX,RZ,col,a0=0.,a1=2*np.pi,th=.07,p=.55,ny=26,na=81,edge=None,wave=None):
    """a sheet of cloth round the body: u from the top (0) to the hem (1), a from the front (0) through his left"""
    u=np.linspace(0,1,ny);s=np.linspace(0,1,na);U,S_=np.meshgrid(u,s,indexing='ij');f=lambda q:q(U) if callable(q) else q;lo,hi=f(a0),f(a1);a=lo+(hi-lo)*S_;rx,rz,y=f(RX),f(RZ),Y(U,a) if callable(Y) else Y[0]+(Y[1]-Y[0])*U
    if wave is not None:k=wave(U,a);rx=rx*(1+k);rz=rz*(1+k)
    x,z=rx*e(np.sin(a),p),-rz*e(np.cos(a),p);Pt=np.stack([x,y,z],2);N=np.stack([np.sin(a)*rz,0*a,-np.cos(a)*rx],2);N/=np.linalg.norm(N,axis=2,keepdims=True)
    C=col(x,y,z,a,U,S_) if callable(col) else np.broadcast_to(col,Pt.shape);slab(mm,Pt,N,A(C),th,edge)
def ring(mm,y,rx,rz,w,c,p=.55,n=73,k=8):b=np.linspace(0,2*np.pi+.02,n);tube(mm,np.stack([rx*e(np.sin(b),p),y+0*b,-rz*e(np.cos(b),p)],1),w,c,k)
def mark(mm,kind,x0,y0,z,s,col,w=.024,n=26):                                                                    # our marks, sewn with thick thread; z: a number or a function of x
    L=[]
    if kind=='gate':L=[[[-.115,-.10],[-.075,.045]],[[.115,-.10],[.075,.045]],[[-.175,.05],[-.08,.08],[0,.065],[.08,.08],[.175,.05]],[[-.09,-.01],[.09,-.01]]]
    if kind=='dune':L=[[[-.17,-.09],[-.08,.0],[-.01,-.045],[.07,.03],[.17,-.09]]];b=np.linspace(0,6.4,16);L.append(np.stack([-.07+.045*np.cos(b),.085+.045*np.sin(b)],1))
    if kind=='tide':L=[[[-.17,-.02],[-.10,.06],[-.03,.02],[-.05,-.03]],[[-.02,-.02],[.05,.06],[.12,.02],[.10,-.03]],[[-.16,-.10],[.16,-.10]]]
    if kind=='bolt':L=[[[.055,.12],[-.065,.01],[.045,-.01],[-.055,-.13]]]
    for q in L:
        q=A(q)*s;t=np.linspace(0,1,n);d=np.r_[0,np.cumsum(np.linalg.norm(np.diff(q,axis=0),axis=1))];x=x0+np.interp(t*d[-1],d,q[:,0]);y=y0+np.interp(t*d[-1],d,q[:,1]);zz=z(x) if callable(z) else z+0*x;tube(mm,np.stack([x,y,zz],1),w*s,col,7)
def clothband(c,c2,kind,thread,y0=.40,r=.880,h=.135,tails=True):
    mm=M();n=97;a=np.linspace(-np.pi,np.pi,n);w=np.linspace(-1,1,9);AA,U=np.meshgrid(a,w,indexing='ij');rr=r+.026*np.sqrt(np.clip(1-U**2,0,1))+.010*np.sin(U*5+AA*3)*(np.abs(AA)>.5);mm.add(np.stack([rr*np.sin(AA),y0+h*U,-rr*np.cos(AA)],2),np.where((np.abs(U)>.72)[...,None],thread,mix(c,c2,.15+.45*np.abs(np.sin(U*4+AA*2))*(np.abs(AA)>.4))),quads(n,9))
    if kind:mark(mm,kind,0,y0-.005,lambda x:zb(x,r+.034),1.0*h/.135,thread)
    if tails:
        ball(mm,[0,y0,r+.03],[.11,.12,.09],c,12)
        for s,l in((-1,.95),(1,.75)):
            U,Q=np.meshgrid(np.linspace(-1,1,7),np.linspace(0,1,20),indexing='ij');Pt=np.stack([s*(.05+.17*Q)+U*(.070+.045*Q),y0-.02-l*Q*.8,r+.05+l*.42*Q+.05*np.sin(Q*6+s)],2);N=np.zeros_like(Pt);N[...,2]=1;slab(mm,Pt,N,np.where((np.abs(Q-.88)<.05)[...,None],thread,mix(c,c2,.25+.4*np.abs(np.sin(U*3+Q*5)))),.035,c2)
    return mm
P['A_Band','Head']=clothband(A([44,86,206.]),A([22,44,120.]),'gate',A([250,246,232.]))
def guard(S,c,c2,rim,on,h=.470):                                                                                 # a stiff guard over the forearm or the shin, two rims
    m=M();rbox(m,[.18,.16,-.24,-.26],[h,h+.02,h-.01,h-.03],[h,h+.02,h-.01,h-.03],lambda a,y,t,f:mix(c,c2,.15+.5*np.abs(np.sin(a*2))),m=26,n=41,th=.05)
    for y in(.15,-.23):ring(m,y,h+.012,h+.012,.036,rim,.42,57,7)
    return m
# ================================================================ DUNE: the traveller of the desert
OC=A([226,150,58.]);OC2=A([160,92,30.]);CR=A([246,234,206.]);CR2=A([196,168,122.]);RU=A([190,62,44.]);RU2=A([112,30,26.]);UM=A([74,46,42.]);BZ=A([226,178,84.]);BZ2=A([146,98,34.])
def stripes(u,seq):                                                                                              # woven bands: [(from,to,colour),...] over cream
    o=np.broadcast_to(CR,u.shape+(3,)).copy()
    for a,b,c in seq:o=np.where(((u>=a)&(u<b))[...,None],c,o)
    return o
def d_coat():
    mm=M();op=lambda U:.13+.50*np.clip(1-U*1.9,0,1)**1.2
    def col(x,y,z,a,U,S_):
        c=mix(OC,OC2,.18+.32*np.abs(np.sin(a*4+U*2.)));b=np.minimum(S_,1-S_);c=np.where((b<.040)[...,None],np.where((tri(U*9)>.5)[...,None],RU,CR),c);return np.where((U<.05)[...,None],CR,c)
    shell(mm,(.76,-.82),1.20,lambda U:.72+.03*U,col,op,lambda U:2*np.pi-op(U),.075,.50,34,113,OC2);return mm
P['D_Coat','UpperTorso']=d_coat()
def d_skirt():
    mm=M();RX,RZ=(lambda U:1.17+.24*U),(lambda U:.71+.34*U)
    def col(x,y,z,a,U,S_):
        c=mix(OC,OC2,.18+.32*np.abs(np.sin(a*4+U*2.)));zg=.80+.055*(tri(a*5.5)*2-1);c=np.where((np.abs(U-zg)<.050)[...,None],RU,c);c=np.where((U>.925)[...,None],CR,c);return np.where((np.minimum(S_,1-S_)<.05)[...,None],CR,c)
    for a,b,l in((.20,1.42,-1.18),(2*np.pi-1.42,2*np.pi-.20,-1.18),(np.pi-1.45,np.pi+1.45,-1.34)):shell(mm,(.46,l),RX,RZ,col,a,b,.07,.55,40,85,OC2,lambda U,a:.030*U*np.sin(a*9))
    return mm
P['D_Skirt','LowerTorso']=d_skirt()
SEQ=[(.12,.20,RU),(.30,.36,UM),(.40,.56,RU),(.60,.66,UM),(.78,.84,OC)]
def d_mantle():
    mm=M();RX,RZ=(lambda U:.66+.90*U**.75),(lambda U:.62+.42*U**.75);hem=lambda U,a:.10*U**3*(tri(a*3.5)*2-1);Y=lambda U,a:.98-.10*U-.52*U**2.2-hem(U,a)
    shell(mm,Y,RX,RZ,lambda x,y,z,a,U,S_:stripes(U,SEQ)*(1-.10*np.abs(np.sin(a*7)))[...,None],0,2*np.pi,.065,.72,34,145,CR2,lambda U,a:.018*U*np.sin(a*14))
    for k in range(22):                                                                                          # tassels on every point of the hem
        a=2*np.pi*(k+.5)/22;x,z=RX(1.)*e(np.sin(a),.72),-RZ(1.)*e(np.cos(a),.72);y=float(Y(1.,a));t=np.linspace(0,1,5);tube(mm,np.stack([x+.03*np.sin(a)*t,y-.03-.17*t,z-.03*np.cos(a)*t],1),.034*(1+.35*t),RU if k%2 else UM,6)
    b=np.linspace(0,2*np.pi+.02,73);tube(mm,np.stack([.71*np.sin(b),.93+.03*np.sin(3*b),-.69*np.cos(b)],1),.150+.018*np.sin(b*9),mix(RU,RU2,.25+.4*np.abs(np.sin(b*9))),12);return mm
P['D_Mantle','UpperTorso']=d_mantle()
def d_wrap():
    mm=M();n=121;a=np.linspace(-np.pi,np.pi,n);y=np.linspace(-.55,1.02,60);AA,Y=np.meshgrid(a,y,indexing='ij');low=.30-.86*sm(.62,-.05,np.cos(AA));Yc=np.maximum(Y,low);ph=Yc*3.1+.42*np.sin(AA*1.0+.6)+.9*np.maximum(0,-np.cos(AA))*.3;f=ph%1;r=.905+.050*np.sin(np.pi*f)**.6;r=r*np.where(Yc>.48,np.sqrt(np.clip(1-(np.clip(Yc-.48,0,None)/.56)**2.3,0,1)),1)
    c=mix(CR,CR2,np.clip(.80-1.15*np.sin(np.pi*f),0,1));c=np.where(((f>.36)&(f<.47))[...,None],RU,c);mm.add(np.stack([r*np.sin(AA),Yc,-r*np.cos(AA)],2),c,quads(n,60))
    b=np.linspace(-np.pi,np.pi,81);tube(mm,np.stack([.93*np.sin(b),.33-.86*sm(.62,-.05,np.cos(b)),-.93*np.cos(b)],1),.052,mix(CR,CR2,.35),8)
    ball(mm,[.62,.18,.62],[.19,.17,.17],CR,14)
    for j,(l,o) in enumerate(((1.30,0),(1.0,.16))):
        U,Q=np.meshgrid(np.linspace(-1,1,9),np.linspace(0,1,28),indexing='ij');Pt=np.stack([.66+.10*Q+o+U*(.12+.07*Q),.16-l*Q,.72+.30*Q+.05*np.sin(Q*6+j)+.02*np.sin(U*4)],2);N=np.zeros_like(Pt);N[...,2]=1;slab(mm,Pt,N,stripes(Q,[(.70,.76,UM),(.80,.90,RU)])*(1-.12*np.abs(np.sin(U*3+Q*4)))[...,None],.045,CR2)
    # goggles pushed up on the brow: strap, two bronze cups, amber glass
    b=np.linspace(0,2*np.pi+.02,81);tube(mm,np.stack([.985*np.sin(b),.575-.03*np.cos(b),-.985*np.cos(b)],1),.060,A([86,52,38.]),8,(1,.5))
    for k in(-1,1):
        s=k*.30;n_=A([np.sin(s),.10,-np.cos(s)]);n_/=np.linalg.norm(n_);ux=A([np.cos(s),0,np.sin(s)]);uy=np.cross(n_,ux);uy=uy*np.sign(uy[1]);c0=A([.955*np.sin(s),.56,-.955*np.cos(s)]);b=np.linspace(0,2*np.pi+.02,37)
        for q,w,d,cc in((.215,.052,.07,BZ),(.235,.045,.0,BZ2)):tube(mm,c0+n_*d+q*(np.cos(b)[:,None]*ux+np.sin(b)[:,None]*uy),w,cc,8)
        g=np.linspace(0,1,7);G,B=np.meshgrid(g,b,indexing='ij');V=c0+n_*(.06+.055*(1-G[...,None]**2))+.205*G[...,None]*(np.cos(B)[...,None]*ux+np.sin(B)[...,None]*uy);hl=np.exp(-((G*np.cos(B)+.35)**2+(G*np.sin(B)-.40)**2)/.05);f=np.asarray(quads(7,37));vv=V.reshape(-1,3);z_=(np.cross(vv[f[:,1]]-vv[f[:,0]],vv[f[:,2]]-vv[f[:,0]])@n_).sum();raw(mm,V,mix(mix(A([236,120,30.]),A([150,52,20.]),G),WH,hl*.9),f if z_>0 else f[:,::-1])
    tube(mm,A([[-.09,.575,-1.02],[0,.585,-1.05],[.09,.575,-1.02]]),.040,BZ,8);return mm
P['D_Wrap','Head']=d_wrap()
def d_belt():
    mm=M();shell(mm,(.62,.22),1.23,.78,lambda x,y,z,a,U,S_:mix(RU,RU2,.15+.55*np.abs(np.sin(U*9+a*1.5))),0,2*np.pi,.06,.52,12,97,RU2)
    b=np.linspace(0,2*np.pi+.02,37);tube(mm,np.stack([.235*np.cos(b),.42+.235*np.sin(b),-.90+0*b],1),.052,BZ,9);ball(mm,[0,.42,-.87],[.22,.22,.06],BZ2,18);mark(mm,'dune',0,.41,-.935,.95,CR,.026)
    for k,l in((-1,.62),(1,.80)):U,Q=np.meshgrid(np.linspace(-1,1,7),np.linspace(0,1,16),indexing='ij');Pt=np.stack([-.62+k*.10*Q+k*.07+U*.085,.26-l*Q,-.84-.14*Q],2);N=np.zeros_like(Pt);N[...,2]=-1;slab(mm,Pt,N,np.where((Q>.86)[...,None],CR,mix(RU,RU2,.2+.4*np.abs(U))),.04,RU2)
    for s in(-1,1):                                                                                              # two open pouches of sand on the hips
        o=M();lathe(o,[[0,-.30],[.17,-.29],[.25,-.18],[.26,.02],[.21,.15],[.24,.22],[.22,.25],[.17,.20]],33,lambda r,y,a:mix(A([128,76,46.]),A([74,40,26.]),.25+.4*np.abs(np.sin(a*3))));w,c,t=o.out();w=A(w);mm.v.append(np.stack([w[:,0]+s*1.36,w[:,1]+.08,w[:,2]+.20],1));mm.c.append(A(c));mm.t.append(np.asarray(t)+mm.n);mm.n+=len(w);ball(mm,[s*1.36,.27,.20],[.19,.11,.19],A([232,192,122.]),12);b=np.linspace(0,6.33,24);tube(mm,np.stack([s*1.36+.225*np.cos(b),.22+0*b,.20+.225*np.sin(b)],1),.030,RU,6)
    n=41;X,B=np.meshgrid(np.linspace(-.86,.86,40),np.linspace(-np.pi,np.pi,n),indexing='ij');sp=.27*np.clip((.88-np.abs(X))/.05,0,1)**.5;V=np.stack([X,.36+sp*np.sin(B),1.06+sp*np.cos(B)],2);mm.add(V,stripes(tri(X*1.45),[(.10,.25,RU),(.42,.52,UM),(.70,.90,OC)]),quads(40,n))   # his bedroll
    for x in(-.42,.42):b=np.linspace(0,6.33,30);tube(mm,np.stack([x+0*b,.36+.29*np.cos(b),1.06+.29*np.sin(b)],1),.040,A([86,52,38.]),7)
    return mm
P['D_Belt','LowerTorso']=d_belt()
# ================================================================ TIDE: the fisherman of the coast
NV=A([42,58,104.]);NV2=A([22,30,62.]);CO=A([240,104,80.]);CO2=A([164,52,44.]);SW=A([232,200,124.]);SW2=A([158,116,56.]);FO=A([232,242,240.])
def e_coat():
    mm=M()
    def col(x,y,z,a,U,S_):c=mix(NV,NV2,.2+.35*np.abs(np.sin(a*4+U*2)));b=np.minimum(S_,1-S_);return np.where((b<.035)[...,None],FO,c)
    a0=lambda U:.42-.95*U;shell(mm,(.76,-.82),1.20,.73,col,a0,lambda U:2*np.pi+a0(U)-.05,.075,.50,30,113,NV2);return mm
P['E_Coat','UpperTorso']=e_coat()
def e_skirt():
    mm=M()
    def col(x,y,z,a,U,S_):
        c=mix(NV,NV2,.2+.35*np.abs(np.sin(a*4+U*2)));w=.74+.060*np.sin(a*11);c=np.where((U>w)[...,None],mix(A([92,156,196.]),NV,.1),c);c=np.where((np.abs(U-w)<.030)[...,None],FO,c);w2=.88+.045*np.sin(a*11+1.6);return np.where((np.abs(U-w2)<.022)[...,None],FO,c)
    for a,b,l in((-.85,1.40,-1.05),(1.62,np.pi+1.30,-1.18),(np.pi+1.45,2*np.pi-1.0,-1.05)):shell(mm,(.46,l),lambda U:1.17+.22*U,lambda U:.71+.30*U,col,a,b,.07,.55,44,73,NV2,lambda U,a:.028*U*np.sin(a*8))
    return mm
P['E_Skirt','LowerTorso']=e_skirt()
def e_cape():                                                                                                    # a rain cape of straw, three rows, each strand its own
    mm=M();r=np.random.RandomState(8);p=.72
    for i,(y0,y1,k0,k1,n) in enumerate(((.60,-.34,1.02,1.20,74),(.80,.02,.88,1.13,68),(.98,.40,.66,1.02,58))):
        shell(mm,lambda U,a:y0+(y1+.16-y0)*(.25*U+.75*U**1.7),lambda U:1.62*(k0*.92+(k1-k0*.92)*U**.7)*.97,lambda U:1.06*(k0*.92+(k1-k0*.92)*U**.7)*.97,mix(SW2,INK,.10),0,2*np.pi,.05,p,10,73,SW2)
        for j in range(n):
            a=2*np.pi*(j+r.rand()*.7)/n;t=np.linspace(0,1,7);k=k0*.95+(k1-k0*.95)*t**.7+.03*r.rand();yy=y0+(y1-.14*r.rand()-y0)*(.25*t+.75*t**1.7);aa=a+.05*(r.rand()-.5)*t;tube(mm,np.stack([1.62*k*e(np.sin(aa),p),yy,-1.06*k*e(np.cos(aa),p)],1),.072*(1-.45*t),mix(SW,SW2,.08+.62*r.rand()**1.6),5,(1,.55))
    ring(mm,.96,.80,.78,.075,CO,.9);ball(mm,[0,.90,-.86],[.13,.13,.09],CO,12)
    for k in(-1,1):t=np.linspace(0,1,9);tube(mm,np.stack([k*(.05+.10*t),.86-.52*t,-.92-.14*np.sin(t*2.2)],1),.042,CO,7);ball(mm,[k*.15,.32,-1.04],[.055,.075,.055],FO,8)
    return mm
P['E_Cape','UpperTorso']=e_cape()
def e_hat():
    mm=M();n=121;a=np.linspace(-np.pi,np.pi,n);u=np.linspace(0,1,34);AA,U=np.meshgrid(a,u,indexing='ij');r=.02+1.50*U;y=1.40-.92*U**1.25+.012*np.sin(AA*44)*U;c=mix(SW,SW2,np.clip(.12+.30*np.abs(np.sin(AA*44))+.45*(np.abs(((U*8)%1)-.5)>.42),0,1));c=np.where(((U>.60)&(U<.72))[...,None],CO,c);w=.66+.030*np.sin(AA*14);c=np.where((np.abs(U-w)<.014)[...,None],FO,c);V=np.stack([r*np.sin(AA),y,-r*np.cos(AA)],2);mm.add(V,c,quads(n,34));f=np.asarray(quads(n,34));v=V-A([0,.05,0]);vv=v.reshape(-1,3);s=np.cross(vv[f[:,1]]-vv[f[:,0]],vv[f[:,2]]-vv[f[:,0]])[:,1].sum();raw(mm,v,mix(SW2,INK,.25),f if s<0 else f[:,::-1])
    b=np.linspace(0,2*np.pi+.02,90);tube(mm,np.stack([1.52*np.cos(b),.475+0*b,1.52*np.sin(b)],1),.050,SW2,7);ball(mm,[0,1.42,0],[.12,.12,.12],CO,12)
    n=97;a=np.linspace(-np.pi,np.pi,n);y=np.linspace(-.40,.62,24);AA,Y=np.meshgrid(a,y,indexing='ij');Yc=np.maximum(Y,.32-.70*sm(.60,.0,np.cos(AA)));r=.880+.016*np.sin(Yc*16+AA*2);mm.add(np.stack([r*np.sin(AA),Yc,-r*np.cos(AA)],2),mix(NV,NV2,.15+.4*np.abs(np.sin(Yc*8+AA))),quads(n,24));return mm
P['E_Hat','Head']=e_hat()
def e_mask():
    mm=M();n=97;a=np.linspace(-np.pi,np.pi,n);y=np.linspace(-.86,-.08,24);AA,Y=np.meshgrid(a,y,indexing='ij');Yc=np.minimum(Y,-.13+.05*np.cos(AA));r=.872+.020*np.sin(Yc*20+AA*3)+.05*sm(-.55,-.86,Yc);w=-.52+.05*np.sin(AA*12);mm.add(np.stack([r*np.sin(AA),Yc,-r*np.cos(AA)],2),np.where((np.abs(Yc-w)<.030)[...,None],FO,mix(CO,CO2,.10+.45*np.abs(np.sin(Yc*10+AA*1.5)))),quads(n,24));return mm
P['E_Mask','Head']=e_mask()
def e_belt():
    mm=M();b=np.linspace(0,2*np.pi+.02,161)
    for j in(0,1):
        for q in(0,np.pi):f=b*17+q;rr=.055;tube(mm,np.stack([(1.25+rr*np.cos(f))*e(np.sin(b),.55),.50-.17*j+rr*np.sin(f),-(.80+rr*np.cos(f))*e(np.cos(b),.55)],1),.062,mix(FO,A([176,168,140.]),.15+.35*(q>0)),7)
    ball(mm,[-.50,.42,-.90],[.15,.17,.11],FO,12)
    for k in(-1,1):t=np.linspace(0,1,10);tube(mm,np.stack([-.50+k*.10*t,.32-.60*t,-.92-.10*np.sin(t*2)],1),.052,FO,7);ball(mm,[-.50+k*.10,-.30,-1.0],[.075,.10,.075],mix(FO,A([176,168,140.]),.4),8)
    c0=A([1.42,.02,-.10]);n=41;a=np.linspace(-np.pi,np.pi,n);ph=np.linspace(-1.5,1.5,22);PH,B=np.meshgrid(ph,a,indexing='ij');V=c0+.36*np.stack([np.cos(PH)*np.sin(B),np.sin(PH),-np.cos(PH)*np.cos(B)],2);hl=np.exp(-((PH-.6)**2+(B-.5)**2)/.09);mm.add(V,mix(mix(A([90,208,170.]),A([24,112,104.]),.5-.5*np.sin(PH)),WH,hl),quads(22,n))   # the glass float in its net
    for k in range(6):f=k*np.pi/3;t=np.linspace(-1.5,1.5,22)
    for k in range(6):
        for s in(-1,1):f=k*np.pi/3+s*.55*np.linspace(-1.5,1.5,24);t=np.linspace(-1.5,1.5,24);tube(mm,c0+.385*np.stack([np.cos(t)*np.sin(f),np.sin(t),-np.cos(t)*np.cos(f)],1),.020,SW,5)
    tube(mm,A([[1.42,.40,-.10],[1.36,.52,-.05],[1.24,.55,0]]),.035,SW,7);return mm
P['E_Belt','LowerTorso']=e_belt()
# ================================================================ STORM: the lightning rider
VI=A([84,62,150.]);VI2=A([44,30,88.]);LQ=A([240,238,230.]);LQ2=A([186,184,196.]);GO=A([250,206,62.]);GO2=A([170,118,18.]);CU=A([224,132,76.]);CU2=A([140,66,36.]);HP=A([250,240,196.]);HP2=A([206,176,96.])
def f_plate():
    mm=M()
    def col(x,y,z,a,U,S_):
        c=mix(LQ,LQ2,.10+.35*np.abs(np.sin(a*2)));z_=.80+.090*(tri(a*3.5)*2-1);c=np.where((U>z_)[...,None],VI,c);return np.where((np.abs(U-z_)<.042)[...,None],GO,c)
    shell(mm,(.74,-.34),lambda U:1.16+.05*np.sin(U*3),lambda U:.70+.09*np.sin(U*2.6),col,0,2*np.pi,.10,.45,40,129,LQ2)
    for j in range(2):shell(mm,(-.26-.24*j,-.56-.24*j),lambda U:1.17+.05*U,lambda U:.71+.05*U,lambda x,y,z,a,U,S_:np.where((U>.80)[...,None],GO,mix(VI,VI2,.15+.35*(tri(a*4)>.86)+.2*U)),0,2*np.pi,.07,.50,10,113,VI2)
    mark(mm,'bolt',0,.27,-.845,2.6,GO,.030);return mm
P['F_Plate','UpperTorso']=f_plate()
def f_shoulder():                                                                                                # one big shoulder guard, three lames
    mm=M()
    for j in range(3):
        u=np.linspace(0,1,14);a=np.linspace(-np.pi/2-.62,np.pi/2+.62,57);U,B=np.meshgrid(u,a,indexing='ij');R=.42+.36*np.sin(np.clip(U,0,1)*1.45)+.10*j;y=.74-.10*U-.34*U**2-.27*j;Pt=np.stack([-.04+R*1.12*np.cos(B)+.16*j*np.cos(B),y+.10,-R*1.06*np.sin(B)],2);N=np.stack([np.cos(B)*.6,.8+0*B,-np.sin(B)*.6],2);slab(mm,Pt,N,np.where((U>.84)[...,None],GO,mix(LQ if j==0 else VI,LQ2 if j==0 else VI2,.15+.4*np.abs(np.sin(B*3)))),.09,GO2)
    return mm
_o=f_shoulder();_v,_c,_t=_o.out();P['F_Shoulder','UpperTorso']=(A(_v)*A([.92,.92,.95])+A([1.30,.04,0]),A(_c),np.asarray(_t))
def f_collar():
    mm=M();shell(mm,lambda U,a:1.20-.52*U+.10*np.abs(np.sin(a/2)),lambda U:.86-.10*U,lambda U:.84-.12*U,lambda x,y,z,a,U,S_:np.where((U<.16)[...,None],GO,mix(VI,VI2,.2+.4*np.abs(np.sin(a*3)))),.55,2*np.pi-.55,.075,.85,14,97,GO2);return mm
P['F_Collar','UpperTorso']=f_collar()
def f_rods():                                                                                                    # two copper rods crossed on his back, coils and round tips
    mm=M()
    for s in(-1,1):
        p0,p1=A([s*.95,-1.0,.98]),A([-s*1.25,2.05,1.02+.05*s]);t=np.linspace(0,1,12)[:,None];tube(mm,p0+(p1-p0)*t,.062,CU,9);d=(p1-p0)/np.linalg.norm(p1-p0);ux=np.cross(d,A([0,0,1.]));uz=A([0,0,1.]);b=np.linspace(0,2*np.pi*6,120);c=p0+(p1-p0)*(.72+.13*b/b[-1])[:,None];tube(mm,c+.115*(np.cos(b)[:,None]*ux+np.sin(b)[:,None]*uz),.030,GO,6);ball(mm,p1,[.17,.17,.17],GO,16);ball(mm,p0,[.10,.10,.10],CU2,10)
    ball(mm,(A([0,.42,1.0])),[.17,.17,.12],VI,12);return mm
P['F_Rods','UpperTorso']=f_rods()
def f_hair():
    mm=M();r=np.random.RandomState(4);n=61;a=np.linspace(-np.pi,np.pi,n);y=np.linspace(-.35,.76,18);AA,Y=np.meshgrid(a,y,indexing='ij');Yc=np.maximum(Y,.42-.84*sm(.60,-.05,np.cos(AA)));rr=.785-.17*np.clip((np.abs(Yc)-.38)/.37,0,1)**2;DK,DK2=A([70,52,50.]),A([40,28,30.]);mm.add(np.stack([rr*np.sin(AA),Yc,-rr*np.cos(AA)],2),mix(DK,DK2,.3),quads(n,18));TT,Q=np.meshgrid(np.linspace(0,1,10),a,indexing='ij');q_=.62*np.sqrt(np.clip(1-TT**2,0,1));mm.add(np.stack([q_*np.sin(Q),.745+.10*TT,-q_*np.cos(Q)],2),mix(DK,DK2,.3),quads(10,n))
    for i,(h,b,l,w) in enumerate(((.62,-.62,.62,.24),(.74,-.40,.86,.29),(.82,-.12,1.02,.32),(.80,.18,1.02,.32),(.70,.44,.92,.30),(.48,.64,.80,.27),(.18,.74,.62,.23))):  # one crest, big locks swept back
        for s in(-1,0,1):
            t=np.linspace(0,1,12);k=(l*(1. if s==0 else .74));up=A([s*.34,.95-.16*i,-.18+.20*i]);up/=np.linalg.norm(up);p=A([s*.15,h,b])+up*(k*t)[:,None]+A([0,0,1.])*(.34*k*t**2)[:,None];tube(mm,p,w*(1-t**1.5)**.8*(1 if s==0 else .82)+.004,mix(HP2,HP,np.clip(t*1.3+.1*s,0,1)),9)
    join(mm,clothband(A([52,40,92.]),A([28,20,52.]),'bolt',GO,y0=.36,r=.870,h=.115));return mm
P['F_Hair','Head']=f_hair()
def f_belt():
    mm=M();shell(mm,(.62,.26),1.23,.78,lambda x,y,z,a,U,S_:mix(GO,GO2,.10+.50*np.abs(np.sin(U*8+a))),0,2*np.pi,.06,.52,12,97,GO2)
    for a,b in((-.42,.42),(np.pi-.55,np.pi+.55)):shell(mm,(.30,-1.12),lambda U:1.17+.1*U,lambda U:.80+.24*U,lambda x,y,z,a,U,S_:np.where(((U>.88)|(np.minimum(S_,1-S_)<.10))[...,None],GO,np.where((np.abs(U-(.60+.12*(tri(S_*2.5)*2-1)))<.045)[...,None],LQ,mix(VI,VI2,.2+.3*U))),a,b,.07,.60,30,41,VI2)
    b=np.linspace(0,2*np.pi+.02,5)+np.pi/4;tube(mm,np.stack([.30*np.cos(b),.43+.22*np.sin(b),-.90+0*b],1),.050,LQ,7);return mm
P['F_Belt','LowerTorso']=f_belt()
for S in('Left','Right'):
    P['D_Arm'+S,S+'LowerArm']=guard(S,A([136,80,48.]),A([80,42,26.]),BZ,'LowerArm');P['D_Shin'+S,S+'LowerLeg']=wraps(S,CR,CR2,'LowerLeg')
    P['E_Arm'+S,S+'LowerArm']=wraps(S,FO,A([150,164,176.]),'LowerArm');P['E_Shin'+S,S+'LowerLeg']=guard(S,CO,CO2,FO,'LowerLeg')
    P['F_Arm'+S,S+'LowerArm']=guard(S,LQ,LQ2,GO,'LowerArm');P['F_Shin'+S,S+'LowerLeg']=guard(S,VI,VI2,GO,'LowerLeg')
# ---------------------------------------------------------------- faces: no paint, only eyes and brows
P['D_Calm','Head']=face('x',False,A([92,54,36.]),A([120,74,30.]));P['D_Shock','Head']=face('x',True,A([92,54,36.]),INK);P['E_Calm','Head']=face('x',False,A([44,46,66.]),A([40,120,150.]),mouth=False);P['F_Calm','Head']=face('x',False,A([206,170,80.]),A([150,96,210.]))
P.pop(('P_Swirl','-'),None)
out={k:v if isinstance(v,tuple) else v.out() for k,v in P.items()};old=pickle.load(open('/home/claude/cm/serie/j14/ramen.pkl','rb'))
for k in(('A_AvYell','Head'),('A_AvWide','Head'),('A_AvAngry','Head'),('A_AvSad','Head'),('P_Puff','-'),('P_Chunk1','-'),('P_Chunk2','-'),('P_Chunk3','-')):out[k]=old[k]
for n,q in pickle.load(open('sandstone.pkl','rb')).items():
    if n!='Swirl':out['P_'+n,'-']=q
pickle.dump(out,open('clans.pkl','wb'));print({k[0]:len(v[2]) for k,v in out.items() if k[0][0] in 'DEF'},len(out))
