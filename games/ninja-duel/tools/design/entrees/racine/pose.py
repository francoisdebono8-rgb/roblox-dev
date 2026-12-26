# Ninja Duel: the victory poses drawn. His body (block head, whole limbs), the game's own clips at the
# moment that says each one, an angle and a face of their own; cel shading and ink lines. Blender + numpy.
import bpy,math,json,sys,os,warnings;warnings.filterwarnings("ignore")
import numpy as np
from mathutils import Vector,Matrix
B="/home/claude/roblox-dev/games/ninja-duel/tools/blender";sys.path.insert(0,B)
import outfit_models as O
from nd_mesh import to_blender
P=json.load(open("/tmp/dz/poses.json"))
PIV={"Root":(0,0,0),"Waist":(0,.2,0),"Neck":(0,1.78,0),"Right":(1.12,1.52,0),"Left":(-1.12,1.52,0),"RightElbow":(1.5,.62,0),"LeftElbow":(-1.5,.62,0),
"RightWrist":(1.5,-.42,0),"LeftWrist":(-1.5,-.42,0),"RightHip":(.5,-.2,0),"LeftHip":(-.5,-.2,0),"RightKnee":(.5,-1.42,0),"LeftKnee":(-.5,-1.42,0),"RightAnkle":(.5,-2.6,0),"LeftAnkle":(-.5,-2.6,0)}
CH={"Waist":"Root","Neck":"Waist","Right":"Waist","Left":"Waist","RightElbow":"Right","LeftElbow":"Left","RightWrist":"RightElbow","LeftWrist":"LeftElbow","RightHip":"Root","LeftHip":"Root","RightKnee":"RightHip","LeftKnee":"LeftHip","RightAnkle":"RightKnee","LeftAnkle":"LeftKnee"}
PART={"LowerTorso":"Root","UpperTorso":"Waist","Head":"Neck","RightUpperArm":"Right","LeftUpperArm":"Left","RightLowerArm":"RightElbow","LeftLowerArm":"LeftElbow","RightHand":"RightWrist","LeftHand":"LeftWrist","RightUpperLeg":"RightHip","LeftUpperLeg":"LeftHip","RightLowerLeg":"RightKnee","LeftLowerLeg":"LeftKnee","RightFoot":"RightAnkle","LeftFoot":"LeftAnkle"}
def mats(clip,i,extra):
    j=P[clip][i]["j"] if clip else {}
    M={}
    def T(v): return Matrix.Translation(Vector(v))
    def get(n):
        if n in M: return M[n]
        c=j.get(n)
        R=Matrix(((c[3],c[4],c[5],0 if n!="Root" else 0),(c[6],c[7],c[8],0),(c[9],c[10],c[11],0),(0,0,0,1))) if c else Matrix.Identity(4)
        if n in extra:
            e=extra[n];R=R@Matrix.Rotation(math.radians(e[1]),4,"Y")@Matrix.Rotation(math.radians(e[0]),4,"X")@Matrix.Rotation(math.radians(e[2]),4,"Z")
        par=get(CH[n]) if n in CH else Matrix.Identity(4)
        M[n]=par@T(PIV[n])@R@T([-x for x in PIV[n]]);return M[n]
    for n in PIV: get(n)
    return M
RB=Matrix(((1,0,0,0),(0,0,-1,0),(0,1,0,0),(0,0,0,1)))
def srgb(c): return tuple((x/255)**2.2 for x in c)
MATS={}
def mat(col,img=None):
    k=(col,img)
    m=bpy.data.materials.new("m");m.use_nodes=True;nt=m.node_tree;nt.nodes.clear()
    d=nt.nodes.new("ShaderNodeBsdfDiffuse");o=nt.nodes.new("ShaderNodeOutputMaterial");d.inputs[0].default_value=(*srgb(col),1)
    if img:
        t=nt.nodes.new("ShaderNodeTexImage");t.image=bpy.data.images.load(img);tr=nt.nodes.new("ShaderNodeBsdfTransparent");mx=nt.nodes.new("ShaderNodeMixShader")
        nt.links.new(t.outputs[0],d.inputs[0]);nt.links.new(t.outputs[1],mx.inputs[0]);nt.links.new(tr.outputs[0],mx.inputs[1]);nt.links.new(d.outputs[0],mx.inputs[2]);nt.links.new(mx.outputs[0],o.inputs[0])
    else: nt.links.new(d.outputs[0],o.inputs[0])
    return m
