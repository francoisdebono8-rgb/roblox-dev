"""ONE JUTSU LEFT. - draws the film. blender -b --factory-startup -P render.py -- W=270 SPP=6 A=0 B=890 STEP=1 OUT=lo"""
import sys,os,math,time,json,zipfile;H=os.path.dirname(os.path.abspath(__file__));sys.path.insert(0,H)
import bpy,numpy as np
A_=dict(a.split('=') for a in sys.argv[sys.argv.index('--')+1:]) if '--' in sys.argv else {}
bpy.ops.wm.read_factory_settings(use_empty=True)
from stage import *
Z=np.load(H+'/film.npz');J=json.load(open(H+'/film.json'));B=dict(np.load(H+'/body.npz'));NF=J['NF'];W=int(A_.get('W',270))
materials(LOOK);world();sun=sunlight();lake=Lake(38,250);shore();cam=camera();me,foe=Ninja('me',B),Ninja('foe',B);CL=[]
LIST=[int(x) for x in A_['LIST'].split(',')] if 'LIST' in A_ else list(range(int(A_.get('A',0)),min(NF,int(A_.get('B',NF))),int(A_.get('STEP',1))))
ci={int(i):k for k,i in enumerate(Z['cl_i'])}
if any(i in ci for i in LIST):
    for k in range(Z['cl_q'].shape[1]):
        n=Ninja('c%d'%k,B)
        for e in n.e:
            for o in e.children_recursive:o.visible_shadow=False                          # a copy has no shadow: that is the whole trick
        n.objs=[o for e in n.e for o in e.children_recursive if o.type=='MESH'];CL.append(n)
BURST,RISE,CRASH,SHD,HIT,E0,FX=[J[k] for k in('BURST','RISE','CRASH','SHD','HIT','E0','FX')];rs=np.random.RandomState(7)
cloth,drops,smoke,flash,drag,sheets=Soup('cloth','Toon',.028),Soup('drops','Toon',.014),Soup('smoke','Toon',.045),Soup('flash','Flat'),None,Soup('sheets','Toon',.03)
WHT,CY,CY2,DEEP=(236,250,255),(160,226,246),(84,186,226),(30,108,180)
def io(t,a,b):x=min(1,max(0,(t-a)/(b-a)));return x*x*(3-2*x)
# ---------------------------------------------------------------- the dragon of the lake, made of nothing but water: it goes up behind its master, passes over the sun and falls on the ten
Kp=np.array([[-4.9,-13,-15.2],[-4.7,-5,-14.4],[-4.2,2.0,-13.4],[-3.4,8.6,-12.2],[-3.3,14.4,-10.6],[-4.9,18.4,-8.4],[-7.3,18.2,-6.0],[-8.9,14.0,-3.8],[-9.4,8.2,-2.0],[-9.2,2.6,-.7],[-8.9,-3.0,.1],[-9.4,-9,.5],[-10.4,-16,.7],[-11.4,-24,.9]],float)
def spline(P,n=40):
    o=[]
    for i in range(len(P)-1):
        a,b,c,d=P[max(0,i-1)],P[i],P[i+1],P[min(len(P)-1,i+2)]
        for u in np.linspace(0,1,n,endpoint=False):o.append(.5*((2*b)+(c-a)*u+(2*a-5*b+4*c-d)*u*u+(3*b-a-3*c+d)*u**3))
    return np.array(o+[P[-1]])
RD=spline(Kp);RL=np.r_[0,np.cumsum(np.linalg.norm(np.diff(RD,axis=0),axis=1))];TOT=RL[-1];_y=RD[:,1];_up=np.argmax(_y>0);_dn=len(_y)-1-np.argmax(_y[::-1]>0);U0,U1=RL[_up],RL[_dn];BODY=34.;IN=RD[_dn];OUTP=RD[_up]
def road(u):return np.stack([np.interp(u,RL,RD[:,i]) for i in range(3)],-1)
def headu(t):
    s=(t-RISE)/(CRASH-RISE);return U0+(U1-U0)*(s+.055*math.sin(2*math.pi*s)) if s<=1 else U1+(U1-U0)*(s-1)*.75
def aqua():
    """the drawn matter of the characters, but lit like water: no brown in its shade, a white edge, a blue line around it"""
    m=bpy.data.materials['Toon'].copy();m.name='Aqua';N={'cool':(.62,.74,.98),'cool2':(.86,.95,1.04),'warm':(1.14,1.12,1.06),'rim':(.75,1.,1.)}
    for n in m.node_tree.nodes:
        if n.bl_idname=='ShaderNodeMix':
            for k,v in N.items():
                if np.allclose(tuple(n.inputs[7].default_value)[:3],LOOK[k],atol=1e-4):n.inputs[7].default_value=(*v,1)
    b=bpy.data.materials['Ink'].copy();b.name='InkBlue'
    for n in b.node_tree.nodes:
        if n.bl_idname=='ShaderNodeEmission':n.inputs[0].default_value=(*lin((14,52,120)),1)
