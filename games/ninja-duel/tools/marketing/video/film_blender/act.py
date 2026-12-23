"""actors on a timeline: clips, turns added on top, a root that travels, feet that stay where they stand"""
from pz import *
HZ=120
CH=('x','z','y','face','pit','rol','tw')
class Actor:
    def __init__(s,who,x,z,face):s.who=who;s.segs=[];s.adds=[];s.ft=[];s.hops=[];s.start=dict(x=x,z=z,y=0,face=face,pit=0,rol=0,tw=0);s.k={c:[] for c in CH};s.stance=[];s.lift=None;s.paths=[];s.hd=[]
    def clip(s,t,name,at=0,sp=1,bl=.07,ik=1,mir=False,hold=None):assert name in CL,name;s.segs.append(dict(t=t,n=name,at=at,sp=sp,bl=bl,ik=ik,mir=mir,hold=hold));return s
    def pose(s,t,d,bl=.10,ik=1):s.segs.append(dict(t=t,d=pose(d),bl=bl,ik=ik));return s
    def go(s,a,b,ez='io',**k):
        for c,v in k.items():s.k[c].append((a,b,v,ez))
        return s
    def at(s,t,**k):return s.go(t,t,'lin',**k)
    def hop(s,a,b,h,p=1):s.hops.append((a,b,h));return s
    def add(s,a,b,d,up=.08,dn=.12,ez='io'):s.adds.append((a,b,{n:np.array(v,float) for n,v in d.items()},up,dn,ez));return s
    def foot(s,a,b,side,fn,up=.05,dn=.07):s.ft.append((a,b,side,fn,up,dn));return s   # fn(t,root xz,facing) -> sole (x,y,z), yaw, pitch
    def stand(s,t,l=(-.55,-.62),r=(.55,.62)):s.stance.append((t,l,r));return s          # where the feet go: (side, ahead is negative)
    def ch(s,c,t):
        v=s.start[c]
        for a,b,w,ez in s.k[c]:
            if t>=b:v=w
            elif t>=a:v=v+(w-v)*EZ[ez]((t-a)/(b-a))
        return v
    def path(s,a,b,fn):s.paths.append((a,b,fn));return s                # the whole root given by a function: dict(x,y,z,face,pit,rol,tw), y counted from the standing height
    def hand(s,a,b,side,fn,pole=(0,-1,.35),up=.09,dn=.10,wr=0):s.hd.append((a,b,side,fn,np.array(pole,float),up,dn,wr));return s   # the hand's centre goes to fn(t), in the world; pole: where the elbow goes (chest's frame)
    def root(s,t):
        for a,b,fn in s.paths:
            if a<=t<b:o=dict(x=0,y=0,z=0,face=0,pit=0,rol=0,tw=0);o.update(fn(t));return np.array([o['x'],3+o['y'],o['z']],float),o['face'],o['pit'],o['rol'],o['tw']
        y=s.ch('y',t)
        for a,b,h in s.hops:
            if a<t<b:u=(t-a)/(b-a);y+=4*h*u*(1-u)
        return np.array([s.ch('x',t),3+y,s.ch('z',t)]),s.ch('face',t),s.ch('pit',t),s.ch('rol',t),s.ch('tw',t)
    def raw(s,i,t):
        g=s.segs[i]
        if 'd' in g:q,p=g['d']
        else:
            u=g['at']+(t-g['t'])*g['sp'];u=min(u,g['hold']) if g['hold'] is not None else u;q,p=samp(g['n'],max(0,u))
            if g['mir']:q,p=mirror(q,p)
        return q,p,float(g['ik'])
    def mixd(s,t):
        i=max([k for k,g in enumerate(s.segs) if g['t']<=t],default=0);q,p,w=s.raw(i,t);g=s.segs[i];u=(t-g['t'])/max(g['bl'],1e-6)
        n=0
        if u<1 and i>0:
            q0,p0,w0=s.under(i-1,t,0);u=u*u*(3-2*u);q=slerp(q0,q,u);p=p0+(p-p0)*u;w=w0+(w-w0)*u
        q=q.copy()
        for a,b,d,up,dn,ez in s.adds:
            if a<t<b:
                k=EZ[ez](cl((t-a)/up))*EZ['io'](cl((b-t)/dn))
                for n,v in d.items():q[IX[n]]=qm(q[IX[n]],qrot(*(v*k)))
        return q,np.array(p,float),w
    def under(s,i,t,dep):
        q,p,w=s.raw(i,t);g=s.segs[i];u=(t-g['t'])/max(g['bl'],1e-6)
        if u<1 and i>0 and dep<3:q0,p0,w0=s.under(i-1,t,dep+1);u=u*u*(3-2*u);return slerp(q0,q,u),p0+(p-p0)*u,w0+(w-w0)*u
        return q,p,w
    def want(s,t):
        P,f,pi,ro,tw=s.root(t);R=yawR(f+tw if abs(pi)<45 else f);q,p,w=s.mixd(t);l,r=(-.55,-.62),(.55,.62)
        for a,l_,r_ in s.stance:
            if t>=a:l,r=l_,r_
        c=P*np.array([1,0,1])+R@(p*np.array([1,0,1]));o=(R@qmat(q[0]));fy=math.degrees(math.atan2(-o[0,2]*-1,o[2,2])) if False else f+tw
        return {'Left':(c+R@np.array([l[0],0,l[1]]),fy+10),'Right':(c+R@np.array([r[0],0,r[1]]),fy-14)},w,P
    def walk(s,T):
        """the feet: planted until they are too far from where they should be, then one step"""
        n=int(T*HZ)+2;s.tr={'Left':[],'Right':[]};st={};last=None
        for i in range(n):
            t=i/HZ;W,w,P=s.want(t);W2,_,_=s.want(min(t+.10,T))
            for sd in('Left','Right'):
                q=st.get(sd)
                if q is None or w<.02 or i and np.linalg.norm(P-last)>1.0:st[sd]=q=dict(p=W2[sd][0].copy(),y=W2[sd][1],m=None)
                o=st.get('Right' if sd=='Left' else 'Left')
                if q['m'] is None:
                    d=np.linalg.norm(W[sd][0]-q['p']);dy=abs((W[sd][1]-q['y']+180)%360-180);sp=np.linalg.norm(W2[sd][0]-W[sd][0])/.1
                    busy=o is not None and o['m'] is not None and (t-o['m'][0])<.6*o['m'][1]
                    od=np.linalg.norm(W['Right' if sd=='Left' else 'Left'][0]-o['p']) if o else 0
                    if (d>.62 or dy>38) and not busy and (d>=od-.05 or d>1.3 or dy>38):
                        du=max(.09,.17-.006*sp);q['m']=(t,du,q['p'].copy(),q['y'])
                if q['m'] is not None:
                    a,du,p0,y0=q['m'];u=(t-a)/du;G,_,_=s.want(min(max(a+du,t)+.03,T))
                    if u>=1:q['p']=G[sd][0].copy();q['y']=G[sd][1];q['m']=None;s.tr[sd].append((q['p'].copy(),q['y'],0.,0.))
                    else:
                        e=u*u*(3-2*u);dy=(G[sd][1]-y0+180)%360-180;pp=p0+(G[sd][0]-p0)*e;L=np.linalg.norm(G[sd][0]-p0);s.tr[sd].append((pp,y0+dy*e,(.18+.12*min(2,L))*math.sin(math.pi*u),-22*math.sin(math.pi*u)))
                else:s.tr[sd].append((q['p'].copy(),q['y'],0.,0.))
            last=P.copy()
    def floor(s,T):
        """when a clip carries the legs, nothing goes under the ground: the body is lifted by what is missing"""
        n=int(T*HZ)+2;L=np.zeros(n)
        for i in range(0,n,2):
            t=min(i/HZ,T)
            if s.mixd(t)[2]<.6:L[i]=L[min(i+1,n-1)]=max(0,-min((c[1]+(CN*np.array(B[k][5])@r_.T)[:,1].min()) for k,(r_,c) in enumerate(s.parts(t)))+.0)
        w=7;M=np.array([L[max(0,i-w):i+w+1].max() for i in range(n)]);k=np.hanning(2*w+1);k/=k.sum();s.lift=np.convolve(np.pad(M,w,'edge'),k,'valid')
    def full(s,t,arms=True):
        P,f,pi,ro,tw=s.root(t)
        if s.lift is not None:P=P+np.array([0,s.lift[min(len(s.lift)-1,int(t*HZ))],0])
        R=eul(pi,f,ro)
        if tw:R=R@yawR(tw)
        q,p,w=s.mixd(t);q=q.copy()
        i=min(int(t*HZ),len(s.tr['Left'])-2);u=t*HZ-i;legs=q.copy();base=q
        for sd in('Left','Right'):
            a,b=s.tr[sd][i],s.tr[sd][i+1];pos=a[0]+(b[0]-a[0])*u;yaw=a[1]+((b[1]-a[1]+180)%360-180)*u;up=a[2]+(b[2]-a[2])*u;pt=a[3]+(b[3]-a[3])*u;ww=w
            for A,Bb,side,fn,u_,d_ in s.ft:
                if side==sd and A<t<Bb:
                    k=EZ['io'](cl((t-A)/u_))*EZ['io'](cl((Bb-t)/d_));g,gy,gp=fn(t,P,f+tw);pos=pos+(np.array([g[0],0,g[2]])-pos)*k;up=up+(g[1]-up)*k;yaw=yaw+((gy-yaw+180)%360-180)*k;pt=pt+(gp-pt)*k;ww=max(ww,k)
            if ww<=0:continue
            for hl in(0,12,24,36,48,60):                                  # the heel comes up when the leg is at its end
                fR=yawR(yaw)@qmat(qrot(pt-hl,0,0));toe=pos+np.array([0,up,0])+yawR(yaw)@np.array([0,0,-.575]);ank=toe+fR@np.array([0,.41,.725])
                far=leg_ik(R,P,legs,p,sd,ank,fR)
                if not far:break
            for nme in('Hip','Knee','Ankle'):j=IX[sd+nme];base[j]=slerp(q[j],legs[j],ww) if ww<1 else legs[j]
        for a,b,sd,fn,pole,u_,d_,wr in (s.hd if arms else ()):
            if a<t<b:
                k=EZ['io'](cl((t-a)/u_))*EZ['io'](cl((b-t)/d_));r0=R@qmat(base[0]);c0=P+R@p;r1=r0@qmat(base[1]);c1=c0+r0@np.array([0,.65,0])-r1@np.array([0,-.5,0]);S=1 if sd=='Right' else -1
                g=fn(t)
                if g is None:continue
                q1,q2=arm_ik(r1,c1,np.asarray(g,float),S,r1@(pole*np.array([S,1,1])));j,e,w_=IX[sd],IX[sd+'Elbow'],IX[sd+'Wrist'];base[j]=slerp(base[j],q1,k);base[e]=slerp(base[e],q2,k);base[w_]=slerp(base[w_],qrot(wr,0,0),k)
        return R,P,base,p
    def parts(s,t):
        if s.lift is None:return fk(*s.full(t))
        k=round(t*1e5);m=s.__dict__.setdefault('memo',{})
        if k not in m:
            if len(m)>6000:m.clear()
            m[k]=fk(*s.full(t))
        return m[k]
    def bare(s,t):return fk(*s.full(t,False))                             # the body before its hands are sent somewhere
