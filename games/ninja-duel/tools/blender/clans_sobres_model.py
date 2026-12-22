"""The three rival clans, sober version (22/12, 17 h 06, François: too bright, too many details). Taken from the real working clothes of the shinobi (Iga-ryu Ninja Museum; prints of the 1810s):
crossed jacket, wide trousers, sash, a cloth wound round the head, strips on the arms and shins. Dark, plain, one quiet accent per clan. The jacket and trousers are the game's own, dyed."""
import pickle,numpy as np
from sand_model import *
from rodeur_model import loft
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
# ================================================================ what all three wear over the game's own jacket and trousers: dark, plain cloth, one quiet accent
K=lambda *a:A([float(x) for x in a])
def dark(c,k=.62):return c*k
def cloth(c,f):return mix(c,dark(c),np.clip(f,0,1))
def hood(c,y0=.255,knot=True):
    """the cloth wound round the head: only the eyes are seen; one fold crosses the brow, a knot behind"""
    mm=M();n=129;a=np.linspace(-np.pi,np.pi,n);y=np.linspace(-.74,1.0,58);AA,Y=np.meshgrid(a,y,indexing='ij');low=y0-1.0*sm(.60,-.02,np.cos(AA));Yc=np.maximum(Y,low);fold=.010*np.sin(Yc*9+1.6*np.sin(AA)+.6)+.008*np.sin(AA*5+Yc*4)*(np.cos(AA)<.3);r=.872+fold+.03*sm(-.35,-.74,Yc);r=r*np.where(Yc>.34,np.sqrt(np.clip(1-(np.clip(Yc-.34,0,None)/.66)**2.4,0,1)),1)
    mm.add(np.stack([r*np.sin(AA),Yc,-r*np.cos(AA)],2),cloth(c,.16+9*np.clip(-fold,0,.03)),quads(n,58))
    b=np.linspace(-np.pi,np.pi,97);tube(mm,np.stack([.880*np.sin(b),y0+.012-1.0*sm(.60,-.02,np.cos(b)),-.880*np.cos(b)],1),.030,cloth(c,.10),8)
    for s,(p,q) in((1,(.30,.62)),(-1,(.34,.56))):                                                              # the two turns that cross on the brow
        U,S_=np.meshgrid(np.linspace(-1,1,7),np.linspace(-1,1,49),indexing='ij');aa=S_*1.75*s;yy=p+(q-p)*(.5+.5*S_)+U*.085;rr=.902+.010*np.sqrt(np.clip(1-U**2,0,1))+(.012 if s<0 else 0);rr=rr*np.where(yy>.34,np.sqrt(np.clip(1-(np.clip(yy-.34,0,None)/.70)**2.4,0,1)),1);Pt=np.stack([rr*np.sin(aa),yy,-rr*np.cos(aa)],2);N=np.stack([np.sin(aa),.35+0*aa,-np.cos(aa)],2);N/=np.linalg.norm(N,axis=2,keepdims=True);slab(mm,Pt,N,cloth(c,.08+.30*np.abs(U)**3),.035,dark(c))
    if knot:
        ball(mm,[0,.30,.92],[.13,.11,.09],cloth(c,.15),12)
        for s,l in((-1,.62),(1,.50)):
            U,Q=np.meshgrid(np.linspace(-1,1,7),np.linspace(0,1,16),indexing='ij');Pt=np.stack([s*(.05+.12*Q)+U*(.075+.03*Q),.28-l*Q,.94+.13*Q+.03*np.sin(Q*5+s)],2);N=np.zeros_like(Pt);N[...,2]=1;slab(mm,Pt,N,cloth(c,.15+.25*np.abs(U)),.035,dark(c))
    return mm
def mask(c,top=-.095):
    mm=M();n=97;a=np.linspace(-1.75,1.75,n);y=np.linspace(-.84,top,24);AA,Y=np.meshgrid(a,y,indexing='ij');nose=.055*np.exp(-(AA/.20)**2)*np.exp(-((Y+.18)/.13)**2);f=.007*np.sin(Y*17+2.2*np.abs(AA));r=.846+nose+f+.02*sm(-.55,-.84,Y);Pt=np.stack([r*np.sin(AA),Y+.03*np.cos(AA),-r*np.cos(AA)],2);N=np.stack([np.sin(AA),0*AA,-np.cos(AA)],2);slab(mm,Pt.transpose(1,0,2),N.transpose(1,0,2),cloth(c,.10+12*np.clip(-f,0,.02)).transpose(1,0,2),.035,dark(c));return mm
