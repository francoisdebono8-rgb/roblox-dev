"""The Tollkeeper, third design (21/12 23 h 27, François: « trop enfantin », « on dirait
un perso lego », wrists and legs not understood): an adult wanderer with real
proportions, one mesh per bone, each modelled from its own joint. An original
character; his gear is what every shinobi tale shares (kunai, scroll, mail, tabi)."""
import numpy as np
import percepteur_model as B
from percepteur_model import A,M,mix,sm,curve,slab,tube,ball,norms,quads,coin,star,lock,GOLD,INK
P={}
CHAR=A([50,52,62.]);CHAR2=A([25,26,34.]);COAT=A([74,80,98.]);COAT2=A([38,42,56.]);RUSTY=A([138,62,56.]);RUSTY2=A([74,28,32.]);LEA=A([104,70,46.]);LEA2=A([58,37,25.]);STEEL=A([150,158,170.]);STEEL2=A([84,90,102.])
LINEN=A([196,184,158.]);LINEN2=A([128,114,92.]);SK=A([226,180,142.]);SK2=A([180,128,98.]);HR=A([70,54,48.]);HR2=A([30,22,22.]);PAPER=A([226,212,178.])
# bone -> (parent, where its joint is in the parent)
BONES=[('LowerTorso',None,(0,3.05,0)),('UpperTorso','LowerTorso',(0,.20,0)),('Head','UpperTorso',(0,1.50,-.02))]
for s,k in(('Left',-1),('Right',1)):
    BONES+=[(s+'UpperArm','UpperTorso',(k*.65,1.235,0)),(s+'LowerArm',s+'UpperArm',(k*.02,-1.0,0)),(s+'Hand',s+'LowerArm',(0,-.92,0)),(s+'UpperLeg','LowerTorso',(k*.27,-.08,0)),(s+'LowerLeg',s+'UpperLeg',(0,-1.30,0)),(s+'Foot',s+'LowerLeg',(0,-1.28,0))]
OFF={}
for b,p,o in BONES: OFF[b]=tuple(A(o)+(A(OFF[p]) if p else 0))
def loft(mm,Y,RX,RZ,CX=0,CZ=0,n=49,m=30,fold=None,col=CHAR,pw=1.,th=.03,inner=False,span=(-np.pi,np.pi),off=0.):
    k=len(Y);s=np.linspace(0,1,k);t=np.linspace(0,1,m);g=lambda q:curve(s,np.broadcast_to(A(q,dtype=float) if np.ndim(q) else np.full(k,float(q)),k).copy(),t)
    a=np.linspace(*span,n);AA,T=np.meshgrid(a,t,indexing='ij');rx,rz,cx,cz,y=(np.broadcast_to(g(q),AA.shape) for q in(RX,RZ,CX,CZ,Y));rx=rx+off;rz=rz+off
    sx,cs=np.sin(AA),np.cos(AA);x=cx+rx*np.sign(sx)*np.abs(sx)**pw;z=cz-rz*np.sign(cs)*np.abs(cs)**pw;N=np.stack([(x-cx)/rx**2,0*x,(z-cz)/rz**2],2);N/=np.maximum(np.linalg.norm(N,axis=2,keepdims=True),1e-9)
    f=fold(AA,y,T) if fold else 0*x;C=col(AA,y,T,f) if callable(col) else np.broadcast_to(col,x.shape+(3,));slab(mm,np.stack([x,y,z],2)+N*np.asarray(f)[...,None],N,C,th,back=inner);return mm
def cloth(c,c2,g=16): return lambda a,y,t,f: mix(c,c2,np.clip(.40-g*f,0,1)*.85)
def strip(mm,P0,P1,w,nrm,off,C,bow=0,n=26,th=.03):
    """a flat strap laid from P0 to P1, facing nrm"""
    P0,P1,nrm=A(P0,dtype=float),A(P1,dtype=float),A(nrm,dtype=float);nrm/=np.linalg.norm(nrm);t=np.linspace(0,1,n);u=np.linspace(-1,1,5);T,U=np.meshgrid(t,u,indexing='ij');d=P1-P0;s=np.cross(d,nrm);s/=np.linalg.norm(s)
    Pt=P0+d*T[...,None]+s*(U*w)[...,None]+nrm*(off+bow*np.sin(T*np.pi)-.012*U**4)[...,None];slab(mm,Pt,0*Pt+nrm,mix(C,C*.6,np.abs(U)**4*.8),th)
