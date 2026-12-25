# The tailor's workshop, V4: one room open on the great street. Its doorway is our mark, « La Porte »: two leaning
# posts under a beam that waves. Everything modelled here; the street is the game's own (a capture from its place).
from hero import *
import glob,random
def L_(c): return lin(c)
def wood(name,c,scale=1.0,rough=.6,axis="X"):
    m=bpy.data.materials.new(name);m.use_nodes=True;nt=m.node_tree;b=nt.nodes["Principled BSDF"];tc=nt.nodes.new("ShaderNodeTexCoord");mp=nt.nodes.new("ShaderNodeMapping");n=nt.nodes.new("ShaderNodeTexNoise");r=nt.nodes.new("ShaderNodeValToRGB")
    s=[6*scale]*3;s["XYZ".index(axis)]=.35*scale;mp.inputs["Scale"].default_value=s;n.inputs["Scale"].default_value=1.6;n.inputs["Detail"].default_value=5;n.inputs["Distortion"].default_value=.6
    e=r.color_ramp.elements;e[0].position=.32;e[0].color=(*[q*.52 for q in L_(c)],1);e[1].position=.68;e[1].color=(*L_(c),1)
    oi=nt.nodes.new("ShaderNodeObjectInfo");ad=nt.nodes.new("ShaderNodeVectorMath");ad.operation="ADD";cm=nt.nodes.new("ShaderNodeCombineXYZ");ml=nt.nodes.new("ShaderNodeMath");ml.operation="MULTIPLY";ml.inputs[1].default_value=40
    nt.links.new(oi.outputs["Random"],ml.inputs[0]);[nt.links.new(ml.outputs[0],cm.inputs[i]) for i in range(3)];nt.links.new(tc.outputs["Object"],ad.inputs[0]);nt.links.new(cm.outputs[0],ad.inputs[1]);nt.links.new(ad.outputs[0],mp.inputs[0]);nt.links.new(mp.outputs[0],n.inputs["Vector"]);nt.links.new(n.outputs[0],r.inputs[0])
    h=nt.nodes.new("ShaderNodeHueSaturation");mr=nt.nodes.new("ShaderNodeMapRange");mr.inputs[3].default_value=.82;mr.inputs[4].default_value=1.14;nt.links.new(oi.outputs["Random"],mr.inputs[0]);nt.links.new(mr.outputs[0],h.inputs["Value"]);nt.links.new(r.outputs[0],h.inputs["Color"]);nt.links.new(h.outputs[0],b.inputs["Base Color"])
    b.inputs["Roughness"].default_value=rough;bp=nt.nodes.new("ShaderNodeBump");bp.inputs["Strength"].default_value=.12;nt.links.new(n.outputs[0],bp.inputs["Height"]);nt.links.new(bp.outputs[0],b.inputs["Normal"]);return m
def plaster(c):
    m=bpy.data.materials.new("pl");m.use_nodes=True;nt=m.node_tree;b=nt.nodes["Principled BSDF"];n=nt.nodes.new("ShaderNodeTexNoise");n.inputs["Scale"].default_value=.55;n.inputs["Detail"].default_value=6;r=nt.nodes.new("ShaderNodeValToRGB");e=r.color_ramp.elements;e[0].position=.3;e[0].color=(*[q*.86 for q in L_(c)],1);e[1].position=.7;e[1].color=(*L_(c),1);tc=nt.nodes.new("ShaderNodeTexCoord");nt.links.new(tc.outputs["Object"],n.inputs["Vector"]);nt.links.new(n.outputs[0],r.inputs[0]);nt.links.new(r.outputs[0],b.inputs["Base Color"]);b.inputs["Roughness"].default_value=.95
    n2=nt.nodes.new("ShaderNodeTexNoise");n2.inputs["Scale"].default_value=9;bp=nt.nodes.new("ShaderNodeBump");bp.inputs["Strength"].default_value=.10;nt.links.new(tc.outputs["Object"],n2.inputs["Vector"]);nt.links.new(n2.outputs[0],bp.inputs["Height"]);nt.links.new(bp.outputs[0],b.inputs["Normal"]);return m
def ob(name,v,f,m,smooth=False,bev=0):
    me=bpy.data.meshes.new(name);me.from_pydata([tuple(p) for p in v],[],f);me.update();me.materials.append(m);[setattr(p,"use_smooth",smooth) for p in me.polygons];o=bpy.data.objects.new(name,me);bpy.context.scene.collection.objects.link(o)
    if bev: b=o.modifiers.new("b","BEVEL");b.width=bev;b.segments=3
    return o