def arm_ik(R1,C1,goal,S,pole):
    """shoulder and elbow turns that bring the hand's centre to a place"""
    sh=C1+R1@np.array([1.05*S,.45,0]);d=goal-sh;D=float(np.clip(np.linalg.norm(d),.80,2.255));c=max(-.80,min(1,(D*D-2.6549)/2.478));th=math.acos(c);h=np.array([.4*S,-1.05-1.18*math.cos(th),-1.18*math.sin(th)]);e=np.array([.4*S,-1.05,0.])
    def fr(a,b):a=a/np.linalg.norm(a);b=b-a*(a@b);n=np.linalg.norm(b);b=b/n if n>1e-6 else np.cross(a,[.3,.5,.8]);b/=np.linalg.norm(b);return np.stack([a,b,np.cross(a,b)],1)
    if th<.02:e=np.array([0,0,.2])
    Rw=fr(d,pole)@fr(h,e).T
    return matq(R1.T@Rw),qrot(math.degrees(th),0,0)
# ---------------------------------------------------------------- how close
def cloud(sz,n=5):
    g=np.linspace(-.5,.5,n);o=[]
    for a in range(3):
        for sg in(-.5,.5):
            for u in g:
                for v in g:p=[0,0,0];p[a]=sg;p[(a+1)%3]=u;p[(a+2)%3]=v;o.append(p)
    return np.array(o)*np.array(sz)
