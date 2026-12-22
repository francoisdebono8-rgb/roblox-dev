"""Five ninjutsu of our own, one per chakra nature (22/12, François: techniques « belles », usable in the game). Shapes from old Japanese crafts: a wheel of fire, two koi of water, a ring of thunder drums, a temple bell of stone, a gale of maple leaves. All ours, in Blender."""
import sys,numpy as np,pickle
sys.path.insert(0,'/home/claude/cm/serie/j18')
from raked import M,A,sm,mix,shard,crack
from scipy.interpolate import PchipInterpolator as PI
tau=2*np.pi
def lathe(m,prof,C,n=73,flip=False,dr=None):
    p=np.asarray(prof,float);a=np.linspace(0,tau,n);Y,Q=np.meshgrid(p[:,1],a,indexing='ij');R=np.repeat(p[:,:1],n,1);R=R+(dr(Y,Q) if dr else 0);C=np.asarray(C,float);C=C if C.ndim==1 else np.repeat(C[:,None],n,1);m.grid(np.stack([R*np.cos(Q),Y,R*np.sin(Q)],2),C,flip)
# ---------------------------------------------------------------- fire: the wheel, in the y-z plane, it rolls toward -z
def wheel():
    o={};core=M();a=np.linspace(0,tau,97);core.tube(np.stack([0*a,2.25*np.sin(a),2.25*np.cos(a)],1),.20,A(255,246,190),11)
    for k in range(8):b=k*tau/8;q=np.linspace(0,1,12);r=.45+1.8*q;w=b+.55*q**1.5;core.tube(np.stack([0*q,r*np.sin(w),r*np.cos(w)],1),.13*(1-.35*q),A(255,238,160),8)
    b=np.linspace(0,tau,33);core.tube(np.stack([0*b,.45*np.sin(b),.45*np.cos(b)],1),.17,A(255,246,190),9);o['WheelCore']=core.out()
    for name,n,L,w0,c0,c1,off,x in(('WheelFire',17,2.5,.36,A(255,204,72),A(255,118,30),0,.0),('WheelFlame',13,3.7,.46,A(255,116,34),A(216,40,28),.2,.0)):
        m=M();m.tube(np.stack([0*a,2.42*np.sin(a),2.42*np.cos(a)],1),.30 if n==17 else .42,c0,11);r=np.random.RandomState(n)
        for k in range(n):
            b=k*tau/n+off;l=L*(.75+.5*r.rand());q=np.linspace(0,1,24);rr=2.32+l*.44*q**1.1+.10*np.sin(q*7+k)*q;w=b-(1.25*l/2.4)*q**1.1;R=w0*(1-q)**.75*(1+.12*np.sin(np.pi*np.clip(q*1.5,0,1)))+.008;m.tube(np.stack([x+.16*np.sin(q*5+k),rr*np.sin(w),rr*np.cos(w)],1),R,mix(c0,c1,q),9)
        o[name]=m.out()
    return o
def tongue():
    m=M();q=np.linspace(0,1,14);m.tube(np.stack([.18*np.sin(q*5),2.0*q,.10*np.cos(q*4)],1),.42*(1-q)**.8*(1+.6*np.sin(np.pi*np.clip(q*1.6,0,1)))+.01,mix(A(255,214,90),A(236,64,26),q),10);return m.out()
