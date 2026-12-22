"""Clean sand (22/12, v4, François: « le sable est tjrs brouillon »): raked like a dry garden, smooth shapes and sharp lines. A shield of rings, a garden round a buried head,
a wave as tall as a house after the great wave of the 1830s prints (claws along the crest), a ball of fire, shards of glass, a crack, a rake. Our own models."""
import numpy as np,pickle
from scipy.interpolate import PchipInterpolator as PI
A=lambda *a:np.array(a,float)
LT,MD,DK,CR=A(240,200,126),A(222,170,94),A(176,120,60),A(250,222,160)
sm=lambda a,b,x:(lambda t:t*t*(3-2*t))(np.clip((np.asarray(x,float)-a)/(b-a),0,1))
mix=lambda a,b,t:np.asarray(a)*(1-np.clip(t,0,1)[...,None])+np.asarray(b)*np.clip(t,0,1)[...,None]
class M:
    def __init__(s):s.v,s.c,s.t,s.n=[],[],[],0
    def grid(s,V,C,flip=False):
        a,b=V.shape[:2];i=np.arange(a*b).reshape(a,b);q=np.stack([i[:-1,:-1],i[1:,:-1],i[1:,1:],i[:-1,1:]],-1).reshape(-1,4);T=np.concatenate([q[:,[0,1,2]],q[:,[0,2,3]]]);T=T[:,::-1] if flip else T
        s.v.append(V.reshape(-1,3));s.c.append(np.broadcast_to(C,V.shape).reshape(-1,3));s.t.append(T+s.n);s.n+=a*b
    def tube(s,P,R,C,k=9):
        P=np.asarray(P,float);T=np.gradient(P,axis=0);T/=np.linalg.norm(T,axis=1,keepdims=True)+1e-9;u=np.cross(T,A(.13,.2,.97));u/=np.linalg.norm(u,axis=1,keepdims=True)+1e-9;w=np.cross(T,u);a=np.linspace(0,2*np.pi,k);R=np.broadcast_to(R,len(P));V=P[:,None]+R[:,None,None]*(np.cos(a)[None,:,None]*u[:,None]+np.sin(a)[None,:,None]*w[:,None]);C=np.asarray(C,float);C=C if C.ndim==1 else np.repeat(C[:,None],k,1);s.grid(V,C,True)
    def out(s):
        V,C,T=np.concatenate(s.v),np.concatenate(s.c),np.concatenate(s.t);a,b,c=V[T[:,0]],V[T[:,1]],V[T[:,2]];k=np.linalg.norm(np.cross(b-a,c-a),axis=1)>1e-9;return V,np.clip(C,0,255),T[k]
stripe=lambda g,w=.22:sm(-w,w,g)                                                                               # 0 in the groove, 1 on the ridge: a sharp edge
def shield():
    m=M();nu,nv=119,141;u=np.linspace(-1,1,nu);v=np.linspace(0,1,nv);U,W=np.meshgrid(u,v,indexing='ij');H=6.9*(1-.34*np.abs(U)**2.3);a=U*.74*(1-.10*W);R=3.7;x=R*np.sin(a);z=R*(1-np.cos(a));y=-.3+(H+.3)*W;r=np.hypot(x*1.02,y-3.65);g=np.sin(2*np.pi*r/.62);edge=sm(1.,.90,np.abs(U))*sm(1.,.93,W);d=.40*edge**.5+.055*g*edge
    n=np.stack([-np.sin(a),0*a,-np.cos(a)],2);P=np.stack([x,y,z],2);C=mix(DK,mix(MD,LT,.35+.65*W),stripe(g));C=mix(C,LT,1-sm(.0,.5,edge));m.grid(P+n*d[...,None],C)
    m.grid((P-n*(.28*edge**.5)[...,None])[::3,::4],MD,True);return m.out()
def garden():
    m=M();nr,na=121,121;r=np.linspace(0,4.6,nr);a=np.linspace(0,2*np.pi,na);R,Q=np.meshgrid(r,a,indexing='ij');g=np.sin(2*np.pi*(R-.10)/.58);f=sm(1.0,1.35,R)*sm(4.6,4.3,R);y=1.46*np.exp(-(R/1.32)**2.8)+.20*sm(4.6,4.0,R)-.10+.075*g*f;m.grid(np.stack([R*np.cos(Q),y,R*np.sin(Q)],2),mix(DK,mix(LT,MD,.3*sm(1.,4.,R)),np.where(f>.02,stripe(g),1.)),True);return m.out()
