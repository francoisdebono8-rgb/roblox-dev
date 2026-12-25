"""Offline stage: the game's own clips on the game's own R15 body, measured and drawn without Studio."""
import re,glob,math,os,pickle,numpy as np,cv2
import os
SRC=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','..','..','src','Client','')
J=["Root","Waist","Neck","Right","Left","RightElbow","LeftElbow","RightWrist","LeftWrist","RightHip","LeftHip","RightKnee","LeftKnee","RightAnkle","LeftAnkle"]
IX={n:i for i,n in enumerate(J)}
LEG=[IX[n] for n in("RightHip","RightKnee","RightAnkle","LeftHip","LeftKnee","LeftAnkle")]
def load():
    pk='clips.pkl'
    if os.path.exists(pk):return pickle.load(open(pk,'rb'))
    D={}
    for fam in('AuthoredClips','AuthoredJutsu'):
        for n in re.findall(r'require\(script\.Parent\.(\w+)\)',open(SRC+fam+'.luau').read()):
            t=open(SRC+n+'.luau').read()
            for m in re.finditer(r'\["([\w.]+)"\]=\{fps=([\d.]+),frames=(\d+),length=([\d.]+),(?:loop=(\w+),)?markers=\{(.*?)\},meta=.*?joints=\{(.*?)\n\t\}\}',t,re.S):
                nm,fps,fr,ln,lp,mk,js=m.groups();fr=int(fr);Q=np.zeros((fr,15,4));Q[...,3]=1;P=np.zeros((fr,3))
                for jn,row in re.findall(r'(\w+)=\{([^}]*)\}',js):
                    a=np.array([float(x) for x in row.split(',') if x.strip()])
                    if jn=='Root':a=a.reshape(-1,7)[:fr];P[:len(a)]=a[:,:3];Q[:len(a),0]=a[:,3:]
                    elif jn in IX:a=a.reshape(-1,4)[:fr];Q[:len(a),IX[jn]]=a
                D[nm]=dict(fps=float(fps),n=fr,len=float(ln),loop=lp=='true',mk={k:float(v) for k,v in re.findall(r'(\w+)=([\d.]+)',mk)},Q=Q,P=P)
    pickle.dump(D,open(pk,'wb'));return D
CL=load()
# ---------------------------------------------------------------- turns
def qm(a,b):
    ax,ay,az,aw=np.moveaxis(a,-1,0);bx,by,bz,bw=np.moveaxis(b,-1,0)
    return np.stack([aw*bx+ax*bw+ay*bz-az*by,aw*by-ax*bz+ay*bw+az*bx,aw*bz+ax*by-ay*bx+az*bw,aw*bw-ax*bx-ay*by-az*bz],-1)
def qrot(x=0,y=0,z=0):                                                  # CFrame.Angles(x,y,z), degrees
    f=lambda a,i:np.array([math.sin(math.radians(a)/2)*(k==i) for k in range(3)]+[math.cos(math.radians(a)/2)])
    return qm(qm(f(x,0),f(y,1)),f(z,2))
def qmat(q):
    x,y,z,w=q;return np.array([[1-2*(y*y+z*z),2*(x*y-z*w),2*(x*z+y*w)],[2*(x*y+z*w),1-2*(x*x+z*z),2*(y*z-x*w)],[2*(x*z-y*w),2*(y*z+x*w),1-2*(x*x+y*y)]])
def matq(m):
    t=m[0,0]+m[1,1]+m[2,2]
    if t>0:s=math.sqrt(t+1)*2;q=[(m[2,1]-m[1,2])/s,(m[0,2]-m[2,0])/s,(m[1,0]-m[0,1])/s,s/4]
    else:
        i=int(np.argmax(np.diag(m)));j,k=(i+1)%3,(i+2)%3;s=math.sqrt(max(1e-12,1+m[i,i]-m[j,j]-m[k,k]))*2;q=[0]*4;q[i]=s/4;q[j]=(m[j,i]+m[i,j])/s;q[k]=(m[k,i]+m[i,k])/s;q[3]=(m[k,j]-m[j,k])/s
    q=np.array(q);return q/np.linalg.norm(q)
