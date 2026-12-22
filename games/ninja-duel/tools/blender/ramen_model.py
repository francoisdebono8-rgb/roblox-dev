"""Props of « 1V1 FOR THE LAST RAMEN. » (22/12): the bowl (full, empty), the chopsticks, the street cart,
a stool, the hole a head makes in the ground, wide eyes and a shout for the avatar's face. Our own design. Roblox axes, studs."""
import sys;sys.path.insert(0,'/home/claude/cm/serie/j10')
import numpy as np,pickle
from bandit_model import A,M,mix,sm,tube,ball,quads,slab,Draw,hz
INK=A([22,18,24.]);WH=A([255,252,244.]);RED=A([188,34,40.]);RED2=A([104,16,24.]);CR=A([244,232,206.]);CR2=A([196,176,142.]);WD=A([164,104,58.]);WD2=A([88,50,28.]);LW=A([206,150,90.]);LW2=A([140,90,50.]);P={}
q=np.linspace(0,2*np.pi,36,endpoint=False)
def bx(mm,c,s,f,n=4):
    """a box, each face its own grid (sharp edges, vertices enough for the baked shadows); f: colour, or f(x,y,z)"""
    c,s=A(c),A(s)/2.;g=np.linspace(-1,1,n+1);U,W=np.meshgrid(g,g,indexing='ij')
    for ax in range(3):
        for k in(-1,1):
            p=np.zeros(U.shape+(3,));p[...,ax]=k;p[...,(ax+1)%3]=U;p[...,(ax+2)%3]=W;v=p*s+c;F=quads(n+1,n+1);N=np.cross(v[1,0]-v[0,0],v[0,1]-v[0,0]);t=F[0];vv=v.reshape(-1,3);nn=np.cross(vv[t[1]]-vv[t[0]],vv[t[2]]-vv[t[0]])
            if nn[ax]*k<0:F=np.asarray(F)[:,::-1]
            col=f(v[...,0],v[...,1],v[...,2]) if callable(f) else np.broadcast_to(A(f),v.shape);mm.add(v,col,F)
def raw(mm,V,C,T):
    """added as it is wound (M.add turns every piece outwards)"""
    V=np.asarray(V,float).reshape(-1,3);C=np.broadcast_to(np.asarray(C,float),V.shape) if np.asarray(C).ndim==1 else np.asarray(C,float).reshape(-1,3);mm.v.append(V);mm.c.append(C.copy());mm.t.append(np.asarray(T,int).reshape(-1,3)+mm.n);mm.n+=len(V)
def disc(mm,v,C,k,n):
    f=np.asarray(quads(k,n));vv=v.reshape(-1,3);u=np.cross(vv[f[:,1]]-vv[f[:,0]],vv[f[:,2]]-vv[f[:,0]])[:,1].sum();raw(mm,v,C,f if u>0 else f[:,::-1])
