"""The ninjas of three other villages (22/12), for « A SAND NINJA BEAT ME. »: sand, mist, storm; the village headbands with our own signs
(ours: the gate), a training post whole and broken, a wave of sand, faces. Our own design, on the avatar's Roblox body. Names: D_ sand, E_ mist, F_ storm, A_ avatar, P_ props."""
import sys;sys.path.insert(0,'/home/claude/cm/serie/j10');sys.path.insert(0,'/home/claude/cm/serie/j14')
import numpy as np,pickle
import thief_model as T
from bandit_model import A,M,mix,sm,tube,ball,quads,slab,lock,Draw,hz,rbox,LINEN,LINEN2,STEEL,STEEL2,LEA,LEA2
INK=A([22,18,24.]);WH=A([255,252,244.]);RED=A([196,40,40.]);P={}
q=np.linspace(0,2*np.pi,40,endpoint=False)
def raw(mm,V,C,T_):
    V=np.asarray(V,float).reshape(-1,3);C=np.broadcast_to(np.asarray(C,float),V.shape) if np.asarray(C).ndim==1 else np.asarray(C,float).reshape(-1,3);mm.v.append(V);mm.c.append(C.copy());mm.t.append(np.asarray(T_,int).reshape(-1,3)+mm.n);mm.n+=len(V)
def lathe(mm,prof,n,col,k=2):
    p=A(prof);t=np.arange(len(p));u=np.linspace(0,len(p)-1,(len(p)-1)*k+1);p=np.stack([np.interp(u,t,p[:,i]) for i in(0,1)],1);a=np.linspace(-np.pi,np.pi,n);J,Q=np.meshgrid(np.arange(len(p)),a,indexing='ij');r,y=p[J,0],p[J,1];mm.add(np.stack([r*np.sin(Q),y,-r*np.cos(Q)],2),col(r,y,Q) if callable(col) else col,quads(len(p),n))
# ---------------------------------------------------------------- a headband: cloth round the head, the plate, the village's sign
def zb(x,r=.905):return -np.sqrt(np.clip(r*r-np.asarray(x)**2,0,None))
def sign(mm,kind,y0,r):
    L=[]                                                                                               # strokes of the sign, engraved dark on the steel
    if kind=='gate':L=[([[-.115,-.075],[-.075,.045]],.024),([[.115,-.075],[.075,.045]],.024),([[-.155,.050],[-.08,.075],[0,.060],[.08,.075],[.155,.050]],.026),([[0,.050],[0,.020]],.012)];D_=[(0,-.012,.030)]
    if kind=='sand':L=[([[-.165,-.060],[-.09,.005],[-.02,-.035],[.07,.040],[.165,-.060]],.026),([[-.165,-.062],[.165,-.062]],.022)];D_=[(-.075,.058,.026)]
    if kind=='mist':a=np.linspace(.25,2*np.pi-.25,16);L=[(np.stack([.088*np.sin(a),.0+.076*np.cos(a)],1),.022)];D_=[(0,-.004,.034)]
    if kind=='storm':L=[([[.045,.085],[-.060,.008],[.030,-.002],[-.050,-.085]],.030),([[-.165,.045],[-.110,.045]],.018),([[.110,-.045],[.165,-.045]],.018)];D_=[]
    for p,w in L:
        p=A(p);t=np.linspace(0,1,24);d=np.r_[0,np.cumsum(np.linalg.norm(np.diff(p,axis=0),axis=1))];x=np.interp(t*d[-1],d,p[:,0]);y=np.interp(t*d[-1],d,p[:,1]);tube(mm,np.stack([x,y0+y,zb(x,r)-.004],1),w*.62,INK,7)
    for x,y,s in D_:ball(mm,[x,y0+y,float(zb(x,r))],[s,s,.018],INK,12)