def cowl(c,wide=1.):                                                                                             # loose cloth round the neck, down to the shoulders
    mm=M();shell(mm,lambda U,a:.98-.12*U-.40*wide*U**1.8+.02*np.sin(a*5)*U,lambda U:.66+.52*wide*U**.8,lambda U:.62+.24*wide*U**.8,lambda x,y,z,a,U,S_:cloth(c,.12+.30*np.abs(np.sin(U*5.5+.8*np.sin(a*2+1)))),0,2*np.pi,.06,.72,22,97,dark(c),lambda U,a:.022*np.sin(U*11+1.2*np.sin(a*2)))
    b=np.linspace(0,2*np.pi+.02,73);tube(mm,np.stack([.70*np.sin(b),.95+.03*np.sin(2*b+.5),-.68*np.cos(b)],1),.115+.012*np.sin(b*5),cloth(c,.15+.25*np.abs(np.sin(b*4))),11);return mm
def scarf_tail(c):
    mm=M()
    for s,l in((-.20,1.75),(.16,1.35)):
        U,Q=np.meshgrid(np.linspace(-1,1,9),np.linspace(0,1,30),indexing='ij');Pt=np.stack([s+.10*np.sign(s)*Q+U*(.17+.05*Q),.92-l*Q,.80+.24*Q+.06*np.sin(Q*6+s*4)],2);N=np.zeros_like(Pt);N[...,2]=1;slab(mm,Pt,N,cloth(c,.12+.30*np.abs(np.sin(U*2.4+Q*2))),.045,dark(c))
    return mm
def obi(c):
    mm=M();shell(mm,(.60,.27),1.19,.745,lambda x,y,z,a,U,S_:cloth(c,.10+.28*(np.abs(((U*3)%1)-.5)>.40)),0,2*np.pi,.055,.52,14,97,dark(c));ball(mm,[-.62,.43,-.83],[.13,.12,.08],cloth(c,.1),12)
    for k,l in((-1,.46),(1,.60)):U,Q=np.meshgrid(np.linspace(-1,1,7),np.linspace(0,1,14),indexing='ij');Pt=np.stack([-.62+k*(.04+.07*Q)+U*.075,.36-l*Q,-.835-.07*Q],2);N=np.zeros_like(Pt);N[...,2]=-1;slab(mm,Pt,N,cloth(c,.12+.25*np.abs(U)),.04,dark(c))
    return mm
def wrap(c,on):                                                                                                 # cloth strips, tone on tone
    m=M();h=.500 if on=='l' else .395;f_=lambda a,y,t:(.018 if on=='l' else .013)*(((-y*6.0+a/(2*np.pi))%1)**.8);T_=lambda a,y,t,f:cloth(c,.75*(1-sm(.0,.012,f)))
    if on=='l':rbox(m,[.30,.05,-.30],[h]*3,[h]*3,T_,m=30,n=41,fold=f_,th=.04)
    else:loft(m,[.20,.0,-.36],[h,h,h*.94],[h,h,h*.94],pw=.72,col=T_,m=30,n=41,fold=f_,th=.035)
    return m
def eyes2(shock):                                                                                               # two plain eyes, like the avatar's own face
    mm=M();D=Draw(mm);SK_=K(40,28,24)
    for k in(-1,1):
        cx,cy=k*.215,.085
        if shock:e=np.stack([cx+.125*np.cos(q),cy+.128*np.sin(q)],1);D.fill((e-[cx,cy])*1.12+[cx,cy],INK,.008);D.fill(e,K(244,240,230),.012);D.fill(np.stack([cx+.036*np.cos(q),cy+.040*np.sin(q)],1),INK,.018)
        else:
            e=np.stack([cx+.112*np.cos(q),cy+.098*np.sin(q)],1);e[:,1]=np.minimum(e[:,1],cy+.030+.34*k*(e[:,0]-cx));D.fill((e-[cx,cy])*1.14+[cx,cy],INK,.008);D.fill(e,K(240,234,222),.012);D.fill(np.stack([cx-k*.020+.056*np.cos(q),np.minimum(cy-.012+.062*np.sin(q),cy+.020)],1),INK,.018);D.line(A([[.075,.145],[.20,.185],[.345,.240]])*A([k,1]),.062,.044,.012,SK_,.024,20)
    return mm
