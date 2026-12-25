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
cloth,drops,smoke,flash,drag,sheets=Soup('cloth','Toon',.028),Soup('drops','Toon',.014),Soup('smoke','Toon',.045),Soup('flash','Flat'),Soup('koi','Toon',.055),Soup('sheets','Toon',.03)
WHT,CY,CY2,DEEP=(236,250,255),(160,226,246),(84,186,226),(30,108,180)
def io(t,a,b):x=min(1,max(0,(t-a)/(b-a)));return x*x*(3-2*x)
# ---------------------------------------------------------------- the great koi of the lake: it leaps over its master, mouth open, and falls on the ten
Kp=np.array([[1.2,-13,-15.5],[.6,-5,-13.6],[.0,2.2,-12.0],[-.9,8.2,-9.8],[-2.0,12.3,-7.0],[-3.6,13.0,-4.4],[-5.6,9.8,-2.2],[-7.4,4.8,-.8],[-8.9,-1.0,-.1],[-10.4,-7.5,.3],[-12.,-14,.6],[-13.6,-21,.9]],float)
def spline(P,n=40):
    o=[]
    for i in range(len(P)-1):
        a,b,c,d=P[max(0,i-1)],P[i],P[i+1],P[min(len(P)-1,i+2)]
        for u in np.linspace(0,1,n,endpoint=False):o.append(.5*((2*b)+(c-a)*u+(2*a-5*b+4*c-d)*u*u+(3*b-a-3*c+d)*u**3))
    return np.array(o+[P[-1]])
RD=spline(Kp);RL=np.r_[0,np.cumsum(np.linalg.norm(np.diff(RD,axis=0),axis=1))];TOT=RL[-1];_y=RD[:,1];_up=np.argmax(_y>0);_dn=len(_y)-1-np.argmax(_y[::-1]>0);U0,U1=RL[_up],RL[_dn];BODY=12.5;IN=RD[_dn];OUTP=RD[_up]
def road(u):return np.stack([np.interp(u,RL,RD[:,i]) for i in range(3)],-1)
def headu(t):
    s=(t-RISE)/(CRASH-RISE);return U0+(U1-U0)*(s+.055*math.sin(2*math.pi*s)) if s<=1 else U1+(U1-U0)*(s-1)*.75   # a little slower at the top
def fan(p0,ax,sp,L_,a0,a1,n,c0,c1,rip,t,m=4):
    """a fin: ribs opened between two angles in the plane (ax, sp), round at the end, rippling"""
    V,C=[],[];nr=np.cross(ax,sp)
    for i in range(n):
        q=a0+(a1-a0)*i/(n-1);d=math.cos(q)*ax+math.sin(q)*sp;l=L_*(.80+.20*math.sin(math.pi*(i+.5)/n))*(1 if i%2 else .88)
        for j in range(m):w=j/(m-1);V.append(p0+d*l*w+nr*rip*w*w*math.sin(13*t-2.2*w-.5*i));C.append(np.array(c0)*(1-w)+np.array(c1)*w)
    F=[(i*m+j,i*m+j+1,(i+1)*m+j+1,(i+1)*m+j) for i in range(n-1) for j in range(m-1)];return np.array(V),np.array(F),np.array(C,float)