def band(kind,cloth,cloth2,y0=.40,r=.880,tails=True,plate=True):
    mm=M();n=97;a=np.linspace(-np.pi,np.pi,n);w=np.linspace(-1,1,7);AA,U=np.meshgrid(a,w,indexing='ij');rr=r+.020*np.sqrt(np.clip(1-U**2,0,1))+.008*np.sin(U*5+AA*3);mm.add(np.stack([rr*np.sin(AA),y0+.135*U+.0*AA,-rr*np.cos(AA)],2),mix(cloth,cloth2,.25+.45*np.abs(np.sin(U*4+AA*2))),quads(n,7))
    if plate:
        U,W=np.meshgrid(np.linspace(-1,1,25),np.linspace(-1,1,9),indexing='ij');x=.275*U;y=.122*W;c=(np.abs(U)**6+np.abs(W)**4)**.2;x=x*np.where(c>1,1/c,1);y=y*np.where(c>1,1/c,1);Pt=np.stack([x,y0+y,zb(x,r+.040)],2);N=np.stack([x/r,0*x,zb(x,r)/r],2);slab(mm,Pt,N,mix(A([214,220,230.]),A([150,158,172.]),.35+.3*W+.15*np.sin(U*7)),.045,A([112,118,132.]))
        for k in(-1,1):ball(mm,[k*.232,y0,float(zb(.232,r+.062))],[.020,.020,.014],A([92,96,108.]),8)
        sign(mm,kind,y0,r+.064)
    if tails:
        ball(mm,[0,y0,r+.03],[.11,.12,.09],cloth,12)
        for s,l in((-1,.95),(1,.75)):
            U,Q=np.meshgrid(np.linspace(-1,1,7),np.linspace(0,1,20),indexing='ij');Pt=np.stack([s*(.05+.17*Q)+U*(.070+.045*Q),y0-.02-l*Q*.8,r+.05+l*.42*Q+.05*np.sin(Q*6+s)],2);N=np.zeros_like(Pt);N[...,2]=1;slab(mm,Pt,N,mix(cloth,cloth2,.25+.4*np.abs(np.sin(U*3+Q*5))),.035,cloth2)
    return mm
P['A_Band','Head']=band('gate',A([38,78,196.]),A([20,40,112.]))
# ---------------------------------------------------------------- faces
def eyes(D,k,cx,cy,rx,ry,cut,pr,px,py,ink=INK):
    e=np.stack([cx+rx*np.cos(q),cy+ry*np.sin(q)],1)
    if cut is not None:e[:,1]=np.minimum(e[:,1],cy+cut[0]+cut[1]*k*(e[:,0]-cx))
    D.fill((e-[cx,cy])*1.13+[cx,cy],INK,.008);D.fill(e,WH,.012);D.fill(np.stack([px+pr*np.cos(q),py+pr*1.1*np.sin(q)],1),ink,.016);D.fill(np.stack([px+pr*.35+pr*.28*np.cos(q),py+pr*.42+pr*.28*np.sin(q)],1),WH,.020,2)
def face(kind,shock,brow,iris,mouth=True,mark=None):
    mm=M();D=Draw(mm)
    for k in(-1,1):
        cx,cy=k*.225,.055
        if shock:eyes(D,k,cx,cy,.150,.185,None,.040,cx+k*.01,cy,INK);D.line(A([[.09,.345],[.22,.405],[.37,.350]])*A([k,1]),.066,.044,.014,brow,.016,22)
        else:eyes(D,k,cx,cy,.150,.135,(.040,.34),.070,cx-k*.022,cy-.022,iris);D.line(A([[.045,.095],[.20,.165],[.400,.262]])*A([k,1]),.094,.058,.014,brow,.024,24)
        if mark=='sand':D.fill(A([[k*.36,-.10],[k*.47,-.14],[k*.41,-.30]]),A([150,52,38.]),.009)                  # two painted marks, a sign of the desert clans
        if mark=='storm':D.line(A([[.41,-.05],[.35,-.14],[.42,-.18],[.36,-.28]])*A([k,1]),.022,.022,.004,A([244,206,70.]),.010,14)
    if mouth:
        if shock:e=np.stack([.085*np.cos(q),-.320+.095*np.sin(q)],1);D.fill(e,INK,.010);D.fill(np.stack([.050*np.cos(q),-.355+.036*np.sin(q)],1),A([186,70,70.]),.014,3)
        else:D.line([[-.12,-.310],[.02,-.318],[.145,-.262]],.028,.024,.006,INK,.012,20)
    return mm
