# the six victory poses: worked out from his stance to the clip's own moment (3D for the scene, cel for the plates)
from acts import *
import ink,cv2
PO={"nice":("Victory.NiceGuy",12,"wink",{"Neck":(0,-4,6)}),"seal":("Victory.CalmSeal",12,"focus",{"Neck":(-4,14,0),"Right":(0,0,-12)}),"easy":("Victory.TooEasy",13,"smug",{"Neck":(-6,0,-8)}),"sky":("Victory.ToTheSky",13,"joy",{"Neck":(2,0,0)}),"tired":("Victory.NotTired",13,"smug",{}),"hungry":("Victory.StillHungry",13,"focus",{"Neck":(2,0,0)})}
def quats(clip,i,ex):
    j=P[clip][i]["j"] if clip else {};o={}
    for n in PIV:
        c=j.get(n);R=Matrix(((c[3],c[4],c[5]),(c[6],c[7],c[8]),(c[9],c[10],c[11]))) if c else Matrix.Identity(3);t=c[1] if (c and n=="Root") else 0
        if n in ex: e=ex[n];R=R@Matrix.Rotation(math.radians(e[1]),3,"Y")@Matrix.Rotation(math.radians(e[0]),3,"X")@Matrix.Rotation(math.radians(e[2]),3,"Z")
        o[n]=(R.to_quaternion(),t)
    return o
def chain(A,B,u):
    M={}
    def g(n):
        if n in M: return M[n]
        q=A[n][0].slerp(B[n][0],u);y=A[n][1]*(1-u)+B[n][1]*u;T=lambda v:Matrix.Translation(Vector(v));par=g(CH[n]) if n in CH else Matrix.Identity(4);M[n]=par@T(PIV[n])@T((0,y,0))@q.to_matrix().to_4x4()@T([-x for x in PIV[n]]);return M[n]
    for n in PIV: g(n)
    return M
def thumb(M):
    hc=M["RightWrist"]@Vector((1.52,-.60,0));Rz=Matrix.Rotation(math.radians(-30),3,"Z");sk=M_("th",SKIN,.55,sheen=.1)
    PZ.tube("thumb",rbox(0,0,.62,0,.20,.21,2.3,.19),lambda v:hc+Rz@v+Vector((.20,.14,.02)),sk)
    dk=M_("kn",(150,96,70),.7,ao=False)
    for q in range(3): y=.14-.19*q;PZ.obj("k",[hc+Vector((x,y+d,-.462)) for x,d in ((-.30,-.014),(.22,-.014),(.22,.014),(-.30,.014))],[(0,1,2,3)],dk)
def his(n,u,face=None):
    c,i,f,ex=PO[n];wipe();M=chain(quats(None,0,R0),quats(c,i,ex),u);person(M,face or (f if u>.5 else "shut"),"HairShort","jacket")
    if n=="nice" and u>.5: thumb(M)
    return M
def cel(n,cam,at,le,sun,R,path):
    shoot("x",cam,at,le,R,sun);a=ink.comp("/tmp/dz/p/x.exr",0,w=2,out=max(4,round(R/150)),rgba=True,shade=(.72,.60,.82));cv2.imwrite(path,a);cv2.imwrite(path.replace(".png","_ink.png"),ink.ink_style("/tmp/dz/p/x.exr",2,max(4,round(R/160))))
CEL={"nice":((-2.2,11,1.1),(.0,0,1.45),84,(.35,.75,.6)),"seal":((3.2,10.4,2.4),(-.05,0,1.62),84,(.5,.75,.6)),"easy":((-4.2,10.6,1.6),(0,0,1.28),78,(-.2,.8,.7)),"sky":((-2.6,11,.2),(-.30,0,2.05),66,(.4,.8,.6)),"tired":((7.4,-7.0,2.4),(0,0,1.45),76,(.8,-.65,.75)),"hungry":((-1.6,11,1.0),(0.05,0,.65),64,(.4,.8,.65))}
if __name__=="__main__":
    os.makedirs("c",exist_ok=True)
    if sys.argv[1]=="cel":
        for n in PO: his(n,1);cel(n,*CEL[n],720,f"c/{n}.png");print("OK",n,flush=True)
        # the heroes of the plates: near, low, a hand towards the reader
        for n,f,cam,at,le,sun in (("hero_col","smug",(2.6,8.6,-1.2),(0,0,1.15),46,(.6,.7,.6)),):
            wipe();M=mats(None,0,{**COL2,"Neck":(4,-16,-10),"Waist":(-4,-14,4)});person(M,f,"HairShort","jacket");cel(n,cam,at,le,sun,1300,f"c/{n}.png");print("OK",n,flush=True)
        his("nice",1);thumb;cel("nice",(-1.6,8.2,-.6),(.35,0,1.35),44,(.35,.75,.6),1300,"c/hero_nice.png");print("OK hero_nice",flush=True)
    else:
        for n in PO:
            for k,u in enumerate((.45,.85,1.0)):
                p=f"f/pose_{n}_{k+1}.png"
                if not os.path.exists(p): his(n,u);setup(560,10,*CAMH,size=(560,840));shot(p)
            print("OK",n,flush=True)
