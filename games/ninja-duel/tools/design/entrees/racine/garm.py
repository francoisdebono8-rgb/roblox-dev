# product pictures of the real garments (Blender, Cycles): one studio light, invisible body, soft cloth
import sys,os,math
B="/home/claude/roblox-dev/games/ninja-duel/tools/blender";sys.path.insert(0,B)
import bpy
from mathutils import Vector,Matrix
import outfit_models as O
from nd_mesh import to_blender,clear,Piece
OUT="/tmp/dz/r"
def srgb(c): return tuple((x/255)**2.2 for x in c)
def cloth(ob,col,mat):
    m=ob.data.materials[0];nt=m.node_tree;b=nt.nodes["Principled BSDF"]
    vc=[n for n in nt.nodes if n.type=="VERTEX_COLOR"][0]
    mix=nt.nodes.new("ShaderNodeMix");mix.data_type="RGBA";mix.blend_type="MULTIPLY";mix.inputs[0].default_value=.55
    mix.inputs[6].default_value=(*srgb(col),1);nt.links.new(vc.outputs[0],mix.inputs[7]);nt.links.new(mix.outputs[2],b.inputs["Base Color"])
    metal=mat=="Metal"
    b.inputs["Roughness"].default_value=.34 if metal else .82
    b.inputs["Metallic"].default_value=.55 if metal else 0
    if not metal:
        b.inputs["Sheen Weight"].default_value=.35;b.inputs["Sheen Roughness"].default_value=.5
        n=nt.nodes.new("ShaderNodeTexNoise");n.inputs["Scale"].default_value=2.2;n.inputs["Detail"].default_value=2
        w=nt.nodes.new("ShaderNodeTexNoise");w.inputs["Scale"].default_value=95
        bp=nt.nodes.new("ShaderNodeBump");bp.inputs["Strength"].default_value=.42;bp.inputs["Distance"].default_value=.16
        b2=nt.nodes.new("ShaderNodeBump");b2.inputs["Strength"].default_value=.10;b2.inputs["Distance"].default_value=.02
        tc=nt.nodes.new("ShaderNodeTexCoord")
        for q in (n,w): nt.links.new(tc.outputs["Object"],q.inputs["Vector"])
        nt.links.new(n.outputs[0],bp.inputs["Height"]);nt.links.new(w.outputs[0],b2.inputs["Height"])
        nt.links.new(bp.outputs[0],b2.inputs["Normal"]);nt.links.new(b2.outputs[0],b.inputs["Normal"])
    # soften the blocky build
    bev=ob.modifiers.new("w","WELD");bev.merge_threshold=.002
    s=ob.modifiers.new("s","SUBSURF");s.levels=s.render_levels=1 if metal else 2
def area(name,loc,size,e,col=(1,1,1),at=(0,0,0)):
    l=bpy.data.lights.new(name,"AREA");l.energy=e;l.size=size;l.color=col
    o=bpy.data.objects.new(name,l);o.location=loc;o.rotation_euler=(Vector(at)-Vector(loc)).to_track_quat("-Z","Y").to_euler()
    bpy.context.scene.collection.objects.link(o)
def shot(name,cols,parts=None,turn=-24,res=640,samples=48,out=None):
    clear()
    R=Matrix.Rotation(math.radians(turn),3,"Z")
    objs=[]
    for part,slot,pc in O.built(name):
        if parts and part not in parts: continue
        c=O.REST[part]
        pc.v=[R@(v+Vector((c[0],-c[2],c[1]))) for v in pc.v]
        ob=to_blender(pc);cloth(ob,cols.get(slot,(150,150,150)),pc.mat);objs.append(ob)
    S=bpy.context.scene;S.render.engine="CYCLES";S.cycles.samples=samples;S.cycles.use_denoising=True
    S.render.film_transparent=True;S.render.resolution_x=S.render.resolution_y=res
    S.view_settings.view_transform="AgX" if False else "Standard"
    S.world=S.world or bpy.data.worlds.new("W");S.world.use_nodes=True
    S.world.node_tree.nodes["Background"].inputs[0].default_value=(.93,.95,1,1);S.world.node_tree.nodes["Background"].inputs[1].default_value=.42
    for o in list(S.objects):
        if o.type in("LIGHT","CAMERA"): bpy.data.objects.remove(o)
    pts=[o.matrix_world@Vector(c) for o in objs for c in o.bound_box]
    lo=Vector([min(p[i] for p in pts) for i in range(3)]);hi=Vector([max(p[i] for p in pts) for i in range(3)])
    ctr=(lo+hi)/2;span=max(hi.x-lo.x,hi.z-lo.z)
    k=span/3
    area("key",ctr+Vector((-3*k,4.2*k,4*k)),2.4*k,330*k*k,(1,.97,.93),ctr)
    area("rim",ctr+Vector((4*k,-2.2*k,2.4*k)),2*k,260*k*k,(.86,.92,1),ctr)
    area("fill",ctr+Vector((3.5*k,4*k,-.3*k)),4*k,60*k*k,(1,1,1),ctr)
    cam=bpy.data.objects.new("c",bpy.data.cameras.new("c"));cam.data.lens=85;S.collection.objects.link(cam);S.camera=cam
    d=Vector((0,1,.13)).normalized();cam.location=ctr+d*(span*1.10*85/36)
    cam.rotation_euler=(ctr-cam.location).to_track_quat("-Z","Y").to_euler()
    S.render.filepath=out or f"{OUT}/{name}.png";bpy.ops.render.render(write_still=True)
if __name__=="__main__":
    T=eval(sys.argv[1])
    for n,c,kw in T: shot(n,c,**kw);print("ok",n,flush=True)