P['D_Calm','Head']=face('sand',False,A([96,54,34.]),A([112,72,30.]),mark='sand');P['D_Shock','Head']=face('sand',True,A([96,54,34.]),INK,mark='sand')
P['E_Calm','Head']=face('mist',False,A([48,58,76.]),A([60,130,150.]),mouth=False);P['F_Calm','Head']=face('storm',False,A([206,170,70.]),A([190,140,20.]),mark='storm')
# ---------------------------------------------------------------- the desert: a wrapped turban, its cloth on the shoulder, scarf, harness, two jars of sand
SA=A([226,190,132.]);SA2=A([158,116,70.]);RU=A([178,74,44.]);RU2=A([104,38,24.]);CL=A([190,116,70.]);CL2=A([116,64,38.])
def turban():
    mm=M();n=121;a=np.linspace(-np.pi,np.pi,n);y=np.linspace(-.50,1.05,56);AA,Y=np.meshgrid(a,y,indexing='ij');low=.27-.80*sm(.62,-.05,np.cos(AA));Yc=np.maximum(Y,low);ph=Yc*7.2+.55*np.sin(AA)+.18*AA;f=(ph%1);r=.885+.060*np.sin(np.pi*f)**.7;r=r*np.where(Yc>.50,np.sqrt(np.clip(1-(np.clip(Yc-.50,0,None)/.60)**2.2,0,1)),1);mm.add(np.stack([r*np.sin(AA),Yc+.02*np.sin(AA*2)*(Yc>.4),-r*np.cos(AA)],2),mix(SA,SA2,np.clip(.85-1.1*np.sin(np.pi*f),0,1)),quads(n,56))
    ball(mm,[.10,1.05,.05],[.22,.10,.22],SA,14);ball(mm,[-.80,.20,.30],[.17,.17,.15],SA,14)
    for j,(l,o) in enumerate(((1.45,0),(1.05,.13))):
        U,Q=np.meshgrid(np.linspace(-1,1,9),np.linspace(0,1,28),indexing='ij');Pt=np.stack([-.86-.14*Q-o+.05*np.sin(Q*6+j),.18-l*Q,.30+.10*j+.22*Q+U*(.11+.10*Q)+.03*np.sin(U*4+Q*6)],2);N=np.zeros_like(Pt);N[...,0]=-1;slab(mm,Pt,N,np.where((np.abs(Q-.86)<.05)[...,None],RU,mix(SA,SA2,.25+.4*np.abs(np.sin(U*3+Q*4)))),.045,SA2)
    b=band('sand',RU,RU2,y0=.43,r=.955,tails=False);v,c,t=b.out();mm.v.append(v);mm.c.append(c);mm.t.append(t+mm.n);mm.n+=len(v);return mm
P['D_Turban','Head']=turban()
def recolour(fn,**k):
    old={n:getattr(T,n) for n in k}
    for n,v in k.items():setattr(T,n,v)
    try:return fn()
    finally:
        for n,v in old.items():setattr(T,n,v)
P['D_Scarf','UpperTorso']=recolour(T.scarf,MU=RU,MU2=RU2,TUN2=SA2)
def strap(mm,p0,p1,w,z,c,c2):
    U,Q=np.meshgrid(np.linspace(-1,1,5),np.linspace(0,1,18),indexing='ij');d=A(p1)-A(p0);n_=np.array([-d[1],d[0]])/np.hypot(*d);Pt=np.stack([p0[0]+d[0]*Q+n_[0]*U*w,p0[1]+d[1]*Q+n_[1]*U*w,z+0*Q],2);N=np.zeros_like(Pt);N[...,2]=np.sign(z);slab(mm,Pt,N,mix(c,c2,.2+.5*(np.abs(U)>.7)),.05,c2)
def harness():
    mm=M()
    for z in(-.655,.655):strap(mm,[.60,.76],[-.62,-.66],.105,z,LEA,LEA2);strap(mm,[-.60,.76],[.62,-.66],.105,z*1.05,LEA,LEA2)
    lathe_=M();b=np.linspace(0,2*np.pi+.02,30);tube(mm,np.stack([.17*np.cos(b),.05+.17*np.sin(b),-.735+0*b],1),.040,A([214,164,72.]),8);ball(mm,[0,.05,-.715],[.12,.12,.05],A([150,52,38.]),12)
    for x in(-.42,.42):bx=np.linspace(0,1,12);tube(mm,np.stack([x+0*bx,-.30-.26*bx,-.74+0*bx],1),.075,mix(CL,CL2,.3),9);ball(mm,[x,-.29,-.74],[.085,.05,.085],LINEN,10)
    return mm