def kunai(mm,c,d,l=.34,side=(0,0,1.)):
    """a throwing knife: leaf blade, wrapped grip, ring"""
    c,d,sd=A(c,dtype=float),A(d,dtype=float),A(side,dtype=float);d/=np.linalg.norm(d);w=np.cross(d,sd);w/=np.linalg.norm(w);n=np.cross(w,d)
    V=A([c,c+d*l*.32+w*l*.17,c+d*l,c+d*l*.32-w*l*.17,c+d*l*.34+n*l*.05,c+d*l*.34-n*l*.05]);mm.add(V,[STEEL*.6,STEEL*1.2,STEEL*1.2,STEEL*1.2,STEEL*.7,STEEL*.7],[[0,1,4],[1,2,4],[2,3,4],[3,0,4],[1,0,5],[2,1,5],[3,2,5],[0,3,5]])
    t=np.linspace(0,1,12);tube(mm,c-d*l*.55*t[:,None],.028,mix(LINEN,LINEN2,.5+.5*np.sin(t*40)),8);b=np.linspace(0,2*np.pi+.2,18);q=c-d*l*.70;tube(mm,q+d*(.052*np.cos(b))[:,None]+w*(.052*np.sin(b))[:,None],.013,STEEL*.7,6)
# ------------------------------------------------------------------ the head
KY=A([.10,.16,.24,.36,.50,.64,.78,.92,1.03,1.10])
def hw(y): return curve(KY,A([.09,.165,.245,.315,.350,.362,.360,.320,.205,.02]),np.clip(y,.10,1.10))
def hf(y): return curve(KY,A([.355,.400,.408,.398,.392,.396,.396,.345,.225,.02]),np.clip(y,.10,1.10))
def hb(y): return curve(KY,A([-.02,.02,.10,.24,.36,.42,.43,.38,.25,.02]),np.clip(y,.10,1.10))
def zf(x,y):
    g=lambda cx,cy,sx,sy:np.exp(-((x-cx)/sx)**2-((y-cy)/sy)**2);w=hw(y);ax=np.abs(x)
    f=hf(y)*np.clip(1-np.abs(np.clip(x/w,-.999,.999))**2.3,0,1)**.5
    d=.085*np.exp(-(x/.040)**2)*sm(.66,.45,y)*sm(.385,.43,y)+.035*g(0,.430,.062,.030)+.026*np.exp(-((y-.690)/.034)**2)*sm(.03,.10,ax)*(1-sm(.22,.30,ax))-.020*(g(.140,.625,.075,.036)+g(-.140,.625,.075,.036))+.018*(g(.20,.50,.07,.06)+g(-.20,.50,.07,.06))+.020*g(0,.315,.085,.022)+.017*g(0,.275,.07,.02)+.026*g(0,.165,.07,.04)-.016*g(0,.225,.08,.02)
    return -(f+d)
class Draw:
    """flat shapes with clean edges, laid on the face"""
    def __init__(s,mm): s.m=mm
    def put(s,V,C,T):
        a,b,d=V[T[:,0]],V[T[:,1]],V[T[:,2]];T=T[:,::-1] if np.cross(b-a,d-a)[:,2].sum()>0 else T;s.m.v.append(V);s.m.c.append(np.broadcast_to(np.asarray(C,float),V.shape).copy());s.m.t.append(T+s.m.n);s.m.n+=len(V)
    def fill(s,Q,col,off,r=5):
        Q=np.asarray(Q,float);c=Q.mean(0);n=len(Q);V=np.concatenate([c+(Q-c)*(1-k/r) for k in range(r)]+[c[None]]);T=[]
        for k in range(r-1):
            for i in range(n):j=(i+1)%n;T+=[[k*n+i,k*n+j,(k+1)*n+j],[k*n+i,(k+1)*n+j,(k+1)*n+i]]
        T+=[[(r-1)*n+i,(r-1)*n+(i+1)%n,r*n] for i in range(n)];s.put(np.c_[V,zf(V[:,0],V[:,1])-off],col(V) if callable(col) else col,A(T).astype(int))
    def path(s,Q,n):
        Q=np.asarray(Q,float);q=np.vstack([2*Q[0]-Q[1],Q,2*Q[-1]-Q[-2]]);o=[]
        for t in np.linspace(0,len(Q)-1-1e-6,n):
            i=int(t);f=t-i;a,b,c,d=q[i:i+4];o.append(.5*(2*b+(c-a)*f+(2*a-5*b+4*c-d)*f*f+(3*b-a-3*c+d)*f**3))
        return A(o)
    def line(s,Q,w0,w1,wm,col,off,n=24):
        q=s.path(Q,n);t=np.gradient(q,axis=0);t/=np.linalg.norm(t,axis=1,keepdims=True);nn=np.stack([-t[:,1],t[:,0]],1);u=np.linspace(0,1,n);w=(w0+(w1-w0)*u+wm*np.sin(u*np.pi))[:,None]/2;V=np.concatenate([q+nn*w,q,q-nn*w]);T=[]
        for r in range(2):
            for i in range(n-1):a=r*n+i;T+=[[a,a+1,a+n+1],[a,a+n+1,a+n]]
        s.put(np.c_[V,zf(V[:,0],V[:,1])-off],col,A(T))