VV=np.array([0,.03,.08,.15,.24,.34,.45,.56,.67,.78,.88,1.]);RR=np.array([.74,.98,1.26,1.56,1.82,1.94,1.86,1.62,1.26,.90,.60,.44])
def dragon(t):
    if not RISE-.05<t<CRASH+.60:return []
    hu=headu(t);n=46;v=np.linspace(0,1,n);u=np.maximum(0,hu-v*BODY);P=road(u);T=np.gradient(P,axis=0);T/=-(np.linalg.norm(T,axis=1,keepdims=True)+1e-9);S_=np.cross(T,[0,1,0]);S_/=np.linalg.norm(S_,axis=1,keepdims=True)+1e-6
    for i in range(1,n):
        if S_[i]@S_[i-1]<0:S_[i]*=-1
    P=P+S_*(.95*np.sin(5.2*v-11*t)*v**1.6)[:,None];B_=np.cross(S_,T);R=np.interp(v,VV,RR);K=16;V=[];C=[];L=[];op=.55+.45*io(t,RISE+.35,RISE+.75)
    q=np.random.RandomState(4);sp=[(.05,1.1,.12),(.21,2.1,.12),(.36,1.0,.14),(.53,2.0,.13),(.70,1.45,.12),(.88,1.6,.08)]
    for i in range(n):
        ry,rx=R[i]*1.16,R[i]*.84
        if v[i]<.05:ry*=.72+.38*op
        for j in range(K):
            a=2*math.pi*j/K;x,y=math.cos(a),math.sin(a);V.append(P[i]+rx*x*S_[i]+ry*y*B_[i]);g=(i+j)%2
            c=np.array(DEEP if y>.55 else (74,160,212) if y>.05 else CY if y>-.45 else WHT,float);c=c*(1.0 if g else .90)
            for vc,ac,rc in sp:
                if y>-.1 and ((v[i]-vc)/rc)**2+((a-ac)/.85)**2<1+.25*math.sin(5*a+9*v[i]):c=np.array((226,60,52),float)*(1. if g else .93)
            V[-1]=V[-1];C.append(c)
    F=[(i*K+j,i*K+(j+1)%K,(i+1)*K+(j+1)%K,(i+1)*K+j) for i in range(n-1) for j in range(K)];L.append((np.array(V),np.array(F),np.array(C)))
    # the mouth: a lip, then the dark
    V,C=[],[]
    for k,(z,s_,cc) in enumerate(((0,1.,(255,214,196)),(.16,.92,(255,190,176)),(.04,.74,(150,40,60)),(-1.5,.50,(60,14,40)),(-2.4,.05,(40,10,30)))):
        for j in range(K):a=2*math.pi*j/K;V.append(P[0]+T[0]*z+R[0]*s_*(.84*math.cos(a)*S_[0]+1.16*(.72+.38*op)*math.sin(a)*B_[0]));C.append(cc)
    L.append((np.array(V),np.array([(i*K+j,i*K+(j+1)%K,(i+1)*K+(j+1)%K,(i+1)*K+j) for i in range(4) for j in range(K)]),np.array(C,float)))
    f=lambda x:min(n-1,int(x*(n-1)))
    for sx in(-1,1):
        i=f(.105);o=P[i]+S_[i]*sx*R[i]*.80+B_[i]*R[i]*.34;ax=S_[i]*sx
        for r_,z,cc in((.44,.02,(255,206,70)),(.25,.22,(30,18,30)),(.09,.40,(255,255,255))):
            vv,ff,c_=smoke.balls(np.zeros((1,3)),np.array([r_]),cc,2);L.append((o+ax*z+(B_[i]*.12+T[i]*.08)*(r_<.1)+vv,ff,c_))
        for k,(a0,l0) in enumerate(((.25,2.3),(-.25,1.7))):                                 # whiskers
            w=np.linspace(0,1,7);b0=P[1]+S_[1]*sx*R[1]*.80-B_[1]*R[1]*(.35-.2*k);pts=b0+np.outer(w*l0*.75,S_[1]*sx)-np.outer(w*w*l0*1.1,T[1])-np.outer(.5*w+.28*np.sin(9*t-3*w+k)*w,B_[1]);vv,ff=tube(pts,np.linspace(.13,.03,7),6);L.append((vv,np.array([g for g in ff if len(g)==4]),np.array(WHT)))
        i=f(.27);L.append(fan(P[i]+S_[i]*sx*R[i]*.74-B_[i]*R[i]*.42,(S_[i]*sx*.86-B_[i]*.5),-T[i],4.3,-.35+.22*math.sin(8*t),1.12+.22*math.sin(8*t),9,(96,190,222),WHT,.40,t))
        i=f(.60);L.append(fan(P[i]+S_[i]*sx*R[i]*.60-B_[i]*R[i]*.62,(S_[i]*sx*.6-B_[i]*.8),-T[i],2.1,.0,1.1,6,(96,190,222),WHT,.25,t))
    V,C=[],[]                                                                                 # the fin of the back
    I=[f(x) for x in np.linspace(.27,.70,13)]
    for k,i in enumerate(I):
        h=(2.0*math.sin(math.pi*(k+1.6)/15)**.8)*(1 if k%2 else .84);b0=P[i]+B_[i]*R[i]*1.02
        for w in(0,.5,1.):V.append(b0+(B_[i]-T[i]*.75*w)*h*w+S_[i]*.20*w*math.sin(12*t-.6*k));C.append(np.array((60,140,200))*(1-w)+np.array(WHT)*w)
    L.append((np.array(V),np.array([(k*3+j,k*3+j+1,k*3+j+4,k*3+j+3) for k in range(12) for j in(0,1)]),np.array(C,float)))
    e=-T[-1];sw=S_[-1]*math.sin(11*t-5.2)*.55
    for a0,a1 in((.10,.98),(-.98,-.10)):L.append(fan(P[-1],(e+sw)/np.linalg.norm(e+sw),B_[-1],5.4,a0,a1,8,(226,60,52) if a0>0 else (74,160,212),WHT,.55,t,5))
    return L