P['D_Harness','UpperTorso']=harness()
def sash_jars(c,c2,jars=True):
    mm=M();m=recolour(T.sash,MU=c,MU2=c2);v,cl,t=m.out();mm.v.append(v);mm.c.append(cl);mm.t.append(t);mm.n+=len(v)
    if jars:
        for s in(-1,1):
            o=M();lathe(o,[[0,-.36],[.16,-.36],[.27,-.22],[.31,-.02],[.27,.16],[.17,.25],[.16,.31],[.21,.35],[.20,.38],[0,.38]],33,lambda r,y,a:np.where((np.abs(y-.02)<.045)[...,None],SA,mix(CL,CL2,.30+.3*np.sin(a*2)+.2*(y<-.2))));w,cl,t=o.out();w=A(w);w=np.stack([w[:,0]*.95+s*.98,w[:,1]-.22,w[:,2]+.46],1);mm.v.append(w);mm.c.append(cl);mm.t.append(t+mm.n);mm.n+=len(w);ball(mm,[s*.98,.20,.46],[.21,.09,.21],LINEN,12);b=np.linspace(0,6.33,24);tube(mm,np.stack([s*.98+.18*np.cos(b),.10+0*b,.46+.18*np.sin(b)],1),.030,RU,6)
    return mm
P['D_Sash','LowerTorso']=sash_jars(RU,RU2)
def wraps(S,c,c2,on):
    m=M();saw=lambda a,y,t:.028*(((-y*7.0+a/(2*np.pi))%1)**.8);h=.505 if on=='LowerLeg' else .500;rbox(m,[.30,.05,-.30],[h]*3,[h]*3,lambda a,y,t,f:mix(c2,c,sm(.002,.012,f)*.9),m=30,n=41,fold=saw,th=.05);return m
for S in('Left','Right'):
    P['D_Shin'+S,S+'LowerLeg']=wraps(S,LINEN,LINEN2,'LowerLeg');P['D_Arm'+S,S+'LowerArm']=wraps(S,LINEN,LINEN2,'LowerArm');P['E_Shin'+S,S+'LowerLeg']=wraps(S,A([120,140,160.]),A([66,80,100.]),'LowerLeg');P['F_Shin'+S,S+'LowerLeg']=wraps(S,A([238,232,214.]),A([150,140,120.]),'LowerLeg')
# ---------------------------------------------------------------- the mist: a wide straw hat, a cloth over the mouth, a pale scarf
MI=A([92,128,154.]);MI2=A([48,72,96.]);ST=A([222,190,120.]);ST2=A([150,112,58.])
def hat():
    mm=M();n=121;a=np.linspace(-np.pi,np.pi,n);u=np.linspace(0,1,26);AA,U=np.meshgrid(a,u,indexing='ij');r=.02+1.62*U;y=1.36-.86*U**1.12+.014*np.sin(AA*40)*U-.02*np.cos(AA*8)*U;c=mix(ST,ST2,np.clip(.25+.35*np.abs(np.sin(AA*40))+.45*(np.abs(((U*7)%1)-.5)>.42),0,1));mm.add(np.stack([r*np.sin(AA),y,-r*np.cos(AA)],2),c,quads(n,26));f=np.asarray(quads(n,26));v=np.stack([r*np.sin(AA),y-.05,-r*np.cos(AA)],2);vv=v.reshape(-1,3);s=np.cross(vv[f[:,1]]-vv[f[:,0]],vv[f[:,2]]-vv[f[:,0]])[:,1].sum();raw(mm,v,mix(ST2,INK,.25),f if s<0 else f[:,::-1])
    b=np.linspace(0,2*np.pi+.02,90);tube(mm,np.stack([1.64*np.cos(b),.475+0*b,1.64*np.sin(b)],1),.045,ST2,7);ball(mm,[0,1.38,0],[.13,.10,.13],MI2,12)
    for s in(-1,1):t=np.linspace(0,1,16);tube(mm,np.stack([s*(1.0-.52*t),.80-1.34*t,-.18*np.sin(t*3)-.10],1),.030,MI2,6)
    b_=band('mist',MI,MI2,y0=.40,r=.880);v,c,t=b_.out();mm.v.append(v);mm.c.append(c);mm.t.append(t+mm.n);mm.n+=len(v);return mm
