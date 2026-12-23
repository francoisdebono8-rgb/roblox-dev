"""the new pieces, drawn by Blender"""
import bpy,sys,numpy as np,math
src=open('pack_c.py').read();exec(src[:src.index('def fix(V,T,N):')])
bpy.ops.wm.read_factory_settings(use_empty=True);sc=bpy.context.scene;sc.render.engine='CYCLES';sc.cycles.samples=24;sc.cycles.device='CPU';sc.render.resolution_x,sc.render.resolution_y=1500,620;sc.view_settings.view_transform='Standard'
w=bpy.data.worlds.new('w');sc.world=w;w.use_nodes=True;w.node_tree.nodes['Background'].inputs[0].default_value=(.62,.5,.46,1);w.node_tree.nodes['Background'].inputs[1].default_value=.8
def put(name,at,k=1,rot=0,emit=0,alpha=1):
    on,mat,V,C,N,T=O[name];me=bpy.data.meshes.new(name);me.from_pydata([(x*k,-z*k,y*k) for x,y,z in V],[],[tuple(map(int,t)) for t in T]);me.update();c=me.color_attributes.new('c','FLOAT_COLOR','POINT');c.data.foreach_set('color',np.c_[(np.asarray(C)/255)**2.2,np.ones(len(V))].ravel().astype(np.float32));o=bpy.data.objects.new(name,me);sc.collection.objects.link(o);o.location=at;o.rotation_euler=(0,0,rot);m=bpy.data.materials.new(name);m.use_nodes=True;n=m.node_tree;b=n.nodes['Principled BSDF'];a=n.nodes.new('ShaderNodeVertexColor');a.layer_name='c';n.links.new(a.outputs[0],b.inputs['Base Color']);b.inputs['Roughness'].default_value=.5
    if emit:n.links.new(a.outputs[0],b.inputs['Emission Color']);b.inputs['Emission Strength'].default_value=emit
    b.inputs['Alpha'].default_value=alpha;me.materials.append(m)
    for p in me.polygons:p.use_smooth=True
for i,(b,p) in enumerate((('A_Band','A_Plate'),('F_Hood','F_Plate'))):
    V,C,T=P[b,'Head'];add(b,'Head','SmoothPlastic',V,C,T);put(b,(-2.6+5.2*i,0,2),2.6,math.pi+.25*(1-2*i));put(p,(-2.6+5.2*i,0,2),2.6,math.pi+.25*(1-2*i))
for l,(p,e) in enumerate((((-4,-8,9),900),((8,-9,6),500))):d=bpy.data.lights.new('l%d'%l,'AREA');d.energy=e;d.size=4;o=bpy.data.objects.new('l%d'%l,d);sc.collection.objects.link(o);o.location=p;from mathutils import Vector as Vv;o.rotation_euler=(Vv((0,0,2))-o.location).to_track_quat('-Z','Y').to_euler()
cd=bpy.data.cameras.new('c');co=bpy.data.objects.new('c',cd);sc.collection.objects.link(co);sc.camera=co;co.location=(0,-19,2.6);co.rotation_euler=(math.radians(88.5),0,0);cd.lens=62;sc.render.filepath='/tmp/look.png';bpy.ops.render.render(write_still=True)
