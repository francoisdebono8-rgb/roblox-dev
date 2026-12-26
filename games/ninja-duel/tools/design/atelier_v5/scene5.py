import sys
from set5 import *
import acts
from acts import R0,CRIM,at as act_at
from thumbs import hanger
TOP6=["tunic","highcollar","jacket","haori","gi"]
POSE5=["nice","seal","easy","sky","tired"]
def move(before,mat):
    for o in bpy.data.objects:
        if o not in before and o.type=="MESH": o.matrix_world=mat@o.matrix_world
def rail_garments(sel,xs,y,z,big=.74,small=.60,red=False,ang=50):
    for i,n in enumerate(TOP6):
        b=set(bpy.data.objects);M=mats(None,0,dict(Right=(0,0,11),Left=(0,0,-11),RightElbow=(0,0,-4),LeftElbow=(0,0,4)))
        for S,q in (("Right",-1),("Left",1)):
            T=Matrix.Translation(Vector((q*.24,-.07,0)))
            for k in (S,S+"Elbow",S+"Wrist"):
                if k in M: M[k]=T@M[k]
        dress(n,M,CRIM if red and n=="jacket" else None);hanger();on=i==sel;s=big if on else small
        bpy.context.view_layer.update()
        move(b,Matrix.Translation((xs[i],y+(.75 if on else 0),z))@Matrix.Rotation(math.radians(-8 if on else -(180-ang) if False else (-ang)),4,"Z")@Matrix.Scale(s,4)@Matrix.Translation((0,0,-2.52)))
def him(x,j,face,top,tint=None,hair="HairShort",y=0,turn=0,clip=None,ci=0,z=.16):
    b=set(bpy.data.objects);M=mats(clip,ci,j);person(M,face,hair,top,tint);bpy.context.view_layer.update()
    zs=[(o.matrix_world@v.co).z for o in bpy.data.objects if o not in b and o.type=="MESH" for v in o.data.vertices];move(b,Matrix.Translation((x,y,FLOOR+z-min(zs)))@Matrix.Rotation(math.radians(turn),4,"Z"))
def slots(sel,f0,f1,wsel,n=5):
    r=(f1-f0-wsel)/(n-1);x=f0;o=[]
    for i in range(n): w=wsel if i==sel else r;o.append(x+w/2);x+=w
    return o
def place():
    shell5();gate5();lintel();yard();street();dais();z=chest();spools(z);tape((GX1-.02,-4.45,2.6));shears((GX1-.30,-4.45,1.1));lamp((8.3,-2.2,FLOOR),.9);rod(9.2,.8,-4.4,4.30);rod(GX1-.5,-10,-3.5,3.98,.085,"Rail");return z
def sun5():
    light(4.2);l=bpy.data.lights.new("w","AREA");l.energy=260;l.size=5;l.color=(1,.93,.84);o=bpy.data.objects.new("w",l);o.location=(-4,3.5,5.5);o.rotation_euler=(Vector((-4.5,-4.8,1))-Vector((-4,3.5,5.5))).to_track_quat("-Z","Y").to_euler();bpy.context.scene.collection.objects.link(o)