P['E_Hat','Head']=hat()
def cover():
    mm=M();n=97;a=np.linspace(-np.pi,np.pi,n);y=np.linspace(-.86,-.10,22);AA,Y=np.meshgrid(a,y,indexing='ij');top=-.12+.05*np.cos(AA);Yc=np.minimum(Y,top);r=.868+.018*np.sin(Yc*22+AA*3)+.04*sm(-.55,-.86,Yc);mm.add(np.stack([r*np.sin(AA),Yc,-r*np.cos(AA)],2),mix(MI,MI2,.30+.45*np.abs(np.sin(Yc*11+AA*1.5))),quads(n,22));return mm
P['E_Cover','Head']=cover();P['E_Scarf','UpperTorso']=recolour(T.scarf,MU=A([206,220,230.]),MU2=A([120,142,162.]),TUN2=MI2);P['E_Sash','LowerTorso']=sash_jars(A([206,220,230.]),A([120,142,162.]),False)
# ---------------------------------------------------------------- the storm: pale spikes, a high collar, gold on black
GO=A([246,204,64.]);GO2=A([168,120,20.]);BK=A([44,42,56.]);BK2=A([22,20,30.]);HA=A([246,236,206.]);HA2=A([188,160,96.])
def spikes():
    mm=M();r=np.random.RandomState(6);n=61;a=np.linspace(-np.pi,np.pi,n);y=np.linspace(-.35,.76,18);AA,Y=np.meshgrid(a,y,indexing='ij');line=.40-.80*sm(.60,-.05,np.cos(AA));Yc=np.maximum(Y,line);rr=.80-.17*np.clip((np.abs(Yc)-.38)/.37,0,1)**2;mm.add(np.stack([rr*np.sin(AA),Yc,-rr*np.cos(AA)],2),mix(HA,HA2,.3),quads(n,18));t=np.linspace(0,1,10);TT,Q=np.meshgrid(t,a,indexing='ij');q_=.63*np.sqrt(np.clip(1-TT**2,0,1));mm.add(np.stack([q_*np.sin(Q),.745+.10*TT,-q_*np.cos(Q)],2),mix(HA,HA2,.3),quads(10,n))
    for k in range(26):
        g=k*2.39996;h=.18+.80*(k/26);R=.74*np.sqrt(max(0,1-(max(0,h-.35)/.62)**2));b=A([R*np.sin(g),h,-R*np.cos(g)*.95]);d=A([.42*np.sin(g),.52+.25*r.rand(),-.34*np.cos(g)+.20]);
        if h<.42 and np.cos(g)>.35:continue
        u=np.linspace(0,1,9)[:,None];p=b*.86+d*u*(1.0+.25*r.rand())+A([0,.10,.05])*u**2;tube(mm,p,.185*(1-u[:,0])**.8+.004,mix(HA,HA2,.10+.45*r.rand()),8)
    b_=band('storm',BK,BK2,y0=.40,r=.880);v,c,t=b_.out();mm.v.append(v);mm.c.append(c);mm.t.append(t+mm.n);mm.n+=len(v);return mm
P['F_Hair','Head']=spikes()
def collar():
    mm=M();n=97;a=np.linspace(-np.pi+.32,np.pi-.32,n)+np.pi;y=np.linspace(0,1,12);AA,U=np.meshgrid(a,y,indexing='ij');e=lambda f,p:np.sign(f)*np.abs(f)**p;rx,rz=.70+.12*U,.66+.12*U;Pt=np.stack([rx*e(np.sin(AA),.75),.70+.52*U*(1+.10*np.cos(AA*1)),-rz*e(np.cos(AA),.75)],2);N=np.stack([np.sin(AA),0*U,-np.cos(AA)],2);slab(mm,Pt,N,np.where((U>.82)[...,None],GO,mix(BK,BK2,.3)),.07,GO2)
    for s in(-1,1):strap(mm,[s*.10,.70],[s*.10,-.76],.045,-.655,GO,GO2)
    for k in range(4):ball(mm,[0,.45-.34*k,-.66],[.055,.055,.03],GO,8)
    return mm
