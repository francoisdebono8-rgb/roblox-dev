import sys;sys.path.insert(0,"/tmp/dz/v5");sys.argv=sys.argv[:1]
import legs5,bpy,math,numpy as np
from mathutils import Vector
bpy.ops.wm.read_factory_settings(use_empty=True)
C={"Cloth":{"Pants":(30,33,45),"WrapPants":(140,100,70),"CargoPants":(96,110,70),"Hakama":(46,54,96),"LongShorts":(60,100,170),"Shorts":(40,42,52),"Leggings":(46,140,60)},"Belt":(236,232,222),"Weights":(236,120,30),"Tie":(226,222,212),"Wrap":(226,222,212),"Pocket":(80,92,58),"skin":(230,190,130)}
lin=lambda c:[(x/255)**2.2 for x in c]+[1]
def mat(n,c,ao=True):
    m=bpy.data.materials.new(n);m.use_nodes=True;nt=m.node_tree;b=nt.nodes["Principled BSDF"];b.inputs["Roughness"].default_value=.8
    if ao:
        a=nt.nodes.new("ShaderNodeVertexColor");a.layer_name="c";x=nt.nodes.new("ShaderNodeMix");x.data_type="RGBA";x.blend_type="MULTIPLY";x.inputs[0].default_value=1;x.inputs[6].default_value=lin(c);nt.links.new(a.outputs[0],x.inputs[7]);nt.links.new(x.outputs[2],b.inputs["Base Color"])
    else: b.inputs["Base Color"].default_value=lin(c)
    return m
P=dict(LowerTorso=(0,0,0,0))
def add(v,t,c,m,M):
    v=(M[:3,:3]@v.T).T+M[:3,3];me=bpy.data.meshes.new("a");me.from_pydata([(x,z,y) for x,y,z in v],[],t.tolist());a=me.color_attributes.new("c","FLOAT_COLOR","POINT")
    for i,k in enumerate(c): g=(.30+.70*k)**2.2;a.data[i].color=(g,g,g,1)
    me.polygons.foreach_set("use_smooth",[True]*len(t));me.materials.append(m);o=bpy.data.objects.new("a",me);bpy.context.scene.collection.objects.link(o)
def rot(a):
    c,s=math.cos(a),math.sin(a);return np.array([[1,0,0,0],[0,c,-s,0],[0,s,c,0],[0,0,0,1.]])
def tr(x,y,z): m=np.eye(4);m[:3,3]=(x,y,z);return m
box=np.array([(x,y,z) for x in(-.5,.5) for y in(-.5,.5) for z in(-.5,.5)]);bt=np.array([(0,1,3),(0,3,2),(4,6,7),(4,7,5),(0,4,5),(0,5,1),(2,3,7),(2,7,6),(0,2,6),(0,6,4),(1,5,7),(1,7,3)])
skin=mat("skin",C["skin"],False)
for i,model in enumerate(legs5.ALL):
    X=tr((i-3)*3.2,0,0)
    for s,side in((1,"Right"),(-1,"Left")):
        hip=tr(s*.5,-.2,0)@rot(.35 if s>0 else -.15);U=X@hip@tr(0,-.6085,0);K=X@hip@tr(0,-1.217,0)@rot(-.75 if s>0 else -.1)@tr(0,-.5965,0)
        P[side+"UpperLeg"]=U;P[side+"LowerLeg"]=K
        add(box*[1,1.217,1],bt,np.ones(8),skin,U);add(box*[1,1.193,1],bt,np.ones(8),skin,K)
    P["LowerTorso"]=X
    for on,sl,v,t,c in legs5.ALL[model]: add(v,t,c,mat(sl,C[sl][model] if sl=="Cloth" else C[sl]),P[on])
S=bpy.context.scene;S.render.engine="CYCLES";S.cycles.samples=24;S.cycles.use_denoising=True;S.world=bpy.data.worlds.new("w");S.world.use_nodes=True;S.world.node_tree.nodes["Background"].inputs[0].default_value=(.8,.82,.9,1)
l=bpy.data.objects.new("s",bpy.data.lights.new("s","SUN"));l.data.energy=3;l.rotation_euler=(.9,.1,.6);S.collection.objects.link(l)
c=bpy.data.objects.new("c",bpy.data.cameras.new("c"));c.location=(-3,-24,2);c.rotation_euler=(Vector((0,0,-1.2))-c.location).to_track_quat("-Z","Y").to_euler();c.data.lens=38;S.collection.objects.link(c);S.camera=c
S.render.resolution_x=1800;S.render.resolution_y=460;S.view_settings.view_transform="Standard";S.render.filepath="/tmp/dz/v5/r/legs.png";bpy.ops.render.render(write_still=True)
