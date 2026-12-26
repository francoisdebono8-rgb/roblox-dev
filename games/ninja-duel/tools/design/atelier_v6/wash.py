# Ink: what a brush does to paper. own/<name>_b.png (the five drawings, brushed), ink/<mask>.png (alpha masks: the wash of the menu, splashes, the far ridges)
import numpy as np,cv2,math,os,sys
sys.path.insert(0,"/tmp/dz/v5")
R=np.random.RandomState
def noise(h,w,sx,sy,seed):
    q=R(seed).rand(max(2,int(h/sy)+3),max(2,int(w/sx)+3)).astype(np.float32);return cv2.resize(q,(w,h),interpolation=cv2.INTER_CUBIC)
def sm(x,a,b): t=np.clip((x-a)/(b-a),0,1);return t*t*(3-2*t)
def fib(h,w,seed,ang=0):
    """the bristles: long thin streaks"""
    n=.55*noise(h,w,w*.6,2.2,seed)+.30*noise(h,w,w*.25,5,seed+1)+.15*noise(h,w,w*.1,1.2,seed+2)
    if ang: n=cv2.warpAffine(n,cv2.getRotationMatrix2D((w/2,h/2),ang,1.3),(w,h),borderMode=cv2.BORDER_REFLECT)
    return (n-n.min())/(n.max()-n.min())
def brushed(im,seed=1):
    h,w=im.shape[:2];dx=(noise(h,w,70,70,seed)-.5)*9+(noise(h,w,23,23,seed+3)-.5)*1.6;dy=(noise(h,w,70,70,seed+1)-.5)*9+(noise(h,w,23,23,seed+4)-.5)*1.6
    y,x=np.mgrid[0:h,0:w].astype(np.float32);p=im.astype(np.float32);a=p[...,3:]/255;p=np.dstack([p[...,:3]*a,a*255]);p=cv2.remap(p,x+dx,y+dy,cv2.INTER_LINEAR);a=np.maximum(p[...,3:]/255,1e-3);c=np.clip(p[...,:3]/a,0,255)
    lum=c.mean(2);dark=sm(-lum,-120,-50);f=fib(h,w,seed+7,-24);dry=sm(f,.56,.80)*dark
    c+=(np.array([150,146,140])-c)*(dry*.55)[...,None]
    # the paper shows in the greys as a wash, not a flat tone
    g=sm(lum,150,190)*sm(-lum,-236,-215);c+=((noise(h,w,60,60,seed+9)-.5)*46*g)[...,None]
    return np.dstack([c,p[...,3]]).clip(0,255).astype(np.uint8)
def sweep(h,w,P,W,seed,dry=.5,taper=.5,start=.04):
    """one big stroke along P (fractions): bristles laid along it, running dry at its end"""
    from lang import cr
    if h==w: P=[(.5+(x-.5)*.84,.5+(y-.5)*.84) for x,y in P];W*=.9   # (all of it inside its sheet)
    q=cr([(x*w,y*h) for x,y in P],60);d=np.gradient(q,axis=0);d/=np.linalg.norm(d,axis=1)[:,None];n=np.c_[-d[:,1],d[:,0]];s=np.r_[0,np.cumsum(np.linalg.norm(np.diff(q,axis=0),axis=1))];s/=s[-1]
    r=R(seed);m=np.zeros((h,w),np.float32);N=int(W*h/2.0)
    a0=r.uniform(0,start,N);b0=1-r.uniform(0,1,N)**2.2*dry;lo=np.convolve(r.uniform(-1,1,N+20),np.ones(9)/9,"same")[10:-10]
    for i in range(N):
        v=2*(i+.5)/N-1;wd=W*h/2*(1-taper*s**1.5)*(1+.10*lo[i]);e=(1-abs(v)**2.4)*.12;A,B=a0[i]+(.07-e*.5),b0[i]-(.10-e*.8)
        gap=r.uniform(0,1)<.10+.2*abs(v);k=(s>=A)&(s<=B)
        if k.sum()<3: continue
        p=q+n*(v*wd)[:,None];t=(s-A)/max(B-A,.01);al=np.clip((1-t)/.25,0,1)*(.55 if gap else 1)*r.uniform(.78,1)
        pp=p[k];aa=al[k]
        for j in range(len(pp)-1): cv2.line(m,tuple(int(z*8) for z in pp[j]),tuple(int(z*8) for z in pp[j+1]),float(aa[j]),2,cv2.LINE_AA,3)
    return np.clip(cv2.GaussianBlur(m,(0,0),.7),0,1)
def drops(h,w,at,n,spread,seed,ang=0):
    r=R(seed);m=np.zeros((h,w),np.float32)
    for i in range(n):
        d=abs(r.normal())*spread*h;a=ang+r.normal()*.5;x,y=at[0]*w+math.cos(a)*d,at[1]*h+math.sin(a)*d;s=max(.8,r.exponential(5)*(1-min(.8,d/(spread*h*3))))
        cv2.ellipse(m,(int(x*8),int(y*8)),(int(s*8*r.uniform(1,1.9)),int(s*8)),math.degrees(a),0,360,1,-1,cv2.LINE_AA,3)
    return m
def panel(h=512,w=512,seed=5):
    """the wash of the menu: full at the right, laid by strokes from the right edge that run dry over the street"""
    x=np.linspace(0,1,w)[None].repeat(h,0);edge=.26+.20*(noise(h,w,w*3,h*.10,seed)-.5)+.12*(noise(h,w,w*3,16,seed+1)-.5)+.07*(noise(h,w,w*3,3,seed+2)-.5)
    y=np.linspace(0,1,h)[:,None];edge+=.10*(1-y)-.03
    m=sm(x,edge-.03,edge+.10);f=fib(h,w,seed+4,3);dry=sm(x,edge+.62,edge+.02);m*=1-.75*dry*sm(f,.46,.70)
    pool=.80+.20*noise(h,w,150,120,seed+8);return np.clip(m*pool,0,1)
