"""The Tollkeeper (an original villain) and the purse, modelled in code after public
domain sources: Edo armours (cuirass, laced lames, skirt, shoulder guards), the demon
masks of the noh theatre, the drawstring pouch (kinchaku) and the square-holed coin."""
import numpy as np
A=np.array
IRON=A([40,43,52.]);EDGE=A([84,90,102.]);LACE=A([212,126,40.]);LACE2=A([150,82,26.]);IVORY=A([238,226,200.]);BONE=A([196,172,134.])
GOLD=A([228,176,66.]);NAVY=A([34,40,68.]);INK=A([16,14,20.]);STRAW=A([206,170,104.]);STRAW2=A([150,114,60.]);RED=A([204,48,40.]);RED2=A([140,26,28.]);WHITE=A([244,238,224.])
def mix(a,b,t): t=np.clip(np.asarray(t,float),0,1)[...,None]; return a*(1-t)+b*t
def sm(a,b,x): t=np.clip((x-a)/(b-a),0,1); return t*t*(3-2*t)
def curve(kx,ky,x):
    # a smooth curve through the points, that never overshoots (monotone cubic)
    h=np.diff(kx);d=np.diff(ky)/h;m=np.zeros_like(ky);w1=2*h[1:]+h[:-1];w2=h[1:]+2*h[:-1];ok=d[:-1]*d[1:]>0
    with np.errstate(divide='ignore',invalid='ignore'): m[1:-1]=np.where(ok,(w1+w2)/(w1/d[:-1]+w2/d[1:]),0)
    m[0],m[-1]=d[0],d[-1];i=np.clip(np.searchsorted(kx,x,'right')-1,0,len(h)-1);t=(x-kx[i])/h[i]
    return (1+2*t)*(1-t)**2*ky[i]+t*(1-t)**2*h[i]*m[i]+t*t*(3-2*t)*ky[i+1]+t*t*(t-1)*h[i]*m[i+1]
class M:
    def __init__(s): s.v=[];s.c=[];s.t=[];s.n=0
    def add(s,V,C,T):
        V=np.asarray(V,float).reshape(-1,3);C=np.asarray(C,float);C=np.broadcast_to(C.reshape(-1,3) if C.ndim>1 else C,V.shape).copy();T=np.asarray(T,int).reshape(-1,3)
        a,b,c=V[T[:,0]],V[T[:,1]],V[T[:,2]]
        o=V.mean(0)
        if np.einsum('ij,ij->i',a-o,np.cross(b-o,c-o)).sum()<0: T=T[:,::-1]
        s.v.append(V);s.c.append(C);s.t.append(T+s.n);s.n+=len(V);return s
    def out(s): return np.concatenate(s.v),np.clip(np.concatenate(s.c),0,255),np.concatenate(s.t)
def quads(nu,nv,wrap=False):
    T=[];U=nu if wrap else nu-1
    i=np.arange(U);j=np.arange(nv-1);I,J=np.meshgrid(i,j,indexing='ij');I=I.ravel();J=J.ravel();K=(I+1)%nu
    a=I*nv+J;b=K*nv+J;c=K*nv+J+1;d=I*nv+J+1
    return np.concatenate([np.stack([a,b,c],1),np.stack([a,c,d],1)])
