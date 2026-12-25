import sys;sys.path.insert(0,"/tmp/dz")
from pose import *
import pose as PZ, pickle
from mathutils import Euler
GD="/tmp/dz/v4/g/"
_G={}
def gar(n):
    if n not in _G: _G[n]=pickle.load(open(GD+n+".pkl","rb"))
    return _G[n]
SKIN,PANT,WRAP,SAND,HAIRC,BLUE,STEEL=(240,204,160),(46,52,76),(238,234,224),(40,52,104),(86,56,40),(60,98,196),(206,212,220)
def lin(c): return tuple((x/255)**2.2 for x in c)
def M_(name,c,rough=.75,metal=0,sheen=.35,ao=True,linear=False,sss=0,img=None):
    m=bpy.data.materials.new(name);m.use_nodes=True;nt=m.node_tree;b=nt.nodes["Principled BSDF"];c=c if linear else lin(c)
    b.inputs["Base Color"].default_value=(*c,1);b.inputs["Roughness"].default_value=rough;b.inputs["Metallic"].default_value=metal;b.inputs["Sheen Weight"].default_value=sheen
    if sss: b.inputs["Subsurface Weight"].default_value=sss;b.inputs["Subsurface Radius"].default_value=(.3,.12,.07);b.inputs["Subsurface Scale"].default_value=.25
    if ao:
        a=nt.nodes.new("ShaderNodeAmbientOcclusion");a.inputs["Distance"].default_value=.45;a.samples=4;mx=nt.nodes.new("ShaderNodeMix");mx.data_type="RGBA";mx.inputs[6].default_value=(*[q*.45 for q in c],1);mx.inputs[7].default_value=(*c,1);nt.links.new(a.outputs["AO"],mx.inputs[0]);nt.links.new(mx.outputs[2],b.inputs["Base Color"])
    if img:
        t=nt.nodes.new("ShaderNodeTexImage");t.image=bpy.data.images.load(img);nt.links.new(t.outputs[0],b.inputs["Base Color"]);nt.links.new(t.outputs[1],b.inputs["Alpha"]);b.inputs["Roughness"].default_value=.5
    return m
def wipe():
    for o in list(bpy.data.objects): bpy.data.objects.remove(o)
    for c in (bpy.data.meshes,bpy.data.materials,bpy.data.images,bpy.data.lights,bpy.data.cameras):
        for x in list(c): c.remove(x)
def np4(m): return np.array(m,np.float32)
def skin(v,A,B,u): h=np.c_[v,np.ones(len(v),np.float32)];return (h@np4(A).T)[:,:3]*(1-u)[:,None]+(h@np4(B).T)[:,:3]*u[:,None]
def ss(x): x=np.clip(x,0,1);return x*x*(3-2*x)
def fastobj(name,v,f,mat):
    # Roblox frame -> Blender (x,-z,y)
    me=bpy.data.meshes.new(name);me.from_pydata(np.c_[v[:,0],-v[:,2],v[:,1]].tolist(),[],f);me.polygons.foreach_set("use_smooth",[True]*len(me.polygons));me.update();me.materials.append(mat)
    o=bpy.data.objects.new(name,me);bpy.context.scene.collection.objects.link(o);return o
def dress(n,M,tint=None):
    for p in gar(n):
        v=p["v"][:,[0,2,1]].copy();c=tint.get(p["name"].split(".")[0],p["col"]) if tint else p["col"]
        mat=M_(p["name"],c,.34 if p["metal"] else .8,p["metal"]*.8,.45,not p["metal"],linear=True);k=p["name"]
        if k.startswith(("sl","cuff","band")) and abs(v[:,0].mean())>1:
            S="Right" if v[:,0].mean()>0 else "Left";w=skin(v,M[S],M[S+"Elbow"],ss((.62+.30-v[:,1])/.60))
        else: w=skin(v,M["Root"],M["Waist"],ss((v[:,1]+.15)/.5))
        fastobj(k,w,p["f"],mat)
def tub(name,rings,fn,m): 
    o=PZ.tube(name,rings,fn,m);return o