# ---------------------------------------------------------------- water: the koi leaps toward -z, bent like a bow
def koi(patch,seed):
    m=M();L=9.6;ns,na=161,61;s=np.linspace(0,1,ns);cy=lambda s:1.35-6.6*(s-.45)**2;z=-L/2+L*s;wy=PI([0,.05,.14,.32,.55,.78,.93,1],[.05,.44,.74,1.0,.86,.46,.26,.22])(s);wx=PI([0,.05,.14,.32,.55,.78,.93,1],[.05,.42,.66,.80,.64,.30,.13,.07])(s);a=np.linspace(0,tau,na);S,Q=np.meshgrid(s,a,indexing='ij');X=wx[:,None]*np.cos(Q);Y=cy(s)[:,None]+wy[:,None]*np.sin(Q);Zz=np.repeat(z[:,None],na,1)
    sc=.5+.5*np.sin(S*92)*np.sin(Q*13+np.floor(S*92/np.pi)*1.57);up=sm(-.35,.75,np.sin(Q));base=mix(A(226,250,252),A(28,132,178),up);base=mix(base,base*.86,.35*(1-sc)*(S>.17)*(S<.93));r=np.random.RandomState(seed);f=0*S
    for _ in range(6):s0,q0=.12+.75*r.rand(),np.pi/2+1.5*(r.rand()-.5);f+=np.exp(-((S-s0)/(.055+.05*r.rand()))**2-((Q-q0)/(.55+.4*r.rand()))**2)
    m.grid(np.stack([X,Y,Zz],2),mix(base,patch,sm(.42,.60,f)))
    def fin(P0,P1,out,n=15,k=9,c0=A(48,160,200),c1=A(236,254,255)):
        u=np.linspace(0,1,n);v=np.linspace(0,1,k);U,W=np.meshgrid(u,v,indexing='ij');B=np.asarray(P0)[None]*(1-u[:,None])+np.asarray(P1)[None]*u[:,None];F=np.stack([o(u) for o in out],1);P=B[:,None]+F[:,None]*W[...,None];C=mix(c0,c1,W*.8+.2*(.5+.5*np.sin(U*34)))
        for d in(-.03,.03):m.grid(P+A(d,0,0) if abs(F[:,0]).max()<.3 else P+A(0,d,0),C,d>0)
    top=lambda s0:float(cy(s0)+PI(s,wy)(s0));zz=lambda s0:-L/2+L*s0
    fin((0,top(.26)-.1,zz(.26)),(0,top(.66)-.1,zz(.66)),(lambda u:0*u,lambda u:1.55*np.sin(np.pi*u**.6)**.8+.05,lambda u:1.3*u+.5))
    for sg in(-1,1):
        fin((sg*.55,cy(.24)-.35,zz(.22)),(sg*.55,cy(.32)-.35,zz(.33)),(lambda u:sg*(2.5*np.sin(.5+1.9*u)),lambda u:-.75-.5*u,lambda u:.5+2.2*u));fin((sg*.35,cy(.58)-.5,zz(.56)),(sg*.35,cy(.64)-.5,zz(.64)),(lambda u:sg*(1.3*np.sin(.5+1.9*u)),lambda u:-.6-.3*u,lambda u:.5+1.4*u))
        q=np.linspace(0,1,10);m.tube(np.stack([sg*(.28+.55*q),cy(.03)-.12-.55*q+.25*q*q,zz(.03)-.10-.35*np.sin(q*2)],1),.05*(1-.7*q),A(240,254,254),6)
        e=np.linspace(0,np.pi,9);g=np.linspace(0,tau,13);E,G=np.meshgrid(e,g,indexing='ij')
        for rad,cc,ox in((.15,A(255,255,255),0),(.10,A(24,30,44),.075)):m.grid(np.stack([sg*(.46+ox)+rad*np.sin(E)*np.cos(G),cy(.085)+.16+rad*np.cos(E),zz(.085)+rad*np.sin(E)*np.sin(G)],2),cc,True)
    body=m.out();t=M();m=t                                                                         # the tail turns on its own root
    u=np.linspace(-1,1,31);v=np.linspace(0,1,15);U,W=np.meshgrid(u,v,indexing='ij');ln=(1.7+2.1*np.abs(U)**1.2);Yt=U*(.22+2.3*W**.9);Zt=ln*W;C=mix(A(40,150,194),A(240,255,255),W*.75+.25*(.5+.5*np.sin(U*24)));C=mix(C,patch,.75*sm(.62,.75,np.abs(U))*sm(.9,.3,W))
    for d in(-.045,.045):t.grid(np.stack([d*(1-W)+.12*np.sin(W*4),Yt,Zt],2),C,d>0)
    return body,t.out()
def crown():
    m=M();a=np.linspace(0,tau,97);v=np.linspace(0,1,21);Vv,Q=np.meshgrid(v,a,indexing='ij');sp=np.abs(np.sin(Q*6))**1.6*(.7+.3*np.sin(Q*5+1));h=(.9+2.3*sp)*Vv;R=1.35+.9*Vv**1.7+.35*sp*Vv**2;C=mix(A(34,150,200),A(236,254,255),Vv**1.3);C=np.minimum(255,C*1.25);m.grid(np.stack([R*np.cos(Q),h,R*np.sin(Q)],2),C,True);m.grid(np.stack([(R-.09)*np.cos(Q),h,(R-.09)*np.sin(Q)],2),C*.93)
    r=np.random.RandomState(4)
    for k in range(22):b=r.rand()*tau;R0=1.9+1.7*r.rand();y=1.4+2.6*r.rand();q=np.linspace(0,1,7);w=.05+.13*r.rand();m.tube(np.stack([R0*np.cos(b)+0*q,y+w*2.6*(q-.5),R0*np.sin(b)+0*q],1),w*np.sin(np.pi*q)**.6+.004,A(226,250,252),7)
    return m.out()
