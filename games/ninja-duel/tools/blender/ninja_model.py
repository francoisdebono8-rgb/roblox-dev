"""Ninja gear for the staged clips (22/12, 2 h), all of our own design: a six-petal
throwing star, a clay bomb and its fuse, cloth headbands with loose tails, a gust of
wind, and the clip's own seal, a circle cut by one blade stroke."""
import numpy as np
import cast_model as C0
from cast_model import T,B,R,A,M,mix,sm,slab,tube,ball,quads,OFF,INK,WH,RED,hz
P={};SHIFT=C0.SHIFT
SAF=A([244,166,44.]);SAF2=A([176,96,18.]);VIO=A([96,52,140.]);GOLD=A([240,192,84.]);IRON=A([72,78,92.]);IRON2=A([176,186,200.]);CLAY=A([92,58,46.])
def facets(mm,poly,apex,col,edge):
    """a pointed plate: the outline poly rises to an apex on both faces"""
    p=A(poly);n=len(p);c=p.mean(0)
    for s in(-1,1):
        a=A([apex[0],apex[1],s*apex[2]])
        for i in range(n):
            t=A([[*p[i],0],[*p[(i+1)%n],0],a]);nz=np.cross(t[1]-t[0],t[2]-t[0])[2];t=t if nz*s>0 else t[[1,0,2]];mm.add(t,A([edge,edge,col]),[[0,1,2]])
def star():
    mm=M();pol=lambda r,a:[r*np.cos(a),r*np.sin(a)]
    for k in range(6):
        a=k*np.pi/3;facets(mm,[pol(.17,a-.50),pol(.40,a-.20),pol(.74,a+.34),pol(.46,a+.46),pol(.17,a+.50)],(*pol(.40,a+.14),.075),IRON,IRON2)
    b=np.linspace(0,2*np.pi+.1,30)
    for z in(-.05,.05):tube(mm,np.stack([.19*np.cos(b),.19*np.sin(b),0*b+z],1),.050,RED,8)
    return mm
P['P_Star','-']=star()
def bomb():
    mm=M();ball(mm,[0,0,0],[.62,.60,.62],CLAY,30);b=np.linspace(0,2*np.pi+.1,40)
    tube(mm,np.stack([.63*np.cos(b),0*b,.63*np.sin(b)],1),.060,A([214,184,128.]),8);tube(mm,np.stack([.63*np.cos(b),.61*np.sin(b),0*b],1),.060,A([214,184,128.]),8);ball(mm,[0,.60,0],[.17,.12,.17],A([54,36,30.]),14)
    t=np.linspace(0,1,14);tube(mm,np.stack([.24*t**2,.66+.42*t,.10*np.sin(t*5)],1),.040,A([232,214,170.]),7)
    for k in(-1,1):ball(mm,[k*.20,.10,-.575],[.060,.095,.05],WH,12)                      # two eyes: it looks at you
    tube(mm,A([[-.14,-.16,-.60],[0,-.21,-.60],[.14,-.16,-.60]]),.028,WH,7);return mm
P['P_Bomb','-']=bomb()
def spark():
    mm=M();pol=lambda r,a:[r*np.cos(a),r*np.sin(a)]
    for k in range(8):a=k*np.pi/4;L=.80 if k%2==0 else .46;facets(mm,[pol(.10,a-.7),pol(L,a),pol(.10,a+.7)],(*pol(.15,a),.10),A([255,248,206.]),A([255,176,40.]))
    ball(mm,[0,0,0],[.17]*3,A([255,252,232.]),12);return mm
P['P_Spark','-']=spark()
def band(col,edge,mark,y0,y1,rad):
    mm=M();n=81;a=np.linspace(-np.pi,np.pi,n);q=np.linspace(0,1,7);AA,Q=np.meshgrid(a,q,indexing='ij');y=y0+(y1-y0)*Q+.030*np.cos(AA);r=rad+.02*np.sin(AA*9)*np.sin(Q*np.pi)
    Pt=np.stack([r*np.sin(AA),y,-r*np.cos(AA)],2);N=np.stack([np.sin(AA),0*Q,-np.cos(AA)],2);C=mix(col,edge,np.clip(.75*(np.abs(Q-.5)>.42)+.18*np.sin(AA*9),0,1));slab(mm,Pt,N,C,.045,edge)
    ball(mm,[0,(y0+y1)/2-.02,rad+.04],[.16,.13,.12],col,16)                              # the knot, behind
    c=(y0+y1)/2+.03;t=np.linspace(-1,1,12);tube(mm,np.stack([.17*t,c+.075*t,-np.sqrt((rad+.05)**2-(.17*t)**2)],1),.030*(1-.7*np.abs(t)),mark,7);return mm