def rev(mm,prof,n,col,flip=False):
    """a turned shape: prof = [[r,y],...] from the bottom outside round to the inside"""
    p=A(prof);a=np.linspace(-np.pi,np.pi,n);J,Q=np.meshgrid(np.arange(len(p)),a,indexing='ij');r,y=p[J,0],p[J,1];v=np.stack([r*np.sin(Q),y,-r*np.cos(Q)],2);f=np.asarray(quads(len(p),n));t=f[len(f)//3];vv=v.reshape(-1,3);nn=np.cross(vv[t[1]]-vv[t[0]],vv[t[2]]-vv[t[0]]);mid=vv[t].mean(0)
    if (nn[[0,2]]@mid[[0,2]]<0)!=flip:f=f[:,::-1]
    (raw if flip else M.add)(mm,v,col(r,y,Q) if callable(col) else np.broadcast_to(A(col),v.shape),f)
OUT=[[.0,-.42],[.34,-.42],[.36,-.40],[.36,-.31],[.33,-.29],[.46,-.24],[.60,-.12],[.70,.03],[.765,.20],[.80,.38],[.80,.41],[.775,.43],[.745,.41]]
INN=[[.745,.41],[.735,.36],[.70,.20],[.63,.05],[.52,-.09],[.36,-.18],[.18,-.22],[.0,-.23]]
def dens(p,k=3):
    p=A(p);t=np.arange(len(p));u=np.linspace(0,len(p)-1,(len(p)-1)*k+1);return np.stack([np.interp(u,t,p[:,i]) for i in(0,1)],1)
def shell(mm):
    def col(r,y,a):
        c=mix(RED,RED2,.10+.55*sm(.1,-.35,y));w=np.abs(y-.275-.030*np.sin(a*12))<.040;c=np.where(w[...,None],CR,c);c=np.where((y>.372)[...,None],A([30,24,30.]),c);return np.where((y<-.285)[...,None],A([30,24,30.]),c)
    rev(mm,dens(OUT,3),61,col);rev(mm,dens(INN,2),41,mix(CR,CR2,.10),True)
def noodle(mm,r,k,y):
    t=np.linspace(0,1,22);a0=r.rand()*6.28;R=.18+.42*r.rand();cx,cz=.22*(r.rand(2)-.5);w=1.6+2.2*r.rand();a=a0+w*t;x=cx+R*np.cos(a)*(1-.15*t);z=cz+R*np.sin(a)*(1-.15*t);d=np.sqrt(x*x+z*z);s=np.minimum(1,.62/np.maximum(d,1e-6));tube(mm,np.stack([x*s,y+.045*np.sin(t*np.pi*2.4+k)+.03*r.rand(),z*s],1),.034,mix(A([252,218,122.]),A([222,166,66.]),.5*r.rand()),5)
def bowl():
    mm=M();shell(mm);RR,Q=np.meshgrid(np.linspace(0,1,12),np.linspace(-np.pi,np.pi,49),indexing='ij');v=np.stack([.725*RR*np.sin(Q),.245+0*Q,-.725*RR*np.cos(Q)],2);disc(mm,v,mix(A([206,120,44.]),A([240,176,86.]),.5+.5*np.sin(RR*9+Q*3)*RR),12,49)
    r=np.random.RandomState(4)
    for k in range(38):noodle(mm,r,k,.285+.10*(k/38))
    for x,z,a in((.30,-.34,.3),(-.02,-.50,-.4)):                                                       # two half eggs, towards the front
        c,s=np.cos(a),np.sin(a);t=M();ball(t,[0,0,0],[.205,.10,.165],A([255,250,238.]),20);ball(t,[.01,.062,0],[.112,.062,.105],A([255,158,24.]),16);v,cl,tr=t.out();v=A(v);w=np.stack([v[:,0]*c-v[:,2]*s,v[:,1]*.96-v[:,2]*.42,v[:,0]*s+v[:,2]*c],1)+A([x,.45,z]);mm.add(w,cl,tr)
    for k,(x,z,ty) in enumerate(((-.36,-.24,.43),(-.44,.02,.46))):                                              # sliced pork
        rr=[[0,.035],[.20,.035],[.235,.02],[.245,0],[.235,-.02],[.20,-.035],[0,-.035]];t=M();rev(t,dens(rr[::-1],3),33,lambda r_,y_,a_:mix(mix(A([206,120,92.]),A([240,196,170.]),.5+.5*np.sin(r_*52+a_)),A([112,56,34.]),sm(.19,.235,r_)*1.));v,cl,tr=t.out();v=A(v);w=np.stack([v[:,0],v[:,1]*.94-v[:,2]*.34,v[:,1]*.34+v[:,2]*.94],1)+A([x,ty,z]);mm.add(w,cl,tr)
    for k in range(3):bx(mm,[.30+.09*k,.66,.36+.05*k],[.36,.62,.018],mix(A([26,48,36.]),A([12,24,20.]),.3*k),3)          # seaweed standing at the back
    for k in range(26):                                                                                  # spring onion
        a,d=r.rand()*6.28,.44*np.sqrt(r.rand());b=np.linspace(0,6.4,10);rr=.034;tube(mm,np.stack([d*np.cos(a)+rr*np.cos(b),.445+.035*r.rand()+0*b,d*np.sin(a)+rr*np.sin(b)],1),.016,mix(A([120,196,72.]),A([54,132,48.]),r.rand()),5)
    return mm
P['P_Bowl','-']=bowl()
def empty():
    mm=M();shell(mm);RR,Q=np.meshgrid(np.linspace(0,1,8),np.linspace(-np.pi,np.pi,37),indexing='ij');v=np.stack([.30*RR*np.sin(Q),-.185+0*Q,-.30*RR*np.cos(Q)],2);disc(mm,v,A([214,134,56.]),8,37)
    for x,z in((.25,-.10),(-.34,.16),(.05,.36)):b=np.linspace(0,6.4,10);tube(mm,np.stack([x+.034*np.cos(b),-.07+0*b,z+.034*np.sin(b)],1),.016,A([92,170,60.]),5)
    return mm
P['P_Empty','-']=empty()
def sticks(food):
    mm=M()
    for k in(-1,1):t=np.linspace(0,1,8);tube(mm,np.stack([k*(.035+.05*t),0*t,-.95+1.75*t],1),.030+.012*t,mix(A([146,40,34.]),INK,.15+.7*sm(.18,.0,t)),7)
    if food:
        r=np.random.RandomState(9)
        for k in range(9):t=np.linspace(0,1,14);x=.11*(k-4)/4.;tube(mm,np.stack([x+.05*np.sin(t*5+k),.09*np.sin(np.pi*np.minimum(1,t*2.2))*(t<.46)-(.62+.30*r.rand())*np.maximum(0,t-.10),-.84+.09*np.cos(k*2.1)*(1-t)+.05*np.sin(t*7+k)],1),.032,mix(A([252,218,122.]),A([222,166,66.]),.5*r.rand()),6)
    return mm
P['P_Sticks','-']=sticks(True)
plank=lambda x,y,z:mix(WD,WD2,.22+.62*((np.abs(((x/ .92)%1)-.5)>.455)*1.)+.12*np.sin(np.floor(x/.92)*2.7))
def lantern(mm,x,y,z):
    b=np.linspace(-1,1,21);a=np.linspace(-np.pi,np.pi,21);BB,AA=np.meshgrid(b,a,indexing='ij');r=.52*np.sqrt(np.clip(1-.62*BB**2,0,1))*(1+.030*np.cos(BB*26));v=np.stack([x+r*np.sin(AA),y+.68*BB,z-r*np.cos(AA)],2);f=np.asarray(quads(21,21));t=f[len(f)//2];vv=v.reshape(-1,3);nn=np.cross(vv[t[1]]-vv[t[0]],vv[t[2]]-vv[t[0]]);f=f if nn@(vv[t].mean(0)-A([x,y,z]))>0 else f[:,::-1];mm.add(v,np.where((np.abs(BB-.02)<.11)[...,None],CR,mix(A([232,52,40.]),A([150,20,24.]),.5-.5*np.cos(BB*26))),f)
    for s in(-1,1):ball(mm,[x,y+s*.70,z],[.34,.085,.34],INK*1.3,14)
    tube(mm,A([[x,y+.7,z],[x,y+1.25,z]]),.035,INK*1.6,6)
def cart():
    mm=M();bx(mm,[0,1.72,0],[7.0,1.75,2.5],plank,14);bx(mm,[0,2.78,0],[7.9,.26,3.1],lambda x,y,z:mix(LW,LW2,.25+.4*np.abs(np.sin(z*5+.4*np.sin(x*1.3)))),14)
    for y in(.95,2.50):
        for z in(-1.30,1.30):bx(mm,[0,y,z],[7.16,.20,.12],WD2,6)
    for x in(-3.55,3.55):
        for z in(-1.25,1.25):bx(mm,[x,5.5,z],[.26,5.2,.26],WD2*1.15,5)
        for zz in(-1,1):t=np.linspace(0,1,41)*2*np.pi;tube(mm,np.stack([x*1.115+0*t,1.15+1.12*np.cos(t),1.12*np.sin(t)],1),.13,WD2*.9,8);break
        for k in range(4):a=k*np.pi/4;tube(mm,A([[x*1.115,1.15-1.08*np.cos(a),-1.08*np.sin(a)],[x*1.115,1.15+1.08*np.cos(a),1.08*np.sin(a)]]),.07,LW2,6)
        ball(mm,[x*1.13,1.15,0],[.20,.24,.24],INK*1.8,12)
    U,Q=np.meshgrid(np.linspace(-1,1,113),np.linspace(-1,1,17),indexing='ij');st=(np.floor((U+1)*7)%2)<1
    y=9.05-.98*np.abs(Q)**1.12+.05*np.sin(U*22)*np.abs(Q);v=np.stack([4.25*U,y,2.35*Q],2);C=np.where(st[...,None],mix(RED,RED2,.18),CR);slab(mm,v,np.stack([0*U,1+0*U,.4*np.sign(Q)],2)/1.08,C,.07,RED2)
    for z in(-2.35,2.35):                                                                                # the short curtain, plain cloth
        for k in range(7):
            x0=-4.15+k*1.19;U,Q=np.meshgrid(np.linspace(0,1,9),np.linspace(0,1,9),indexing='ij');v=np.stack([x0+1.12*U,8.02-1.05*Q,z+.07*np.sin(U*6+k)*Q],2);n=np.zeros_like(v);n[...,2]=np.sign(z);c=RED if k%2==0 else CR;slab(mm,v,n,np.where((np.abs(Q-.80)<.07)[...,None],CR if k%2==0 else RED,mix(A(c),A(c)*.62,.12)),.035,A(c)*.7)
    for x in(-3.55,3.55):
        for z in(-2.0,2.0):lantern(mm,x,6.55,z)
    rev(mm,dens([[0,2.93],[.62,2.93],[.72,3.0],[.74,3.75],[.80,3.80],[.80,3.86],[.70,3.88],[.66,3.70],[0,3.70]],2),37,lambda r,y,a:mix(A([112,116,128.]),A([54,56,66.]),.4+.4*np.sin(a*2)))  # the pot (moved below)
    return mm
def cart2():
    m=cart();v,c,t=m.out();v=A(v).copy();pot=(np.hypot(v[:,0],v[:,2])<.82)&(v[:,1]>2.915)&(v[:,1]<3.9);v[pot]+=A([2.55,0,0]);mm=M();mm.add(v,c,t)
    for k in range(4):                                                                                  # a pile of bowls at the other end
        o=M();rev(o,dens(OUT[4:],1),33,lambda r,y,a:np.where((np.abs(y-.27)<.045)[...,None],CR,mix(RED,RED2,.25)));rev(o,dens(INN,1),25,CR,True);w,cl,tr=o.out();mm.add(A(w)*.72+A([-2.6,3.22+.17*k,.35]),cl,tr)
    return mm
P['P_Cart','-']=cart2()
def stool():
    mm=M();rev(mm,dens([[0,1.30],[.74,1.30],[.80,1.34],[.80,1.48],[.72,1.54],[0,1.54]],2),33,lambda r,y,a:mix(RED,RED2,.2+.5*(y<1.36)))
    for k in range(4):a=k*np.pi/2+.78;tube(mm,A([[.52*np.cos(a),1.34,.52*np.sin(a)],[.66*np.cos(a),0,.66*np.sin(a)]]),.09,WD2,7)
    b=np.linspace(0,6.33,30);tube(mm,np.stack([.60*np.cos(b),.55+0*b,.60*np.sin(b)],1),.055,WD2,6);return mm
P['P_Stool','-']=stool()
def crater():
    """the ground pushed up round a hole, clods, cracks"""
    mm=M();n=61;a=np.linspace(-np.pi,np.pi,n);r_=np.concatenate([np.linspace(.62,1.25,9),np.linspace(1.35,2.5,11)]);RR,Q=np.meshgrid(r_,a,indexing='ij');k=.10*np.sin(Q*5+1)+.07*np.sin(Q*9+2);h=.46*np.exp(-((RR-1.12-k)/.36)**2)*(1+.35*np.sin(Q*7)+.2*np.sin(Q*13+RR*4));h=np.where(RR<.9,h-.9*sm(.92,.62,RR),h)-.05*(RR>2.3);v=np.stack([RR*np.sin(Q)*(1+.4*k),h,-RR*np.cos(Q)*(1+.4*k)],2);D1=A([158,122,86.]);D2=A([84,58,40.]);f=np.asarray(quads(len(r_),n));t=f[len(f)//2+300];vv=v.reshape(-1,3);f=f if np.cross(vv[t[1]]-vv[t[0]],vv[t[2]]-vv[t[0]])[1]>0 else f[:,::-1];mm.add(v,mix(D1,D2,np.clip(.25+.75*sm(1.0,.68,RR)+.18*np.sin(Q*17+RR*8),0,1)),f)
    r=np.random.RandomState(5)
    for i in range(22):
        t=r.rand()*6.28;d=1.05+1.35*r.rand();s=.16+.24*r.rand();B=(A([[x,y,z] for x in(-.5,.5) for y in(-.5,.5) for z in(-.5,.5)])+(r.rand(8,3)-.5)*.5)*s*A([1.3,.9,1]);F=[[0,1,3],[0,3,2],[4,6,7],[4,7,5],[0,4,5],[0,5,1],[2,3,7],[2,7,6],[0,2,6],[0,6,4],[1,5,7],[1,7,3]];B=B+A([d*np.cos(t),.42*np.exp(-((d-1.12)/.4)**2)+.06,d*np.sin(t)]);mm.add(A([B[j] for f_ in F for j in f_]),A([mix(D1,D2,.1+.6*r.rand())*(.9+.2*r.rand()) for f_ in F for _ in range(3)]),[[3*j,3*j+1,3*j+2] for j in range(12)])
    for i in range(9):
        t=i*.7+.2*r.randn();p=[A([1.9*np.cos(t),1.9*np.sin(t)])]
        for _ in range(5):t+=.35*r.randn();p.append(p[-1]+(.22+.3*r.rand())*A([np.cos(t),np.sin(t)]))
        p=A(p);tube(mm,np.stack([p[:,0],0*p[:,0]+.02,p[:,1]],1),np.linspace(.055,.010,len(p)),A([46,32,24.]),5)
    return mm
P['P_Crater','-']=crater()
def wide(D,s=1.):
    for k in(-1,1):c=A([k*.215,.09]);e=np.stack([.150*s*np.cos(q),.190*s*np.sin(q)],1);D.fill(c+e*1.13,INK,.010);D.fill(c+e,WH,.014);D.fill(c+np.stack([.038*np.cos(q),.046*np.sin(q)],1),INK,.018,3);D.line(A([[.09,.375],[.22,.440],[.36,.385]])*A([k,1]),.060,.040,.014,A([62,40,24.]),.016,22)
def yell():
    mm=M();D=Draw(mm);wide(D,1.05);e=np.stack([.200*np.cos(q),-.340+.185*np.sin(q)*(1+.10*np.cos(q*2))],1);D.fill((e-A([0,-.34]))*1.12+A([0,-.34]),INK,.010);D.fill(e,A([96,18,28.]),.014);D.fill(np.stack([.125*np.cos(q),-.430+.075*np.sin(q)],1),A([232,104,104.]),.018,3);D.fill(np.stack([.155*np.cos(q),-.200+.034*np.sin(q)],1),WH,.018,3);return mm
def wides():
    mm=M();D=Draw(mm);wide(D);return mm
P['A_AvYell','Head']=yell();P['A_AvWide','Head']=wides()
out={k:v.out() for k,v in P.items()};old=pickle.load(open('/home/claude/cm/serie/j13/film.pkl','rb'))
for k,v in old.items():
    if 'Log' not in k[0]:out[k]=v
import cast_model as CM
for n in('G_Hair','G_Glasses','G_Happy','G_Angry'):out[n,'Head']=CM.P[n,'Head'].out()
out['G_Shawl','UpperTorso']=CM.P['G_Shawl','UpperTorso'].out();out['G_Apron','LowerTorso']=CM.P['G_Apron','LowerTorso'].out()
pickle.dump(out,open('ramen.pkl','wb'));print({k[0]:len(v[2]) for k,v in out.items()},sum(len(v[2]) for v in out.values()))