P['F_Collar','UpperTorso']=collar();P['F_Sash','LowerTorso']=sash_jars(GO,GO2,False)
# ---------------------------------------------------------------- the avatar's bad days
def swollen():
    mm=M();ball(mm,[0,-.10,0],[.52,.50,.54],A([232,72,60.]),26)
    for k in(-1,0,1):ball(mm,[k*.26,-.26,-.40],[.17,.17,.17],A([240,96,80.]),14)
    for d in((1,1),(1,-1)):t=np.linspace(-1,1,9);tube(mm,np.stack([.20*d[0]*t,.10+.20*d[1]*t,-.52+.06*t*t],1),.060,LINEN,7)
    for k in range(3):a=2.1*k;t=np.linspace(0,1,6);tube(mm,A([[.60*np.cos(a),.35,.60*np.sin(a)]])+t[:,None]*A([.22*np.cos(a),.20,.22*np.sin(a)]),.030*(1-.6*t),A([255,228,120.]),5)
    return mm
P['A_Swollen','RightHand']=swollen()
def dizzy():
    mm=M();D=Draw(mm);t=np.linspace(0,1,40)
    for k in(-1,1):e=np.stack([k*.215+.175*np.cos(q),.075+.185*np.sin(q)],1);D.fill((e-[k*.215,.075])*1.10+[k*.215,.075],INK,.008);D.fill(e,WH,.012);a=t*4.4*np.pi;r=.012+.140*t;D.line(np.stack([k*.215+r*np.cos(a)*k,.075+r*np.sin(a)],1)[::2],.026,.026,.004,INK,.018,80)
    D.line([[-.16,-.32],[-.08,-.27],[0,-.34],[.08,-.27],[.16,-.32]],.026,.026,.004,INK,.012,30);return mm
P['A_AvDizzy','Head']=dizzy()
# ---------------------------------------------------------------- the training post, whole then in two
WB=A([150,102,62.]);WB2=A([84,52,30.]);WI=A([236,202,148.]);WI2=A([184,132,78.])
def post(y0,y1,ends):
    mm=M();n=65;a=np.linspace(-np.pi,np.pi,n);y=np.linspace(0,1,int(10+8*(y1-y0)));AA,U=np.meshgrid(a,y,indexing='ij');jag=lambda a,s:.20*np.sin(a*5+s)+.13*np.sin(a*9+2*s)+.09*np.sin(a*15);lo=y0+(jag(AA,1.) if ends[0] else 0);hi=y1+(jag(AA,1.) if ends[1] else 0);Y=lo+(hi-lo)*U;r=.62+.022*np.sin(AA*11+Y*1.3)+.014*np.sin(AA*23+Y*3);mm.add(np.stack([r*np.sin(AA),Y,-r*np.cos(AA)],2),mix(WB,WB2,np.clip(.4-12*(r-.62),0,1)),quads(n,len(y)))
    for e,yy,s in((ends[0],y0,-1),(ends[1],y1,1)):
        RR,Q=np.meshgrid(np.linspace(0,1,12),a,indexing='ij');h=yy+(jag(Q,1.)*RR+.10*np.sin(Q*4+RR*9)*(1-RR) if e else 0*Q);f=np.asarray(quads(12,n));v=np.stack([.61*RR*np.sin(Q),h,-.61*RR*np.cos(Q)],2);vv=v.reshape(-1,3);z=np.cross(vv[f[:,1]]-vv[f[:,0]],vv[f[:,2]]-vv[f[:,0]])[:,1].sum();raw(mm,v,mix(WI,WI2,(np.sin(RR*26)>.2)*.7),f if z*s>0 else f[:,::-1])
    ya=np.arange(3.35,4.75,.155)
    for k,yy in enumerate(ya):
        if y0+.12<yy<y1-.12:b=np.linspace(0,2*np.pi+.02,44);tube(mm,np.stack([.68*np.cos(b),yy+.02*np.sin(b*2+k),.68*np.sin(b)],1),.088,mix(LINEN,LINEN2,.4+.4*np.sin(b*22)),7)
    return mm
