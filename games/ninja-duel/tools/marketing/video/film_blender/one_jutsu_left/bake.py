"""everything the picture needs, for every picture of the film -> film.npz + film.json"""
import json
from film import *
ready();import time;T0=time.time()
W=np.array([when(i/FPS)[0] for i in range(NF)])
def ql(a,t):p=a.parts(t);return [matq(r) for r,c in p],[c for r,c in p]
D={'t':W}
for nm,a in(('me',me),('foe',foe)):
    q=[ql(a,t) for t in W];D[nm+'_q']=np.array([x[0] for x in q],np.float32);D[nm+'_c']=np.array([x[1] for x in q],np.float32)
on=(W>BURST-.05)&(W<CRASH+.05);ix=np.where(on)[0];D['cl_i']=ix
D['cl_q']=np.array([[ql(c,t)[0] for c in CL_] for t in W[ix]],np.float32);D['cl_c']=np.array([[ql(c,t)[1] for c in CL_] for t in W[ix]],np.float32)
CAM=[];
for i in range(NF):
    t,nm,cam,s=when(i/FPS);e,a,f,r=cam(t);CAM.append([*e,*a,f,r])
D['cam']=np.array(CAM)
# the heads: towards the other one, and a little towards us, as one draws them
def turned(q,c,oth,eye,w,k):
    Rh=qmat(q[2].astype(float));Rc=qmat(q[1].astype(float));cc=c[2].astype(float);pv=cc+Rh@np.array([0,-.5537,0]);a=oth-cc;a/=np.linalg.norm(a)+1e-9;b=eye-cc;b/=np.linalg.norm(b);d=a*(1-k)+b*k;d/=np.linalg.norm(d)+1e-9;f=-Rc[:,2];an=math.degrees(math.acos(max(-1,min(1,d@f))))
    if an>78:v=d-f*(d@f);v/=np.linalg.norm(v)+1e-9;d=f*math.cos(math.radians(78))+v*math.sin(math.radians(78))
    up=.6*Rh[:,1]+.4*np.array([0,1,0]);z=-d;x=np.cross(up,z);x/=np.linalg.norm(x);T=np.stack([x,np.cross(z,x),z],1);qn=slerp(q[2].astype(float),matq(T),w*(1 if an<120 else .4));Rn=qmat(qn);return qn,pv-Rn@np.array([0,-.5537,0])
SHN=[when(i/FPS)[1] for i in range(NF)];W_={k:np.array([HEAD.get(n,(0,0,0))[j] for n in SHN]) for j,k in enumerate(('me','foe','k'))}
def hurt(t,who):                                                                            # a head that has just been struck does what the blow says
    o=1.
    for (tb,w,p,n,f) in BLOWS:
        if w!=who and n in('to the body','knee in the stomach','the heel') and -.02<t-tb<.5:o=min(o,.15+.85*max(0,(t-tb-.16)/.34))
    return o
OLD=D['me_q'][:,2].copy(),D['me_c'][:,2].copy()
for i in range(NF):
    e=D['cam'][i,:3];hm,hf=D['me_c'][i,2].astype(float),D['foe_c'][i,2].astype(float);t=W[i]
    for nm,o in(('me',hf),('foe',hm)):
        w=W_[nm][i]*hurt(t,nm)
        if w>0:
            tg=o if SHN[i] not in('skip','burst','end','sun') else e
            q,c=turned(D[nm+'_q'][i],D[nm+'_c'][i],tg,e,w,W_['k'][i]);D[nm+'_q'][i,2]=q;D[nm+'_c'][i,2]=c;D['shot']=np.array([[n for n,_,_ in SH].index(when(i/FPS)[1]) for i in range(NF)])
