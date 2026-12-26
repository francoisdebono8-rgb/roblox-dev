# The other gestures, brushed the same way: ink/<name>.png (640 x 960)
import sys,json,os;sys.path.insert(0,"/tmp/dz/v5")
from poses3 import *
import poses3 as P3
P.update(json.load(open("/tmp/dz/poses_more.json")))
def peak(c):
    def reach(j): return sum(math.acos(max(-1,min(1,(q[3]+q[7]+q[11]-1)/2)))*(2 if n in("Waist","Root") else 1) for n,q in j.items())
    r=[reach(f["j"]) for f in P[c]];return max(range(3,21),key=lambda i:r[i])
MORE={"twirl":("Victory.KunaiTwirl",None,"smug",{}),"bow":("Victory.Bow",None,"shut",{}),"laugh":("Emote.Laugh",None,"joy",{}),"signs":("Emote.HandSeals",None,"focus",{}),"stretch":("Emote.Stretch",None,"shut",{}),"meditate":("Emote.Meditate",None,"shut",{}),"pushups":("Emote.PushUps",None,"focus",{}),"wave":("Emote.Wave",None,"joy",{})}
CAMS={"bow":((9.5,5.2,1.4),(0,1.3,.9),60,(.6,.6,.7)),"pushups":((9.8,4.6,.6),(0,.9,-1.9),46,(.6,.6,.7)),"meditate":((-2.2,11,1.1),(0,0,-.4),84,(.35,.75,.6)),"stretch":((-2.6,11,.4),(0,0,1.6),72,(.4,.8,.6)),"wave":((-2.6,11,.4),(0,0,1.7),74,(.4,.8,.6))}
def fit(n):
    """the same brush as the first six: his bands in the shop's navy, the foot of the drawing left ragged"""
    a=cv2.imread(f"c/{n}_ink.png",-1);y,x=np.where(a[...,3]>20);a=a[y.min():y.max()+1,x.min():x.max()+1];cut=y.max()>=716
    r=a[...,2].astype(int)-a[...,1];m=np.clip((r-40)/70,0,1)[...,None];a=a.copy();a[...,:3]=(a[...,:3]*(1-m)+np.array([132,62,44])*m).astype(np.uint8)
    s=min(600/a.shape[1],700/a.shape[0]);a=cv2.resize(a,None,fx=s,fy=s,interpolation=cv2.INTER_AREA if s<1 else cv2.INTER_CUBIC);h,w=a.shape[:2]
    if cut:
        q=np.random.RandomState(3);e=np.interp(np.arange(w),np.arange(0,w+14,14),q.uniform(0,34,len(range(0,w+14,14))))+q.uniform(0,3,w)
        a[np.arange(h)[:,None]>(h-1-e)[None]]=0
    o=np.zeros((960,640,4),np.uint8);t=(960-h)//2+40;o[t:t+h,(640-w)//2:(640-w)//2+w]=a;cv2.imwrite(f"ink/{n}.png",o)
os.makedirs("c",exist_ok=True)
for n in (sys.argv[1].split(",") if len(sys.argv)>1 else MORE):
    c,i,f,ex=MORE[n];i=i or peak(c);PO[n]=(c,i,f,ex)
    his(n,1);cam,at_,le,sun=CAMS.get(n,((-2.2,11,1.1),(0,0,1.45),84,(.35,.75,.6)))
    cel(n,cam,at_,le,sun,720,f"c/{n}.png")
    fit(n)
    print("OK",n,i,flush=True)
