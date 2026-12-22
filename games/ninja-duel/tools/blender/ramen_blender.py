"""Blender (cloud, bpy): the shadows of the hollows baked into the props of the ramen clip, .blend, check renders."""
import bpy,math,pickle,time,numpy as np
from mathutils import Vector
D='/home/claude/cm/serie/j14/';P=pickle.load(open(D+'ramen.pkl','rb'));bpy.ops.wm.read_factory_settings(use_empty=True);sc=bpy.context.scene
Z=lambda v:np.stack([v[:,0],v[:,2],v[:,1]],1);AT={'P_Cart':(0,14,0),'P_Bowl':(0,0,0),'P_Empty':(2.2,0,0),'P_Sticks':(4.2,0,0),'P_Stool':(6.6,0,-.9),'P_Crater':(11,0,0)}
mat=bpy.data.materials.new('Painted');mat.use_nodes=True;nt=mat.node_tree;bs=nt.nodes['Principled BSDF'];vc=nt.nodes.new('ShaderNodeVertexColor');vc.layer_name='Final';nt.links.new(vc.outputs['Color'],bs.inputs['Base Color']);bs.inputs['Roughness'].default_value=.38
obs={}
for i,((n,on),(V,C,T)) in enumerate(P.items()):
    V,C,T=np.asarray(V,float),np.asarray(C,float),np.asarray(T);me=bpy.data.meshes.new(n);me.from_pydata(Z(V).tolist(),[],T[:,::-1].tolist());me.update();me.polygons.foreach_set('use_smooth',[True]*len(me.polygons))
    lin=np.where(C/255<=.04045,C/255/12.92,((C/255+.055)/1.055)**2.4);q=np.c_[lin,np.ones(len(C))].astype(np.float32).ravel()
    for a in('Base','AO','Final'):me.color_attributes.new(a,'FLOAT_COLOR','POINT')
    for a in('Base','Final'):me.color_attributes[a].data.foreach_set('color',q)
    ob=bpy.data.objects.new(n,me);ob.location=AT.get(n,(i*4,-30,0));sc.collection.objects.link(ob);me.materials.append(mat);obs[n]=ob
sc.render.engine='CYCLES';sc.cycles.device='CPU';sc.cycles.samples=24;w=bpy.data.worlds.new('W');sc.world=w;w.use_nodes=True;w.node_tree.nodes['Background'].inputs[0].default_value=(.62,.74,.86,1);w.light_settings.distance=.6
for o in obs.values():o.select_set(True);o.data.color_attributes.active_color=o.data.color_attributes['AO'];bpy.context.view_layer.objects.active=o
sc.render.bake.target='VERTEX_COLORS';t=time.time();bpy.ops.object.bake(type='AO');out={}
for n,o in obs.items():
    me=o.data;k=len(me.vertices);a=np.empty(k*4,np.float32);me.color_attributes['AO'].data.foreach_get('color',a);ao=np.clip(a.reshape(-1,4)[:,0],0,1);b=np.empty(k*4,np.float32);me.color_attributes['Base'].data.foreach_get('color',b);b=b.reshape(-1,4);b[:,:3]*=((.34+.66*ao**.9)[:,None])**1.6;me.color_attributes['Final'].data.foreach_set('color',b.ravel());me.color_attributes.active_color=me.color_attributes['Final'];out[n]=ao
np.savez_compressed(D+'ramen_baked.npz',**out);print('bake %.1f s'%(time.time()-t))
for nm,rot,e in(('Key',(50,8,-32),3.2),('Rim',(62,0,150),1.6)):l=bpy.data.lights.new(nm,'SUN');l.energy=e;l.angle=.12;o=bpy.data.objects.new(nm,l);o.rotation_euler=[math.radians(x) for x in rot];sc.collection.objects.link(o)
bpy.ops.wm.save_as_mainfile(filepath=D+'NinjaDuel_DernierBol.blend')
cam=bpy.data.objects.new('Cam',bpy.data.cameras.new('Cam'));sc.collection.objects.link(cam);sc.camera=cam;cam.data.lens=60;sc.cycles.samples=12;sc.render.resolution_x=640;sc.render.resolution_y=520;sc.view_settings.view_transform='Standard'
def shot(name,eye,look):cam.location=eye;cam.rotation_euler=(Vector(look)-Vector(eye)).to_track_quat('-Z','Y').to_euler();sc.render.filepath=D+name;bpy.ops.render.render(write_still=True)
shot('r0.png',(.9,-4.6,2.6),(.9,0,.05));shot('r1.png',(8.2,-13,6.5),(8.0,0,-.2));shot('r2.png',(7,-10,7.5),(0,14,4.6))
sc.render.resolution_x=400
for n in('A_AvYell','A_AvWide'):o=obs[n];o.location=(o.location.x,-60,0)