def person(M,face,hair="HairShort",top="jacket",tint=None,legs=True,hairc=HAIRC,extra=None):
    X=lambda n:(lambda v:M[n]@v)
    ms=dict(sk=M_("sk",SKIN,.55,sheen=.1,sss=.0),p=M_("p",PANT),w=M_("w",WRAP),n=M_("n",SAND,.6))
    def limb(up,lo,yj,w=.28):
        def f(v): u=min(1,max(0,(yj+w-v.y)/(2*w)));u=u*u*(3-2*u);return (M[up]@v)*(1-u)+(M[lo]@v)*u
        return f
    if legs: tub("hip",rbox(0,-.36,.2,0,.96,.485,5,.1),X("Root"),ms["p"])
    for s,S in ((1,"Right"),(-1,"Left")):
        f=limb(S,S+"Elbow",.62)
        tub(S+"arm",[ring(s*1.52,y,0,r,r,3.2) for y,r in ((1.80,.25),(1.74,.38),(1.6,.44),(1.3,.45),(1.1,.45),(.95,.45),(.8,.45),(.7,.45),(.6,.45),(.5,.45),(.4,.45),(.25,.45),(0,.445),(-.3,.44),(-.45,.38))],f,ms["sk"])
        g_=limb(S+"Elbow",S+"Wrist",-.42,.12);tub(S+"hand",rbox(s*1.52,-.96,-.26,0,.445,.445,3.4,.17),g_,ms["sk"])
        if legs:
            k=limb(S+"Hip",S+"Knee",-1.42)
            tub(S+"leg",[ring(s*.5,y,0,r,r,4.5) for y,r in ((-.16,.44),(-.4,.485),(-.7,.495),(-1.0,.495),(-1.2,.495),(-1.35,.495),(-1.5,.495),(-1.65,.495),(-1.85,.50),(-2.0,.505),(-2.04,.44))],k,ms["p"])
            tub(S+"wrap",[ring(s*.5,y,0,r,r,4.5) for y,r in ((-1.98,.44),(-2.0,.49),(-2.18,.50),(-2.2,.48),(-2.22,.50),(-2.38,.50),(-2.4,.48),(-2.42,.50),(-2.56,.50),(-2.58,.42))],k,ms["w"])
            tub(S+"foot",rbox(s*.5,-2.94,-2.5,-.10,.50,.62,4,.14),X(S+"Ankle"),ms["n"])
    tub("neck",[ring(0,y,0,.42,.40,2.4) for y in (1.6,1.75,1.95,2.05)],X("Waist"),ms["sk"])
    tub("head",rbox(0,1.88,3.10,0,.68,.655,4.4,.18),X("Neck"),M_("hd",SKIN,.55,sheen=.1,ao=False))
    s=.62;seg=14;vs=[];fs=[]
    for iy in range(2):
        for ix in range(seg+1):
            x=-s+2*s*ix/seg;y=1.86+iy*1.24;ex=(1-min(1,abs(x)/.682)**4.4)**(1/4.4);vs.append(M["Neck"]@Vector((x,y,-.655*max(ex,.35)-.012)))
    for ix in range(seg): fs.append((ix,ix+1,seg+2+ix,seg+1+ix))
    o=PZ.obj("face",vs,fs,M_("face",(20,20,24),.5,ao=False,img=f"/tmp/dz/v4/faces/{face}.png"));o.visible_shadow=False;l=o.data.uv_layers.new()
    for li,lp in enumerate(o.data.loops): v=lp.vertex_index;l.data[li].uv=(1-(v%(seg+1))/seg,v//(seg+1))
    for name,col in ((hair,{"Hair":hairc,"Tie":(150,40,40)}),("HeadbandClassic",{"Band":BLUE,"Plate":STEEL})):
        if name is None: continue
        for part,slot,pc in O.built(name):
            cc=O.REST[part];q=[M[PZ.PART[part]]@Vector((v.x*(1.18 if slot=='Hair' else 1.13)+cc[0],v.z*(1.16 if slot=='Hair' else 1.07)+cc[1]+.08,-v.y*(1.17 if slot=='Hair' else 1.12)+cc[2])) for v in pc.v]
            ob=PZ.obj(name,q,[tuple(f) for f in pc.f],M_(slot,col.get(slot,(120,120,120)),.35 if slot=="Plate" else .5,.6 if slot=="Plate" else 0,.2),smooth=not pc.flat)
            w=ob.modifiers.new("w","WELD");w.merge_threshold=.003;u=ob.modifiers.new("s","SUBSURF");u.levels=u.render_levels=1 if slot=="Hair" else 0
    if top: dress(top,M,tint)
def joints(**k): return {n.replace("RS","Right").replace("LS","Left").replace("RE","RightElbow").replace("LE","LeftElbow") if n in("RS","LS","RE","LE") else n:v for n,v in k.items()}
def setup(res,samples,cam,at,lens,lights="studio",transparent=True,size=None):
    S=bpy.context.scene;S.render.engine="CYCLES";S.cycles.samples=samples;S.cycles.use_denoising=True;S.cycles.max_bounces=5;S.cycles.diffuse_bounces=3;S.render.film_transparent=transparent
    S.render.resolution_x,S.render.resolution_y=size or (res,res);S.view_settings.view_transform="Standard"
    v=S.view_layers[0];v.use_pass_diffuse_color=v.use_pass_diffuse_direct=v.use_pass_normal=v.use_pass_z=False
    if hasattr(S.render.image_settings,"media_type"): S.render.image_settings.media_type="IMAGE"
    S.render.image_settings.file_format="PNG";S.render.image_settings.color_mode="RGBA"
    w=S.world or bpy.data.worlds.new("W");S.world=w;w.use_nodes=True;bg=w.node_tree.nodes["Background"];bg.inputs[0].default_value=(1,.95,.88,1);bg.inputs[1].default_value=.42
    c=bpy.data.objects.new("c",bpy.data.cameras.new("c"));c.data.lens=lens;S.collection.objects.link(c);S.camera=c;c.location=Vector(cam);c.rotation_euler=(Vector(at)-Vector(cam)).to_track_quat("-Z","Y").to_euler()
    def area(loc,to,size_,e,col):
        l=bpy.data.lights.new("a","AREA");l.energy=e;l.size=size_;l.color=col;o=bpy.data.objects.new("a",l);o.location=loc;o.rotation_euler=(Vector(to)-Vector(loc)).to_track_quat("-Z","Y").to_euler();S.collection.objects.link(o)
    # (screen left is +x) a warm window on his right, a cool bounce behind, a soft fill
    area((6.5,6.5,6),(0,0,.8),4,1050,(1,.90,.76));area((-6,-4,4),(0,0,1),3,820,(.80,.89,1));area((-4,9,1),(0,0,.5),6,230,(1,.96,.92))
    return c
def shot(path): bpy.context.scene.render.filepath=path;bpy.ops.render.render(write_still=True)