def slerp(a,b,u):
    d=(a*b).sum(-1,keepdims=True);b=np.where(d<0,-b,b);d=np.clip(abs(d),0,1);o=np.arccos(d);s=np.sin(o)
    with np.errstate(divide='ignore',invalid='ignore'):r=np.where(s<1e-4,a+(b-a)*u,(np.sin((1-u)*o)*a+np.sin(u*o)*b)/s)
    return r/np.linalg.norm(r,axis=-1,keepdims=True)
def samp(name,t):
    c=CL[name];f=t*c['fps'];lo=c['mk'].get('loop')
    if lo is not None and t>c['len']:t=lo+(t-lo)%max(c['len']-lo,1/c['fps']);f=t*c['fps']
    f=f%(c['n']-1) if c['loop'] else min(max(f,0),c['n']-1);i=int(f);k=min(i+1,c['n']-1);u=f-i
    return slerp(c['Q'][i],c['Q'][k],u),c['P'][i]*(1-u)+c['P'][k]*u
MIR={'Right':'Left','Left':'Right'}
def mirror(q,p):
    o=q.copy()
    for i,n in enumerate(J):
        m=n.replace('Right','@').replace('Left','Right').replace('@','Left');s=q[IX[m]];o[i]=[s[0],-s[1],-s[2],s[3]]
    return o,p*np.array([-1,1,1])
def pose(d,p=(0,0,0)):
    q=np.zeros((15,4));q[:,3]=1
    for n,a in d.items():
        if n=='y':continue
        q[IX[n]]=qrot(*a)
    return q,np.array([0,d.get('y',0),0.]) if 'y' in d else np.array(p,float)
# ---------------------------------------------------------------- the body
B=[("Root",None,(0,0,0),(0,0,0),'LowerTorso',(2,1,1)),("Waist","Root",(0,.65,0),(0,-.5,0),'UpperTorso',(2,1.4,1)),("Neck","Waist",(0,.9,0),(0,-.5537,0),'Head',(1.5,1.5,1.5)),
("Right","Waist",(1.05,.45,0),(-.4,.5,0),'RUA',(.8,1.1,.8)),("Left","Waist",(-1.05,.45,0),(.4,.5,0),'LUA',(.8,1.1,.8)),("RightElbow","Right",(0,-.55,0),(0,.45,0),'RLA',(.76,.95,.76)),("LeftElbow","Left",(0,-.55,0),(0,.45,0),'LLA',(.76,.95,.76)),
("RightWrist","RightElbow",(0,-.48,0),(0,.25,0),'RH',(.72,.5,.72)),("LeftWrist","LeftElbow",(0,-.48,0),(0,.25,0),'LH',(.72,.5,.72)),
("RightHip","Root",(.5,-.55,0),(0,.5,0),'RUL',(.85,1.1,.85)),("LeftHip","Root",(-.5,-.55,0),(0,.5,0),'LUL',(.85,1.1,.85)),("RightKnee","RightHip",(0,-.55,0),(0,.5,0),'RLL',(.8,1.05,.8)),("LeftKnee","LeftHip",(0,-.55,0),(0,.5,0),'LLL',(.8,1.05,.8)),
("RightAnkle","RightKnee",(0,-.5,0),(0,.2,.15),'RF',(.8,.42,1.15)),("LeftAnkle","LeftKnee",(0,-.5,0),(0,.2,.15),'LF',(.8,.42,1.15))]
BI={b[0]:b for b in B};PN={b[4]:i for i,b in enumerate(B)}
def fk(R,P,q,p):
    """R,P the root; q the joints; p the clip's root shift -> 15 (rot, centre)"""
    o={}
    for n,par,c0,c1,_,_s in B:
        m=qmat(q[IX[n]])
        if par is None:r=R@m;c=P+R@np.asarray(p,float)
        else:pr,pc=o[par];r=pr@m;c=pc+pr@np.array(c0)-r@np.array(c1)
        o[n]=(r,c)
    return [o[b[0]] for b in B]
