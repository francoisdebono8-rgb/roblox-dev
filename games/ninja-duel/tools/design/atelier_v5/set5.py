# The tailor's workshop, V5: the same room for the picture (Cycles) and for the game (packed meshes).
# Frame: x to the reader's left, y to the reader, z up; 1 = 1 stud; his soles at z=-2.94, y=0.
import room
from room import *
room.GX0,room.GX1=9.0,.55
GX0,GX1=room.GX0,room.GX1
CAMV=((0,15.6,1.25),-1.0,27.1)      # where, pitch, vertical field
FLOOR=-2.94
def cam(size,samples,transparent=False,fstop=1.1,at=CAMV):
    camera(size,samples,transparent,None,((0,15.6,1.25),(0,0,1.0),42));c=bpy.context.scene.camera
    c.data.sensor_fit="VERTICAL";c.data.angle_y=math.radians(at[2]);c.location=at[0];c.rotation_euler=(math.radians(90+at[1]),0,math.pi)
    if fstop: c.data.dof.use_dof=True;c.data.dof.focus_distance=15.6;c.data.dof.aperture_fstop=fstop
def proj(p,asp=16/9,at=CAMV):
    """a point of the room -> where it is in the picture (0..1, from the top left)"""
    x,y,z=[a-b for a,b in zip(p,at[0])];a=math.radians(at[1]);d=-y;f=d*math.cos(a)+z*math.sin(a);u=z*math.cos(a)-d*math.sin(a);t=math.tan(math.radians(at[2]/2));return .5-x/(2*f*t*asp),.5-u/(2*f*t)
def unproj(fx,fy,y,asp=16/9,at=CAMV):
    a=math.radians(at[1]);t=math.tan(math.radians(at[2]/2));k=(.5-fy)*2*t;d=at[0][1]-y;s=(math.sin(a)+k*math.cos(a))/(math.cos(a)-k*math.sin(a));f=d*math.cos(a)+d*s*math.sin(a);return at[0][0]+(.5-fx)*2*f*t*asp,y,at[0][2]+d*s
PIECE={}
def tag(name,before):
    for o in bpy.data.objects:
        if o not in before and o.type=="MESH": PIECE[o.name]=name
class part:
    def __init__(s,n): s.n=n
    def __enter__(s): s.b=set(bpy.data.objects)
    def __exit__(s,*a): tag(s.n,s.b)
WD=dict(post=(134,84,54),beam=(116,70,46),rail=(118,72,46),dado=(140,90,58),cab=(150,98,62),top=(172,118,76),floor=(196,144,96),light=(204,162,112))
RAILZ=None
def shell5():
    q=random.Random(4)
    with part("Floor"):
        fl=wood("floor",WD["floor"],.55,.42,"Y");x=13.
        while x>-15: w=q.uniform(.95,1.35);bx_((x-w+.02,-5.6,-3.16),(x-.02,7,FLOOR),fl,.025,"plank");x-=w
    with part("Wall"): pl=plaster((240,230,210));bx_((GX1-.2,-5.2,-3),(-15,-4.8,8),pl,0,"wall")
    with part("Dado"):
        d=wood("dado",WD["dado"],.7,.5,"Z");x=GX1-.9
        while x>-14: bx_((x-.74,-4.82,-3),(x,-4.66,-1.36),d,.03);x-=.78
    with part("Rails"):
        r=wood("rail",WD["rail"],.6,.5,"X");bx_((GX1-.55,-4.84,-1.36),(-15,-4.52,-1.14),r,.04);bx_((GX1-.55,-4.84,4.62),(-15,-4.44,5.02),r,.05)
def gate5():
    with part("Posts"):
        w=wood("post",WD["post"],.7,.5,"Z");st=M_("stone",(150,146,138),.95,ao=False)
        for x,s in ((GX0,1),(GX1,-1)):
            R=[]
            for z,q in ((-2.95,.42),(-2.4,.38),(0,.35),(3,.34),(5.5,.33)):
                cx=x+s*(5.5-z)*.075;R.append([(cx+se(q,q,k/20*math.tau,4)[0],-5+se(q,q,k/20*math.tau,4)[1],z) for k in range(20)])
            loft_("post",R,w)
    with part("Stones"):
        for x,s in ((GX0,1),(GX1,-1)): loft_("foot",[[(x+s*8.4*.075+se(q,q,k/20*math.tau,4)[0],-5+se(q,q,k/20*math.tau,4)[1],z) for k in range(20)] for z,q in ((-3,.62),(-2.95,.64),(-2.6,.60),(-2.55,.5))],st)
        bx_((GX0+2,-14,-3.05),(GX1-2,-5.4,-2.98),M_("sill",(206,190,158),.9,ao=False),0)
    with part("Beam"):
        b=wood("beam",WD["beam"],.6,.5,"X");R=[];N=48
        for i in range(N+1):
            t=i/N;x=GX0+1.9+(GX1-1.9-GX0-1.9)*t;u=2*t-1;z=5.02+.30*u**4+.14*math.sin(t*math.tau+.3)+.10*u;h=.40+.05*math.cos(t*math.tau)
            R.append([(x,-5+a_,z+b_) for a_,b_ in ((-.44,-h),(.44,-h),(.50,-h+.1),(.50,h-.1),(.44,h),(-.44,h),(-.5,h-.1),(-.5,-h+.1))])
        loft_("beam",R,b,False)