def ridges(h=400,w=1000,seed=3):
    """the cliffs and the forest behind the village, in four washes: each ridge dark at its crest, lost in its mist"""
    m=np.zeros((h,w),np.float32);X=np.arange(w);Y=np.arange(h)[:,None]
    for k,(b,A,t,fr) in enumerate(((.30,.17,.30,3),(.47,.14,.42,4),(.63,.11,.58,6),(.80,.08,.80,9))):
        q=R(seed+k*11);c=sum(np.interp(X,np.linspace(0,w,int(fr*2**o)+2),q.uniform(-1,1,int(fr*2**o)+2))*.62**o for o in range(6));crest=h*(b-A*c*.8)
        d=(Y-crest)/h;body=sm(d,-.002,.006)*np.exp(-np.maximum(d,0)/(.10+.05*k));st=fib(h,w,seed+k,0).T[:h,:] if False else cv2.resize(noise(h//4,w,3.4,60,seed+k+40),(w,h))
        body*=.66+.34*st;m=m*(1-sm(d,-.002,.01)*.72)+body*t
        if k>=2:   # pines along the crest
            for i in range(26 if k==2 else 34):
                px=q.uniform(0,w);py=np.interp(px,X,crest);H=h*q.uniform(.045,.10)*(1+.4*(k-2));L=np.zeros_like(m[:1])
                P=[(px,py-H)]+[(px+sg*(H*.05+H*.30*(a_/6)*(1.25 if b_ else .62)*q.uniform(.75,1.2)),py-H+H*1.02*(a_+(.55 if b_ else .35))/6.4) for sg in (1,) for a_ in range(6) for b_ in (1,0)]
                P+=[(px+H*.05,py+2),(px-H*.05,py+2)]+[(px-(H*.05+H*.30*(a_/6)*(1.25 if b_ else .62)*q.uniform(.75,1.2)),py-H+H*1.02*(a_+(.55 if b_ else .35))/6.4) for a_ in range(5,-1,-1) for b_ in (0,1)]
                cv2.fillPoly(m,[np.array([(int(x_*8),int(y_*8)) for x_,y_ in P])],t*q.uniform(.85,1.05),cv2.LINE_AA,3)
    e=np.minimum(X,w-1-X)/w;return np.clip(m*sm(e,0,.10)[None]*sm(1-Y/h,0,.10),0,1)
if __name__=="__main__":
    os.makedirs("ink",exist_ok=True)
    for i,n in enumerate(("duels","techniques","dressing","map","shop","settings")): cv2.imwrite(f"own/{n}_b.png",brushed(cv2.imread(f"own/{n}.png",-1),i*17+3))
    A=(900,900);o={}
    o["panel"]=panel(1024,1024);o["ridges"]=ridges(520,1300)
    o["sp_duels"]=np.maximum(np.maximum(sweep(*A,[(.04,.80),(.40,.52),(.97,.16)],.30,1,.7),sweep(*A,[(.96,.86),(.60,.60),(.05,.22)],.16,2,.8)*.9),drops(*A,(.80,.24),60,.16,4,-.5))
    o["sp_techniques"]=np.maximum(sweep(*A,[(.10,.16),(.62,.10),(.90,.44),(.62,.86),(.16,.84)],.27,3,.6),drops(*A,(.22,.82),44,.13,6,2.9))
    o["sp_dressing"]=np.maximum(np.maximum(sweep(*A,[(.03,.34),(.5,.28),(.97,.36)],.24,4,.7),sweep(*A,[(.95,.60),(.5,.58),(.06,.70)],.24,5,.7)),drops(*A,(.9,.36),36,.12,8,0))
    o["sp_map"]=np.maximum(sweep(*A,[(.0,.84),(.45,.78),(1.0,.86)],.20,6,.5),sweep(*A,[(.10,.30),(.5,.10),(.92,.32)],.18,7,.8)*.8)
    o["sp_shop"]=np.maximum(sweep(*A,[(.92,.20),(.42,.10),(.08,.46),(.34,.86),(.90,.82)],.25,8,.6),drops(*A,(.88,.8),40,.12,9,.3))
    o["sp_settings"]=np.maximum(np.maximum(sweep(*A,[(.06,.62),(.26,.20),(.62,.10),(.92,.36)],.21,13,.6),sweep(*A,[(.94,.50),(.76,.84),(.40,.92),(.12,.74)],.17,14,.7)*.85),drops(*A,(.14,.24),40,.13,15,-2.4))
    o["stroke"]=sweep(220,1200,[(.01,.52),(.5,.46),(.99,.50)],.78,12,.45,.35)
    for k,v in o.items(): cv2.imwrite(f"ink/{k}.png",(v*255).astype(np.uint8))
    L=[]
    for n in ("duels","techniques","dressing","map","shop","settings"):
        a=cv2.imread(f"own/{n}_b.png",-1).astype(float);bg=np.zeros((900,900,3))+[206,221,238];s=o["sp_"+n][...,None];bg=bg*(1-s*.9)+np.array([74,44,30])*s*.9;q=a[...,3:]/255;L.append(cv2.resize(a[...,:3]*q+bg*(1-q),(420,420),interpolation=cv2.INTER_AREA))
    cv2.imwrite("v.jpg",np.hstack(L))
    p=cv2.resize(o["panel"],(900,900));r=np.zeros((900,1300));r[:520]=o["ridges"];r[600:820,:1200]=o["stroke"];cv2.imwrite("t.jpg",np.hstack([255-p*255,255-r*255]))