def yawR(d):a=math.radians(d);return np.array([[math.cos(a),0,math.sin(a)],[0,1,0],[-math.sin(a),0,math.cos(a)]])
def eul(p,y,r):return yawR(y)@qmat(qrot(p,0,0))@qmat(qrot(0,0,r))        # facing first, then pitch (+ back), then roll
def leg_ik(R,P,q,p,side,ank,fR):
    """hip, knee, ankle turns that bring the ankle to a place with the foot turned fR"""
    s=1 if side=='Right' else -1;r0=R@qmat(q[0]);c0=P+R@p;hip=c0+r0@np.array([.5*s,-.55,0]);d=ank-hip;L1,L2=1.05,1.0;D=np.linalg.norm(d);D2=min(max(D,.55),L1+L2-.012);dn=d/max(D,1e-6)
    fw=-fR[:,2]*.75-r0[:,2]*.55;fw=fw-dn*(fw@dn);fw/=np.linalg.norm(fw)+1e-9   # the knee goes where foot and body look
    a=math.acos(max(-1,min(1,(L1*L1+D2*D2-L2*L2)/(2*L1*D2))));th=dn*math.cos(a)+fw*math.sin(a);kn=hip+th*L1;sh=hip+dn*D2-kn;sh/=np.linalg.norm(sh)
    def basis(dn_,f):y=-dn_;z=-(f-y*(f@y));z/=np.linalg.norm(z)+1e-9;x=np.cross(y,z);return np.stack([x,y,z],1)
    up=basis(th,fw if abs(fw@th)<.97 else dn);lo=basis(sh,np.cross(np.cross(sh,fw),sh) if abs(fw@sh)<.99 else fw)
    q[IX[side+'Hip']]=matq(r0.T@up);q[IX[side+'Knee']]=matq(up.T@lo);q[IX[side+'Ankle']]=matq(lo.T@fR);return D>L1+L2
EZ={'lin':lambda x:x,'io':lambda x:x*x*(3-2*x),'out':lambda x:1-(1-x)**2,'out3':lambda x:1-(1-x)**3,'in':lambda x:x*x,'in3':lambda x:x**3,'snap':lambda x:1-(1-x)**4}
def cl(x):return min(1,max(0,x))
# ---------------------------------------------------------------- drawing
FC=[((0,1,3,2),(-1,0,0)),((4,6,7,5),(1,0,0)),((0,4,5,1),(0,-1,0)),((2,3,7,6),(0,1,0)),((0,2,6,4),(0,0,-1)),((1,5,7,3),(0,0,1))]
CN=np.array([[x,y,z] for x in(-.5,.5) for y in(-.5,.5) for z in(-.5,.5)])
LI=np.array([.35,.8,.45]);LI/=np.linalg.norm(LI)
def camera(eye,at,fov,roll=0):
    eye=np.array(eye,float);z=eye-np.array(at,float);z/=np.linalg.norm(z);x=np.cross([0,1,0],z);x/=np.linalg.norm(x);y=np.cross(z,x);a=math.radians(roll);R=np.stack([x,y,z],1)@np.array([[math.cos(a),-math.sin(a),0],[math.sin(a),math.cos(a),0],[0,0,1]]);return eye,R,fov
class View:
    def __init__(s,cam,w,h):s.e,s.R,f=cam;s.w,s.h=w,h;s.k=h/2/math.tan(math.radians(f)/2);s.f=[]
    def pr(s,p):q=(np.atleast_2d(p)-s.e)@s.R;z=np.minimum(q[:,2],-.05);return np.stack([s.w/2+q[:,0]*s.k/-z,s.h/2-q[:,1]*s.k/-z],1),-q[:,2]
    def poly(s,v,n,col,bias=0,amb=.42):
        c=v.mean(0)
        if n is not None and (s.e-c)@n<=0:return
        p,z=s.pr(v)
        if z.min()<.1:return
        l=amb+(1-amb)*max(0,(n@LI) if n is not None else 1);s.f.append((z.mean()+bias,p,tuple(int(x*l) for x in col)))
    def box(s,R,c,sz,col,bias=0):
        v=c+(CN*sz)@R.T
        for ix,n in FC:s.poly(v[list(ix)],R@np.array(n,float),col,bias)
    def draw(s,im):
        for z,p,c in sorted(s.f,key=lambda a:-a[0]):q=(p*8).astype(np.int32);cv2.fillConvexPoly(im,q,c,cv2.LINE_AA,3);cv2.polylines(im,[q],True,(24,20,20),1,cv2.LINE_AA,3)
        return im