aqua();drag=Soup('dragon','Aqua',.055);mane=Soup('mane','Aqua',.016);drag.me.materials[1]=mane.me.materials[1]=bpy.data.materials['InkBlue'];MANE=[]
FOAM,LIGHT,MID,DARK=[np.array(c,float) for c in((240,253,255),(150,228,248),(62,164,224),(22,92,178))]
def tint(x):                                                                            # 0 deep .. 1 foam
    x=np.clip(np.asarray(x,float),0,1)[...,None]*3;return np.where(x<1,DARK+(MID-DARK)*x,np.where(x<2,MID+(LIGHT-MID)*(x-1),LIGHT+(FOAM-LIGHT)*(x-2)))
def fan(p0,ax,sp,L_,a0,a1,n,c0,c1,rip,t,m=5):
    V,C=[],[];nr=np.cross(ax,sp)
    for i in range(n):
        q=a0+(a1-a0)*i/(n-1);d=math.cos(q)*ax+math.sin(q)*sp;l=L_*(.80+.20*math.sin(math.pi*(i+.5)/n))*(1 if i%2 else .80)
        for j in range(m):w=j/(m-1);V.append(p0+d*l*w+nr*rip*w*w*math.sin(13*t-2.2*w-.5*i));C.append(np.array(c0)*(1-w)+np.array(c1)*w)
    F=[(i*m+j,i*m+j+1,(i+1)*m+j+1,(i+1)*m+j) for i in range(n-1) for j in range(m-1)];return np.array(V),np.array(F),np.array(C,float)
def lock_(P,r,c0,c1,k=5,fl=.6):                                                       # a tongue of water: thick at its root, a point at its end
    P=np.asarray(P,float);n=len(P);w=np.linspace(0,1,n);v,f=tube(P,r*(1-w**1.4)+.012,k,fl);MANE.append((v,np.array([q for q in f if len(q)==4]),np.repeat(np.array(c0)*(1-w)[:,None]+np.array(c1)*w[:,None],k,0)));return None
