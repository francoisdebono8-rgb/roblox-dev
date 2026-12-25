# what he does (his joints, degrees): the start is always his stance, so any act may be left half way
from hero import *
R0=dict(Waist=(0,-6,2),Neck=(2,10,-4),Right=(6,0,7),Left=(-10,0,-7),RightElbow=(20,0,0),LeftElbow=(34,0,0),RightHip=(0,-8,5),LeftHip=(4,10,-6))
def mix(a,b,u):
    k=set(a)|set(b);z=(0,0,0);return {n:tuple(p+(q-p)*u for p,q in zip(a.get(n,z),b.get(n,z))) for n in k}
def D(**k): o=dict(R0);o.update(k);return o
COL=D(Right=(46,0,-34),RightElbow=(112,0,-22),Left=(40,0,32),LeftElbow=(112,0,22),Neck=(-6,4,-2),Waist=(2,-4,1))
COL2=D(Right=(40,0,-26),RightElbow=(108,0,-16),Left=(34,0,24),LeftElbow=(108,0,16),Neck=(8,8,-6),Waist=(-4,-4,2))
SLV=D(Left=(62,0,16),LeftElbow=(74,0,30),Neck=(-14,-24,4),Waist=(0,-10,0),Right=(30,0,-6),RightElbow=(70,0,-34))
SLV2=D(Left=(66,0,4),LeftElbow=(60,0,34),Neck=(-10,-28,8),Waist=(0,-12,-2),Right=(16,0,2),RightElbow=(50,0,-20))
JOY0=D(Right=(-20,0,14),RightElbow=(80,0,0),Left=(-20,0,-14),LeftElbow=(80,0,0),Waist=(8,-4,0),Neck=(-8,6,0))
JOY=D(Right=(172,0,8),RightElbow=(24,0,0),Left=(24,0,-26),LeftElbow=(104,0,0),Waist=(-8,-8,4),Neck=(12,8,-6))
ACT={"collar":[(R0,"calm",0),(COL,"calm",4),(COL2,"smug",7)],"sleeve":[(R0,"calm",0),(SLV,"look",4),(SLV2,"joy",7)],"joy":[(R0,"calm",0),(JOY0,"shut",2),(JOY,"joy",6),(mix(JOY,R0,.08),"joy",7)]}
def ease(t): return t*t*(3-2*t)
def at(act,i):
    K_=ACT[act]
    for (a,fa,ta),(b,fb,tb) in zip(K_,K_[1:]):
        if i<=tb: u=(i-ta)/(tb-ta);return mix(a,b,ease(u)),(fb if u>.45 else fa)
    return K_[-1][0],K_[-1][1]
CAMH=((-.4,13.5,1.55),(0,0,.12),58)
def frame(path,j,face,top,tint=None,size=(600,860),sm=12,cam=CAMH,clip=None,ci=0,hair="HairShort"):
    wipe();M=mats(clip,ci,j);person(M,face,hair,top,tint);setup(size[0],sm,*cam,size=size);shot(path)
CRIM={"body":lin((204,44,52)),"slR":lin((204,44,52)),"slL":lin((204,44,52)),"hem":lin((36,34,44)),"cuffR":lin((36,34,44)),"cuffL":lin((36,34,44)),"bandR":lin((36,34,44)),"bandL":lin((36,34,44)),"collar":lin((36,34,44)),"zip":lin((36,34,44)),"yk":lin((36,34,44)),"yk2":lin((36,34,44))}
if __name__=="__main__":
    import cv2
    L=[]
    for a,i in (("collar",4),("collar",7),("sleeve",4),("sleeve",7),("joy",2),("joy",7)):
        j,f=at(a,i);frame("h/a.png",j,f,"jacket",CRIM if a=="sleeve" else None,(300,430),6);im=cv2.imread("h/a.png",-1).astype(float);q=im[...,3:]/255;L.append(im[...,:3]*q+225*(1-q))
    cv2.imwrite("h/acts.jpg",np.hstack(L))