def ripple():
    m=M();r=np.linspace(0,1,41);a=np.linspace(0,tau,73);R,Q=np.meshgrid(r,a,indexing='ij');y=.05+.07*np.sin(R*22)*(1-R)+.02;m.grid(np.stack([R*np.cos(Q),y,R*np.sin(Q)],2),mix(A(70,178,206),A(228,250,252),(.5+.5*np.sin(R*22))**2*.8+.2*(R>.94)),True);return m.out()
# ---------------------------------------------------------------- lightning: a drum (its skin toward -z), the bolt from the sky
def drum():
    m=M();lathe_=[]
    def ring(z0,z1,r0,r1,c,k=2):a=np.linspace(0,tau,49);t=np.linspace(0,1,k);T,Q=np.meshgrid(t,a,indexing='ij');R=r0+(r1-r0)*T;m.grid(np.stack([R*np.cos(Q),R*np.sin(Q),z0+(z1-z0)*T],2),c)
    t=np.linspace(0,1,13);a=np.linspace(0,tau,49);T,Q=np.meshgrid(t,a,indexing='ij');R=.78+.20*np.sin(np.pi*T);st=.5+.5*np.sin(Q*16);m.grid(np.stack([R*np.cos(Q),R*np.sin(Q),-.55+1.1*T],2),mix(A(122,36,44),A(168,52,54),st))
    for z,sg in((-.56,-1),(.56,1)):
        r=np.linspace(0,.80,81);Rr,Q=np.meshgrid(r,np.linspace(0,tau,121),indexing='ij');bx,by=Rr*np.cos(Q),Rr*np.sin(Q);zx=np.where(by>.02,.16-.42*(by-.02),np.where(by<-.02,-.16-.42*(by+.02),-8*by));wd=.115*np.clip(1.25-np.abs(by)/.56,0,1)+.0;c=mix(A(250,238,206),A(74,46,150),sm(.012,-.012,np.abs(bx-zx)-wd)*(np.abs(by)<.56));c=mix(c,A(74,46,150),sm(.03,.018,np.abs(Rr-.69)));m.grid(np.stack([Rr*np.cos(Q),Rr*np.sin(Q),z+0*Rr],2),c,sg<0)
        b=np.linspace(0,tau,49);m.tube(np.stack([.82*np.cos(b),.82*np.sin(b),z+0*b],1),.09,A(232,184,74),9)
        for k in range(14):w=k*tau/14;q=np.linspace(0,1,5);m.tube(np.stack([(.90+.05*np.sin(np.pi*q))*np.cos(w)+0*q,(.90+.05*np.sin(np.pi*q))*np.sin(w)+0*q,z-sg*(.10+.10*q)],1),.05*np.sin(np.pi*np.clip(q+.05,0,1))+.004,A(246,206,96),6)
    return m.out()
def halo():
    m=M();a=np.linspace(-.42*np.pi,1.42*np.pi,81);m.tube(np.stack([3.1*np.cos(a),3.1*np.sin(a),0*a],1),.10,A(92,70,150),9)
    for sg in(0,1):
        e=a[0] if sg==0 else a[-1];q=np.linspace(0,1,26);w=q*4.4;R=.75*(1-.78*q);c=A(3.1*np.cos(e),3.1*np.sin(e),0);d=-1 if sg==0 else 1;m.tube(np.stack([c[0]+d*(R*np.cos(w)-.75)*-1,c[1]-R*np.sin(w),0*q],1),.10*(1-.4*q)+.03,A(132,104,196),8)
    return m.out()