def obj(name,vs,fs,m,smooth=True,uv=None):
    me=bpy.data.meshes.new(name);me.from_pydata([tuple((RB@Vector((*v,1)))[:3]) for v in vs],[],fs);me.update()
    for p in me.polygons:p.use_smooth=smooth
    if uv:
        l=me.uv_layers.new();[setattr(l.data[i],"uv",uv[i]) for i in range(4)]
    o=bpy.data.objects.new(name,me);bpy.context.scene.collection.objects.link(o);me.materials.append(m);return o
def se(a,b,t,p): c,s=math.cos(t),math.sin(t);return a*math.copysign(abs(c)**(2/p),c),b*math.copysign(abs(s)**(2/p),s)
def tube(name,rings,fn,m,cap=True,n=32):
    vs=[fn(Vector(p)) for r in rings for p in r];fs=[]
    for i in range(len(rings)-1):
        for k in range(n): fs.append((i*n+k,i*n+(k+1)%n,(i+1)*n+(k+1)%n,(i+1)*n+k))
    if cap: fs.append(tuple(range(n))[::-1]);fs.append(tuple((len(rings)-1)*n+k for k in range(n)))
    return obj(name,vs,fs,m)
def ring(cx,y,cz,a,b,p,n=32): return [(cx+se(a,b,k/n*math.tau,p)[0],y,cz+se(a,b,k/n*math.tau,p)[1]) for k in range(n)]
def rbox(cx,y0,y1,cz,a,b,p=5,r=.12,n=32,taper=1):
    out=[]
    for i in range(7): u=i/6*math.pi/2;out.append(ring(cx,y0+r*(1-math.sin(u)),cz,(a-r+r*math.cos(math.pi/2-u)) ,(b-r+r*math.cos(math.pi/2-u)),p,n))
    out=[ring(cx,y0+r-r*math.cos(q),cz,a-r+r*math.sin(q),b-r+r*math.sin(q),p,n) for q in [i/6*math.pi/2 for i in range(7)]]
    out+=[ring(cx,y1-r+r*math.sin(q),cz,(a-r+r*math.cos(q))*taper,(b-r+r*math.cos(q))*taper,p,n) for q in [i/6*math.pi/2 for i in range(7)]]
    return out