GLOW=[]
VV=np.array([0,.03,.08,.18,.32,.50,.68,.84,.94,1.]);RR=np.array([1.12,1.16,1.10,1.18,1.34,1.40,1.26,.92,.52,.10])
def dragon(t):
    GLOW.clear();MANE.clear()
    if not RISE-.05<t<CRASH+.40:return []
    hu=headu(t);n=190;v=np.linspace(0,1,n);u=hu-v*BODY;P=road(np.maximum(u,0));w=v*BODY;T=np.gradient(road(np.maximum(hu-v*BODY,0)),axis=0);T/=-(np.linalg.norm(T,axis=1,keepdims=True)+1e-9)
    S_=np.cross(T,[0,1,0]);S_/=np.linalg.norm(S_,axis=1,keepdims=True)+1e-6
    for i in range(1,n):
        if S_[i]@S_[i-1]<0:S_[i]*=-1
    k9=np.ones(15)/15;S_=np.stack([np.convolve(np.pad(S_[:,c],7,'edge'),k9,'valid') for c in range(3)],1);S_-=T*(S_*T).sum(1)[:,None];S_/=np.linalg.norm(S_,axis=1,keepdims=True)+1e-9;B_=np.cross(S_,T)
    am=np.minimum(1,w/7.)[:,None];P=P+S_*(1.0*np.sin(.62*w-9.5*t))[:,None]*am+B_*(.55*np.sin(.80*w-8.*t+1))[:,None]*am                     # it swims in the air
    T=np.gradient(P,axis=0);T/=-(np.linalg.norm(T,axis=1,keepdims=True)+1e-9);S_-=T*(S_*T).sum(1)[:,None];S_/=np.linalg.norm(S_,axis=1,keepdims=True);B_=np.cross(S_,T)
    K=20;a=2*math.pi*np.arange(K)/K;A,Wm=np.meshgrid(a,w);fl_=Wm+16*t                    # the current runs from its head to its tail
    rip=.10*np.sin(3*A+1.15*fl_)+.055*np.sin(5*A-1.9*fl_+1)+.03*np.sin(2*A+4.1*fl_);R=np.interp(v,VV,RR)[:,None]*(1+rip);X=np.cos(A)*R*.94;Y=np.sin(A)*R*1.08
    V=P[:,None]+X[...,None]*S_[:,None]+Y[...,None]*B_[:,None];st=.42-.24*np.sin(A)+.34*np.sin(3*A+1.15*fl_+.6)+.20*np.sin(7*A+2.3*fl_)*np.cos(.9*fl_);st=np.where(np.sin(A)<-.62,np.maximum(st,.74+.2*np.sin(2.6*Wm)),st);C=tint(st)
    F=(np.arange(n-1)[:,None,None]*K+np.stack([np.arange(K),(np.arange(K)+1)%K,(np.arange(K)+1)%K+K,np.arange(K)+K],1)[None]).reshape(-1,4);L=[(V.reshape(-1,3),F,C.reshape(-1,3))];rs_=np.random.RandomState(8)
    # its crest: waves that break along the back, one after the other
    for i in range(5,n-8,3):
        h=(1.9 if i<60 else 1.5)*np.interp(v[i],[0,.06,.5,1],[1.,1.15,1.,.25])*(.72+.34*math.sin(1.3*i-10*t))*rs_.uniform(.8,1.2);sd=rs_.uniform(-.30,.30);p0=P[i]+B_[i]*R[i].mean()*.86+S_[i]*sd;q=np.linspace(0,1,5)[:,None]
        L.append(lock_(p0+B_[i]*h*np.sin(q*1.5)*.95-T[i]*h*1.25*q**1.6+S_[i]*(sd*q*1.4+.22*np.sin(9*t+i-3*q)*q),.36*h/1.6,MID if i%2 else LIGHT,FOAM))
    # the head
    k=1.62;O=P[0]-T[0]*.3;d=T[0]*.9+T[2]*.1;d/=np.linalg.norm(d);a_=S_[0]-d*(S_[0]@d);a_/=np.linalg.norm(a_);b=np.cross(a_,d);Mx=np.stack([a_,b,d],1);put=lambda V:O+(np.asarray(V,float)*k)@Mx.T;op=.20+.62*io(t,RISE+.30,RISE+.62)+.05*math.sin(17*t)
    def loft(S,col):
        K=16;V,C=[],[]
        for z,y,rx,rt_,rb in S:
            for j in range(K):q=2*math.pi*j/K;c,s=math.cos(q),math.sin(q);V.append((rx*np.sign(c)*abs(c)**.8,y+(rt_ if s>0 else rb)*np.sign(s)*abs(s)**.85,z));C.append(col(z,c,s))
        n=len(S);V.append((0,S[-1][1],S[-1][0]+.06));C.append(col(S[-1][0],0,1));return np.array(V),np.array([(i*K+j,i*K+(j+1)%K,(i+1)*K+(j+1)%K,(i+1)*K+j) for i in range(n-1) for j in range(K)]),np.array([((n-1)*K+j,(n-1)*K+(j+1)%K,len(V)-1) for j in range(K)]),np.array(C,float)
    up=lambda z,c,s:tint(.30+.30*max(0,z/3.2)+.22*math.sin(5*z+4*c-14*t)) if s>-.35 else np.array((18,44,104),float)
    for S,cf,ja in(([(-1.3,.05,.78,.72,.74),(-.6,.18,.98,.86,.62),(.1,.26,1.04,.88,.44),(.7,.22,.88,.70,.34),(1.4,.12,.66,.46,.26),(2.1,.10,.60,.40,.22),(2.7,.14,.58,.44,.20),(3.1,.12,.40,.30,.16)],up,0),
                 ([(-.5,-.34,.80,.24,.46),(.3,-.40,.76,.14,.40),(1.1,-.42,.60,.10,.30),(1.9,-.40,.50,.10,.24),(2.5,-.36,.44,.12,.22),(2.8,-.34,.28,.08,.14)],lambda z,c,s:tint(.55+.3*max(0,-s)+.15*math.sin(6*z-12*t)) if s<.5 else np.array((22,54,120),float),op)):
        V,F1,F2,C=loft(S,cf);y,z=V[:,1]+.30,V[:,2]+.35;cr,sr=math.cos(ja),math.sin(ja);V=np.c_[V[:,0],y*cr-z*sr-.30,y*sr+z*cr-.35] if ja else V;L+=[(put(V),F1,C),(put(V),F2,C)]
    low=lambda x,y,z:(x,(y+.30)*math.cos(op)-(z+.35)*math.sin(op)-.30,(y+.30)*math.sin(op)+(z+.35)*math.cos(op)-.35)
    for sx in(-1,1):
        for q,(z,h) in enumerate(((.75,.30),(1.15,.34),(1.55,.36),(1.95,.40),(2.4,.58),(2.8,.40))):                        # teeth: drops that hang, and those of the jaw
            x=sx*np.interp(z,[.7,1.4,2.7,3.1],[.74,.56,.50,.30]);L.append(lock_([put([(x,-.06,z)])[0],put([(x*.98,-.06-h*.6,z+.03)])[0],put([(x*.95,-.06-h,z+.10)])[0]],.17,FOAM,FOAM,6,1.))
            if q<5:x2=x*.84;L.append(lock_([put([low(x2,-.34,z*.9)])[0],put([low(x2,-.34+h*.5,z*.9)])[0],put([low(x2*.97,-.34+h*.85,z*.9+.06)])[0]],.14,FOAM,FOAM,6,1.))
        q=np.linspace(0,1,13)[:,None];an=q*4.6-.5;rad=1.55*(1-.62*q);cx=np.array([.66*sx,2.05,-1.75]);H=cx+np.c_[(sx*.45*q)[:,0],(rad*np.sin(an+.2-math.pi/2)*1.05)[:,0],(-rad*np.cos(an-math.pi/2+.2)*1.05)[:,0]];H[0]=(.46*sx,.62,-.05);H[1]=(.56*sx,1.05,-.45)
        v2,f2=tube(put(H),k*(.36*(1-q[:,0])**.8+.03),8,1.);L.append((v2,np.array([g for g in f2 if len(g)==4]),np.repeat(DARK*np.clip(1-2.2*q,0,1)+(LIGHT*(1-q)+FOAM*q)*np.clip(2.2*q,0,1),8,0)))                                    # horns: two waves that curl
        L.append(lock_(put([(.62*sx,.62,1.02),(.80*sx,.86,.55),(.92*sx,1.02,-.05),(.98*sx,1.18,-.85)]),k*.20,FOAM,LIGHT,6,.8))                                                       # the brow
        e=put([(.70*sx,.50,.62)])[0];ax=a_*sx
        for r_,z_,cc in((.30,.0,(255,70,48)),(.17,.17,(255,214,120)),(.075,.29,(255,255,250))):
            vv,ff,c_=smoke.balls(np.zeros((1,3)),np.array([[r_*k*.75]*3]),cc,1);GLOW.append((e+ax*z_*k*.75+d*.05+vv,ff,c_))
        w2=np.linspace(0,1,12)[:,None];b0=put([(.42*sx,.16,2.75)])[0];L.append(lock_(b0+a_*sx*(1.9*np.sin(1.7*w2))+b*(.9*np.sin(2.2*w2)+.5*np.sin(9*t-6*w2)*w2)-d*(6.4*w2**1.5)+a_*.4*np.sin(7*t-5*w2)*w2,.17*k,LIGHT,FOAM,6,1.))      # long whiskers
        L.append(fan(put([(.86*sx,.0,-.70)])[0],(a_*sx*.80-d*.60),b,2.7*k*.8,-.75+.12*math.sin(9*t),.80+.12*math.sin(9*t),9,MID,FOAM,.30,t))                                     # ears like fins
        for g in range(4):q3=np.linspace(0,1,4)[:,None];L.append(lock_(put([low(.42*sx,-.62,.1+.42*g)])[0]-b*(.75*q3)-d*(1.1*q3**1.5)+a_*sx*.25*q3+a_*.12*np.sin(11*t+g-3*q3)*q3,.17*k,LIGHT,FOAM))      # beard of foam
    for g in range(22):                                                                     # the mane
        an=math.pi*(-.12+1.24*g/21);q=np.linspace(0,1,6)[:,None];r=a_*math.cos(an)+b*math.sin(an);ln=(2.6+.9*math.sin(g*2.1))*k*.8;p0=put([(.86*math.cos(an),.12+.80*math.sin(an),-.9-.25*(g%2))])[0]
        L.append(lock_(p0+r*ln*.62*np.sin(q*1.5)-d*ln*1.05*q**1.35+np.cross(r,d)*.35*np.sin(10*t+g-4*q)*q,.36*k*.8,MID if g%2 else LIGHT,FOAM,6,.6))
    for x in(-1,1):vv,ff,c_=smoke.balls(np.zeros((1,3)),np.array([[.13*k,.10*k,.16*k]]),(18,44,104),1);L.append((put([(.24*x,.50,2.78)])[0]+vv,ff,c_))
    # and it loses water all along
    q=np.random.RandomState(int(t*30)//1%9973);m=130;ii=q.randint(2,n-4,m);an=q.uniform(0,6.28,m);rr=R.mean(1)[ii]*q.uniform(1.05,1.75,m);pp=P[ii]+S_[ii]*(np.cos(an)*rr)[:,None]+B_[ii]*(np.sin(an)*rr)[:,None];ok=pp[:,1]>.1;MANE.append(smoke.balls(pp[ok],q.uniform(.04,.13,m)[ok],tint(q.uniform(.75,1.,m))[ok],1,(-T[ii]*9)[ok]))
    return [q for q in L if q is not None]
# when each reflection is swallowed
OUT_=[]
for c in J['CT']:
    te=CRASH+.10
    for k,q in enumerate(c):
        t=BURST+k/30
        if t>RISE+.5 and np.linalg.norm(road(headu(t)+1.5)-np.array(q))<3.6:te=t;break
    OUT_.append(min(te,CRASH+.012*abs(c[-1][0]-IN[0])+.02))
D0S,PALM=J['D0S'],J['PALM']
# ---------------------------------------------------------------- what flies: each event throws its drops once and for all
DR=[]
def throw(t,p,n,r,v,up,size,cone=1.,seed=0,d=None,life=9.,back=0.):
    n=int(n*1.35)
    q=np.random.RandomState(seed+int(t*1000)%99991);a=q.uniform(0,2*math.pi,n);k=q.uniform(.35,1,n);rr=r*q.uniform(.7,1.1,n);P=np.c_[p[0]+rr*np.cos(a),0*a+p[1],p[2]+rr*np.sin(a)];V=np.c_[v*k*np.cos(a)*cone,up*q.uniform(.35,1.,n),v*k*np.sin(a)*cone]
    if d is not None:V=V*.55+np.asarray(d,float)*q.uniform(.4,1.1,n)[:,None]
    DR.append((np.full(n,t)+q.uniform(0,.03,n),P,V,size*.62*q.uniform(.35,1.,n)**1.5,np.full(n,life)))
SHEET=[]                                                                                  # (t, x, z, r0, speed, height, life)
RING=[]                                                                                   # (t, x, z, amplitude, speed, width, life)
for e in J['EV']:
    t,x,z,f,k=e['t'],e['x'],e['z'],e['f'],e['k']
    if t>HIT-.2 and t<E0:continue
    if k=='step':throw(t,(x,.05,z),int(5+20*f),.15,2.6+4*f,3.2+7*f,.10+.10*f);RING.append((t,x,z,.05+.10*f,4.2,.35,.9))
    if k=='ring':throw(t,(x,.05,z),int(60*f),1.6*f,9*f,10*f,.20);RING.append((t,x,z,.42*f,13,.8,1.2));SHEET.append((t,x,z,1.4*f,7*f,1.5*f,.55))
    if k=='spray':throw(t,(x,.05,z),60,.6,7,6.5,.17);RING.append((t,x,z,.2,9,.5,.8))
    if k=='skip':throw(t,(x,.05,z),int(80*f),.7,6*f,12*f,.24,d=(-9,3,0));RING.append((t,x,z,.35*f,10,.7,1.1));SHEET.append((t,x,z,.6,6*f,2.7*f,.50))
for k in range(26):t=J['C10']+.92+k*.02;i=int(t*30);p=J['TR']['me'][i];throw(t,(p[0]-1.0,.05,p[2]),6,.6,4,5.5*(1-k/30),.17,d=(-7*(1-k/26),2,0),seed=k)
for c,te in zip(J['CT'],OUT_):
    for k in range(3,len(c),4):
        t=BURST+k/30
        if t<te and c[k][1]<3.3 and c[k][0]-c[k-1][0]>.15:throw(t,(c[k][0],.05,c[k][2]),7,.3,3.6,5.2,.17,d=(-3,1,0),seed=k);RING.append((t,c[k][0],c[k][2],.07,4,.4,.7))
throw(BURST,(PALM[0],.05,PALM[1]),150,.7,9,12,.26);SHEET.append((BURST,PALM[0],PALM[1],.8,8,2.6,.6))
for c,d0 in zip(J['CT'],D0S):x,z=c[0][0],c[0][2];throw(d0+.02,(x,.05,z),46,.7,3.6,8.5,.24);RING.append((d0,x,z,.42,7,.6,1.0));SHEET.append((d0+.02,x,z,.75,2.6,2.6,.5))
for c,te in zip(J['CT'],OUT_):
    p=c[min(len(c)-1,int((te-BURST)*30))]
    for h_ in(1.,2.6,4.2):throw(te,(p[0],p[1]-3+h_,p[2]),34,.6,6.5,6,.30,d=(-4,2,0),seed=int(h_*10),back=0)
throw(RISE,(OUTP[0],0,OUTP[2]),300,1.7,10,19,.42);SHEET.append((RISE,OUTP[0],OUTP[2],1.9,6,5.0,.9));RING.append((RISE,OUTP[0],OUTP[2],.8,14,1.4,1.6))
for k in range(44):
    t=RISE+.06+k*.030
    if t<CRASH:
        for w in(3.,9.,15.,21.,27.):
            p=road(max(0,headu(t)-w))
            if p[1]>.3:throw(t,p,4,1.3,3.0,1.2,.26,seed=k+int(w))
throw(CRASH-.02,(IN[0],0,IN[2]),460,2.4,15,23,.46);SHEET.append((CRASH-.02,IN[0],IN[2],2.4,11,7.5,1.05));RING.append((CRASH,IN[0],IN[2],1.1,16,1.8,1.8))
throw(HIT,(FX,-.2,0),460,3.4,17,25,.42);throw(HIT+.05,(FX,-.2,0),240,4.2,12,31,.32,seed=5);SHEET.append((HIT,FX,0,3.0,11.0,9.5,1.35));RING.append((HIT,FX,0,1.6,17,2.2,2.4));RING.append((HIT+.35,FX,0,.7,12,1.4,2.2))
q=np.random.RandomState(3);n=900;tt=HIT+q.uniform(.75,3.3,n)**1.0;DR.append((tt,np.c_[q.uniform(-16,14,n),np.full(n,17.),q.uniform(-14,12,n)],np.c_[0*tt,-2-0*tt,0*tt],q.uniform(.05,.11,n),np.full(n,3.)))     # it all comes down again
DT,DP,DV,DS,DL=[np.concatenate([d[i] for d in DR]) for i in range(5)];G=34.
def flying(t,eye,near=5.,i_=0):
    s=t-DT;m=(s>0)&(s<DL)&(s<3);s=s[m];P=DP[m]+DV[m]*s[:,None];P[:,1]-=.5*G*s*s*.62;V=DV[m].copy();V[:,1]-=G*.62*s;k=(P[:,1]>-.05)&(np.linalg.norm(P-eye,axis=1)>near);P,V,S=P[k],V[k],DS[m][k]*np.clip(1.15-.25*s[k],.4,1)
    if J['shots'][Z['shot'][i_]]=='hit' and len(P):                                             # nothing between us and them
        sd=(P-np.array([FX,0,0]))@((eye-np.array([FX,0,0]))/np.linalg.norm(eye-np.array([FX,0,0])));q=(sd<1.)|(np.arange(len(P))%7==0);P,V,S=P[q],V[q],S[q]
    if not len(P):return []
    big=S>.13;L=[];c=np.array([WHT,CY,CY2,CY,CY2],float)[np.arange(len(P))%5]
    for q,lod in((big,1),(~big,0)):
        if q.any():L.append(drops.balls(P[q],S[q],c[q],lod,V[q]))
    return L
def sheet(t,eye):
    L=[]
    for k,(t0,x,z,r0,v,h,life) in enumerate(SHEET):
        s=t-t0
        if not 0<s<life:continue
        u=s/life;n=72;m=6;a=np.linspace(0,2*math.pi,n,endpoint=False);q=np.random.RandomState(k+50);ph=q.uniform(0,6.28,6);jag=.62+.22*np.sin(5*a+ph[0])+.16*np.sin(11*a+ph[1])+.22*np.abs(np.sin(9*a+ph[2]))**3+.25*q.uniform(0,1,n)**3
        ca=math.atan2(eye[2]-z,eye[0]-x);near=.5+.5*np.cos(a-ca);hh=h*jag*(4*u*(1-u))**.7*(1-.80*near**1.5);R=r0+v*(1-math.exp(-2.2*s))/2.2;V=[];C=[]
        for i in range(m):
            w=i/(m-1);rr=R*(1+.50*w*w*min(1,2*u+.25));y=hh*w**.85-1.6*max(0,u-.5)*w;V.append(np.c_[x+rr*np.cos(a),y-.05,z+rr*np.sin(a)]);C.append(np.repeat([[WHT,CY,CY2][0 if w>.72 else 1 if w>.34 else 2]],n,0))
        V=np.concatenate(V);F=np.array([(i*n+j,i*n+(j+1)%n,(i+1)*n+(j+1)%n,(i+1)*n+j) for i in range(m-1) for j in range(n)])
        if u>.45:                                                                          # it tears as it falls
            keep=q.uniform(0,1,len(F))>(u-.45)*1.9*np.repeat(np.linspace(1.,.4,m-1),n);F=F[keep]
        L.append((V,F,np.concatenate(C)))
    return L
# ---------------------------------------------------------------- a blow that lands: a star, two or three pictures long
TT=Z['t'];TS=Z['shot']
def stars(t,eye,i):
    L=[]
    for (tb,w,p,n,f),h in zip(J['BLOWS'],J['hits']):
        if f<.5 or abs(t-tb)>1:continue
        k_=i-int(np.argmax((TT>=tb-.006)&(np.abs(TT-tb)<.4)));N_=4+2*(f>1.4)+2*(f>2.5)
        if not 0<=k_<N_:continue
        u=(k_+.4)/N_;c=np.array(h);d=np.asarray(eye)-c;l=np.linalg.norm(d);d/=l;c=c+d*1.15;a=np.cross([0,1,0],d);a/=np.linalg.norm(a);b=np.cross(d,a);q=np.random.RandomState(int(tb*100));m=int(10+4*f);R=(.62+.46*f)*(.62+.62*u)
        for lay,(k,cc) in enumerate(((1.16,(255,150,60)),(1.,(255,252,236)))):
            V=[c+d*.03*lay]
            for i in range(m*2):
                an=2*math.pi*(i+.3*q.uniform(-1,1))/(m*2);r=R*k*(q.uniform(.8,1.5) if i%2==0 else .30+.45*u);V.append(c+d*.03*lay+r*(math.cos(an)*a+math.sin(an)*b))
            F=[(0,1+i,1+(i+1)%(m*2)) for i in range(m*2)]
            if u<.60:L.append((np.array(V),np.array(F),np.array(cc,float)))
        if f<.75:continue
        n=40;an=np.linspace(0,2*math.pi,n,endpoint=False);r1=R*(1.1+1.4*u);r0=r1-.16*R*(1-u);V=np.r_[[c+r1*(math.cos(x)*a+math.sin(x)*b) for x in an],[c+r0*(math.cos(x)*a+math.sin(x)*b) for x in an]];L.append((V,np.array([(i,(i+1)%n,n+(i+1)%n,n+i) for i in range(n)]),np.array((255,246,220),float)))
    return L
def ribbons(i,t,foe_=True):
    L=[]
    for k in range(2):
        P=Z['me_tail'][i][k];v,f=tube(P,np.linspace(.13,.17,len(P)),6,.28);L.append((v,np.array([q for q in f if len(q)==4]),BLUE));L.append((v[-6:],np.array([[0,1,2,3],[0,3,4,5]]),BLUE))
        if not foe_:continue
        P=Z['foe_tail'][i][k];v,f=tube(P,np.linspace(.20,.30,len(P)),6,.24);L.append((v,np.array([q for q in f if len(q)==4]),RED if k else (184,30,42)));L.append((v[-6:],np.array([[0,1,2,3],[0,3,4,5]]),RED))
    if i in ci:
        for k in range(len(CL)):
            if D0S[k]+.10<t<OUT_[k]:
                c=Z['cl_c'][ci[i]][k][2]
                for sg in(-1,1):s=np.linspace(0,2.4,8);P=np.c_[c[0]-.95-s,c[1]+.40-.10*s+.16*np.sin(17*t+k-2.2*s)*s**.6,c[2]+.10*sg+.14*sg*s+.16*np.sin(13*t+2*k-2*s)*s**.6];v,f=tube(P,np.linspace(.13,.16,8),6,.28);L.append((v,np.array([q for q in f if len(q)==4]),BLUE))
    return L
def water(t):
    Rg=[(t-a,x,z,A,v,w,l) for a,x,z,A,v,w,l in RING if 0<t-a<l];sh=t-HIT
    tr=[]
    for nm in('me','foe'):
        T=J['TR'][nm]
        for k in range(0,30,2):
            j=int(t*30)-k
            if 0<j<len(T) and T[j][1]<4.2 and T[j][1]>1.0 and (abs(T[j][0]-T[j-1][0])+abs(T[j][2]-T[j-1][2]))>.12:tr.append((T[j][0],T[j][2],1-k/30,.75))
    if BURST+.5<t<CRASH+.6:
        for c,te in zip(J['CT'],OUT_):
            for k in range(0,22,3):
                j=int((t-BURST)*30)-k
                if 1<j<len(c) and BURST+j/30<te and c[j][1]<3.3 and c[j][0]-c[j-1][0]>.1:tr.append((c[j][0],c[j][2],1-k/22,.6))
    def h(X,Z_):
        y=0*X
        for s,x,z,A,v,w,l in Rg:r=np.hypot(X-x,Z_-z);e=(r-v*s)/w;y+=A*np.exp(-e*e)*(1-s/l)*np.minimum(1,3/(1+.35*r))-A*.5*np.exp(-((r-v*s+1.9*w)/w)**2)*(1-s/l)
        if 0<sh<2.6:r=np.hypot(X-FX,Z_);k=min(1,sh/.10)*(1-io(sh,.90,1.35))+.0;y=y*(1-k*np.exp(-(r/7.)**2))-3.0*k*np.exp(-(r/5.4)**4)+.8*k*np.exp(-((r-7.2-2*sh)/1.3)**2)
        return y
    def fo(X,Z_):
        f=0*X
        for s,x,z,A,v,w,l in Rg:r=np.hypot(X-x,Z_-z);f=np.maximum(f,min(1,.25+1.6*A)*np.exp(-((r-v*s)/(w*.8))**2)*(1-s/l))
        for x,z,k,w in tr:f=np.maximum(f,(.30+.28*k)*np.exp(-((X-x)**2+(Z_-z)**2)/(w*(1.6-k))**2)*k**.5)
        if 0<sh<3.2:r=np.hypot(X-FX,Z_);f=np.maximum(f,.62*np.exp(-((r-3.5-7*sh)/(2.6+2*sh))**2)*(1-sh/3.2))
        if RISE<t<CRASH+2:
            for x,z,a in((OUTP[0],OUTP[2],RISE),(IN[0],IN[2],CRASH)):
                s=t-a
                if 0<s<1.8:r=np.hypot(X-x,Z_-z);f=np.maximum(f,.6*np.exp(-(r/(3+5*s))**2)*(1-s/1.8))
        return f
    return h,fo
def shake(t,sp):
    d=np.zeros(3)
    for tb,w,p,n,f in J['BLOWS']:
        s=t-tb
        if 0<=s<.5 and f>.8:k=.10*f*math.exp(-s*9);d+=k*np.array([math.sin(90*s+f),math.cos(77*s),math.sin(63*s+2)])
    for a,f in((RISE,1.6),(CRASH,2.2)):
        s=t-a
        if 0<=s<.9:k=.14*f*math.exp(-s*4.5);d+=k*np.array([math.sin(60*s),math.cos(71*s),0])
    return d
# ---------------------------------------------------------------- the words stand in the picture: behind him, over the lake, and the lake shows them too
WZ=np.load(H+'/words.npz');WM=json.loads(str(WZ['meta']));wfront,wink=Soup('wfront','Flat'),Soup('wink','Flat')
for o_ in(wfront.o,wink.o):o_.visible_shadow=False
def back_(u):u=min(1,max(0,u));c=1.9;return 1+(c+1)*(u-1)**3+c*(u-1)**2
def words3(t,c):
    A,B=[],[]
    for name,ta,tb in J['WRD']:
        if not ta-.001<=t<tb:continue
        e,a=c[:3].astype(float),c[3:6].astype(float);f=a-e;f/=np.linalg.norm(f);rg=np.cross(f,[0,1,0]);rg/=np.linalg.norm(rg);up=np.cross(rg,f);T_=math.tan(math.radians(c[6])/2);d=f+.78*T_*up;zp=-5.4;p=e+d*((zp-e[2])/d[2]);L=(p-e)@f;W_=.86*2*L*T_*.5625
        ls=[(i,m) for i,m in enumerate(WM) if m[0]==name];tall=max(m[4]+m[5] for _,m in ls);y0=p[1]-tall*W_;an=math.radians(-3.5);r2=rg*math.cos(an)-np.array([f[0],0,f[2]])/math.hypot(f[0],f[2])*math.sin(an)*-1;bk=np.cross([0,1,0],r2);bk=bk if bk@f>0 else -bk
        out=io(t,tb-.12,tb)
        for q,(i,(n_,tx,c1,c2,y,h,w)) in enumerate(ls[::-1]):                            # the top line first
            s=t-ta-.10*q
            if s<0:continue
            k=back_(.45+s/.17);sl=(1-io(s,.03,.17))*.16+out*.9;cy=y+h*.48;sq=1-out**2
            def put(v,dx,z):v=np.asarray(v,float);return np.array([p[0],y0,p[2]])+r2*(((v[...,0]+dx)*k*W_)[...,None])+np.array([0,1,0])*(((cy+(v[...,1]-cy)*k*sq)*W_)[...,None])+bk*z
            for key,dx in(('lo',-sl),('hi',sl)):A.append((put(WZ['%d_%s_v'%(i,key)],dx,-.05),WZ['%d_%s_f'%(i,key)],np.array(c1,float)))
            if sl<.02:
                A.append((put(WZ['%d_cut_v'%i],0,-.07),WZ['%d_cut_f'%i],np.array(c2,float)));v=WZ['%d_ink_v'%i];B.append((put(v,0,0.),WZ['%d_ink_f'%i],np.array((26,18,34),float)))
                rm=WZ['%d_rim'%i];n=len(rm);V=np.concatenate([put(rm[:,0],0,0.),put(rm[:,1],0,0.),put(rm[:,1],0,.62),put(rm[:,0],0,.62)]);I=np.arange(n);B.append((V,np.stack([I,I+n,I+2*n,I+3*n],1),np.array((112,46,84),float)))
            if s<.15 or 0<out<1:                                                         # the blade: a line of light across the letters
                u=s/.15 if s<.15 else out;x0,x1=-.75+1.5*max(0,u*1.5-.5),-.75+1.5*min(1,u*1.5);th=.012*(1-u)+.003;A.append((put(np.array([[x0,cy-th*.2],[(x0+x1)/2,cy-th],[x1,cy],[(x0+x1)/2,cy+th]]),0,-.16),np.array([[0,1,2,3]]),np.array((255,255,255),float)))
    return A,B
MEO=[o for e in me.e for o in e.children_recursive]
out=A_.get('OUT','lo');out=out if out.startswith('/') else H+'/'+out;os.makedirs(out,exist_ok=True);engine(W,W*16//9,int(A_.get('SPP',8)));S=bpy.context.scene;S.render.image_settings.quality=int(A_.get('Q',92));T0=time.time()
for n_,i in enumerate(LIST):
    t=float(Z['t'][i]);me.pose(Z['me_q'][i],Z['me_c'][i]);foe.pose(Z['foe_q'][i],Z['foe_c'][i]);me.face(J['FM'][i]);foe.show(J['shots'][Z['shot'][i]]!='sun')
    for o_ in MEO:o_.visible_shadow=J['shots'][Z['shot'][i]]!='koi';foe.face(J['FF'][i])
    for k,c in enumerate(CL):
        on=i in ci and D0S[k]<t<OUT_[k];c.show(on);wet=max(1-io(t,D0S[k]+.30,D0S[k]+.62),io(t,OUT_[k]-.05,OUT_[k])) if on else 0
        for e_ in c.objs:e_['wet']=float(wet)
        if on:c.pose(Z['cl_q'][ci[i]][k],Z['cl_c'][ci[i]][k]);c.face(dict(brow=.9,mouth=-.4,open=1.,w=.21,teeth=1,hurt=1,look=(.4,0)) if (k%3) else dict(brow=.8,mouth=.9,open=.6,w=.21,teeth=1,hurt=1,look=(.4,0)))
    c=Z['cam'][i];eye,at=c[:3]+shake(t,1),c[3:6]+shake(t,1)*.6;aim(cam,eye,at,c[6],c[7]);h,fo=water(t);tx,tz=c[3],c[5];lake.set(t,h,fo,(round(tx*.5)*2*.0+tx*0,0));cloth.set(ribbons(i,t,J['shots'][Z['shot'][i]]!='sun'));drops.set(flying(t,eye,{'end':9.5,'alone':10.5,'burst':6.,'knee':8.}.get(J['shots'][Z['shot'][i]],5.),i));DG=dragon(t) if J['shots'][Z['shot'][i]]=='koi' else (GLOW.clear() or []);flash.set(stars(t,eye,i)+GLOW);drag.set([(np.asarray(v),np.asarray(f),cc) for v,f,cc in DG]);mane.set(MANE if DG else []);wa,wb=words3(t,c) if J['shots'][Z['shot'][i]]=='end' else ([],[]);wfront.set(wa);wink.set(wb);sheets.set(sheet(t,eye))
    S.render.filepath=out+'/f%04d.jpg'%i;bpy.ops.render.render(write_still=True)
    if n_%20==0:open(out+'/log.txt','w').write('%d/%d %.1f s'%(n_+1,len(LIST),time.time()-T0))
with zipfile.ZipFile(out+'/all.zip','w',zipfile.ZIP_STORED) as z:
    for i in LIST:z.write(out+'/f%04d.jpg'%i,'f%04d.jpg'%i)
open(out+'/log.txt','w').write('DONE %d in %.1f s'%(len(LIST),time.time()-T0))