def bx_(a,b,m,bev=.04,name="b"):
    x0,y0,z0=a;x1,y1,z1=b;v=[(x,y,z) for x in(x0,x1) for y in(y0,y1) for z in(z0,z1)];return ob(name,v,[(0,1,3,2),(4,6,7,5),(0,4,5,1),(2,3,7,6),(0,2,6,4),(1,5,7,3)],m,bev=bev)
def loft_(name,rings,m,smooth=True,cap=True):
    n=len(rings[0]);v=[p for r in rings for p in r];f=[(i*n+k,i*n+(k+1)%n,(i+1)*n+(k+1)%n,(i+1)*n+k) for i in range(len(rings)-1) for k in range(n)]
    if cap: f+=[tuple(range(n))[::-1],tuple((len(rings)-1)*n+k for k in range(n))]
    return ob(name,v,f,m,smooth)
def cyl(a,b,r,m,n=24,r2=None):
    a,b=Vector(a),Vector(b);d=(b-a).normalized();u=d.orthogonal().normalized();w=d.cross(u);r2=r2 or r
    return loft_("c",[[a.lerp(b,t)+(u*math.cos(k/n*math.tau)+w*math.sin(k/n*math.tau))*q for k in range(n)] for t,q in ((0,r*.86),(.004,r),(.996,r2),(1,r2*.86))],m)
def curve(p0,p1,p2,p3,t): return ((1-t)**3*Vector(p0)+3*(1-t)**2*t*Vector(p1)+3*(1-t)*t*t*Vector(p2)+t**3*Vector(p3))
GX0,GX1=8.2,-1.6   # the doorway, screen left to middle
def gate(y=-5.0):
    w=wood("post",(150,96,60),.7,.5,"Z");b=wood("beam",(132,80,50),.6,.5,"X")
    for x,s in ((GX0,1),(GX1,-1)):   # the posts lean out at the foot
        R=[]
        for z,q in ((-2.95,.42),(-2.4,.38),(0,.35),(3,.34),(5.5,.33)):
            cx=x+s*(5.5-z)*.075;R.append([(cx+se(q,q,k/20*math.tau,4)[0],y+se(q,q,k/20*math.tau,4)[1],z) for k in range(20)])
        loft_("post",R,w);loft_("foot",[[(x+s*8.4*.075+se(q,q,k/20*math.tau,4)[0],y+se(q,q,k/20*math.tau,4)[1],z) for k in range(20)] for z,q in ((-3,.62),(-2.95,.64),(-2.6,.60),(-2.55,.5))],M_("stone",(150,146,138),.95,ao=False))
    R=[];N=60   # the beam: a slow wave, its ends lifted
    for i in range(N+1):
        t=i/N;x=GX0+1.9+(GX1-1.9-GX0-1.9)*t;u=2*t-1;z=5.35+.30*u*u*u*u+.16*math.sin(t*math.tau*1.0+.3)+.12*u;h=.40+.05*math.cos(t*math.tau)
        R.append([(x,y+a_,z+b_) for a_,b_ in ((-.44,-h),(.44,-h),(.50,-h+.1),(.50,h-.1),(.44,h),(-.44,h),(-.5,h-.1),(-.5,-h+.1))])
    loft_("beam",R,b,False);bx_((GX1+.3,y-.22,4.05),(GX0-.3,y+.22,4.42),b,.05)
def rolls(x0,x1,y,z,cols,seed=1,r=.27):
    q=random.Random(seed);x=x0
    i=0
    while x>x1:
        c=cols[i%len(cols)];rr=r*q.uniform(.85,1.12);cyl((x-rr,y-1.0,z+rr),(x-rr,y+q.uniform(.75,1.0),z+rr),rr,M_("roll",c,.85),28);cyl((x-rr,y-1.02,z+rr),(x-rr,y+1.06,z+rr),.07,wood("core",(190,150,100)),12);x-=rr*2.04;i+=1