def lintel():
    with part("Lintel"): bx_((GX0+6,-5.12,5.0),(GX1-.4,-4.9,8),plaster((240,230,210)),0,"lintel")
def rod(x0,x1,y,z,r=.10,n="Rod"):
    with part(n): cyl((x0,y,z),(x1,y,z),r,wood("rod",(150,104,66),.8,.45,"X"),16)
def chest():
    X0,X1=-.05,-9.4;Y0,Y1=-4.6,-2.7;T=-1.46;w=wood("cab",WD["cab"],.6,.45,"X");tp=wood("top",WD["top"],.6,.4,"X")
    with part("Chest"):
        for a,b in (((X0,Y0,-2.94),(X0-.16,Y1,T)),((X1,Y0,-2.94),(X1+.16,Y1,T)),((-5.05,Y0,-2.94),(-5.2,Y1,T))): bx_(a,b,w,.03)
        bx_((X0,Y0,-2.94),(X1,Y1,-2.76),w,.03);bx_((X0,Y0,-2.94),(X1,Y0+.1,T),wood("back",(84,54,38),.6,.6,"X"),0)
        for x in (-1.7,-3.38): bx_((x,Y0,-2.8),(x-.12,Y1-.02,T),w,.02)
    with part("ChestTop"): bx_((X0+.22,Y0-.05,T),(X1-.2,Y1+.12,T+.17),tp,.05)
    with part("Drawers"):
        for i in range(2):
            for z in (-2.72,-2.09): bx_((-5.26-i*2.05,Y1-.06,z),(-7.22-i*2.05,Y1+.05,z+.57),w,.03)
    with part("Knobs"):
        k=M_("knob",(64,56,52),.4,.6,0,False)
        for i in range(2):
            for z in (-2.72,-2.09): cyl((-6.24-i*2.05,Y1+.04,z+.29),(-6.24-i*2.05,Y1+.16,z+.29),.085,k,12)
    q=random.Random(7);C=[(226,214,190),(64,88,150),(222,170,84),(112,142,112),(186,112,86),(92,76,126),(150,178,192)]
    with part("Stock"):
        for c in range(3):
            x0=(-.24,-1.86,-3.54)[c];n=0
            for row,(k,off) in enumerate(((3,0),(2,.24))):
                for j in range(k):
                    r=.235;x=x0-.26-off-j*.48;z=-2.76+r+row*.41
                    cyl((x,-4.4,z),(x,Y1-.22-.12*((j+row)%2),z),r,M_("roll",C[(c*3+n)%7],.9),20);n+=1
    with part("Fold"):
        for i,c in enumerate(((236,224,200),(70,96,158),(222,176,92),(236,226,206),(112,146,120))): bx_((-7.35+.05*(i%2),-4.2,T+.17+i*.16),(-9.0-.05*(i%3),-3.1,T+.17+i*.16+.145),M_("fold",c,.9),.06)
    return T+.17
def spools(z):
    with part("Spools"):
        w=wood("sp",WD["light"],.8,.5,"Z")
        for i,(x,y) in enumerate(((-5.55,-3.15),(-6.15,-3.55),(-6.62,-3.05))):
            cyl((x,y,z),(x,y,z+.07),.27,w,18);cyl((x,y,z+.56),(x,y,z+.63),.27,w,18)
    with part("Threads"):
        for i,((x,y),c) in enumerate(zip(((-5.55,-3.15),(-6.15,-3.55),(-6.62,-3.05)),((226,172,72),(70,104,176),(92,140,104)))): cyl((x,y,z+.07),(x,y,z+.56),.21,M_("th",c,.85),18)