COL={'me':dict(LowerTorso=(170,160,30),UpperTorso=(190,178,36),Head=(150,205,235),RUA=(190,178,36),LUA=(170,158,30),RLA=(190,178,36),LLA=(170,158,30),RH=(150,205,235),LH=(130,185,215),RUL=(70,42,36),LUL=(60,36,30),RLL=(70,42,36),LLL=(60,36,30),RF=(40,30,30),LF=(40,30,30)),
'foe':dict(LowerTorso=(84,60,44),UpperTorso=(92,66,48),Head=(74,54,40),RUA=(92,66,48),LUA=(80,58,42),RLA=(104,86,72),LLA=(94,76,62),RH=(120,160,205),LH=(110,150,195),RUL=(60,46,38),LUL=(52,40,32),RLL=(84,70,60),LLL=(74,60,50),RF=(34,28,26),LF=(34,28,26))}
def body(V,pt,who,hat=True):
    for i,b in enumerate(B):r,c=pt[i];V.box(r,c,np.array(b[5]),COL[who][b[4]])
    r,c=pt[2]
    for x in(-.32,.32):V.box(r,c+r@np.array([x,.05,-.76]),np.array([.2,.26,.04]),(20,20,20),-.6)
    if who in('me','cl'):V.box(r,c+r@np.array([0,.32,0]),np.array([1.62,.3,1.62]),(230,70,30),-.05);V.box(r,c+r@np.array([0,.8,.05]),np.array([1.56,.35,1.5]),(36,50,70))
    elif hat:
        ap=c+r@np.array([0,1.55,0]);rg=[c+r@np.array([1.45*math.cos(a),.52,1.45*math.sin(a)]) for a in np.linspace(0,2*math.pi,13)]
        for a,b_ in zip(rg,rg[1:]):n=np.cross(b_-a,ap-a);n/=np.linalg.norm(n);n=n if n@(ap-c+0*n)>-9 and n@((a+b_)/2-c)>0 else -n;V.poly(np.array([a,b_,ap]),n,(120,180,214),-.35)
def ground(V,im,y=0,ext=60,st=4):
    im[:]=(214,176,120);hz=np.array([[x,y,z] for x,z in((-400,-400),(400,-400),(400,400),(-400,400))],float)
    e,R=V.e,V.R;n=im.shape
    # the floor: everything under the horizon
    yy,xx=np.mgrid[0:V.h:8,0:V.w:8];d=np.stack([(xx-V.w/2)/V.k,-(yy-V.h/2)/V.k,-np.ones_like(xx,float)],-1)@R.T
    t=(y-e[1])/np.where(abs(d[...,1])<1e-6,-1e-6,d[...,1]);X=e[0]+d[...,0]*t;Z=e[2]+d[...,2]*t;m=(d[...,1]<-1e-4)&(t>0)
    c=np.where(((np.floor(X/st)+np.floor(Z/st))%2==0)[...,None],np.array([150,172,196]),np.array([136,158,182])).astype(np.uint8)
    im[:]=np.where(cv2.resize(m.astype(np.uint8),(V.w,V.h),interpolation=cv2.INTER_NEAREST)[...,None]>0,cv2.resize(c,(V.w,V.h),interpolation=cv2.INTER_NEAREST),im)
def shadow(V,im,pt,y=0):
    for i in(0,1,9,10,11,12,13,14):
        r,c=pt[i];s=B[i][5];v=np.array([[c[0]+dx,y+.02,c[2]+dz] for dx,dz in((-.5,-.5),(.5,-.5),(.5,.5),(-.5,.5))]);p,z=V.pr(v)
        if z.min()>.1:cv2.fillConvexPoly(im,(p*8).astype(np.int32),(96,112,132),cv2.LINE_AA,3)