def tools_(x,y,z):
    st=M_("steel",(196,200,208),.28,.9,0,False);bk=M_("blk",(40,38,46),.5,ao=False)
    for s in (-1,1):   # shears
        d=Vector((math.cos(.45+s*.16),math.sin(.45+s*.16),0));p=Vector((x,y,z+.05));q=Vector((-d.y,d.x,0));ob("bl",[p-d*.1+q*.06,p-d*.1-q*.06,p+d*1.1,p-d*.1+q*.06+Vector((0,0,.05)),p-d*.1-q*.06+Vector((0,0,.05)),p+d*1.1+Vector((0,0,.03))],[(0,1,2),(3,5,4),(0,2,5,3),(1,4,5,2),(0,3,4,1)],st)
        c=p-d*.55;loft_("h",[[c+d*(.34+.05*math.cos(a))*math.cos(t)+q*(.20+.05*math.cos(a))*math.sin(t)+Vector((0,0,.05*math.sin(a)+.02)) for a in [k/8*math.tau for k in range(8)]] for t in [j/28*math.tau for j in range(29)]],bk,cap=False)
    for i,c in enumerate(((226,172,72),(70,104,176),(92,140,104))):
        X=x-1.7-i*.62;cyl((X,y+.2*(i%2),z),(X,y+.2*(i%2),z+.62),.24,M_("th",c,.8),24);w=wood("sp",(200,160,110));cyl((X,y+.2*(i%2),z-.0),(X,y+.2*(i%2),z+.07),.31,w);cyl((X,y+.2*(i%2),z+.60),(X,y+.2*(i%2),z+.68),.31,w)
def noren(strip=None,phase=0,y=-4.62,N=6):
    # short curtain, strips of indigo cloth under the beam; our mark, dyed white, across the middle ones
    out=[];x0,x1=GX0-.25,GX1+.25;W=(x1-x0)/N
    for i in range(N):
        if strip is not None and i!=strip: continue
        nu,nv=18,16;v=[];
        for b in range(nv+1):
            t=b/nv
            for a in range(nu+1):
                s=a/nu;x=x0+W*(i+.035+.93*s);sw=.20*t*math.sin(phase+i*.9)+.0;fold=.09*(.35+t)*math.sin(s*math.tau*1.5+i*1.7+phase*.6)+.05*t*math.sin(s*9+i)
                v.append((x+sw*.25,y+sw+fold,4.18-t*(1.72+.05*math.sin(i*2.1))))
        f=[(b*(nu+1)+a,b*(nu+1)+a+1,(b+1)*(nu+1)+a+1,(b+1)*(nu+1)+a) for b in range(nv) for a in range(nu)]
        m=M_("indigo",(46,66,126),.85);o=ob("noren",v,f,m,True);uv=o.data.uv_layers.new()
        for l in o.data.loops: a=l.vertex_index;p=v[a];uv.data[l.index].uv=((x0-p[0])/(x0-x1),1-(4.18-p[2])/1.77)
        if N==6 and os.path.exists("r/mark.png"):
            nt=m.node_tree;t=nt.nodes.new("ShaderNodeTexImage");t.image=bpy.data.images.load("/tmp/dz/v4/r/mark.png");t.extension="CLIP";mx=nt.nodes.new("ShaderNodeMix");mx.data_type="RGBA";b=nt.nodes["Principled BSDF"];src=b.inputs["Base Color"].links[0].from_socket;nt.links.new(t.outputs[1],mx.inputs[0]);nt.links.new(src,mx.inputs[6]);mx.inputs[7].default_value=(.80,.77,.70,1);nt.links.new(mx.outputs[2],b.inputs["Base Color"])
        s=o.modifiers.new("t","SOLIDIFY");s.thickness=.035;q=o.modifiers.new("s","SUBSURF");q.levels=q.render_levels=1;out.append(o)
    return out
def lantern(x,y,z,s=1):
    m=bpy.data.materials.new("lan");m.use_nodes=True;b=m.node_tree.nodes["Principled BSDF"];b.inputs["Base Color"].default_value=(*lin((250,226,178)),1);b.inputs["Emission Color"].default_value=(1,.66,.30,1);b.inputs["Emission Strength"].default_value=.72
    R=[]
    for i in range(25):
        t=i/24;r=(.34+.30*math.sin(t*math.pi)**.7)*s*(1+.025*math.cos(i*math.pi));R.append([(x+r*math.cos(k/24*math.tau),y+r*math.sin(k/24*math.tau),z-t*1.25*s) for k in range(24)])
    loft_("lan",R,m);k=wood("cap",(70,46,36));cyl((x,y,z),(x,y,z+.10*s),.30*s,k);cyl((x,y,z-1.35*s),(x,y,z-1.25*s),.30*s,k);cyl((x,y,z+.1),(x,y,z+2.4),.018,k,8)
    l=bpy.data.lights.new("lp","POINT");l.energy=55*s;l.color=(1,.70,.40);l.shadow_soft_size=.5;o=bpy.data.objects.new("lp",l);o.location=(x,y+.9,z-.6);bpy.context.scene.collection.objects.link(o)