# ---------------------------------------------------------------- cloth in the wind: two tails each, run in fight time
def tails(a,anchor,T1,L,n=9,wind=(3.2,.6,2.6),g=-9.,seed=0):
    dt=1/240;N=int(T1/dt)+1;X=None;out=np.zeros((int(T1*60)+2,len(anchor),n,3),np.float32);seg=L/(n-1);last=None
    for k in range(N):
        t=k*dt
        if k%2==0 or last is None:R,C=a.parts(t)[anchor[0][0]] if len({x[0] for x in anchor})==1 else (None,None);RC=[a.parts(t)[j] for j,_,_ in anchor];last=RC
        A=np.array([c+r@np.array(o,float) for (r,c),(_,o,_) in zip(RC,anchor)]);B=np.array([r@np.array(d,float) for (r,c),(_,_,d) in zip(RC,anchor)])
        if X is None or np.abs(A-X[:,0]).max()>4:X=A[:,None]+B[:,None]*np.linspace(0,L,n)[None,:,None];O=X.copy()
        v=(X-O)*.968;O=X.copy();w=np.array(wind)*(1+.55*math.sin(2.1*t+seed)+.3*math.sin(5.3*t+2*seed));ph=np.arange(n)*.9
        f=np.zeros_like(X);f+=w*2.4;f[...,1]+=g+3.4*np.sin(9*t-ph+seed);f[...,2]+=3.0*np.sin(7.4*t-ph*1.1+1+seed);f[:,:,0]+=2.2*np.sin(8.1*t-ph+seed*2)
        X=X+v+f*dt*dt;X[:,0]=A;X[:,1]=A+B*seg
        for _ in range(7):
            d=X[:,1:]-X[:,:-1];l=np.linalg.norm(d,axis=2,keepdims=True)+1e-9;c=d*(1-seg/l)*.5;X[:,1:]-=c;X[:,:-1]+=c;X[:,0]=A;X[:,1]=A+B*seg
        y=X[:,2:,1];X[:,2:,1]=np.maximum(y,.06)
        if k%4==0 and k//4<len(out):out[k//4]=X
    return out
def pick(o):return np.array([o[min(len(o)-1,int(round(t*60)))] for t in W],np.float32)
D['me_tail']=pick(tails(me,[(2,(-.10,.40,.98),(-.30,-.25,.9)),(2,(.10,.40,.98),(.30,-.35,.9))],END,2.5,seed=1))
for i in range(NF):                                                                         # the band follows the turned head
    R0,R1=qmat(OLD[0][i].astype(float)),qmat(D['me_q'][i,2].astype(float))
    for k,o in enumerate(((-.10,.40,.98),(.10,.40,.98))):
        dl=(D['me_c'][i,2]+R1@np.array(o))-(OLD[1][i]+R0@np.array(o));D['me_tail'][i,k]+=(dl[None]*np.linspace(1,.25,D['me_tail'].shape[2])[:,None]).astype(np.float32)
D['foe_tail']=pick(tails(foe,[(1,(-.34,.86,.66),(-.4,.1,.9)),(1,(.30,.86,.66),(.3,.0,.9))],END,3.9,n=11,seed=4))
np.savez_compressed('film.npz',**D)
# ---------------------------------------------------------------- what the water and the air are told
EV=[dict(t=t,x=x,z=z,f=f,k=k) for t,x,z,f,k in WET]
for a in(me,foe):                                                                            # the feet that strike the water
    pt=np.arange(0,END,1/60);Y={13:[],14:[]};Q={13:[],14:[]}
    for t in pt:
        p=a.parts(t)
        for j in(13,14):Y[j].append(p[j][1][1]);Q[j].append(p[j][1])
    for j in(13,14):
        y=np.array(Y[j]);q=np.array(Q[j])
        for i in range(2,len(pt)-1):
            if y[i]<.30 and y[i-2]>.36 and y[i-2]-y[i]>.05:sp=np.linalg.norm(q[i]-q[i-2])*30;EV.append(dict(t=float(pt[i]),x=float(q[i][0]),z=float(q[i][2]),f=float(min(.6,.10+.022*sp)),k='step'))
TR={nm:[[float(round(v,2)) for v in(rt(a,t)[0],rt(a,t)[1],rt(a,t)[2])] for t in np.arange(0,END,1/30)] for nm,a in(('me',me),('foe',foe))}
CT=[[[float(round(v,2)) for v in rt(c,t)] for t in np.arange(BURST,CRASH+.1,1/30)] for c in CL_]
json.dump(dict(EV=EV,TR=TR,CT=CT,BURST=BURST,S0=S0,D0S=[c.d0 for c in CL_],PALM=[X0+1.9,-.75],RISE=RISE,CRASH=CRASH,SHD=SHD,HIT=HIT,E0=E0,END=END,KICK=KICK,C10=C10,FISTS=FISTS,FX=FX,WRD=WRD,NF=NF,LEN=LEN,shots=[n for n,_,_ in SH],starts={n:start(n) for n,_,_ in SH},BLOWS=[(t,w,p,n,f) for t,w,p,n,f in BLOWS],hits=[[float(x) for x in (me if w=='me' else foe).parts(t)[PN.get({'Right':'RH','Left':'LH'}.get(p,p))][1]] for t,w,p,n,f in BLOWS],FM=[face_at(FM,t) for t in W],FF=[face_at(FF,t) for t in W],SUN=SUN.tolist()),open('film.json','w'))
print('pictures',NF,'%.1f s'%LEN,'events',len(EV),'took %.0f s'%(time.time()-T0))