SK,OR,NV,PA,WH,HA,BA,PL=(238,205,160),(244,130,38),(38,48,104),(48,52,74),(238,234,224),(74,50,38),(66,104,190),(206,212,220)
def build(clip,i,face,extra,hair="HairShort",thumb=None,fist=()):
    for o in list(bpy.data.objects): bpy.data.objects.remove(o)
    for m in list(bpy.data.materials): bpy.data.materials.remove(m)
    M=mats(clip,i,extra);X=lambda n:(lambda v:M[n]@v)
    def limb(up,lo,yj,w=.26):
        def f(v):
            u=min(1,max(0,(yj+w-v.y)/(2*w)));u=u*u*(3-2*u);return (M[up]@v)*(1-u)+(M[lo]@v)*u
        return f
    ms={k:mat(v) for k,v in dict(sk=SK,o=OR,n=NV,p=PA,w=WH,h=HA,b=BA,pl=PL).items()}
    # trunk
    tr=[ring(0,lerp(-.36,.4,t),0,.98,.50,5) for t in (0,.5,1)]
    tube("hip",rbox(0,-.32,.3,0,.95,.47,5,.1),X("Root"),ms["p"])
    def trunk(v): u=min(1,max(0,(v.y+.1)/.5));return (M["Root"]@v)*(1-u)+(M["Waist"]@v)*u
    R=rbox(0,-.16,1.80,0,1.03,.55,4.2,.18);
    a=R[6];b=R[7];mid=[[tuple(np.array(p)*(1-t)+np.array(q)*t) for p,q in zip(a,b)] for t in (.2,.4,.6,.8)]
    tube("coat",R[:7]+mid+R[7:],trunk,ms["o"])
    tube("hem",[ring(0,y,0,1.03+d,.55+d,4.2) for y,d in ((-.20,.0),(-.18,.05),(.02,.05),(.04,.0))],trunk,ms["n"])
    tube("collar",[ring(0,y,.0,a_,b_,3) for y,a_,b_ in ((1.68,.62,.46),(1.72,.70,.52),(2.02,.78,.60),(2.05,.74,.56),(1.95,.60,.44))],X("Waist"),ms["n"],cap=False)
    zs=[(x,y,-.55-.035) for y in (-.18,1.74) for x in (-.05,.05)]
    q=[]
    for k in range(9): y=-.18+1.9*k/8;q+=[trunk(Vector((-.055,y,-.585))),trunk(Vector((.055,y,-.585)))]
    obj("zip",q,[(2*k,2*k+1,2*k+3,2*k+2) for k in range(8)],ms["n"])
    for s,S in ((1,"Right"),(-1,"Left")):
        f=limb(S,S+"Elbow",.62)
        L=[]
        for y,r in ((1.80,.30),(1.76,.42),(1.66,.50),(1.5,.53),(1.3,.53),(1.1,.52),(.95,.51),(.8,.50),(.7,.50),(.6,.50),(.5,.50),(.4,.50),(.25,.50),(.1,.50),(-.05,.50),(-.2,.49),(-.26,.44)): L.append(ring(s*1.52,y,0,r,r*.98,3.2))
        tube(S+"sleeve",L,f,ms["o"]);tube(S+"cuff",[ring(s*1.52,y,0,r,r,3.2) for y,r in ((-.10,.49),(-.12,.545),(-.30,.545),(-.32,.46))],f,ms["n"])
        tube(S+"band",[ring(s*1.52,y,0,r,r*.98,3.2) for y,r in ((1.32,.51),(1.31,.56),(1.17,.56),(1.16,.51))],f,ms["n"])
        g=limb(S+"Elbow",S+"Wrist",-.42,.12)
        if thumb!=S: tube(S+"hand",rbox(s*1.52,-.94,-.24,0,.43,.43,3.4,.16),g,ms["sk"])
        if thumb==S:
            # thumb up: a real fist (four knuckles) and a short, fat thumb leaning back from its edge
            hc=M[S+"Wrist"]@Vector((s*1.52,-.58,0));Rz=lambda d:Matrix.Rotation(math.radians(d),3,"Z")
            tube("fist",rbox(0,-.36,.30,0,.46,.44,3.2,.17),lambda v:hc+v+Vector((0,.05,-.12)),ms["sk"])
            tube("thumb",rbox(0,0,.60,0,.20,.21,2.3,.19),lambda v:hc+Rz(-30)@v+Vector((.20,.12,.02)),ms["sk"])
            for q in range(3):
                y=.12-.17*q;obj("k",[hc+Vector((x_,y+dy,-.12-.452)) for x_,dy in ((-.34,-.012),(.24,-.012),(.24,.012),(-.34,.012))],[(0,1,2,3)],mat((60,40,34)))
        k=limb(S+"Hip",S+"Knee",-1.42)
        L=[ring(s*.5,y,0,r,r,4.5) for y,r in ((-.16,.44),(-.4,.49),(-.7,.5),(-1.0,.5),(-1.2,.5),(-1.35,.5),(-1.5,.5),(-1.65,.5),(-1.85,.5),(-2.0,.5),(-2.04,.44))]
        tube(S+"leg",L,k,ms["p"]);tube(S+"wrap",[ring(s*.5,y,0,r,r,4.5) for y,r in ((-1.98,.46),(-2.0,.50),(-2.5,.50),(-2.52,.44))],k,ms["w"])
        tube(S+"foot",rbox(s*.5,-2.92,-2.5,-.10,.50,.62,4,.12),X(S+"Ankle"),ms["n"])
    # head: the block head, a little soft
    tube("head",rbox(0,1.86,3.10,0,.66,.64,4.6,.16),X("Neck"),ms["sk"])
    s=.655;c=[(-s,1.86+.0),(s,1.86),(s,3.16),(-s,3.16)]
    seg=10;vs=[];fs=[];uv=[]
    for iy in range(2):
        for ix in range(seg+1):
            x=-s+2*s*ix/seg;y=1.83+iy*1.31;ex=(1-min(1,abs(x)/.662)**4.6)**(1/4.6);vs.append(M["Neck"]@Vector((x,y,-.64*max(ex,.35)-.012)))
    me=[]
    for ix in range(seg): fs.append((ix,ix+1,seg+2+ix,seg+1+ix))
    fm=mat((0,0,0),f"/tmp/dz/faces/{face}.png");o=obj("face",vs,fs,fm)
    l=o.data.uv_layers.new()
    for li,lp in enumerate(o.data.loops):
        v=lp.vertex_index;ix=v%(seg+1);iy=v//(seg+1);l.data[li].uv=(1-(1-ix/seg) if False else 1-ix/seg,iy)
    # hair and headband: the wardrobe's own models
    for name,col in ((hair,{"Hair":HA,"Tie":(150,40,40)}),("HeadbandClassic",{"Band":BA,"Plate":PL})):
        for part,slot,pc in O.built(name):
            n=PART[part];cc=O.REST[part];vs=[]
            for v in pc.v:
                r=Vector((v.x*1.10+cc[0],(v.z)*1.06+cc[1]+.08,-v.y*1.08+cc[2]));vs.append(M[n]@r)
            obj(name,vs,[tuple(f) for f in pc.f],mat(col.get(slot,(120,120,120))),smooth=not pc.flat)
    return M