P['A_Band','Head']=band(SAF,SAF2,INK,.27,.47,.80);P['G_Band','Head']=band(VIO,A([54,26,84.]),GOLD,.30,.50,.875)
def tail(col,edge):
    """two loose ends of cloth, flying backwards (+Z) from the knot"""
    mm=M()
    for k,L,w0,ph in((-1,2.5,.17,0.),(1,2.1,.15,1.3)):
        t=np.linspace(0,1,26);u=np.linspace(-1,1,5);TT,U=np.meshgrid(t,u,indexing='ij');w=w0*(1+.35*TT)*(1-.0*TT);y=k*.05+.16*np.sin(TT*5.2+ph)*TT-.22*TT**2;x=k*(.05+.30*TT)+.10*np.sin(TT*4+ph)*TT;z=.05+L*TT-(np.abs(U)*.16)*(TT>.98)
        Pt=np.stack([x+.25*U*w,y+U*w,z],2);N=np.zeros_like(Pt);N[...,0]=1.;C=mix(col,edge,np.clip(.7*(np.abs(U)>.8)+.25*np.sin(TT*9+ph),0,1));slab(mm,Pt,N,C,.035,edge)
    return mm
P['P_TailA','-']=tail(SAF,SAF2);P['P_TailB','-']=tail(A([198,38,42.]),A([110,16,22.]));P['P_TailG','-']=tail(VIO,GOLD)
def gust():
    mm=M()
    for r,w,a0,z in((2.5,.34,1.10,0.),(2.0,.22,.86,.18),(1.55,.15,.66,-.16)):
        a=np.linspace(-a0,a0,40);u=np.linspace(-1,1,5);AA,U=np.meshgrid(a,u,indexing='ij');k=np.cos(AA/a0*np.pi/2)**.8;rr=r+U*w*k;Pt=np.stack([rr*np.sin(AA),rr*np.cos(AA)-r+.0,0*U+z],2);N=np.zeros_like(Pt);N[...,2]=-1;slab(mm,Pt,N,mix(A([236,255,252.]),A([110,214,206.]),np.clip(.5-.5*U,0,1)),.05,A([190,246,240.]))
    return mm
P['P_Gust','-']=gust()
def seal():
    mm=M();a=np.linspace(.32,2*np.pi-.05,90)
    tube(mm,np.stack([1.25*np.cos(a+.6),1.25*np.sin(a+.6),0*a],1),.085*(.35+.65*np.sin(np.linspace(.15,np.pi-.05,90))),GOLD,8)
    t=np.linspace(-1,1,30);tube(mm,np.stack([1.62*t,.92*t,0*t-.03],1),.095*(1-t**2)**.5+.006,A([255,240,196.]),8)
    for k in range(3):b=np.linspace(-.22,.22,12)+k*2*np.pi/3+1.9;tube(mm,np.stack([.80*np.cos(b),.80*np.sin(b),0*b],1),.060,GOLD,7)
    return mm
P['P_Seal','-']=seal()
if __name__=='__main__':
    import pickle,cv2,view;out={k:v.out() for k,v in P.items()};pickle.dump(out,open('model_ninja.pkl','wb'));print(len(out),{k[0]:len(v[0]) for k,v in out.items()})
    s=view.shot;pr=lambda n,at=(0,0,0),k=1.:[(out[n,'-'][0]*k+A(at),out[n,'-'][1],out[n,'-'][2])]
    head=lambda n:[(v+A(OFF['Head']),c,t) for (m,on),(v,c,t) in out.items() if m==n]
    g=[(v+A(OFF[on]),c,t) for (n,on),(v,c,t) in ((k,m.out()) for k,m in C0.P.items()) if n[:2]=='G_' and n!='G_Happy']+[(m.out()[0]+A(OFF[on]),m.out()[1],m.out()[2]) for on,m in T.BODY.items()]
    av=[(m.out()[0]+A(OFF[on]),m.out()[1],m.out()[2]) for on,m in T.BODY.items()]
    cv2.imwrite('ninja.jpg',np.vstack([np.hstack([s(pr('P_Star'),25,10,2.2,(0,0,0)),s(pr('P_Bomb'),18,8,2.6,(0,.2,0)),s(pr('P_Spark'),20,8,2.4,(0,0,0)),s(pr('P_Gust'),0,4,5.5,(0,-.6,0)),s(pr('P_Seal'),10,4,4,(0,0,0))]),
      np.hstack([s(head('A_Band')+av,0,2,5,(0,5.6,0)),s(head('G_Band')+g,0,2,5,(0,5.6,0)),s(pr('P_TailA'),70,8,4,(0,0,1.2)),s(pr('P_TailB'),110,8,4,(0,0,1.2)),s(pr('P_TailG'),60,14,4,(0,0,1.2))])]))