P['P_Post','-']=post(0,6.0,(0,0));P['P_PostA','-']=post(4.05,6.0,(1,0));P['P_PostB','-']=post(0,4.05,(0,1))
# ---------------------------------------------------------------- the wave of sand that stops every blow
def wave():
    mm=M();pr=A([[2.4,0],[1.9,1.6],[1.45,3.4],[.95,5.2],[.15,6.6],[-1.05,7.25],[-2.25,6.95],[-2.95,6.1],[-2.75,5.45],[-1.95,5.85],[-1.15,5.75],[-.60,4.6],[-.35,3.0],[-.55,1.4],[-1.2,0]]);t=np.arange(len(pr));u=np.linspace(0,len(pr)-1,60);z,y=np.interp(u,t,pr[:,0]),np.interp(u,t,pr[:,1]);k=np.array([1,2,3,2,1.])/9
    for _ in range(2):z[2:-2]=np.convolve(z,k,'valid');y[2:-2]=np.convolve(y,k,'valid')
    x=np.linspace(-1,1,61);X,J=np.meshgrid(x,np.arange(60),indexing='ij');h=(1-.42*np.abs(X)**2.2)*(1+.05*np.sin(X*9));Y=y[J]*h;Z=z[J]*(1-.25*X**2)+.9*X**2+.10*np.sin(X*14+J*.35);rip=.5+.5*np.sin(J*.9+4*np.sin(X*3)+X*5);C=mix(mix(A([236,200,134.]),A([188,140,82.]),rip),A([132,90,52.]),sm(38,48,J)*.65);v=np.stack([4.6*X+.12*np.sin(J*.5),Y,Z],2);mm.add(v,C,quads(61,60));r=np.random.RandomState(3)
    for i in range(34):x_=2*r.rand()-1;ball(mm,[4.5*x_,(6.2+1.4*r.rand())*(1-.42*abs(x_)**2.2),-1.6-1.8*r.rand()],[.10+.16*r.rand()]*3,mix(A([236,200,134.]),A([188,140,82.]),r.rand()),7)
    return mm
P['P_Wave','-']=wave()
def mound():
    mm=M();n=73;a=np.linspace(-np.pi,np.pi,n);r_=np.concatenate([np.linspace(.0,1.0,10),np.linspace(1.1,3.3,16)]);RR,Q=np.meshgrid(r_,a,indexing='ij');h=1.62*np.exp(-(RR/1.55)**2.4)*(1+.10*np.sin(Q*3+1)*np.minimum(1,RR))+.05*np.sin(RR*9+3*np.sin(Q*2))*np.minimum(1,RR)-.05*(RR>3.1);v=np.stack([RR*np.sin(Q)*(1+.07*np.sin(Q*4)),h,-RR*np.cos(Q)*(1+.07*np.sin(Q*4))],2);mm.add(v,mix(A([236,200,134.]),A([188,140,82.]),.5+.5*np.sin(RR*11+3*np.sin(Q*2)+Q)),quads(26,n));r=np.random.RandomState(8)
    for i in range(26):g=r.rand()*6.28;d=1.2+2.2*r.rand();ball(mm,[d*np.sin(g),1.62*np.exp(-(d/1.55)**2.4)+.04,-d*np.cos(g)],[.08+.10*r.rand()]*3,mix(A([236,200,134.]),A([188,140,82.]),r.rand()),7)
    return mm
P['P_Mound','-']=mound()
out={k:v.out() for k,v in P.items()};old=pickle.load(open('/home/claude/cm/serie/j14/ramen.pkl','rb'))
for k in(('A_AvYell','Head'),('A_AvWide','Head'),('A_AvAngry','Head'),('A_AvSad','Head'),('P_Puff','-'),('P_Chunk1','-'),('P_Chunk2','-'),('P_Chunk3','-')):out[k]=old[k]
pickle.dump(out,open('sand.pkl','wb'));print({k[0]:len(v[2]) for k,v in out.items()},sum(len(v[2]) for v in out.values()),len(out))