DESK=dict(cam=CAMV,asp=16/9,him=(.236,-1.75),rod=(.015,.462,.075,-4.4),pan=1.42,rail=(.522,.992,.105,-3.5),wsel=.245,big=.84,small=.60,rolls=(.512,-2.75))
TEL=dict(cam=((-1.45,8.9,1.75),-1.0,27.1),asp=844/390,him=(.175,-1.7),rod=(.055,.945,-.03,-2.4),pan=1.0,rail=(.385,.975,.235,-3.2),wsel=.27,big=.78,small=.56,rolls=None)
def scene(L,sel,face,j,red=False,kind=1,n=11,hero=True,clip=None,ci=0,top=None,garm=True):
    C,a=L["cam"],L["asp"];wipe();shell5();gate5();lintel();yard();street();z=chest();spools(z);tape((GX1+.02,-4.45,2.5));lamp((7.7,-3.6,FLOOR),.8)
    f0,f1,fy,y=L["rod"];x0,x1=unproj(f0,fy,y,a,C)[0],unproj(f1,fy,y,a,C)[0];zr=unproj(.3,fy,y,a,C)[2];rod(x0+.5,x1-.45,y,zr)
    for k in range(n): pan(k,n,x0,x1,y,zr,L["pan"]*(1.13 if k==kind else 1),(238,228,206) if k==kind else (46,66,126),.6)
    f0,f1,fy,y=L["rail"];zr=unproj(.7,fy,y,a,C)[2];rod(unproj(f0-.012,fy,y,a,C)[0],-12,y,zr,.085,"Rail")
    if garm=="linen":
        X=[unproj(f,fy,y,a,C)[0] for f in slots(sel,f0,f1,L["wsel"]*.86)]
        for i,k in enumerate(POSE5): on=i==sel;linen(X[i],y+(.5 if on else 0),zr,L["big"]*(2.9 if on else 2.3),L["big"]*(4.1 if on else 3.5),k,0 if on else 50,i)
    elif garm: rail_garments(sel,[unproj(f,fy,y,a,C)[0] for f in slots(sel,f0,f1,L["wsel"])],y,zr+.03,L["big"],L["small"],red)
    if L["rolls"] and sel==2 and garm!="linen":
        for k,c in enumerate(((236,120,30),(196,44,44))): roll_cut(unproj(L["rolls"][0]+.035,.7,L["rolls"][1],a,C)[0]-k*.86,L["rolls"][1],z,c)
    f,y=L["him"];x=unproj(f,.9,y,a,C)[0];dais(x)
    for o in bpy.data.objects:
        if PIECE.get(o.name)=="Dais": o.location.y=y-.1
    if hero: him(x,j,face,top or TOP6[sel],CRIM if red else None,y=y,clip=clip,ci=ci)
    sun5()
def pic(L,out,W,sm,*a,**k):
    scene(L,*a,**k);cam((W,round(W/L["asp"])),sm,at=L["cam"],fstop=1.0);shot(out)

HAIR=dict(DESK);HAIR["cam"]=((1.55,9.6,1.95),-1.0,27.1)
J=dict(desk=(DESK,(2,"calm",R0),{}),haori=(DESK,(3,"smug",act_at("collar",7)[0]),{}),red=(DESK,(2,"joy",act_at("sleeve",7)[0]),dict(red=True)),joy=(DESK,(2,"joy",act_at("joy",7)[0]),{}),
 tel=(TEL,(2,"calm",R0),{}),telhaori=(TEL,(3,"smug",act_at("collar",7)[0]),{}))
def pose_kw(n):
    from poses3 import PO
    return PO[n]
if __name__=="__main__":
    W,sm=int(sys.argv[2]),int(sys.argv[3])
    for n in sys.argv[1].split(","):
        if n in("nice","sky","telnice"):
            from poses3 import PO,chain,quats,thumb
            k=n.replace("tel","");c_,i_,f_,ex=PO[k];L=dict(TEL,him=(.205,-1.9)) if "tel" in n else DESK;scene(L,POSE5.index(k),f_,R0,garm="linen",hero=False)
            b=set(bpy.data.objects);M=chain(quats(None,0,R0),quats(c_,i_,ex),1);person(M,f_,"HairShort","jacket")
            if k=="nice": thumb(M)
            bpy.context.view_layer.update();zs=[(o.matrix_world@v.co).z for o in bpy.data.objects if o not in b and o.type=="MESH" for v in o.data.vertices];f,y=L["him"];move(b,Matrix.Translation((unproj(f,.9,y,L["asp"],L["cam"])[0],y,FLOOR+.16-min(zs))));cam((W,round(W/L["asp"])),sm,at=L["cam"],fstop=1.0);shot(f"r/{n}.png")
        else: L,a,k=J[n];pic(L,f"r/{n}.png",W,sm,*a,**k)
        print("OK",n,flush=True)