CLD=[cloud(b[5]) for b in B]
def gap(a,ia,b,ib):
    """signed-ish distance between two boxes (negative: inside)"""
    ra,ca=a[ia];rb,cb=b[ib];q=np.abs((ca+CLD[ia]@ra.T-cb)@rb)-np.array(B[ib][5])/2;d=np.linalg.norm(np.maximum(q,0),axis=1)+np.minimum(q.max(1),0);return d.min()
def near(a,ia,b,ibs=range(15)):
    r=[(min(gap(a,ia,b,i),gap(b,i,a,ia)),B[i][4]) for i in ibs];return min(r)
def reach(goal,side,q0=(40,0,0,40),R=None,c=None,tries=1):
    """arm turns (shoulder x,y,z, elbow) that bring the hand to a place in the chest's frame"""
    a=list(q0);sh=B[3 if side=='Right' else 4];el=B[5 if side=='Right' else 6];wr=B[7 if side=='Right' else 8]
    def hand(a):
        r=qmat(qrot(*a[:3]));c=np.array(sh[2])-r@np.array(sh[3]);r2=r@qmat(qrot(a[3]));c2=c+r@np.array(el[2])-r2@np.array(el[3]);return c2+r2@np.array(wr[2])-r2@np.array(wr[3])
    e=lambda a:np.linalg.norm(hand(a)-goal)+.0006*sum(abs(a[i]-q0[i]) for i in range(4));b=e(a)
    for st in(24,12,6,3,1.5):
        for _ in range(4):
            for i in range(4):
                for d in(-1,1):
                    o=a[i];a[i]=min(150,max(0,o+d*st)) if i==3 else o+d*st;v=e(a)
                    if v<b:b=v
                    else:a[i]=o
    return tuple(a),b