def head():
    mm=M();loft(mm,[-.12,.05,.20,.34],[.24,.170,.160,.17],[.21,.165,.165,.17],CZ=[.02,.02,.03,.06],n=33,m=12,col=lambda a,y,t,f:mix(SK2*.9,SK,sm(-.05,-.12,y)*0+.25))
    n=91;a=np.linspace(-np.pi,np.pi,n);y=np.concatenate([np.linspace(.10,.80,64),np.linspace(.81,1.10,16)]);AA,Y=np.meshgrid(a,y,indexing='ij');s=np.sin(AA);c=np.cos(AA);X=hw(Y)*np.sign(s)*np.abs(s)**.92;Z=np.where(c>0,zf(X,Y),hb(Y)*np.abs(c)**.95)
    Pt=np.stack([X,Y,Z],2);N=np.stack([X,(Y-.55)*.4,Z],2);N/=np.maximum(np.linalg.norm(N,axis=2,keepdims=True),1e-9)
    ax=np.abs(X);beard=sm(.40,.27,Y)*sm(.05,.20,ax+.35*sm(.26,.18,Y))*(c>-.2);side=sm(.55,.66,Y)*sm(.255,.300,ax)*(c<.80);cheek=sm(.52,.36,Y)*sm(.17,.27,ax)
    C=mix(SK,SK2,.55*cheek*(c>0)+.5*np.exp(-((Y-.60)/.03)**2)*(np.abs(ax-.10)<.07)*(c>0));C=mix(C,HR*1.15,.72*beard);C=mix(C,HR*1.05,.88*np.clip(side,0,1));slab(mm,Pt,N,C,.02,back=False)
    D=Draw(mm);INKC=A([26,18,22.])
    for k in(-1,1):
        E=D.path(A([[.060,.606],[.095,.626],[.150,.640],[.208,.638],[.232,.626],[.194,.604],[.130,.596],[.060,.606]])*A([k,1]),34)[:-1];D.fill(E,A([240,232,220.]),.004)
        q=np.linspace(0,2*np.pi,26,endpoint=False);cx=k*.142;cy=.620
        for r,col,o in((.033,INKC,.007),(.027,lambda V:mix(A([150,104,52.]),A([72,42,26.]),sm(-.02,.02,V[:,1]-cy)),.0095),(.012,INKC,.012)):
            e=np.stack([cx+r*np.cos(q),np.clip(cy+r*np.sin(q),.598,.6345)],1);D.fill(e,col,o,4)
        D.fill(np.stack([cx+.010+.0055*np.cos(q),cy+.010+.0055*np.sin(q)],1),A([255,255,255.]),.0145,2)
        D.line(A([[.046,.596],[.095,.629],[.150,.645],[.210,.644],[.254,.626]])*A([k,1]),.010,.004,.016,INKC,.013);D.line(A([[.090,.597],[.150,.590],[.215,.606]])*A([k,1]),.003,.004,.003,SK2*.55,.007)
        D.line(A([[.085,.668],[.150,.681],[.215,.668]])*A([k,1]),.003,.003,.003,SK2*.62,.004);D.line(A([[.075,.575],[.125,.560],[.175,.568]])*A([k,1]),.002,.002,.005,SK2*.78,.003)   # lids, tired eyes
        lift=.012 if k>0 else 0;D.line(A([[.030,.640],[.105,.672+lift],[.195,.706+lift],[.270,.694+lift]])*A([k,1]),.034,.006,.010,HR2,.012)
    D.line([[-.036,.424],[-.018,.414],[0,.420],[.018,.414],[.036,.424]],.004,.004,.004,SK2*.5,.006);D.line([[-.112,.300],[-.05,.307],[0,.310],[.05,.307],[.112,.303]],.005,.006,.005,A([92,44,38.]),.007);D.line([[-.045,.262],[0,.257],[.045,.262]],.002,.002,.005,SK2*.7,.004)
    D.line([[.045,.445],[.080,.415],[.100,.370]],.002,.002,.004,SK2*.72,.004);D.line([[-.045,.445],[-.080,.415],[-.100,.370]],.002,.002,.004,SK2*.72,.004)
    for k in(-1,1):D.line(A([[.018,.640],[.026,.675],[.020,.705]])*A([k,1]),.003,.002,.004,SK2*.60,.004)
    D.line([[-.215,.800],[-.190,.700],[-.205,.600],[-.165,.500],[-.185,.395]],.006,.005,.012,A([198,120,102.]),.010,30)                                                                            # the scar
    for k in(-1,1):ball(mm,[k*.355,.56,.03],[.045,.10,.065],SK,14)
    return mm