def street(y=-26,ex=1.0):
    m=bpy.data.materials.new("st");m.use_nodes=True;nt=m.node_tree;nt.nodes.clear();e=nt.nodes.new("ShaderNodeEmission");t=nt.nodes.new("ShaderNodeTexImage");t.image=bpy.data.images.load("/tmp/dz/v4/r/street.jpg");o=nt.nodes.new("ShaderNodeOutputMaterial");e.inputs[1].default_value=ex;nt.links.new(t.outputs[0],e.inputs[0]);nt.links.new(e.outputs[0],o.inputs[0])
    w=25.;h=w*t.image.size[1]/t.image.size[0];cx,cz=5.2,1.9;q=ob("street",[(cx+w/2,y,cz-h/2),(cx-w/2,y,cz-h/2),(cx-w/2,y,cz+h/2),(cx+w/2,y,cz+h/2)],[(0,1,2,3)],m);u=q.data.uv_layers.new()
    for i,c in enumerate(((0,0),(1,0),(1,1),(0,1))): u.data[i].uv=c
    q.visible_shadow=False;q.visible_diffuse=False
def shell():
    fl=wood("floor",(196,142,92),.55,.42,"Y");q=random.Random(4);x=13.
    while x>-16: w=q.uniform(.9,1.35);bx_((x-w+.015,-5.6,-3.12),(x-.015,9,-2.94),fl,.02,"plank");x-=w
    pl=plaster((240,229,208));bx_((GX1-.2,-5.2,-3),(-16,-4.8,8),pl,0,"wall");bx_((GX0+.2,-5.2,-3),(14,-4.8,8),pl,0,"wall")
    d=wood("dado",(148,98,62),.7,.5,"Z")
    x=GX1-1.0
    while x>-15: bx_((x-.72,-4.82,-3),(x,-4.66,-1.35),d,.03);x-=.76
    r=wood("rail",(126,78,48),.6,.5,"X");bx_((GX1-.6,-4.84,-1.36),(-16,-4.52,-1.14),r,.04);bx_((GX1-.6,-4.84,5.0),(-16,-4.5,5.36),r,.04)
    for xx in (14,): pass
    c=wood("ceil",(150,102,66),.6,.6,"Y")
    for xx in range(-15,14,3): bx_((xx-.2,-5,5.9),(xx+.2,9,6.35),c,.05)
    bx_((GX0+2,-14,-3.05),(GX1-2,-5.4,-2.98),M_("sill",(206,190,158),.9,ao=False),0)
def light(sun=4.6):
    S=bpy.context.scene;l=bpy.data.lights.new("sun","SUN");l.energy=sun;l.color=(1,.84,.64);l.angle=.05;o=bpy.data.objects.new("sun",l);o.rotation_euler=Vector((.42,-.95,.62)).to_track_quat("Z","Y").to_euler();S.collection.objects.link(o)
    def area(loc,to,s,e,c):
        l=bpy.data.lights.new("a","AREA");l.energy=e;l.size=s;l.color=c;o=bpy.data.objects.new("a",l);o.location=loc;o.rotation_euler=(Vector(to)-Vector(loc)).to_track_quat("-Z","Y").to_euler();S.collection.objects.link(o)
    area((3.4,-7,2.5),(1,4,-1),6,430,(1,.88,.72));area((8,9,6),(-3,-4,1),6,620,(1,.90,.78));area((-9,7,5),(-6,-4,1),5,420,(.95,.95,1))
CAM=((.0,15.6,1.7),(0,0,.62),42)
def camera(size,samples,transparent=False,fstop=.9,cam=CAM):
    S=bpy.context.scene;S.render.engine="CYCLES";S.cycles.samples=samples;S.cycles.use_denoising=True;S.cycles.max_bounces=6;S.render.film_transparent=transparent;S.render.resolution_x,S.render.resolution_y=size;S.view_settings.view_transform="Standard"
    if hasattr(S.render.image_settings,"media_type"): S.render.image_settings.media_type="IMAGE"
    S.render.image_settings.file_format="PNG";S.render.image_settings.color_mode="RGBA"
    w=S.world or bpy.data.worlds.new("W");S.world=w;w.use_nodes=True;bg=w.node_tree.nodes["Background"];bg.inputs[0].default_value=(1,.94,.86,1);bg.inputs[1].default_value=.34
    c=bpy.data.objects.new("c",bpy.data.cameras.new("c"));c.data.lens=cam[2];S.collection.objects.link(c);S.camera=c;c.location=Vector(cam[0]);c.rotation_euler=(Vector(cam[1])-Vector(cam[0])).to_track_quat("-Z","Y").to_euler()
    if fstop: c.data.dof.use_dof=True;c.data.dof.focus_distance=Vector(cam[0]).length-.5;c.data.dof.aperture_fstop=fstop