def lerp(a,b,t): return a+(b-a)*t
def shoot(name,cam,at,lens,res=900,sun=(.55,.6,.8)):
    S=bpy.context.scene;S.render.engine="CYCLES";S.cycles.samples=20;S.cycles.use_denoising=False;S.render.film_transparent=True;S.render.resolution_x=S.render.resolution_y=res;S.cycles.max_bounces=0;S.cycles.transparent_max_bounces=6
    w=S.world or bpy.data.worlds.new("W");S.world=w;w.use_nodes=True;w.node_tree.nodes["Background"].inputs[1].default_value=0
    l=bpy.data.objects.new("s",bpy.data.lights.new("s","SUN"));l.data.energy=math.pi;l.data.angle=.02;l.rotation_euler=Vector(sun).to_track_quat("Z","Y").to_euler();S.collection.objects.link(l)
    c=bpy.data.objects.new("c",bpy.data.cameras.new("c"));c.data.lens=lens;S.collection.objects.link(c);S.camera=c;c.location=Vector(cam);c.rotation_euler=(Vector(at)-Vector(cam)).to_track_quat("-Z","Y").to_euler()
    v=S.view_layers[0];v.use_pass_diffuse_color=v.use_pass_diffuse_direct=v.use_pass_normal=v.use_pass_z=True
    S.render.image_settings.media_type="MULTI_LAYER_IMAGE" if hasattr(S.render.image_settings,"media_type") else S.render.image_settings.file_format
    S.render.image_settings.file_format="OPEN_EXR_MULTILAYER";S.render.filepath=f"/tmp/dz/p/{name}.exr";bpy.ops.render.render(write_still=True)