P['Head','Head']=head()
def hair():
    """combed back, short on the sides, tied low; two strands have come loose"""
    mm=M();r=np.random.RandomState(3)
    for k in range(37):
        q=(k-18)/18.;arch=np.sqrt(1-.62*q*q);x0=.325*q;y0=.905-.235*q*q+.010*r.randn();t=np.linspace(0,1,22);w=.050+.012*r.rand();lift=.012+.022*r.rand()+(.040+.035*r.rand())*np.exp(-((t-.13)/.15)**2)*arch
        ph=.52+t*(2.62-.25*abs(q));cy=.60;top=(.500*arch+lift);yy=cy+top*np.sin(ph);zz=-(.435*(.55+.45*arch)+lift)*np.cos(ph)+.02;xx=x0*(1.10*(1-sm(.45,1,t))+.22*sm(.45,1,t))+.010*np.sin(t*7+k)
        s_=sm(0,.09,t);p=np.stack([xx,yy*s_+(1-s_)*y0,zz*s_+(1-s_)*(zf(A([x0]),A([y0]))[0]+.004)],1);p[:,1]-=.13*sm(.70,1,t)
        tube(mm,p,w*(.35+.65*sm(0,.16,t))*(1-.40*t),mix(HR*(1+.13*r.randn()),HR2,.35+.35*np.cos(t*8+k)),8,(1.,.60),A([1,0,0.]))
    ball(mm,[0,.60,.12],[.352,.458,.350],HR2,22);ball(mm,[0,.66,.135],[.372,.440,.345],HR2,26);b=np.linspace(0,2*np.pi+.1,20)
    for o in(0,.05):tube(mm,np.stack([.085*np.cos(b),.43+.085*np.sin(b),.50+o+0*b],1),.024,RUSTY,6)
    for k in range(7):a=k*.9;lock(mm,[.05*np.cos(a),.43+.05*np.sin(a),.52],[.10*np.cos(a),.02+.10*np.sin(a*2),.66+.05*np.sin(a)],[0,.02,.07],.062,.8,HR,HR2,12)
    lock(mm,[-.07,.90,-.36],[-.15,.50,-.475],[-.05,.06,-.10],.030,.7,HR,HR2,18,A([1,0,0.]));lock(mm,[-.02,.91,-.36],[-.075,.60,-.485],[.02,.06,-.10],.024,.7,HR,HR2,18,A([1,0,0.]));return mm
P['Hair','Head']=hair()
# ------------------------------------------------------------------ the trunk
TY=[-.14,.05,.35,.70,1.00,1.24,1.40,1.52];TX=[.40,.395,.44,.52,.565,.545,.36,.19];TZ=[.27,.262,.285,.325,.345,.31,.235,.185]
def trunk():
    mm=M();loft(mm,TY,TX,TZ,m=44,n=61,pw=.94,off=-.075,fold=lambda a,y,t:.012*np.sin(a*6+y*9)*sm(.6,.0,y)+.008*np.sin(a*11-y*14)*sm(.5,0,y),col=cloth(CHAR2*1.25,INK,22))
    s1=.078                                                                         # the coat, open on the chest, crossed at the belt
    def fr(y): return .23+.62*sm(.10,1.35,y)
    k=61;t=np.linspace(0,1,40);u=np.linspace(0,1,k);U,T=np.meshgrid(u,t,indexing='ij');y=-.16+1.60*T;s=(y-TY[0])/(TY[-1]-TY[0]);g=lambda q:curve(A([(v-TY[0])/(TY[-1]-TY[0]) for v in TY]),A(q),s)
    a0=fr(y)*.80;a=a0+(2*np.pi-2*a0)*U;rx,rz=g(TX)+s1+.05*sm(.3,-.1,y),g(TZ)+s1+.05*sm(.3,-.1,y);sx,cs=np.sin(a),np.cos(a);x=rx*np.sign(sx)*np.abs(sx)**.94;z=-rz*np.sign(cs)*np.abs(cs)**.94;N=np.stack([x/rx**2,0*x+.25*sm(1.1,1.4,y),z/rz**2],2);N/=np.linalg.norm(N,axis=2,keepdims=True)
    f=.014*np.sin(a*5+y*7)*sm(.9,.1,y)+.010*np.sin(a*9-y*11)+.012*np.exp(-((np.minimum(U,1-U))/.012)**2);C=mix(COAT,COAT2,np.clip(.42-17*f,0,1)*.9);e=np.minimum(U,1-U)<.035;C=np.where(e[...,None],RUSTY*.92,C);slab(mm,np.stack([x,y,z],2)+N*f[...,None],N,C,.085,CHAR2)
    return mm
