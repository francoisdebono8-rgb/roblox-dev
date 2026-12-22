"""The substitution log cut in two by one blade stroke, upper and lower halves (22/12, 15 h). Roblox axes, studs."""
import sys;sys.path.insert(0,'/home/claude/cm/serie/j10')
import numpy as np,pickle
from bandit_model import A,M,mix,tube,ball,quads
BK=A([122,82,50.]);BK2=A([58,36,22.]);WD=A([238,204,150.]);WD2=A([184,132,78.]);INK=A([22,18,24.]);P={}
cut=lambda x:.10+.62*x
def half(s):
    mm=M();n=97;a=np.linspace(-np.pi,np.pi,n);u=np.linspace(0,1,26);AA,U=np.meshgrid(a,u,indexing='ij');c=cut(.86*np.sin(AA));Y=(c+(1.95-c)*U) if s>0 else (-1.95+(c+1.95)*U)
    r=.86+.035*np.sin(AA*17+1.6*np.sin(Y*1.7))+.022*np.sin(AA*31+Y*2.3)+.03*np.sin(Y*2.1+AA*2);mm.add(np.stack([r*np.sin(AA),Y,-r*np.cos(AA)],2),mix(BK,BK2,np.clip(.45-9*(r-.86),0,1)),quads(n,26))
    RR,Q=np.meshgrid(np.linspace(0,1,24),a,indexing='ij');rings=mix(WD,WD2,(np.sin(RR*34)>.25)*.7);x,z=.87*RR*np.sin(Q),-.87*RR*np.cos(Q);f=quads(24,n)
    mm.add(np.stack([x,s*(1.95+.02*(1-RR)),z],2),rings,f if s>0 else f[:,::-1]);mm.add(np.stack([x,cut(x),z],2),mix(WD,WD2,(np.sin(RR*30+1)>.35)*.55),f[:,::-1] if s>0 else f)
    if s>0:
        q=np.linspace(0,2*np.pi,36,endpoint=False);zz=lambda x:-np.sqrt(np.clip(.925**2-np.asarray(x)**2,0,None))
        for k in(-1,1):e=np.stack([k*.20+.085*np.cos(q),.98+.150*np.sin(q)],1);mm.add(np.concatenate([np.c_[e,zz(e[:,0])-.012],[[k*.20,.98,-.95]]]),INK,[[i,(i+1)%36,36] for i in range(36)]+[[(i+1)%36,i,36] for i in range(36)])
        t=np.linspace(-.22,.22,14);tube(mm,np.stack([t,.60+0*t,zz(t)-.005],1),.036,INK,8);X=(.62,.95,.45,.55,.42,.30)
    else:X=(-.70,-.95,.30,-.50,.30,.20)
    x,yv,z,dx,dy,dz=X;t=np.linspace(0,1,8)[:,None];tube(mm,A([x,yv,z])+A([dx,dy,dz])*t,.20*(1-.25*t[:,0]),BK,10);ball(mm,A([x+dx,yv+dy,z+dz]),[.155,.10,.155],WD,12);return mm
P['P_LogA','-']=half(1);P['P_LogB','-']=half(-1);out={k:v.out() for k,v in P.items()};pickle.dump(out,open('split.pkl','wb'));print({k[0]:len(v[2]) for k,v in out.items()})