def bolt(seed,w,c):
    m=M();r=np.random.RandomState(seed);H=34
    def zig(p0,p1,n,amp,w0,w1):
        q=np.linspace(0,1,n);P=np.asarray(p0)[None]*(1-q[:,None])+np.asarray(p1)[None]*q[:,None];J=r.randn(n,3)*amp;J[:,1]=0;J[0]=J[-1]=0;P=P+J*np.where(np.arange(n)%2,1,-.6)[:,None];D=np.repeat(P,2,0)[1:-1];m_=np.linspace(0,1,len(D));m.tube(np.stack([np.interp(np.linspace(0,1,n*3),q,P[:,k]) for k in range(3)],1),w0+(w1-w0)*np.linspace(0,1,n*3),c,7);return P
    P=zig((r.randn()*5,H,r.randn()*2),(0,0,0),17,1.55,w*1.5,w*.80)
    for k in(4,6,8,10,12):p=P[k];zig(p,p+A(r.choice([-1,1])*(3.0+3.4*r.rand()),-3.6-2.6*r.rand(),r.randn()*1.6),7,.62,w*.55,w*.08)
    return m.out()
# ---------------------------------------------------------------- earth: the bell
def bell():
    m=M();ST,DK,MS,GD=A(150,142,132),A(104,97,92),A(112,128,84),A(206,172,96)
    p=PI([0,.06,.14,.30,.55,.75,.86,.93,.97,1.],[3.05,3.10,2.92,2.72,2.60,2.46,2.20,1.62,.95,.02]);h=np.r_[np.linspace(0,.86,86),np.linspace(.866,1,30)];H=7.0;y=h*H;bump=0*h
    for c_,w_,k_ in((.035,.022,.16),(.17,.012,.10),(.205,.010,.08),(.52,.012,.10),(.555,.010,.08),(.86,.014,.10)):bump+=k_*np.exp(-((h-c_)/w_)**4)
    r=np.random.RandomState(2);dr=lambda Y,Q:.035*np.sin(Q*7+Y*3.1)*np.sin(Y*5.3+Q*3)
    pr=np.c_[p(h)+bump,y];n=121;a=np.linspace(0,tau,n);Y,Q=np.meshgrid(y,a,indexing='ij');R=np.repeat(pr[:,:1],n,1);st=np.zeros_like(R)
    for b in range(4):st=np.maximum(st,np.exp(-(((Q-b*np.pi/2-np.pi/4+np.pi)%tau-np.pi)/.10)**6))
    band=(Y>.17*H)*(Y<.86*H);R=R+.09*st*band+dr(Y,Q);C=mix(ST,DK,.5+.5*np.sin(Q*5+Y*2.3)*np.sin(Y*1.7-Q*2));C=mix(C,ST*1.12,sm(.05,.12,np.repeat(bump[:,None],n,1))+.6*st*band);C=mix(C,MS,.75*sm(.55,.95,Y/H+.12*np.sin(Q*6)+.10*np.sin(Q*11+Y*3)));m.grid(np.stack([R*np.cos(Q),Y,R*np.sin(Q)],2),C)
    lathe(m,[(3.0,0.),(2.55,.05),(2.40,2.0),(2.3,4.6),(1.7,6.1),(.02,6.5)],A(58,52,52),61,True)
    for g in range(4):
        for i in range(4):
            for j in range(4):
                b=g*np.pi/2+(i-1.5)*.225;yy=(.615+.065*j)*H;R0=float(p(yy/H));e=np.linspace(0,np.pi/2,7);q=np.linspace(0,tau,13);E,G=np.meshgrid(e,q,indexing='ij');s_=.17;o=A(np.cos(b),0,np.sin(b));u=A(-np.sin(b),0,np.cos(b));V=o*(R0-.02)+A(0,yy,0)+s_*(np.sin(E)*np.cos(G))[...,None]*u+s_*(np.sin(E)*np.sin(G))[...,None]*A(0,1,0)+1.25*s_*np.cos(E)[...,None]*o;m.grid(V,mix(ST*1.1,GD,np.cos(E)))
    q=np.linspace(0,np.pi,25);m.tube(np.stack([.85*np.cos(q),6.75+1.15*np.sin(q),0*q],1),.24,DK,10);m.tube(np.stack([0*q,6.80+.75*np.sin(q),.62*np.cos(q)],1),.17,DK,9)
    for b in(0,np.pi/2,np.pi,3*np.pi/2):                                                           # the village's own gate sign, in gold: two leaning pillars, a beam like a wave
        o=A(np.cos(b),0,np.sin(b));u=A(-np.sin(b),0,np.cos(b));f=lambda x,yy:o*(float(p(yy/H))+.10)+u*x+A(0,yy,0)
        for sg in(-1,1):m.tube([f(sg*(.62-.20*k),1.75+1.35*k) for k in np.linspace(0,1,7)],.085,GD,8)
        m.tube([f(-.95+1.9*k,3.05+.17*np.sin(k*tau)) for k in np.linspace(0,1,19)],.10,GD,8)
    return m.out()