P['Trunk','UpperTorso']=trunk()
def gear():
    """the hood let down, the scarf, the strap and its knives, the scroll, the sword"""
    mm=M();n=73;a=np.linspace(np.pi,3*np.pi,n);b=np.linspace(0,2*np.pi,19);AA,BB=np.meshgrid(a,b,indexing='ij');f=.014*np.sin(BB*3+AA*4)+.012*np.sin(AA*9+BB*2);bk=.5-.5*np.cos(AA);r=.085+.055*bk+f;R=.235+.03*bk
    mm.add(np.stack([(R+r*np.cos(BB))*np.sin(AA)*1.12,1.42+.06*bk+r*1.05*np.sin(BB),-(R*.95+r*np.cos(BB))*np.cos(AA)+.02],2),mix(RUSTY,RUSTY2,np.clip(.42-16*f,0,1)*.9),quads(n,19))
    u=np.linspace(-1,1,21);w=np.linspace(0,1,22);U,Q=np.meshgrid(u,w,indexing='ij');x=U*(.40-.27*Q**1.4);y=1.38-.62*Q-.05*U*U;z=.40+.17*np.sin(Q*2.4)*(1-.35*U*U)+.02*np.sin(U*8)*Q;Pt=np.stack([x,y,z],2);N=norms(Pt);N=np.where(N[...,2:3]<0,-N,N);slab(mm,Pt,N,mix(COAT,COAT2,.45+.4*np.sin(U*8)*Q),.05,CHAR2)                       # the hood
    for sg,l,ph in((-1,1.35,0),(1,1.05,1.7)):                                         # the scarf's two ends, behind
        U,Q=np.meshgrid(np.linspace(-1,1,9),np.linspace(0,1,34),indexing='ij');wd=.075+.05*Q;x=-.17+sg*.05-.10*Q*sg+U*wd+.03*np.sin(Q*6+ph);y=1.40-l*Q*.86-.04*np.abs(np.sin(U*6+ph))*(Q>.95);z=.30+.30*np.sin(Q*1.8)+.03*np.sin(U*3+Q*7+ph);Pt=np.stack([x,y,z+.10],2);N=norms(Pt);N=np.where(N[...,2:3]<0,-N,N);slab(mm,Pt,N,mix(RUSTY,RUSTY2,.45+.45*np.sin(U*3+Q*7)),.025,RUSTY2)
    strip(mm,[.36,1.34,-.27],[-.44,.10,-.31],.050,[.10,.05,-1],.055,LEA,.075);strip(mm,[.36,1.34,.20],[-.42,.10,.26],.050,[0,.05,1],.09,LEA,.06)
    for q in(.36,.54,.72):
        c=A([.36,1.34,-.27])+(A([-.44,.10,-.31])-A([.36,1.34,-.27]))*q;c=c+A([0,0,-.095-.075*np.sin(q*np.pi)]);kunai(mm,c+A([.0,.03,0]),[-.10,-1,0],.24,(0,0,1));strip(mm,c+A([-.055,-.045,.015]),c+A([.055,-.045,.015]),.030,[0,0,-1],.022,LEA2,0,6)
    t=np.linspace(-1,1,31);bump=np.where(np.abs(t)>.86,1.25,1.);tube(mm,np.stack([t*.66,.30+.10*t,0*t+.52],1),.135*bump,np.where((np.abs(t)>.86)[:,None],LEA2,mix(PAPER,PAPER*.8,.5+.5*np.sin(t*3))),20,(1,1),A([0,1,0.]))
    for q in(-.38,.38):
        b=np.linspace(0,2*np.pi+.1,26);tube(mm,np.stack([q*.66+0*b,.30+.10*q+.150*np.cos(b),.52+.150*np.sin(b)],1),.022,RUSTY,6)
    d=A([.60,.80,0]);o=A([.02,.62,.70]);h=lambda s:o+d*np.asarray(s)[:,None];s=np.linspace(-.95,.62,20);tube(mm,h(s),.050,np.where((np.abs(s-.45)<.04)[:,None],RUSTY,INK*1.6),12,(1,.62),A([0,0,1.]));s=np.linspace(.62,.665,3);tube(mm,h(s),.115,STEEL2,4,(1,.9),A([0,0,1.]))
    s=np.linspace(.67,1.16,40);tube(mm,h(s),.043,np.where((np.abs((s*18)%1-.5)<.17)[:,None],LINEN,CHAR2),10,(1,.7),A([0,0,1.]));return mm
