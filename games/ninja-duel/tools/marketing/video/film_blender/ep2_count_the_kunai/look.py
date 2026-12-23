"""the new pieces, drawn by Blender"""
import bpy,sys,numpy as np,math
src=open('pack2.py').read();exec(src[:src.index('def fix(V,T,N):')])
bpy.ops.wm.read_factory_settings(use_empty=True);sc=bpy.context.scene;sc.render.engine='CYCLES';sc.cycles.samples=16;sc.cycles.device='CPU';sc.render.resolution_x,sc.render.resolution_y=1700,800;sc.view_settings.view_transform='Standard'
w=bpy.data.worlds.new('w');sc.world=w;w.use_nodes=True;w.node_tree.nodes['Background'].inputs[0].default_value=(.62,.5,.46,1);w.node_tree.nodes['Background'].inputs[1].default_value=.8
def put(name,at,k=1,rot=0,emit=0,alpha=1):
    on,mat,V,C,N,T=O[name];me=bpy.data.meshes.new(name);me.from_pydata([(x*k,-z*k,y*k) for x,y,z in V],[],[tuple(map(int,t)) for t in T]);me.update();c=me.color_attributes.new('c','FLOAT_COLOR','POINT');c.data.foreach_set('color',np.c_[(np.asarray(C)/255)**2.2,np.ones(len(V))].ravel().astype(np.float32));o=bpy.data.objects.new(name,me);sc.collection.objects.link(o);o.location=at;o.rotation_euler=(0,0,rot);m=bpy.data.materials.new(name);m.use_nodes=True;n=m.node_tree;b=n.nodes['Principled BSDF'];a=n.nodes.new('ShaderNodeVertexColor');a.layer_name='c';n.links.new(a.outputs[0],b.inputs['Base Color']);b.inputs['Roughness'].default_value=.5
    if emit:n.links.new(a.outputs[0],b.inputs['Emission Color']);b.inputs['Emission Strength'].default_value=emit
    b.inputs['Alpha'].default_value=alpha;me.materials.append(m)
    for p in me.polygons:p.use_smooth=True
put('X_HandO',(-8.2,0,3.4),1.);put('X_HandF',(-4.6,0,4.2),1.)
for i in range(6):put('X_Seg%d'%(i%2),(-8.2,.0,2.2-.62*i),1.0+.03*i,i*.7)
for i in range(4):put('X_Seg%d'%(i%2),(-4.6,.0,2.9-.7*i),.95+.03*i,i*.9)
put('X_Wall',(.4,1.5,.3),1.,math.pi);put('X_Plate',(5.6,0,4.6),1.1,.25);put('X_Spike',(4.9,0,.3),2.2);put('X_Star',(8.0,0,5.0),.9);put('X_Star',(8.0,0,3.0),.9,.9)
for k in range(3):put('X_Chunk%d'%k,(6.2+.9*k,0,1.6),.4);put('X_Slab%d'%k,(6.2+1.5*k,-.5,.3),.7,.3)
put('X_Post',(11.4,1,-.6),1.)
if 'D_Hood' not in O:V,C,T=P['D_Hood','Head'];add('D_Hood','Head','SmoothPlastic',V,C,T)
put('D_Hood',(-1.2,0,5.6),1.2);put('D_Plate',(-1.2,0,5.6),1.2)
if 'A_Band' not in O:V,C,T=P['A_Band','Head'];add('A_Band','Head','SmoothPlastic',V,C,T)
put('A_Band',(1.6,0,5.6),1.2);put('A_Plate',(1.6,0,5.6),1.2)
for l,(p,e) in enumerate((((-4,-8,9),900),((8,-9,6),500))):d=bpy.data.lights.new('l%d'%l,'AREA');d.energy=e;d.size=4;o=bpy.data.objects.new('l%d'%l,d);sc.collection.objects.link(o);o.location=p;from mathutils import Vector as Vv;o.rotation_euler=(Vv((0,0,2))-o.location).to_track_quat('-Z','Y').to_euler()
cd=bpy.data.cameras.new('c');co=bpy.data.objects.new('c',cd);sc.collection.objects.link(co);sc.camera=co;co.location=(1.4,-22,3.1);co.rotation_euler=(math.radians(88.5),0,0);cd.lens=34;sc.render.filepath='/tmp/look.png';bpy.ops.render.render(write_still=True)