def hat(c):                                                                                                      # a plain sedge hat, no paint
    mm=M();n=121;a=np.linspace(-np.pi,np.pi,n);u=np.linspace(0,1,30);AA,U=np.meshgrid(a,u,indexing='ij');r=.02+1.40*U;y=1.24-.78*U**1.15+.008*np.sin(AA*40)*U;C=cloth(c,.12+.34*np.abs(np.sin(AA*40))+.25*(np.abs(((U*7)%1)-.5)>.44));V=np.stack([r*np.sin(AA),y,-r*np.cos(AA)],2);mm.add(V,C,quads(n,30));f=np.asarray(quads(n,30));v=V-A([0,.05,0]);vv=v.reshape(-1,3);s=np.cross(vv[f[:,1]]-vv[f[:,0]],vv[f[:,2]]-vv[f[:,0]])[:,1].sum();raw(mm,v,dark(c,.45),f if s<0 else f[:,::-1]);b=np.linspace(0,2*np.pi+.02,90);tube(mm,np.stack([1.42*np.cos(b),.455+0*b,1.42*np.sin(b)],1),.036,dark(c,.7),7)
    for s in(-1,1):t=np.linspace(0,1,14);tube(mm,np.stack([s*(.92-.42*t),.66-1.36*t,-.10-.22*np.sin(t*2.6)],1),.026,dark(c,.5),6)
    return mm
def blade():                                                                                                     # one straight sword on the back
    mm=M();d=A([-.62,.78,0]);d/=np.linalg.norm(d);o=A([-.05,.05,.92]);n_=A([0,0,1.]);s_=np.cross(d,n_);IR=K(58,58,64);LK=K(30,30,36)
    def bar(a,b,w,h,c):t=np.linspace(a,b,10)[:,None];b_=np.linspace(0,2*np.pi,25);V=(o+d*t)[:,None]+(w*np.cos(b_)[None,:,None]*s_+h*np.sin(b_)[None,:,None]*n_);mm.add(V,c,quads(10,25));ball(mm,o+d*a,[w,w,h],c,10);ball(mm,o+d*b,[w,w,h],c,10)
    bar(-1.45,.98,.105,.062,LK);bar(1.02,1.09,.21,.17,IR);bar(1.10,1.86,.082,.062,K(44,42,48))
    for k in range(6):c_=o+d*(1.18+.12*k);b=np.linspace(0,6.33,20);tube(mm,c_+.088*np.cos(b)[:,None]*s_+.068*np.sin(b)[:,None]*n_,.020,K(92,90,96),5)
    return mm
# the three clans: cloth (jacket and trousers are dyed in the game), hood, accent
SAND_=dict(hood=K(112,90,64),acc=K(150,122,82),wrap=K(96,78,58));TIDE_=dict(hood=K(40,48,60),acc=K(92,104,116),wrap=K(56,66,80));STORM_=dict(hood=K(92,92,94),acc=K(120,120,122),wrap=K(112,112,114))
P['D_Hood','Head']=hood(SAND_['hood']);P['D_Mask','Head']=mask(SAND_['hood']);P['D_Cowl','UpperTorso']=cowl(SAND_['acc']);P['D_Tail','UpperTorso']=scarf_tail(SAND_['acc'])
P['E_Hood','Head']=hood(TIDE_['hood'],knot=False);P['E_Mask','Head']=mask(TIDE_['hood']);P['E_Hat','Head']=hat(K(146,124,84))
P['F_Hood','Head']=hood(STORM_['hood']);P['F_Mask','Head']=mask(STORM_['hood']);P['F_Blade','UpperTorso']=blade()
for S in('Left','Right'):
    for p,c in(('D',SAND_),('E',TIDE_),('F',STORM_)):P[p+'_Arm'+S,S+'LowerArm']=wrap(c['wrap'],'a');P[p+'_Shin'+S,S+'LowerLeg']=wrap(c['wrap'],'l')
P['D_Calm','Head']=eyes2(False);P['D_Shock','Head']=eyes2(True);P['E_Calm','Head']=eyes2(False);P['F_Calm','Head']=eyes2(False)
P.pop(('P_Swirl','-'),None)
out={k:v if isinstance(v,tuple) else v.out() for k,v in P.items()};old=pickle.load(open('/home/claude/cm/serie/j14/ramen.pkl','rb'))
for k in(('A_AvYell','Head'),('A_AvWide','Head'),('A_AvAngry','Head'),('A_AvSad','Head'),('P_Puff','-'),('P_Chunk1','-'),('P_Chunk2','-'),('P_Chunk3','-')):out[k]=old[k]
for n,q in pickle.load(open('sandstone.pkl','rb')).items():
    if n!='Swirl':out['P_'+n,'-']=q
pickle.dump(out,open('clans.pkl','wb'));print({k[0]:len(v[2]) for k,v in out.items() if k[0][0] in 'DEF'},len(out))