def shears(p,tilt=.0):
    """hung on a peg of the post"""
    x,y,z=p;st=M_("steel",(196,200,208),.28,.9,0,False);bk=M_("blk",(44,42,50),.5,ao=False)
    with part("Steel"):
        for s in (-1,1):
            d=Vector((math.sin(s*.10+tilt),0,-math.cos(s*.10+tilt)));q=Vector((d.z,0,-d.x));c=Vector((x,y,z))
            ob("bl",[c-d*.12+q*.07,c-d*.12-q*.07,c+d*1.05,c-d*.12+q*.07+Vector((0,.05,0)),c-d*.12-q*.07+Vector((0,.05,0)),c+d*1.05+Vector((0,.03,0))],[(0,1,2),(3,5,4),(0,2,5,3),(1,4,5,2),(0,3,4,1)],st)
    with part("Grip"):
        for s in (-1,1):
            c=Vector((x-s*.20,y+.03,z+.42));loft_("h",[[c+Vector(((.17+.045*math.cos(a))*math.cos(t),.045*math.sin(a),(.25+.045*math.cos(a))*math.sin(t))) for a in [k/8*math.tau for k in range(8)]] for t in [j/20*math.tau for j in range(21)]],bk,cap=False)
def tape(p):
    """the measure, hung over its peg: it is what a tailor is known by"""
    x,y,z=p;m=M_("tape",(236,196,92),.8,ao=False)
    with part("Tape"):
        for s,L in ((-1,2.3),(1,1.75)):
            n=26;v=[]
            for i in range(n+1):
                t=i/n;cx=x+s*(.09+.10*math.sin(min(t*3,1)*math.pi/2))+.05*math.sin(t*5+s);cz=z-t*L;cy=y+.10*math.sin(t*4+s)*t
                v+=[(cx-.085,cy,cz),(cx+.085,cy+.02,cz)]
            o=ob("tp",v,[(2*i,2*i+1,2*i+3,2*i+2) for i in range(n)],m,True);q=o.modifiers.new("t","SOLIDIFY");q.thickness=.02
    with part("Pegs"): cyl((x,y-.35,z+.03),(x,y+.22,z+.08),.05,wood("peg",WD["light"]),10)
def lamp(p,s=1.0):
    """the standing lamp of the workshop: four thin posts, paper, a warm light"""
    x,y,z=p;w=wood("lampw",(96,60,42),.8,.5,"Z")
    with part("LampWood"):
        for a in (-1,1):
            for b in (-1,1): bx_((x+a*.42*s-.045,y+b*.42*s-.045,z),(x+a*.42*s+.045,y+b*.42*s+.045,z+2.15*s),w,.015)
        for h in (.28,2.05): 
            for a in (-1,1): bx_((x-.42*s,y+a*.42*s-.035,z+h*s),(x+.42*s,y+a*.42*s+.035,z+h*s+.08),w,.01);bx_((x+a*.42*s-.035,y-.42*s,z+h*s),(x+a*.42*s+.035,y+.42*s,z+h*s+.08),w,.01)
    with part("Glow"):
        m=bpy.data.materials.new("glow");m.use_nodes=True;b=m.node_tree.nodes["Principled BSDF"];b.inputs["Base Color"].default_value=(*lin((252,226,176)),1);b.inputs["Emission Color"].default_value=(1,.68,.34,1);b.inputs["Emission Strength"].default_value=1.0;m["rgb"]=(255,214,150)
        bx_((x-.37*s,y-.37*s,z+.34*s),(x+.37*s,y+.37*s,z+2.03*s),m,.02)
    l=bpy.data.lights.new("lp","POINT");l.energy=70*s;l.color=(1,.70,.42);l.shadow_soft_size=.4;o=bpy.data.objects.new("lp",l);o.location=(x-.9,y+1.0,z+1.4*s);bpy.context.scene.collection.objects.link(o)
def dais(x=3.46):
    with part("Dais"):
        w=wood("dais",WD["light"],.7,.4,"X");bx_((x+2.15,-1.35,FLOOR-.02),(x-2.15,1.45,FLOOR+.16),w,.07)