def slab(m,P,N,C,th,Cb=None,back=True):
    """a sheet P[nu,nv,3] made a plate of thickness th along -N (its back coarser)"""
    nu,nv=P.shape[:2];C=np.broadcast_to(np.asarray(C,float),P.shape);n=nu*nv
    f=quads(nu,nv);V=P.reshape(-1,3);a,b,c=V[f[:,0]],V[f[:,1]],V[f[:,2]]
    if (np.cross(b-a,c-a)*N.reshape(-1,3)[f[:,0]]).sum()<0: f=f[:,::-1]
    def put(V,C,T): m.v.append(V);m.c.append(C);m.t.append(T+m.n);m.n+=len(V)
    put(V,C.reshape(-1,3),f)
    if not back: return
    Q=P-N*th;iu=np.unique(np.r_[np.arange(0,nu,3),nu-1]);iv=np.unique(np.r_[0,nv//2,nv-1]);B=Q[np.ix_(iu,iv)]
    CB=(C*.5 if Cb is None else np.broadcast_to(np.asarray(Cb,float),P.shape))[np.ix_(iu,iv)];g=quads(len(iu),len(iv));VB=B.reshape(-1,3);a,b,c=VB[g[:,0]],VB[g[:,1]],VB[g[:,2]]
    if (np.cross(b-a,c-a)*N[np.ix_(iu,iv)].reshape(-1,3)[g[:,0]]).sum()>0: g=g[:,::-1]
    put(VB,CB.reshape(-1,3),g)
    r=[k*nv for k in range(nu)]+[(nu-1)*nv+k for k in range(1,nv)]+[k*nv+nv-1 for k in range(nu-2,-1,-1)]+[k for k in range(nv-2,-1,-1)];r=A(r);L=len(r)
    E=np.concatenate([V[r],Q.reshape(-1,3)[r]]);k=np.arange(L-1);e=np.concatenate([np.stack([k,k+L,k+L+1],1),np.stack([k,k+L+1,k+1],1)])
    mid=V.mean(0);a,b,c=E[e[:,0]],E[e[:,1]],E[e[:,2]];bad=np.einsum('ij,ij->i',np.cross(b-a,c-a),(a+b+c)/3-mid)<0;e[bad]=e[bad][:,::-1]
    put(E,np.concatenate([C.reshape(-1,3)[r]*.9]*2),e)
def norms(P):
    du=np.gradient(P,axis=0);dv=np.gradient(P,axis=1);N=np.cross(du,dv);return N/np.maximum(np.linalg.norm(N,axis=2,keepdims=True),1e-9)
def tube(m,path,rad,C,ns=10,ell=(1,1),up=A([0,1,0.])):
    path=np.asarray(path,float);n=len(path);rad=np.broadcast_to(rad,n);t=np.gradient(path,axis=0);t/=np.linalg.norm(t,axis=1,keepdims=True)
    s=np.cross(t,up);bad=np.linalg.norm(s,axis=1)<.1;s[bad]=np.cross(t[bad],A([1,0,0.]));s/=np.linalg.norm(s,axis=1,keepdims=True);w=np.cross(s,t)
    a=np.linspace(0,2*np.pi,ns,endpoint=False)
    P=path[:,None]+(s[:,None]*np.cos(a)[None,:,None]*ell[0]+w[:,None]*np.sin(a)[None,:,None]*ell[1])*rad[:,None,None]
    C=np.asarray(C,float);C=np.broadcast_to(C[:,None] if C.ndim==2 else C,P.shape)
    V=np.concatenate([P.reshape(-1,3),path[:1],path[-1:]]);CC=np.concatenate([C.reshape(-1,3),C[0,:1],C[-1,:1]])
    T=[]
    for i in range(n-1):
        for j in range(ns):
            k=(j+1)%ns;p,q,r,u=i*ns+j,i*ns+k,(i+1)*ns+k,(i+1)*ns+j;T+=[[p,q,r],[p,r,u]]
    e=n*ns
    for j in range(ns): k=(j+1)%ns;T+=[[e,k,j],[e+1,(n-1)*ns+j,(n-1)*ns+k]]
    # winding by the sides
    T=A(T);v=V[T];nn=np.cross(v[:,1]-v[:,0],v[:,2]-v[:,0]);cen=v.mean(1);near=path[np.argmin(((cen[:,None]-path[None])**2).sum(2),1)]
    sd=slice(0,2*ns*(n-1))
    if np.einsum('ij,ij->i',nn[sd],cen[sd]-near[sd]).sum()<0: T=T[:,::-1]
    m.v.append(V);m.c.append(CC);m.t.append(T+m.n);m.n+=len(V)
def ball(m,c,r,C,n=18):
    u=np.linspace(0,2*np.pi,n,endpoint=False);v=np.linspace(0,np.pi,n//2+1);U,W=np.meshgrid(u,v,indexing='ij')
    P=np.stack([np.sin(W)*np.cos(U),np.cos(W),np.sin(W)*np.sin(U)],2)*A(r)+A(c);m.add(P,C,quads(n,n//2+1,True))
def lame(m,fn,w0,w1,rows,nu=41,nv_=7,th=.05,lace=LACE,step=.045,n_lace=9,back=True):
    """laced lames: fn(u in -1..1, h in 0..1) -> point, normal. Each row: a lacquered plate
    whose top is covered by cords, and that overhangs the next one."""
    u=np.linspace(-1,1,nu)
    for k in range(rows):
        h=np.linspace(k/rows,(k+1)/rows+.03,nv_);U,H=np.meshgrid(u,h,indexing='ij');s=(H-k/rows)*rows
        P,N=fn(U,H);P=P+N*(step*s+.008*np.sin(s*np.pi))[...,None]
        cord=np.cos(U*np.pi*n_lace)
        C=mix(IRON,EDGE,sm(.86,1.0,s)*.9)
        on=(cord>-.35)&(s<.62)&(s>.02)
        P=P+N*(.022*np.clip(cord+.35,0,1)*(s<.62))[...,None]
        Cl=mix(LACE2,lace,sm(-.35,.5,cord));C=np.where(on[...,None],Cl,C)
        slab(m,P,N,C,th,back=back)
P={}
# ---------------------------------------------------------------- head
m=M();ball(m,[0,-.02,.04],[.64,.74,.62],A([104,20,50.]),20);P['Skull','Head']=m
SKINC=A([244,204,166.]);SKIN2=A([214,158,126.]);HAIRC=A([176,42,74.]);HAIR2=A([104,20,50.]);INKC=A([22,16,28.])
def width(y): return .69*(1-.40*sm(.28,.86,-y)**1.2)
def zf(x,y):
    """the front of the head: a soft square, a chin, a small nose"""
    w=width(y);n=.075*np.exp(-(x/.075)**2-((y+.13)/.10)**2)
    return -(.70-.10*sm(.35,.85,-y))*np.clip(1-np.abs(np.clip(x/w,-.995,.995))**2.7,0,1)**.42-n
def face():
    mm=M();u=np.linspace(-1,1,61);y=np.linspace(-.84,.56,44);U,Y=np.meshgrid(u,y,indexing='ij');X=np.sin(U*1.5)/np.sin(1.5)*width(Y)*.995
    Pt=np.stack([X,Y,zf(X,Y)],2);N=np.stack([X,0*X+.0,-(.35+0*X)],2);C=mix(SKINC,SKIN2,sm(.30,.42,Y)*1.+sm(-.70,-.78,Y)*.9);slab(mm,Pt,N,C,.05,back=False)      # the hood's shadow, painted
    def fill(P_,col,off,rings=6):
        P_=np.asarray(P_,float);c=P_.mean(0);n=len(P_);V=[];CC=[]
        for k in range(rings):
            q=c+(P_-c)*(1-k/rings);V.append(np.c_[q,zf(q[:,0],q[:,1])-off])
        V.append([[c[0],c[1],zf(c[0],c[1])-off]]);V=np.concatenate(V);T=[]
        for k in range(rings-1):
            for i in range(n):j=(i+1)%n;a,b,d,e=k*n+i,k*n+j,(k+1)*n+j,(k+1)*n+i;T+=[[a,b,d],[a,d,e]]
        m0=(rings-1)*n;T+=[[m0+i,m0+(i+1)%n,rings*n] for i in range(n)];T=A(T).astype(int);a,b,d=V[T[:,0]],V[T[:,1]],V[T[:,2]]
        if np.cross(b-a,d-a)[:,2].sum()>0:T=T[:,::-1]
        col=np.asarray(col(V[:,:2]) if callable(col) else col,float);mm.v.append(V);mm.c.append(np.broadcast_to(col,V.shape).copy());mm.t.append(T+mm.n);mm.n+=len(V)
    def smooth(P_,n=10):
        P_=np.asarray(P_,float);k=len(P_);o=[]
        for i in range(k):
            a,b,c,d=P_[i-1],P_[i],P_[(i+1)%k],P_[(i+2)%k]
            for t in np.linspace(0,1,n,endpoint=False): o.append(.5*((2*b)+(c-a)*t+(2*a-5*b+4*c-d)*t*t+(3*b-a-3*c+d)*t**3))
        return A(o)
    def curve2(P_,n=30):
        P_=np.asarray(P_,float);q=np.vstack([2*P_[0]-P_[1],P_,2*P_[-1]-P_[-2]]);o=[];m_=len(P_)-1
        for t in np.linspace(0,m_-1e-6,n):
            i=int(t);f=t-i;a,b,c,d=q[i],q[i+1],q[i+2],q[i+3];o.append(.5*((2*b)+(c-a)*f+(2*a-5*b+4*c-d)*f*f+(3*b-a-3*c+d)*f**3))
        return A(o)
    def stroke(P_,w0,w1,wm,col,off,n=30):
        q=curve2(P_,n);t=np.gradient(q,axis=0);t/=np.linalg.norm(t,axis=1,keepdims=True);nn=np.stack([-t[:,1],t[:,0]],1);s_=np.linspace(0,1,n);w=(w0+(w1-w0)*s_+wm*np.sin(s_*np.pi))[:,None]/2
        V=np.concatenate([q+nn*w,q,q-nn*w]);V=np.c_[V,zf(V[:,0],V[:,1])-off];T=[]
        for r in range(2):
            for i in range(n-1):a=r*n+i;T+=[[a,a+1,a+n+1],[a,a+n+1,a+n]]
        T=A(T);a,b,d=V[T[:,0]],V[T[:,1]],V[T[:,2]];T=T[:,::-1] if np.cross(b-a,d-a)[:,2].sum()>0 else T
        mm.v.append(V);mm.c.append(np.broadcast_to(np.asarray(col,float),V.shape).copy());mm.t.append(T+mm.n);mm.n+=len(V)
    def clip(S,K):
        """the polygon S kept inside the convex polygon K"""
        S=[tuple(p) for p in S];K=np.asarray(K,float);c=K.mean(0)
        for i in range(len(K)):
            a,b=K[i],K[(i+1)%len(K)];n=A([-(b-a)[1],(b-a)[0]]);n=n if (c-a)@n>0 else -n;o=[]
            for p,q in zip(S,S[1:]+S[:1]):
                dp,dq=(A(p)-a)@n,(A(q)-a)@n
                if dp>=0:o.append(p)
                if dp*dq<0:t=dp/(dp-dq);o.append(tuple(A(p)+(A(q)-A(p))*t))
            S=o
            if len(S)<3:return None
        return A(S)
    a=np.linspace(0,2*np.pi,36,endpoint=False);el=lambda cx,cy,rx,ry:np.stack([cx+rx*np.cos(a),cy+ry*np.sin(a)],1)
    for k in(-1,1):
        up=.03 if k>0 else 0                                                        # one eye a little wider: he looks down on you
        E=A([[.095,-.045],[.15,.075+up],[.31,.19+up],[.49,.255+up],[.555,.20],[.525,.05],[.41,-.095],[.23,-.125]])*A([k,1]);L=smooth(E,6);fill(L,A([255,252,244.]),.010)
        hull=A([[.095,-.045],[.14,.07+up],[.30,.185+up],[.50,.26+up],[.555,.20],[.52,.04],[.40,-.10],[.23,-.128]])*A([k,1]);cx=k*.305;cy=.035+up*.5
        for r,col,off in(((.125,.165),INKC,.016),((.105,.145),lambda V:mix(A([255,196,48.]),A([206,86,20.]),sm(-.05,.13,V[:,1]-cy)),.021),((.046,.080),INKC,.026)):
            q=clip(el(cx,cy,*r),hull)
            if q is not None: fill(q,col,off)
        fill(el(cx+.045,cy+.065,.030,.038),A([255,255,255.]),.032,3);fill(el(cx-.04,cy-.065,.016,.020),A([255,240,200.]),.032,3)
        stroke(A([[.06,-.075],[.13,.055+up],[.30,.185+up],[.50,.27+up],[.66,.345+up]])*A([k,1]),.035,.012,.075,INKC,.036,34)      # the upper lid and its flick
        stroke(A([[.21,-.135],[.41,-.108],[.53,.045]])*A([k,1]),.010,.016,.012,INKC,.030,20)
        r=.075 if k>0 else 0;B=A([[.045,.10+r],[.075,.245+r],[.36,.42+r],[.63,.475+r*.4],[.60,.40+r*.4],[.36,.305+r],[.14,.165+r]])*A([k,1]);fill(smooth(B,6),HAIR2,.040)
    stroke([[-.015,-.10],[.055,-.205],[-.02,-.235]],.010,.012,.016,SKIN2*.72,.012,16)
    U_=curve2([[-.33,-.375],[-.10,-.435],[.14,-.415],[.44,-.235]],26);D_=curve2([[.44,-.235],[.33,-.475],[.08,-.625],[-.16,-.545],[-.33,-.375]],30)      # the grin, up on one side
    fill(np.concatenate([U_,D_[1:-1]]),A([92,14,36.]),.014,8)
    T_=np.concatenate([U_[1:-1],curve2([[.405,-.315],[.12,-.50],[-.09,-.515],[-.27,-.41]],24)]);fill(T_,A([255,252,246.]),.022,8)
    fill(A([[.17,-.44],[.30,-.36],[.255,-.56]]),A([255,252,246.]),.026,4);fill(smooth([[-.09,-.575],[.08,-.545],[.20,-.545],[.08,-.615]],6),A([226,96,106.]),.018,4)
    stroke(U_[::3],.018,.030,.020,INKC,.032,34);stroke(D_[::3],.022,.018,.012,INKC,.032,34);stroke([[.40,-.19],[.47,-.235],[.485,-.31]],.010,.010,.016,INKC,.030,14)
    stroke([[-.06,-.69],[.09,-.70]],.008,.008,.012,SKIN2*.75,.012,10)
    # a plaster on the cheek
    c,s1=np.cos(.5),np.sin(.5);q=A([[-.13,-.05],[.13,-.05],[.13,.05],[-.13,.05]]);R=lambda q:np.stack([-.47+q[:,0]*c-q[:,1]*s1,-.215+q[:,0]*s1+q[:,1]*c],1);sq=lambda q:np.concatenate([q[i]+(q[(i+1)%4]-q[i])*np.linspace(0,1,6,endpoint=False)[:,None] for i in range(4)])
    fill(R(sq(q*1.16)),INKC,.012,4);fill(R(sq(q)),A([238,226,200.]),.018,4);fill(R(sq(q*A([.36,1]))),A([206,186,150.]),.023,3)
    for k in(-1,1):ball(mm,[k*.69,-.08,-.02],[.09,.17,.12],SKINC,12)
    return mm
P['Face','Head']=face()
def lock(mm,p0,p1,bend,w,flat,C0,C1,n=16,up=A([0,0,1.])):
    """one pointed lock of hair, from p0 to p1, bent on the way"""
    t=np.linspace(0,1,n)[:,None];p0,p1,bend=A(p0,),A(p1),A(bend);q=p0*(1-t)+p1*t+bend*np.sin(t*np.pi)
    tube(mm,q,(w*(1-t[:,0])**.60*(.72+.28*np.minimum(1,t[:,0]*5))+.006),mix(C0,C1,sm(.62,.0,t[:,0])),10,(1,flat),up)
def hair():
    """a mane of points swept back, a fringe over the brow, one white lock"""
    mm=M();ball(mm,[0,.17,.24],[.80,.72,.74],HAIR2*1.15,26);W=A([244,236,224.]);W2=A([190,170,170.])
    for x0,y0,x1,y1,w,b,c in((-.52,.60,-.70,.06,.18,-.05,0),(-.30,.66,-.34,.17,.21,-.10,0),(-.05,.68,.02,.21,.21,.02,0),(.18,.68,.36,.30,.19,.08,1),(.42,.64,.66,.26,.17,.10,0)):
        t=np.linspace(0,1,16);X=x0+(x1-x0)*t+b*np.sin(t*np.pi);Y=y0+(y1-y0)*t;Z=zf(np.clip(X,-.60,.60),np.minimum(Y,.5))-.075-.07*np.sin(t*np.pi)
        tube(mm,np.stack([X,Y,Z],1),(w*(1-t)**.62+.006),mix(W if c else HAIRC,W2 if c else HAIR2,sm(.55,.05,t)),10,(1,.36),A([0,0,1.]))
    rng=np.random.RandomState(4)
    for row,(ph,n,l,w) in enumerate(((.42,5,.62,.26),(.80,7,.72,.27),(1.22,8,.74,.27),(1.66,8,.66,.25),(2.08,6,.50,.22))):
        for k in range(n):
            a=(k-(n-1)/2)/((n-1)/2)*(1.30 if row else 1.0)+.05*rng.randn();d=A([np.sin(a)*.80*max(np.sin(ph),.55),np.cos(ph)*.72+.02,-.58*np.cos(a*.6)*np.cos(ph*.9)+.42*np.sin(ph)*np.cos(a*.7)])
            o=A([0,.17,.20])+d*A([.96,.92,.92]);dirn=d/np.linalg.norm(d)*.62+A([.10*np.sin(k*2.1),.36-.16*row,.62]);dirn/=np.linalg.norm(dirn);L=l*(1+.16*rng.randn())
            lock(mm,o,o+dirn*L,A([0,.10,0]),w,.55,HAIRC*(1+.05*rng.randn()),HAIR2)
    for k in(-1,1):                                                                # the temples, before the ears
        lock(mm,[k*.66,.50,-.20],[k*.78,-.50,-.26],[k*.09,0,0],.21,.62,HAIRC,HAIR2);lock(mm,[k*.68,.52,.02],[k*.86,-.20,.10],[k*.10,0,0],.20,.62,HAIRC,HAIR2)
    return mm
P['Hair','Head']=hair()
def tail():
    """the high tail, held in a square-holed coin"""
    mm=M();o=A([0,.74,.66])
    for k in range(9):
        a=k/9*2*np.pi;r=.13;p=o+A([r*np.cos(a),.10+r*.6*np.sin(a),0]);L=1.15+.25*np.sin(k*2.3);lock(mm,p,p+A([.46*np.cos(a)+.10,.36+.34*np.sin(a),.86*L]),A([0,.30,0]),.17,.7,HAIRC*(1+.04*np.sin(k*5)),HAIR2,20)
    b=np.linspace(0,2*np.pi+.1,30)
    for q in(0,.09): tube(mm,np.stack([.19*np.cos(b),.84+.17*np.sin(b),.70+q+0*b],1),.055,RUST*1.1,8)
    m2=M();coin(m2,[0,0,0],.25,.05,GOLD,'c',32);V,C,T=m2.out();mm.add(np.stack([V[:,0],V[:,1]*.55+V[:,2]*.83+1.04,-V[:,1]*.83+V[:,2]*.55+.68],1),C,T);return mm
NIGHT=A([44,47,60.]);NIGHT2=A([24,25,34.]);RUST=A([112,62,146.]);RUST2=A([54,28,78.]);ASH=A([116,114,118.]);ASH2=A([62,61,68.]);STEEL=A([168,176,188.]);LEATHER=A([84,56,38.])
def sup(a,rx,rz,p=.72): c,s=np.cos(a),np.sin(a);return rx*np.sign(s)*np.abs(s)**p,-rz*np.sign(c)*np.abs(c)**p
def coin(mm,c,r,h,C,axis='z',n=40):
    """a round coin with a square hole (its rims raised)"""
    a=np.linspace(0,2*np.pi,n+1)
    sq=lambda a,q:q/np.maximum(np.abs(np.cos(a)),np.abs(np.sin(a)))
    prof=[(1,.0,1),(1,1,1),(.86,1,1),(.82,.6,.72),(.34,.6,.72),(.30,1,1),(.2,1,1),(.2,0,.6)]
    rows=[]
    for f,hh,s in prof:
        rad=np.where(f>.5,f*r,sq(a,f*r*.98));rows.append((np.stack([rad*np.cos(a),rad*np.sin(a),0*a-h*hh],1),s))
    P0=np.stack([p for p,_ in rows],1);C0=np.stack([np.broadcast_to(C*s,(n+1,3)) for _,s in rows],1)
    if axis=='c':   # both faces
        Q=P0.copy();Q[...,2]*=-1;V=np.concatenate([P0.reshape(-1,3),Q.reshape(-1,3)]);T=quads(n+1,len(prof));T2=T[:,::-1]+(n+1)*len(prof)
        v=V[T];
        if (np.cross(v[:,1]-v[:,0],v[:,2]-v[:,0])[:,2]).sum()>0: T=T[:,::-1];T2=T2[:,::-1]
        mm.v.append(V+A(c));mm.c.append(np.concatenate([C0.reshape(-1,3)]*2));mm.t.append(np.concatenate([T,T2])+mm.n);mm.n+=len(V)
    else:
        V=P0.reshape(-1,3);T=quads(n+1,len(prof));v=V[T]
        if (np.cross(v[:,1]-v[:,0],v[:,2]-v[:,0])[:,2]).sum()>0: T=T[:,::-1]
        mm.v.append(V+A(c));mm.c.append(C0.reshape(-1,3));mm.t.append(T+mm.n);mm.n+=len(V)

def hood():
    """a cloth hood wound round the head: open on the mask, gathered at its edge"""
    mm=M();n=121;th=np.linspace(-np.pi/2,1.5*np.pi,n);v=np.linspace(0,1,44)**1.25;T,W=np.meshgrid(th,v,indexing='ij')
    ph=np.radians(60)+W*(np.pi-np.radians(60));s_=np.sin(ph)**.80;c,sn=np.cos(T),np.sin(T);pw=.70
    lip=1-(.15-.02*np.clip(sn,0,1)**2)*(1-sm(0,.13,W))**2;ry=np.where(sn>0,.80,.90);x=.87*s_*np.sign(c)*np.abs(c)**pw*lip;y=-.09+ry*s_*np.sign(sn)*np.abs(sn)**pw*lip;z=-.90*np.sign(np.cos(ph))*np.abs(np.cos(ph))**.8+.04+.10*(1-sm(0,.10,W))
    N=np.stack([x,y+.09,z*.9],2);N/=np.maximum(np.linalg.norm(N,axis=2,keepdims=True),1e-9)
    f=(.026*np.sin(T*9+W*7)*np.exp(-W*2.2)+.020*np.sin(T*5-W*11)+.030*np.sin(W*22+T*2)*sm(.2,.5,W)*(1-sm(.75,1,W)))*sm(.02,.14,W)
    Pt=np.stack([x,y,z],2)+N*f[...,None];C=mix(NIGHT,NIGHT2,np.clip(.45-11*f,0,1)*.8);C=mix(C,RUST,(1-sm(.075,.095,W))*.95)
    slab(mm,Pt,N,C,.05,NIGHT2,back=False);return mm
P['Tail','Head']=tail()
def tunic():
    """a crossed tunic, the left side over the right, on a shirt of rings"""
    mm=M();n=121;a=np.linspace(-np.pi,np.pi,n);v=np.linspace(0,1,44);AA,W=np.meshgrid(a,v,indexing='ij');y=.88-1.66*W
    nk=sm(0,.20,W);rx=.50+.58*nk-.05*sm(.55,1,W);rz=.44+.22*nk-.03*sm(.6,1,W);x,z=sup(AA,rx,rz,.72+.18*(1-nk))
    N=np.stack([x/rx**2,.55*(1-nk),z/rz**2],2);N/=np.linalg.norm(N,axis=2,keepdims=True)
    f=.018*np.sin(x*9+y*14)*sm(.3,1,W)+.016*np.sin(AA*7-y*6)+.02*np.sin(AA*15+y*3)*sm(.6,1,W);C=mix(NIGHT,NIGHT2,np.clip(.45-14*f,0,1)*.75)
    slab(mm,np.stack([x,y,z],2)+N*f[...,None],N,C,.05,back=False)
    def front(X,Y,off):
        W=(.88-Y)/1.66;nk=sm(0,.20,W);rx=.50+.58*nk-.05*sm(.55,1,W);rz=.44+.22*nk-.03*sm(.6,1,W);p=.72+.18*(1-nk)
        return np.stack([X,Y,-(rz*np.clip(1-np.abs(np.clip(X/rx,-.98,.98))**(2/p),0,1)**(p/2))-off],2)
    u=np.linspace(-1,1,57);v=np.linspace(0,1,49);U,Q=np.meshgrid(u,v,indexing='ij');Y=.86-.80*Q;X=U*(.40*(1-Q)+.02)-.05*Q       # rings
    r=np.abs(np.sin(X*36+Y*36))*np.abs(np.sin(X*36-Y*36));Pt=front(X,Y,.045+.018*r);slab(mm,Pt,0*Pt+A([0,0,-1.]),mix(INK*1.3,STEEL*.95,sm(.25,.8,r)),.02,back=False)
    def collar(x0,y0,x1,y1,off,w):
        t=np.linspace(0,1,44);u=np.linspace(-1,1,9);T_,U=np.meshgrid(t,u,indexing='ij');dx,dy=x1-x0,y1-y0;l=np.hypot(dx,dy);X=x0+dx*T_-dy/l*U*w+.05*np.sin(T_*np.pi)*np.sign(dx);Y=y0+dy*T_+dx/l*U*w
        Pt=front(X,Y,off+.035*(1-U**4));slab(mm,Pt,0*Pt+A([0,0,-1.]),mix(RUST,RUST2,.35*np.abs(U)**3+.25*(.5+.5*np.sin(T_*17))),.05,back=False)
    collar(.40,.84,-.22,-.02,.05,.085);collar(-.40,.84,.52,-.46,.085,.095);return mm
P['Tunic','UpperTorso']=tunic()
def sash():
    mm=M();n=121;a=np.linspace(-np.pi,np.pi,n);v=np.linspace(0,1,22);AA,W=np.meshgrid(a,v,indexing='ij');bulge=.06*np.sin(W*np.pi);w3=np.abs(np.sin((W*3+.12*np.sin(AA*2))*np.pi))**.5
    x,z=sup(AA,1.10+bulge,.70+bulge);N=np.stack([x/1.21,0*x,z/.5],2);N/=np.linalg.norm(N,axis=2,keepdims=True);Pt=np.stack([x,-.42-.40*W,z],2)+N*(.045*w3+.012*np.sin(AA*11+W*5))[...,None]
    slab(mm,Pt,N,mix(RUST2,RUST,w3),.06,RUST2,back=False);ball(mm,[-.66,-.62,-.80],[.17,.17,.13],RUST,16)
    for l,dx,ph in((.95,-.12,0),(.72,.12,1.3)):                                     # the two ends of the knot
        u=np.linspace(-1,1,9);w=np.linspace(0,1,20);U,Q=np.meshgrid(u,w,indexing='ij');wd=.09+.09*Q
        Pt=np.stack([-.66+dx*Q*1.6+U*wd,-.66-l*Q-.05*U*Q,-.84-.05*np.sin(Q*6+ph)-.03*np.cos(U*4)],2);slab(mm,Pt,norms(Pt)*A([1,1,1.])*np.sign(-norms(Pt)[4,5,2]),mix(RUST,RUST2,.4+.4*np.cos(U*4+Q*3)),.04,RUST2)
    coin(mm,[.02,-.62,-.80],.21,.06,GOLD)
    # a coil of rope and its hook, on the right hip
    for k in range(4):
        b=np.linspace(0,2*np.pi+.1,40);tube(mm,np.stack([1.20+.035*k+.02*np.sin(b*3+k),-.98+.27*np.cos(b),-.12+.23*np.sin(b)],1),.045,mix(STRAW,STRAW2,.5+.5*np.sin(b*22)),8)
    tube(mm,np.stack([0*np.linspace(0,1,8)+1.36,-1.2-.34*np.linspace(0,1,8),0*np.linspace(0,1,8)-.12],1),.032,STEEL*.6,8)
    for g in range(3):
        b=np.linspace(0,1,14);h=g*2*np.pi/3+.4;r=.20*np.sin(b*2.5);tube(mm,np.stack([1.36+r*np.cos(h),-1.54-.10*np.sin(b*np.pi)+.24*b**2,-.12+r*np.sin(h)],1),.034*(1-b)**.6+.006,STEEL*.75,8)
    # the leather pouch and two stars, on the left of the belt
    u=np.linspace(-np.pi,np.pi,41);w=np.linspace(-np.pi/2,np.pi/2,21);U,Q=np.meshgrid(u,w,indexing='ij');e=lambda t:np.sign(t)*np.abs(t)**.35
    mm.add(np.stack([.70+.20*e(np.cos(Q))*e(np.cos(U)),-.72+.20*e(np.sin(Q)),-.82+.11*e(np.cos(Q))*e(np.sin(U))],2),mix(LEATHER,LEATHER*.6,.5-.5*np.sin(Q)),quads(41,21));ball(mm,[.70,-.74,-.95],[.035,.035,.03],GOLD,10)
    for sx,sy,sz,ro in((1.06,-.66,-.60,.3),(1.13,-.72,-.42,1.0)): star(mm,[sx,sy,sz],.19,ro,A([.80,0,-.60]))
    return mm
def star(mm,c,r,rot,nrm):
    """a four pointed throwing star"""
    k=np.arange(8);rad=np.where(k%2==0,r,r*.30);a=k*np.pi/4+rot;nrm=nrm/np.linalg.norm(nrm);sx=np.cross([0,1,0.],nrm);sx/=np.linalg.norm(sx);sy=np.cross(nrm,sx)
    ring=A(c)+(rad*np.cos(a))[:,None]*sx+(rad*np.sin(a))[:,None]*sy;V=np.concatenate([ring,[A(c)+nrm*.045],[A(c)-nrm*.045]]);T=[]
    for i in range(8): j=(i+1)%8;T+=[[8,i,j],[9,j,i]]
    C=np.concatenate([np.where((k%2==0)[:,None],STEEL*1.25,STEEL*.6),[STEEL*.5]*2]);mm.add(V,C,T)
P['Sash','UpperTorso']=sash()
def scarf():
    mm=M();n=97;a=np.linspace(np.pi,3*np.pi,n);b=np.linspace(0,2*np.pi,25);AA,B=np.meshgrid(a,b,indexing='ij');fold=.030*np.sin(B*4+AA*3)+.022*np.sin(AA*8+B*2)
    r=.215+fold+.03*np.sin(AA*2+1);R=.62+.02*np.cos(AA*2);x=(R+r*np.cos(B))*np.sin(AA)*1.05;z=-(R*.92+r*np.cos(B))*np.cos(AA);yy=.80+r*.95*np.sin(B)-.10*np.cos(AA)
    mm.add(np.stack([x,yy,z],2),mix(RUST,RUST2,np.clip(.45-9*fold,0,1)*.9),quads(n,25))
    for sgn,l,ph,dx in((-1,2.5,0,-.40),(1,2.0,1.4,-.12)):                          # the two long tails, in the wind
        u=np.linspace(-1,1,13);w=np.linspace(0,1,46);U,Q=np.meshgrid(u,w,indexing='ij');wd=.17+.15*sm(0,.5,Q);cut=1-.07*np.abs(np.sin(U*7+ph))*(Q>.9)
        x=dx-.42*Q*sgn*-1*.6-.15*np.sin(Q*5+ph)+U*wd;y=.80-(.95+.25*sgn)*Q+.16*np.sin(Q*7+ph)+.05*U*Q;z=.66+l*Q*cut*.62+.07*np.sin(U*3+Q*8)
        Pt=np.stack([x,y,z],2);NN=norms(Pt);NN=np.where(NN[...,1:2]<0,-NN,NN);slab(mm,Pt,NN,np.where((Q>.93)[...,None],RUST2,mix(RUST,RUST2,.45+.45*np.sin(U*3+Q*8+1))),.04,RUST2)
    return mm
P['Scarf','UpperTorso']=scarf()
def sword():
    """a straight sword, its square guard"""
    mm=M();d=A([-.70,.714,0]);o=A([.05,.02,.92]);up=A([0,0,1.]);f=lambda s:o+d*np.asarray(s)[:,None]
    s=np.linspace(-1.55,.72,28);t=np.linspace(0,1,28);tube(mm,f(s),.12,np.where(((t<.05)|(np.abs(t-.80)<.03))[:,None],STEEL*.55,np.where((np.abs(t-.88)<.05)[:,None],RUST,NIGHT2*1.1)),12,(1,.6),up)
    n=A([.714,.70,0]);
    g=[o+d*(.74+e)+n*sx*.23+up*sz*.23 for e in(0,.07) for sx,sz in((-1,-1),(1,-1),(1,1),(-1,1))];mm.add(g,STEEL*.6,[[0,1,2],[0,2,3],[4,6,5],[4,7,6]]+[t for i in range(4) for t in([i,(i+1)%4+4,(i+1)%4],[i,i+4,(i+1)%4+4])])
    s=np.linspace(.80,1.66,44);q=(s-.8)/.86;tube(mm,f(s),.10+.008*np.cos(q*50),np.where((np.abs((q*7)%1-.5)<.17)[:,None],RUST,NIGHT2),12,(1,.72),up);s=np.linspace(1.66,1.74,3);tube(mm,f(s),.115,STEEL*.55,12,(1,.72),up);return mm
P['Sword','UpperTorso']=sword()
def flaps():
    """the tunic's skirts, split at the sides"""
    mm=M()
    for ang,w,l in((0,.62,.92),(np.pi,.70,1.0),(1.55,.36,.74),(-1.55,.36,.74)):
        c0,s0=np.cos(ang),np.sin(ang);bx,bz=sup(A([ang]),1.03,.62);u=np.linspace(-1,1,31);v=np.linspace(0,1,18);U,W=np.meshgrid(u,v,indexing='ij');fl=.06+.24*W
        wave=.045*np.sin(U*7+ang)*W+.02*np.sin(U*13)*W;bow=(.10 if w>.5 else .03)*(1-U**2);x=bx+s0*(fl+bow+wave)+c0*U*w*(1+.10*W);z=bz-c0*(fl+bow+wave)+s0*U*w*(1+.10*W);y=.16-l*W-.03*np.sin(U*9+ang)*(W>.95)
        N=np.stack([0*U+s0,0*U+.2,0*U-c0],2);N/=np.linalg.norm(N,axis=2,keepdims=True);C=mix(NIGHT,NIGHT2,.5-.45*np.sin(U*7+ang));C=np.where(((W>.90)|(np.abs(U)>.95))[...,None],RUST*.92,C);slab(mm,np.stack([x,y,z],2),N,C,.05,NIGHT2)
    return mm
P['Flaps','LowerTorso']=flaps()
def wraps(ry,h,turns,tie):
    """cloth bands wound round the limb, tied by a cord"""
    mm=M();n=57;u=np.linspace(0,2*np.pi,n);v=np.linspace(0,1,64);U,W=np.meshgrid(u,v,indexing='ij');sp=(W*turns+.16*np.sin(U+1)+.07*np.sin(U*2))%1;pr=sm(0,.62,sp)*(1-sm(.80,1,sp))
    tp=ry*(1.03-.09*W);x,z=sup(U,tp,tp,.86);N=np.stack([x,0*x,z],2);N/=np.linalg.norm(N,axis=2,keepdims=True);Pt=np.stack([x,h*(.5-W),z],2)+N*(.045+.040*pr)[...,None]
    slab(mm,Pt,N,mix(ASH2*.85,ASH,pr),.05,back=False)
    b=np.linspace(0,2*np.pi+.1,48)
    for q in tie: x,z=sup(b,ry*(1.03-.09*q)+.095,ry*(1.03-.09*q)+.095,.86);tube(mm,np.stack([x,h*(.5-q)+.02*np.sin(b*3),z],1),.036,RUST,6)
    return mm
for s in('Left','Right'):
    P['Kote'+s,s+'LowerArm']=wraps(.50,.98,5,(.10,.17));P['Shin'+s,s+'LowerLeg']=wraps(.50,1.10,6,(.12,.86))
def pad():
    """what is left of an old armour: one small laced plate on the left shoulder"""
    mm=M()
    def fn(U,H):
        a=U*.86;R=.74;y=.70-.74*H;x=-.12+R*np.cos(a)*.88+.16*H;z=R*np.sin(a);N=np.stack([np.cos(a)*.95,0*a+.2,np.sin(a)*.95],2);return np.stack([-x,y,z],2),N*A([-1,1,1.])
    lame(mm,fn,0,0,3,nu=49,n_lace=8,step=.05,lace=RUST);return mm
P['Pad','LeftUpperArm']=pad()
# ---------------------------------------------------------------- the purse, the coin
def purse():
    """(21/12 23 h 07, François: « la plus simple, en toile ») a plain canvas pouch: raw
    cloth gathered by a hemp cord, a soft uneven belly, one side seam, nothing else"""
    mm=M();n=145;a=np.linspace(0,2*np.pi,n);v=np.linspace(0,1,54);U,W=np.meshgrid(a,v,indexing='ij')
    CLOTH=A([222,202,160.]);SHADE=A([158,134,92.]);CORD=A([112,78,46.])
    kx=A([0,.05,.14,.28,.42,.55,.66,.735,.79,.87,.94,1.]);kr=A([.02,.40,.60,.70,.67,.53,.34,.205,.21,.31,.38,.40])
    fold=.60*np.cos(U*8+.5)+.30*np.cos(U*13+1.7)+.18*np.cos(U*21);pl=sm(.34,.74,W)
    R=curve(kx,kr,W)*(1+pl*.17*fold)*(1+.035*np.sin(U*2+1)+.022*np.sin(U*3-W*4))+.012*np.sin(U*5+W*9)*(1-pl)
    y=-.70+1.56*W+.035*np.sin(U+.6)*(1-W)+.045*fold*sm(.88,1,W)
    Pt=np.stack([R*np.cos(U),y,R*np.sin(U)],2);N=norms(Pt)
    if (N[...,0]*np.cos(U)).sum()<0:N=-N
    C=mix(CLOTH,SHADE,.80*pl*np.clip(.45-.55*fold,0,1)+.30*sm(.75,1,1-W)+.05*np.sin(U*36)*np.sin(W*70))
    seam=np.exp(-((U-5.2)/.022)**2)*(W<.72);C=mix(C,SHADE*.8,seam*.8);C=mix(C,CLOTH*1.08,sm(.955,1,W)*.8)
    slab(mm,Pt,N,C,.03,SHADE,back=False);k0=int(.72*53);slab(mm,(Pt-N*.03)[::2,k0:],-N[::2,k0:],SHADE*.75,.01,back=False)
    b=np.linspace(0,2*np.pi+.2,44);tw=lambda q:mix(CORD,CORD*.6,.5+.5*np.sin(q))
    for dy,ph in((-.035,0),(.035,1.5)): tube(mm,np.stack([.232*np.cos(b),.455+dy+.012*np.sin(b*2+ph),.232*np.sin(b)],1),.042,tw(b*20),8)
    ball(mm,[.03,.455,-.27],[.075,.07,.06],CORD,12)
    for k,l in((-1,.34),(1,.46)):
        t=np.linspace(0,1,16);tube(mm,np.stack([.03+k*(.03+.13*t+.03*np.sin(t*5)),.44-l*t,-.29-.30*np.sin(t*1.5)],1),.032*(1+.35*(t>.9)),tw(t*46),8)
    return mm
P['Purse','-']=purse();m=M();coin(m,[0,0,0],.36,.05,GOLD,'c',36);P['Coin','-']=m
if __name__=='__main__':
    import pickle;out={k:v.out() for k,v in P.items()};pickle.dump(out,open('model.pkl','wb'))
    for k,(v,c,t) in out.items():print(k,len(v),len(t),(v.min(0)).round(2),(v.max(0)).round(2))