# when each reflection is swallowed
OUT_=[]
for c in J['CT']:
    te=CRASH+.10
    for k,q in enumerate(c):
        t=BURST+k/30
        if t>RISE+.5 and np.linalg.norm(road(headu(t)-1.)-np.array(q))<3.3:te=t;break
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
        for w in(3.,7.,11.):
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
MEO=[o for e in me.e for o in e.children_recursive]
out=A_.get('OUT','lo');out=out if out.startswith('/') else H+'/'+out;os.makedirs(out,exist_ok=True);engine(W,W*16//9,int(A_.get('SPP',8)));S=bpy.context.scene;S.render.image_settings.quality=int(A_.get('Q',92));T0=time.time()
for n_,i in enumerate(LIST):
    t=float(Z['t'][i]);me.pose(Z['me_q'][i],Z['me_c'][i]);foe.pose(Z['foe_q'][i],Z['foe_c'][i]);me.face(J['FM'][i]);foe.show(J['shots'][Z['shot'][i]]!='sun')
    for o_ in MEO:o_.visible_shadow=J['shots'][Z['shot'][i]]!='koi';foe.face(J['FF'][i])
    for k,c in enumerate(CL):
        on=i in ci and D0S[k]<t<OUT_[k];c.show(on);wet=max(1-io(t,D0S[k]+.30,D0S[k]+.62),io(t,OUT_[k]-.05,OUT_[k])) if on else 0
        for e_ in c.objs:e_['wet']=float(wet)
        if on:c.pose(Z['cl_q'][ci[i]][k],Z['cl_c'][ci[i]][k]);c.face(dict(brow=.9,mouth=-.4,open=1.,w=.21,teeth=1,hurt=1,look=(.4,0)) if (k%3) else dict(brow=.8,mouth=.9,open=.6,w=.21,teeth=1,hurt=1,look=(.4,0)))
    c=Z['cam'][i];eye,at=c[:3]+shake(t,1),c[3:6]+shake(t,1)*.6;aim(cam,eye,at,c[6],c[7]);h,fo=water(t);tx,tz=c[3],c[5];lake.set(t,h,fo,(round(tx*.5)*2*.0+tx*0,0));cloth.set(ribbons(i,t,J['shots'][Z['shot'][i]]!='sun'));drops.set(flying(t,eye,{'alone':10.5,'burst':6.,'knee':8.}.get(J['shots'][Z['shot'][i]],5.),i));flash.set(stars(t,eye,i));drag.set([(np.asarray(v),np.asarray(f),cc) for v,f,cc in dragon(t)]);sheets.set(sheet(t,eye))
    S.render.filepath=out+'/f%04d.jpg'%i;bpy.ops.render.render(write_still=True)
    if n_%20==0:open(out+'/log.txt','w').write('%d/%d %.1f s'%(n_+1,len(LIST),time.time()-T0))
with zipfile.ZipFile(out+'/all.zip','w',zipfile.ZIP_STORED) as z:
    for i in LIST:z.write(out+'/f%04d.jpg'%i,'f%04d.jpg'%i)
open(out+'/log.txt','w').write('DONE %d in %.1f s'%(len(LIST),time.time()-T0))