def yard():
    with part("Yard"): bx_((GX0+5,-11.4,-3.1),(GX1-5,-10.8,-1.35),plaster((236,222,190)),.03,"yard")
    with part("Coping"):
        R=M_("tile",(206,112,66),.7);x=GX0+4.5
        while x>GX1-4: loft_("t",[[(x-.02-.40*a/6,-11.75+1.3*t,-1.32+.30*math.sin(t*math.pi)+.07*math.sin(a/6*math.pi)) for a in range(7)] for t in [k/6 for k in range(7)]],R,cap=False);x-=.42
    q=random.Random(5)
    for px,py in ((GX0-1.6,-8.2),(GX1+1.5,-8.4)):
        with part("Pots"): loft_("pot",[[(px+r*math.cos(k/20*math.tau),py+r*math.sin(k/20*math.tau),-3+h) for k in range(20)] for h,r in ((0,.42),(.9,.62),(.98,.66),(.98,.56),(.80,.52))],M_("pot",(58,76,124),.35),True)
        with part("Leaves"):
            g=M_("leaf",(70,122,60),.7,ao=False)
            for i in range(60):
                a=q.uniform(0,math.tau);e=q.uniform(.2,1.35);L=q.uniform(.5,1.35);d=Vector((math.cos(a)*math.cos(e),math.sin(a)*math.cos(e),math.sin(e)));o=Vector((px,py,-2.1));t=o+d*L;s=d.cross(Vector((0,0,1))).normalized()*q.uniform(.10,.17);n=s.cross(d).normalized()*.05
                ob("lf",[t-d*.34,t-d*.05+s+n,t+d*.3,t-d*.05-s+n],[(0,1,2,3)],g,True)
def pan(i,N,x0,x1,y,z,h,col=(46,66,126),phase=0,name="Pan"):
    """one width of the curtain, hemmed, a loop at each end over the rod"""
    W=(x1-x0)/N;nu,nv=12,12;v=[]
    for b in range(nv+1):
        t=b/nv
        for a in range(nu+1):
            s=a/nu;fold=.055*(.25+t)*math.sin(s*math.tau*1.25+i*1.7);v.append((x0+W*(i+.05+.90*s),y+.12+fold+.05*t*math.sin(phase+i),z+.10-t*(h+.05*math.sin(i*2.1))))
    with part(name):
        o=ob("noren",v,[(b*(nu+1)+a,b*(nu+1)+a+1,(b+1)*(nu+1)+a+1,(b+1)*(nu+1)+a) for b in range(nv) for a in range(nu)],M_("indigo" if col[2]>100 else "linen",col,.9),True);s=o.modifiers.new("t","SOLIDIFY");s.thickness=.04
def roll_cut(x,y,z,c,r=.36,L=1.35):
    """a cloth's own roll, its end to the reader: that is how a colour is shown"""
    with part("Roll"): cyl((x,y-L,z+r),(x,y,z+r),r,M_("cut",c,.9),28)
    with part("Core"): cyl((x,y-L-.02,z+r),(x,y+.09,z+r),.085,wood("core",WD["light"]),12)

def linen(x,y,z,w,h,draw,ang=0,i=0):
    """a width of linen on the rail, a pose brushed on it"""
    nu,nv=14,18;v=[];uv=[]
    R=Matrix.Translation((x,y,z))@Matrix.Rotation(math.radians(-ang),4,"Z")
    for b in range(nv+1):
        t=b/nv
        for a in range(nu+1):
            s=a/nu;v.append(R@Vector(((.5-s)*w,.05*(.2+t)*math.sin(s*math.tau*1.1+i*1.7)+.03*t,.08-t*h)));uv.append((s,1-t))
    with part("Linen"):
        m=M_("linen",(240,231,212),.92);o=ob("lin",v,[(b*(nu+1)+a,b*(nu+1)+a+1,(b+1)*(nu+1)+a+1,(b+1)*(nu+1)+a) for b in range(nv) for a in range(nu)],m,True);u=o.data.uv_layers.new()
        for l in o.data.loops: u.data[l.index].uv=uv[l.vertex_index]
        nt=m.node_tree;t=nt.nodes.new("ShaderNodeTexImage");t.image=bpy.data.images.load(f"/tmp/dz/v5/ink/{draw}.png");t.extension="CLIP";mx=nt.nodes.new("ShaderNodeMix");mx.data_type="RGBA";b=nt.nodes["Principled BSDF"];src=b.inputs["Base Color"].links
        if src: nt.links.new(src[0].from_socket,mx.inputs[6])
        else: mx.inputs[6].default_value=b.inputs["Base Color"].default_value
        nt.links.new(t.outputs[1],mx.inputs[0]);nt.links.new(t.outputs[0],mx.inputs[7]);nt.links.new(mx.outputs[2],b.inputs["Base Color"])
        s=o.modifiers.new("t","SOLIDIFY");s.thickness=.03