def ring():
    m=M();a=np.linspace(0,tau,97);m.tube(np.stack([np.cos(a),.03*np.sin(a*9),np.sin(a)],1),.022,A(255,236,180),8);return m.out()
def rock(seed):
    r=np.random.RandomState(seed);m=M();e=np.linspace(0,np.pi,8);q=np.linspace(0,tau,10);E,G=np.meshgrid(e,q,indexing='ij');w=1+.32*np.round(r.randn(8,10),1);w[:,-1]=w[:,0];w[0]=w[0,0];w[-1]=w[-1,0];V=np.stack([w*np.sin(E)*np.cos(G),w*np.cos(E)*.8,w*np.sin(E)*np.sin(G)],2)*.6;m.grid(V,mix(A(120,112,104),A(166,156,144),.5+.5*np.cos(E)),True);return m.out()
# ---------------------------------------------------------------- wind: a maple leaf, a ribbon of air
def leaf(c0,c1):
    m=M();L=[(0,1.),(.62,.82),(1.35,.62),(-.62,.82),(-1.35,.62)];n=140;a=np.linspace(0,tau,n+1);R=0*a+.20
    for b,l in L:d=(a-b+np.pi)%tau-np.pi;R=np.maximum(R,l*np.clip(1-np.abs(d)/.47,0,1)**.55*(1+.10*np.sign(np.sin(np.abs(d)*52))))
    v=np.linspace(0,1,7);Vv,Q=np.meshgrid(v,a,indexing='ij');X=Vv*R[None]*np.sin(Q);Yy=Vv*R[None]*np.cos(Q);Zz=.16*(X*X+Yy*Yy)-.05*np.cos(5*Q)*Vv
    C=mix(c0,c1,Vv**.8)
    for d,f in((.015,False),(-.015,True)):m.grid(np.stack([X,Yy,Zz+d],2),C,f)
    q=np.linspace(0,1,6);m.tube(np.stack([.06*q*q,-.1-.6*q,.02+.1*q*q],1),.028,c0*.7,6);return m.out()
def gust():
    m=M();q=np.linspace(0,1,150);w=q*tau*1.9;R=1.5+2.1*q**.8;y=.2+10.2*q;h=1.15*np.sin(np.pi*np.clip(q*1.04,0,1))**.7+.02;v=np.linspace(-.5,.5,9);Q,Vv=np.meshgrid(q,v,indexing='ij');X=(R[:,None]+.35*Vv)*np.cos(w)[:,None];Zz=(R[:,None]+.35*Vv)*np.sin(w)[:,None];Y=y[:,None]+h[:,None]*Vv;C=mix(A(196,236,226),A(255,255,255),.5+Vv)
    for d in(-.02,.02):m.grid(np.stack([X+d*np.cos(w)[:,None],Y,Zz+d*np.sin(w)[:,None]],2),C,d>0)
    return m.out()
if __name__=='__main__':
    o=dict(wheel());o['Tongue']=tongue();o['KoiA'],o['KoiATail']=koi(A(255,104,70),3);o['KoiB'],o['KoiBTail']=koi(A(255,190,64),8);o['Crown']=crown();o['Ripple']=ripple();o['Drum']=drum();o['Halo']=halo()
    for k in(1,2,3):o['Bolt%d'%k]=bolt(k+4,.17,A(255,255,255));o['BoltGlow%d'%k]=bolt(k+4,.44,A(116,122,255))
    o['Bell']=bell();o['Ring']=ring();o['Crack']=crack();o['Rock1'],o['Rock2']=rock(1),rock(5);o['LeafA'],o['LeafB']=leaf(A(214,52,40),A(246,96,54)),leaf(A(178,32,48),A(232,62,58));o['Gust']=gust()
    print({k:len(v[2]) for k,v in o.items()},sum(len(v[2]) for v in o.values()));pickle.dump(o,open('raked.pkl','wb'))
