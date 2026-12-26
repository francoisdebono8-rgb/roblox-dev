# Where a hand has to be, on the game's own body (the standard Roblox block body, its joints read in Studio): the angles for poses6.
import numpy as np
from scipy.optimize import minimize
R=np.radians
def rot(e):
    p,y,r=[R(v) for v in e]
    X=np.array([[1,0,0],[0,np.cos(p),-np.sin(p)],[0,np.sin(p),np.cos(p)]]);Y=np.array([[np.cos(y),0,np.sin(y)],[0,1,0],[-np.sin(y),0,np.cos(y)]]);Z=np.array([[np.cos(r),-np.sin(r),0],[np.sin(r),np.cos(r),0],[0,0,1]])
    return Y@X@Z
SH=np.array([1.148,.756,.024]);S1=np.array([-.2905,.4246,-.0936]);E0=np.array([.1332,-.30,-.0936]);E1=np.array([-.1751,.3701,.0011]);W0=np.array([.0856,-.5651,-.2559]);W1=np.array([-.0556,.2925,.1556])
def arm(v):   # shoulder p,y,r  elbow p,y,r  wrist p,y,r -> elbow, wrist, hand, hand turn (upper torso's space, right arm)
    A=rot(v[:3]);a=SH-A@S1;B=A@rot(v[3:6]);e=a+A@E0;b=e-B@E1;w=b+B@W0;C=B@rot(v[6:9]);h=w-C@W1
    return e,w,h,C
def solve(hand,down,palm=None,x0=(48,0,-32,74,0,-24,3,0,-3),lim=None):
    lo=np.array([-40,-60,-70,0,-25,-45,-35,-40,-35]);hi=np.array([170,60,40,125,25,10,45,40,35])
    down=np.array(down)/np.linalg.norm(down)
    def f(v):
        e,w,h,C=arm(v);c=((h-hand)**2).sum()*12+ (1-(-C[:,1])@down)*2.2
        if palm is not None: p=np.array(palm)/np.linalg.norm(palm);c+=(1-(-C[:,0])@p)*1.0
        c+=(np.maximum(0,.2-e[0]+.9)**2)*2+.00004*(v[4]**2+v[6]**2+v[7]**2+v[8]**2)+.00002*(v[1]**2)
        c+=(np.maximum(0,lo-v)**2+np.maximum(0,v-hi)**2).sum()*.01
        return c
    best=min((minimize(f,np.array(x0)+np.random.default_rng(i).normal(0,18,9)*(i>0),method="Powell",options=dict(maxiter=60)) for i in range(8)),key=lambda r:r.fun)
    e,w,h,C=arm(best.x);print(np.round(best.fun,3),"angles",[int(round(a)) for a in best.x],"elbow",e.round(2),"hand",h.round(2),"fingers",(-C[:,1]).round(2),"inner",(-C[:,0]).round(2))
    return best.x
if __name__=="__main__":
    print("seal");solve(np.array([.46,.42,-1.38]),(-.55,.62,-.3),(-.8,-.5,0))
    print("coin");solve(np.array([.62,.35,-1.35]),(-.35,.35,-.85),(-.9,-.3,0))
    print("coinup");solve(np.array([.62,.62,-1.42]),(-.35,.5,-.8),(-.9,-.3,0))
    print("tug R");solve(np.array([-.55,.05,-1.2]),(-.95,-.1,-.2))
