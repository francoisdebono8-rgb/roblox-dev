import sys;sys.path.insert(0,"/tmp/dz")
from pose import *
from ink import *
import cv2
#      clip,frame,face,thumb,extra, camera, looks at, lens
F={
"nice":("Victory.NiceGuy",12,"wink","Right",{"Neck":(0,-4,6)},(-2.2,11,1.1),(.0,0,1.55),88,(.35,.75,.6)),
"seal":("Victory.CalmSeal",12,"focus",None,{"Neck":(-4,14,0),"Right":(0,0,-12)},(3.2,10.4,2.4),(-.05,0,1.72),88,(.5,.75,.6)),
"easy":("Victory.TooEasy",13,"calm",None,{"Neck":(-6,0,-8)},(-4.2,10.6,1.6),(0,0,1.38),82,(-.2,.8,.7)),
"sky":("Victory.ToTheSky",13,"joy",None,{"Neck":(2,0,0)},(-2.6,11,.2),(-.30,0,2.15),68,(.4,.8,.6)),
"tired":("Victory.NotTired",13,"calm",None,{},(7.4,-7.0,2.4),(0,0,1.55),80,(.8,-.65,.75)),
"hungry":("Victory.StillHungry",13,"focus",None,{"Neck":(2,0,0)},(-1.6,11,1.0),(0.05,0,.75),68,(.4,.8,.65)),
}
R=int(sys.argv[1]);only=sys.argv[2].split(",") if len(sys.argv)>2 else list(F)
for n in only:
    c,i,face,th,ex,cam,at,le,sun=F[n];build(c,i,face,ex,thumb=th);shoot(n,cam,at,le,R,sun)
    q=R/900;cv2.imwrite(f"p/{n}_a.png",comp(f"p/{n}.exr",0,w=max(2,round(3*q)),out=round(7*q),rgba=True,shade=(.70,.62,.80)))
    cv2.imwrite(f"p/{n}_b.png",ink_style(f"p/{n}.exr",max(2,round(3*q)),round(6*q)))
    cv2.imwrite(f"p/{n}_c.png",sticker(comp(f"p/{n}.exr",0,w=max(2,round(3*q)),out=round(9*q),rgba=True,shade=(.80,.62,.70),ink=(38,28,52)),round(18*q)))
def sheet(sfx,bg):
    r=[]
    for n in F:
        im=cv2.imread(f"p/{n}_{sfx}.png",-1).astype(np.float32);a=im[...,3:]/255;r.append(cv2.resize((im[...,:3]*a+np.array(bg)*(1-a)).astype(np.uint8),(420,420),interpolation=cv2.INTER_AREA))
    return np.hstack(r)
cv2.imwrite("p/sheet.jpg",np.vstack([sheet("a",(240,232,226)),sheet("b",(245,247,247)),sheet("c",(200,220,250))]))