P['Gear','UpperTorso']=gear()
def hips():
    mm=M();loft(mm,[.26,.05,-.16,-.30],[.415,.43,.44,.30],[.285,.30,.32,.24],m=14,n=49,col=CHAR2)
    loft(mm,[.27,.17,.06],[.515,.520,.524],[.382,.388,.392],m=9,n=61,off=.02,col=lambda a,y,t,f:mix(LEA,LEA2,.2+.8*(np.abs(t-.5)>.40)),fold=lambda a,y,t:.010*(1-(2*t-1)**4));coin(mm,[0,.165,-.440],.085,.03,STEEL*1.05,n=28)
    for x in(-.20,.27):                                                              # two pouches
        u=np.linspace(-np.pi,np.pi,29);w=np.linspace(-np.pi/2,np.pi/2,15);U,Q=np.meshgrid(u,w,indexing='ij');e=lambda t:np.sign(t)*np.abs(t)**.4;mm.add(np.stack([x+.10*e(np.cos(Q))*e(np.cos(U)),.02+.11*e(np.sin(Q)),.40+.075*e(np.cos(Q))*e(np.sin(U))],2),mix(LEA,LEA2,.5-.5*np.sin(Q)),quads(29,15))
    def tail(a0,a1,l,fl,n=41):
        U,Q=np.meshgrid(np.linspace(a0,a1,n),np.linspace(0,1,24),indexing='ij');r=.045+fl*Q;wv=(.030*np.sin(U*7)+.016*np.sin(U*13+1))*Q;x=(.465+r+wv)*np.sin(U);z=-(.335+r+wv)*np.cos(U);y=.10-l*Q-.03*np.abs(np.sin(U*9))*(Q>.94);N=np.stack([np.sin(U),0*U+.2,-np.cos(U)],2);N/=np.linalg.norm(N,axis=2,keepdims=True)
        ed=(Q>.93)|(np.minimum(U-a0,a1-U)<.045);C=mix(COAT,COAT2,np.clip(.45-9*wv,0,1)*.9);C=np.where(ed[...,None],RUSTY*.88,C);slab(mm,np.stack([x,y,z],2),N,C,.05,CHAR2)
    tail(.62,1.95,1.12,.16);tail(-1.95,-.62,1.12,.16);tail(2.02,4.26,1.42,.26,61);return mm