def outside():
    # the low wall of the yard, its coping of tiles, a few leaves: the street goes on behind it
    bx_((13,-11.4,-3.1),(-6,-10.8,-1.35),plaster((236,222,190)),.03,"yard")
    R=M_("tile",(206,112,66),.7)
    x=13
    while x>-6: loft_("t",[[(x-.02-.40*a/6,-11.75+1.3*t,-1.32+.30*math.sin(t*math.pi)+.07*math.sin(a/6*math.pi)) for a in range(7)] for t in [k/8 for k in range(9)]],R,cap=False);x-=.42
    q=random.Random(8);G_=[M_("leaf",c,.6,ao=False) for c in ((92,150,70),(66,122,62),(128,172,84))]
    for cx,cz,n in ((7.4,-1.6,60),(-.2,-1.9,46)):
        for i in range(n):
            a=q.uniform(0,math.tau);r=q.uniform(.0,.95);p=Vector((cx+math.cos(a)*r,-9.7+q.uniform(-.4,.4),cz+math.sin(a)*r*.7));d=Vector((q.uniform(-1,1),q.uniform(-.4,1),q.uniform(-.2,1))).normalized();u=d.orthogonal().normalized();L_f=q.uniform(.35,.6);ob("leaf",[p,p+d*L_f*.5+u*L_f*.2,p+d*L_f,p+d*L_f*.5-u*L_f*.2],[(0,1,2,3)],G_[i%3],True)
    for cx in (7.4,-.2): loft_("pot",[[(cx+r*math.cos(k/20*math.tau),-9.7+r*math.sin(k/20*math.tau),z) for k in range(20)] for z,r in ((-3,.5),(-2.3,.72),(-2.2,.76),(-2.2,.6))],M_("pot",(72,92,132),.35,0,.1))
def furniture():
    w=wood("cab",(158,104,64),.6,.45,"X")
    # a low chest under the wall, cloth on it
    bx_((-3.4,-4.6,-3),(-13,-2.6,-1.55),w,.06);bx_((-3.2,-4.7,-1.58),(-13.2,-2.5,-1.42),wood("top",(178,122,78),.6,.4,"X"),.04)
    for i in range(4):
        x=-3.7-i*2.35
        for z in (-2.85,-2.2): bx_((x,-2.62,z),(x-2.15,-2.50,z+.56),w,.03);cyl((x-1.07,-2.5,z+.28),(x-1.07,-2.40,z+.28),.09,M_("knob",(70,60,54),.4,.6,0,False),12)
    C1=[(238,226,202),(64,88,150),(226,168,76),(120,150,118),(196,120,92),(240,232,216),(88,70,120),(150,176,190)]
    rolls(-3.6,-7.4,-3.6,-1.42,C1,2);rolls(-3.95,-6.8,-3.6,-.92,C1[3:]+C1[:3],5,.25)
    for i,c in enumerate(((236,224,200),(70,96,158),(222,160,70),(236,226,206),(112,146,120))): bx_((-8.4+.04*(i%2),-4.2,-1.42+i*.17),(-10.3-.05*(i%3),-2.9,-1.42+i*.17+.155),M_("fold",c,.85),.06)
if __name__=="__main__":
    what=sys.argv[1];W,H,sm=int(sys.argv[2]),int(sys.argv[3]),int(sys.argv[4]);wipe()
    shell();gate();furniture();(None if "x" in what else lantern(7.4,-4.1,3.7,1.0));lantern(-12.4,-3.4,4.2,.9);street();outside();light()
    if "c" in what: noren()
    if "n" in what:   # the curtain alone, in the same light
        for o in list(bpy.data.objects):
            if o.type=="MESH": o.is_holdout=False;o.visible_camera=False
        noren(N=int(sys.argv[6]) if len(sys.argv)>6 else 6)
    if "w" in what: CAM=((-4.6,15.6,1.5),(-4.0,0,.55),40)
    camera((W,H),sm,cam=CAM,transparent="n" in what,fstop=None if "n" in what else .9);shot(sys.argv[5])