PF=np.array([[6.4,-.6],[5.6,.2],[4.3,2.3],[3.0,4.7],[1.5,7.0],[-.5,8.9],[-2.8,9.95],[-4.9,9.75],[-6.4,8.75],[-7.0,7.55],[-6.2,8.05],[-5.0,8.30],[-3.6,7.75],[-2.4,6.3],[-1.9,4.4],[-2.3,2.5],[-3.5,1.0],[-5.4,.15],[-6.6,-.6]])   # the wave's side: back foot, back, crest, lip, hollow, front foot
def wave():
    m=M();t=np.r_[0,np.cumsum(np.linalg.norm(np.diff(PF,axis=0),axis=1))];t/=t[-1];s=np.linspace(0,1,131);z0,y0=PI(t,PF[:,0])(s),PI(t,PF[:,1])(s);X=np.linspace(-1,1,151);XX,S=np.meshgrid(X,s,indexing='ij');h=.10+.90*(1-np.abs(XX)**2.7);lean=.9*XX**2;z=z0[None]*(.45+.55*h)+2.2*lean;y=np.where(y0[None]>0,y0[None]*h,y0[None]);x=7.4*XX+.35*np.sin(S*5+XX*3)
    g=np.sin(2*np.pi*(7.4*XX+1.1*np.sin(S*4.2)+.5*XX*S*6)/1.02);hol=sm(.565,.60,S);C=mix(mix(MD*.92,LT,stripe(g,.30)),mix(DK*.72,MD,stripe(g,.26)),hol);lip=np.exp(-((S-.545)/.030)**2);C=mix(C,CR,lip*1.2);dz=np.gradient(z,axis=1);dy=np.gradient(y,axis=1);q=np.hypot(dz,dy)+1e-9;m.grid(np.stack([x,y-.10*g*dz/q*(1-lip),z+.10*g*dy/q*(1-lip)],2),C,True)
    r=np.random.RandomState(7);i0=int(np.argmin(np.abs(s-.545)))
    for k in range(34):                                                                                            # the claws of the crest, each a hook with two smaller ones
        X0=-.93+1.86*(k+.5)/34+.012*r.randn();hh=.10+.90*(1-abs(X0)**2.7);b=A(7.4*X0+.35*np.sin(.545*5+X0*3),y0[i0]*hh,z0[i0]*(.45+.55*hh)+2.2*.9*X0**2);L=(1.15+.75*r.rand())*(.35+.65*hh)
        for j,(ox,l,w,up) in enumerate(((0,1.,.30,.0),(-.34,.62,.19,.35),(.34,.68,.20,-.25))):
            q=np.linspace(0,1,10);an=.25+up*.5+2.5*q;P=b+A(ox*L*.7,.10+up*.35,.15)+np.stack([ox*L*.35*q+.10*np.sin(k*1.7)*q,L*l*.46*(np.cos(an)-np.cos(an[0])),-L*l*(.55*q+.30*np.sin(an)-.30*np.sin(an[0]))],1);m.tube(P,w*(.5+.5*hh)*(1-q**1.6)+.012,mix(LT,CR,np.clip(q*2.2,0,1)))
    return m.out()
def ball():                                                                                                       # the ball flies toward -z, its flames behind
    o={}
    for n,R,c0,c1,sp in(('Core',.74,A(255,255,226),A(255,232,120),.10),('Fire',1.0,A(255,206,60),A(255,122,22),.55),('Flame',1.18,A(255,120,24),A(214,40,16),1.)):
        m=M();a=np.linspace(0,2*np.pi,73);b=np.linspace(0,np.pi,37);B,Q=np.meshgrid(b,a,indexing='ij');back=.5-.5*np.cos(B);w=np.abs(np.sin(Q*4.5+B*2.2))**1.5;r=R*(1+sp*(.10+.55*w)*back**2.2);z=-np.cos(B)*R+sp*2.1*back**3*(.35+.65*w);m.grid(np.stack([r*np.sin(B)*np.cos(Q),r*np.sin(B)*np.sin(Q),z],2),mix(c0,c1,sm(.25,.9,back)));o['Ball'+n]=m.out()
    return o
def shard(seed):
    r=np.random.RandomState(seed);n=r.randint(3,6);a=np.sort(r.rand(n)*2*np.pi)+np.linspace(0,1.2,n);p=np.stack([np.cos(a)*(.5+.7*r.rand(n)),np.sin(a)*(.5+.7*r.rand(n))],1);m=M();t=.09;c=A(236,252,240)
    V=np.r_[np.c_[p,np.full(n,t)],np.c_[p*.9,np.full(n,-t)],[[0,0,t*1.6]],[[0,0,-t*1.6]]];T=[];[T.extend([[2*n,i,(i+1)%n],[2*n+1,n+(i+1)%n,n+i],[i,n+i,(i+1)%n],[(i+1)%n,n+i,n+(i+1)%n]]) for i in range(n)];T=np.array(T);V2=V[T].reshape(-1,3);return V2,np.broadcast_to(c,V2.shape)*1.,np.arange(len(V2)).reshape(-1,3)
def crack():
    m=M();r=np.random.RandomState(3);c=A(255,255,255)
    for k in range(13):
        a=k*2*np.pi/13+.2*r.randn();L=2.2+2.4*r.rand();q=np.linspace(0,1,9);w=np.cumsum(r.randn(9))*.10;P=np.stack([L*q*np.cos(a)-w*np.sin(a),L*q*np.sin(a)+w*np.cos(a),0*q],1);m.tube(P,.075*(1-.8*q),c,6)
        for h in(.35,.62,.86):
            if r.rand()<.85:b=a+2*np.pi/13;u=np.linspace(0,1,5);P=np.stack([L*h*((1-u)*np.cos(a)+u*np.cos(b)),L*h*((1-u)*np.sin(a)+u*np.sin(b)),0*u],1);m.tube(P,.035,c,5)
    return m.out()
def rake():
    m=M();W1,W2=A(176,126,76),A(120,80,46);q=np.linspace(0,1,12);m.tube(np.stack([0*q,0*q,6.2*q],1),.085,W1,10);m.tube(np.stack([-1.0+2.0*q,0*q,0*q],1),.13,W2,10)
    for k in range(6):x=-.85+.34*k;m.tube(np.stack([x+0*q,-.50*q,0*q],1),.075*(1-.35*q),W2,8)
    return m.out()
if __name__=='__main__':
    o={'Shield':shield(),'Garden':garden(),'Wave':wave(),'Crack':crack(),'Rake':rake()};o.update(ball());o.update({'Shard%d'%k:shard(k+2) for k in range(1,5)});print({k:len(v[2]) for k,v in o.items()},o['Wave'][0].min(0).round(1),o['Wave'][0].max(0).round(1));pickle.dump(o,open('raked.pkl','wb'))