P['Hips','LowerTorso']=hips()
# ------------------------------------------------------------------ arms and legs
for S,k in(('Left',-1),('Right',1)):
    m=M();ball(m,[k*-.03,-.06,0],[.150,.140,.150],mix(COAT,COAT2,.25),18)                        # upper arm: a short sleeve, the bare arm, a band
    loft(m,[.135,.115,.06,-.02,-.12,-.30,-.50],[.012,.075,.138,.176,.190,.197,.192],[.012,.075,.138,.176,.190,.195,.190],m=18,n=41,fold=lambda a,y,t:.012*np.sin(a*4+y*16)+.008*np.sin(a*7-y*20),col=lambda a,y,t,f:np.where((t>.93)[...,None],RUSTY*.9,mix(COAT,COAT2,np.clip(.42-20*f,0,1)*.9)),inner=True)
    loft(m,[-.30,-.48,-.68,-.88,-1.06],[.155,.165,.152,.128,.122],[.155,.172,.158,.128,.120],m=20,n=33,col=lambda a,y,t,f:mix(SK,SK2,.18+.30*np.exp(-((a-np.pi/2*k)/.5)**2)));loft(m,[-.64,-.70,-.76],[.158,.156,.150],[.165,.162,.154],m=7,n=33,off=.012,col=LINEN)
    ball(m,[0,-1.0,0],[.124,.13,.122],SK*.97,16);P['UpperArm'+S,S+'UpperArm']=m
    m=M();loft(m,[.04,-.14,-.32,-.60,-.92],[.120,.142,.140,.108,.082],[.120,.140,.136,.100,.072],m=20,n=33,col=mix(SK,SK2,.2)) # forearm: a leather guard, a steel plate, three straps
    loft(m,[-.16,-.30,-.56,-.84],[.146,.146,.116,.092],[.144,.142,.108,.084],m=24,n=41,off=.020,col=lambda a,y,t,f:mix(LEA,LEA2,.35*(.5+.5*np.sin(y*60))*0+.9*((t<.05)|(t>.95))+.12),inner=False)
    U,Q=np.meshgrid(np.linspace(-.95,.95,15),np.linspace(0,1,22),indexing='ij');yy=-.20-.60*Q;rr=np.interp(-yy,[.16,.30,.56,.84],[.146,.146,.116,.092])+.036+.010*np.cos(U*1.6)+.006*np.sin(Q*np.pi);wd=1-.35*np.abs(2*Q-1)**4;a=np.pi/2*k+U*wd;Pt=np.stack([rr*np.sin(a),yy,-rr*np.cos(a)*.96],2);N=np.stack([np.sin(a),0*a,-np.cos(a)],2)
    slab(m,Pt,N,mix(STEEL,STEEL2,.9*((np.abs(U)>.86)|(Q<.05)|(Q>.95))+.25*(np.abs(U)<.07)),.022,STEEL2)
    for q in(.27,.50,.73):
        r=np.interp(q,[.16,.30,.56,.84],[.146,.146,.116,.092])+.030;loft(m,[-q+.030,-q,-q-.030],[r,r,r],[r*.97]*3,m=6,n=41,off=.014,th=.02,col=LEA2);tube(m,A([[k*.02-.03,-q,-(r+.028)],[k*.02+.03,-q,-(r+.028)]]),.022,STEEL,6)
    P['LowerArm'+S,S+'LowerArm']=m
    m=M();ball(m,[0,-.13,-.005],[.062,.135,.098],CHAR2*1.25,16)                       # the hand: a fingerless glove, a half closed fist
    for i,(z,l) in enumerate(((-.075,.19),(-.026,.215),(.024,.205),(.070,.165))):
        t=np.linspace(0,1,14);an=t*2.15;x=-k*(.02+l*.62*(1-np.cos(an)));y=-.235-l*.62*np.sin(an);tube(m,np.stack([x+k*.03,y,z+0*t],1),.029*(1-.18*t),np.where((t<.34)[:,None],CHAR2*1.25,SK*(1-.10*t[:,None])),9)
    t=np.linspace(0,1,12);tube(m,np.stack([-k*(.01+.075*t),-.075-.15*t,-.085-.045*np.sin(t*2.4)],1),.033*(1-.2*t),np.where((t<.45)[:,None],CHAR2*1.25,SK),9);loft(m,[.03,-.03],[.088,.080],[.080,.082],m=5,n=25,off=.01,col=LEA2);P['Hand'+S,S+'Hand']=m
    m=M();ball(m,[0,-.02,0],[.225,.22,.255],CHAR,20)                                  # thigh: loose trousers, a holster on the right
    loft(m,[.05,-.22,-.55,-.90,-1.18,-1.36],[.200,.238,.235,.218,.205,.180],[.240,.268,.262,.238,.220,.195],m=30,n=45,fold=lambda a,y,t:.015*np.sin(a*4+y*9)+.011*np.sin(a*7-y*13)+.013*np.sin(y*26+a)*sm(-.85,-1.1,y),col=cloth(CHAR,CHAR2,18))
    if k>0:
        for y in(-.42,-.62):loft(m,[y+.030,y-.030],[.244,.242],[.274,.270],m=5,n=45,off=.018,col=LINEN)
        U,Q=np.meshgrid(np.linspace(-.42,.42,11),np.linspace(0,1,14),indexing='ij');a=np.pi/2+U;Pt=np.stack([.315*np.sin(a)+.02*np.sin(Q*np.pi),-.34-.42*Q,-.335*np.cos(a)],2);slab(m,Pt,np.stack([np.sin(a),0*a,-np.cos(a)],2),mix(LEA,LEA2,.9*((np.abs(U)>.36)|(Q<.06)|(Q>.94))),.06)
        for z in(-.075,.0,.075):t=np.linspace(0,1,8);tube(m,np.stack([.325+0*t,-.34+.16*t,z+0*t],1),.024,mix(LINEN,LINEN2,.5+.5*np.sin(t*22)),8);b=np.linspace(0,2*np.pi+.2,16);tube(m,np.stack([.325+0*b,-.135+.045*np.cos(b),z+.045*np.sin(b)*.8],1),.012,STEEL,6)
    P['UpperLeg'+S,S+'UpperLeg']=m
    m=M();ball(m,[0,0,-.02],[.190,.19,.205],CHAR*.95,18)                             # shin: the trouser gathered, tight linen bands crossed by a cord
    loft(m,[.10,-.10,-.26,-.36],[.196,.216,.218,.165],[.212,.232,.236,.180],CZ=[0,0,.01,.015],m=18,n=41,fold=lambda a,y,t:.017*np.sin(y*34+a*1.5)+.010*np.sin(a*8),col=cloth(CHAR,CHAR2,16))
    cy=[-.28,-.45,-.70,-1.00,-1.24];cx=[.158,.166,.146,.112,.104];cz=[.172,.184,.158,.116,.112];co=[.015,.03,.025,.01,0]
    saw=lambda a,y,t:.012*(((-y*11.5+a/(2*np.pi)*1.+.05*np.sin(a*2))%1)**.8)
    loft(m,cy,cx,cz,CZ=co,m=64,n=45,off=.006,fold=saw,col=lambda a,y,t,f:mix(LINEN2,LINEN,sm(.001,.006,f)*.92))
    for ph in(0,np.pi):
        t=np.linspace(0,1,60);y=-.36-.80*t;an=ph+t*2*np.pi*1.5;s=(-y-.28)/.96;g=lambda q:curve(np.linspace(0,1,5),A(q),np.clip(s,0,1));tube(m,np.stack([(g(cx)+.024)*np.sin(an),y,g(co)-(g(cz)+.024)*np.cos(an)],1),.0135,LEA2,6)
    for y in(-.34,-1.18):s=(-y-.28)/.96;rx,rz,oz=(float(curve(np.linspace(0,1,5),A(q),A([s]))[0]) for q in(cx,cz,co));loft(m,[y+.025,y-.025],[rx]*2,[rz]*2,CZ=[oz]*2,m=5,n=41,off=.022,col=RUSTY)
    P['LowerLeg'+S,S+'LowerLeg']=m
    m=M();n=33                                                                        # the foot: a split-toed boot on a flat sole
    def shoe(x0,z0,z1,w0,w1,h0,h1,col,m_=16):
        t=np.linspace(0,1,m_);a=np.linspace(0,2*np.pi,n);T,AA=np.meshgrid(t,a,indexing='ij');end=np.sqrt(np.clip(1-((T-.5)*2)**8,0,1));w=(w0+(w1-w0)*T)*end;h=(h0+(h1-h0)*T**.8)*end;sn=np.sin(AA);m.add(np.stack([x0+w*np.sign(np.cos(AA))*np.abs(np.cos(AA))**.8,-.345+np.where(sn>0,h*sn,.035*sn)+.0,z0+(z1-z0)*T],2),mix(col,col*.6,.5-.5*sn),quads(m_,n))
    shoe(0,.20,-.36,.125,.150,.33,.185,CHAR2*1.35);shoe(-k*.070,-.22,-.60,.068,.066,.17,.090,CHAR2*1.35,14);shoe(k*.072,-.22,-.55,.094,.080,.17,.085,CHAR2*1.35,14);loft(m,[.10,-.05,-.16],[.118,.128,.140],[.125,.150,.185],CZ=[0,-.01,-.03],m=8,n=33,off=.006,col=CHAR2*1.35)
    U=np.linspace(0,2*np.pi,49);V=np.linspace(0,1,2);sx=lambda a:k*.004+(.158-.018*np.cos(a))*np.sin(a);sz=lambda a:-.19-.42*np.cos(a)
    top=np.stack([sx(U),0*U-.335,sz(U)],1);bot=top-A([0,.055,0]);m.add(np.concatenate([top,bot,[[0,-.335,-.19],[0,-.39,-.19]]]),LEA2*1.1,[[i,i+1,i+50] for i in range(48)]+[[i,i+50,i+49] for i in range(48)]+[[98,i+1,i] for i in range(48)]+[[99,i+49,i+50] for i in range(48)])
    for z in(-.10,-.30):t=np.linspace(-1,1,14);tube(m,np.stack([.158*t,-.335+(.215 if z>-.2 else .175)*np.sqrt(np.clip(1-t**2,0,1))**.8+.01,z+0*t],1),.020,LEA,6)
    P['Foot'+S,S+'Foot']=m
P['Purse','-']=B.P['Purse','-'];P['Coin','-']=B.P['Coin','-']
if __name__=='__main__':
    import pickle;out={k:v.out() for k,v in P.items()};pickle.dump(out,open('model.pkl','wb'));print(sum(len(v[0]) for v in out.values()),sum(len(v[2]) for v in out.values()),max((len(v[2]),k) for k,v in out.items()))
