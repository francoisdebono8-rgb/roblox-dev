"""Blender (cloud, bpy): the crown and the cape, shadows of the hollows baked in, .blend, check render."""
import bpy,math,pickle,time,numpy as np
from mathutils import Vector
P=pickle.load(open('split.pkl','rb'));bpy.ops.wm.read_factory_settings(use_empty=True);sc=bpy.context.scene
Z=lambda v:np.stack([v[:,0],v[:,2],v[:,1]],1)
mat=bpy.data.materials.new('Painted');mat.use_nodes=True;nt=mat.node_tree;bs=nt.nodes['Principled BSDF'];vc=nt.nodes.new('ShaderNodeVertexColor');vc.layer_name='Final';nt.links.new(vc.outputs['Color'],bs.inputs['Base Color']);bs.inputs['Roughness'].default_value=.38
obs={}
for i,((n,on),(V,C,T)) in enumerate(P.items()):
    me=bpy.data.meshes.new(n);me.from_pydata(Z(V).tolist(),[],T[:,::-1].tolist());me.update();me.polygons.foreach_set('use_smooth',[True]*len(me.polygons))
    lin=np.where(C/255<=.04045,C/255/12.92,((C/255+.055)/1.055)**2.4);q=np.c_[lin,np.ones(len(C))].astype(np.float32).ravel()
    for a in('Base','AO','Final'):me.color_attributes.new(a,'FLOAT_COLOR','POINT')
    for a in('Base','Final'):me.color_attributes[a].data.foreach_set('color',q)
    ob=bpy.data.objects.new(n,me);ob.location=(i*3.4,0,0);sc.collection.objects.link(ob);me.materials.append(mat);obs[n]=ob
sc.render.engine='CYCLES';sc.cycles.device='CPU';sc.cycles.samples=32;w=bpy.data.worlds.new('W');sc.world=w;w.use_nodes=True;w.node_tree.nodes['Background'].inputs[0].default_value=(.62,.74,.86,1);w.light_settings.distance=.45
for o in obs.values():o.select_set(True);o.data.color_attributes.active_color=o.data.color_attributes['AO'];bpy.context.view_layer.objects.active=o
sc.render.bake.target='VERTEX_COLORS';t=time.time();bpy.ops.object.bake(type='AO');out={}
for n,o in obs.items():
    me=o.data;k=len(me.vertices);a=np.empty(k*4,np.float32);me.color_attributes['AO'].data.foreach_get('color',a);ao=np.clip(a.reshape(-1,4)[:,0],0,1);b=np.empty(k*4,np.float32);me.color_attributes['Base'].data.foreach_get('color',b);b=b.reshape(-1,4);b[:,:3]*=((.34+.66*ao**.9)[:,None])**1.6;me.color_attributes['Final'].data.foreach_set('color',b.ravel());me.color_attributes.active_color=me.color_attributes['Final'];out[n]=ao
np.savez_compressed('split_baked.npz',**out);print('bake %.1f s'%(time.time()-t),{n:round(float(a.mean()),2) for n,a in out.items()})
for nm,rot,e in(('Key',(50,8,-32),3.2),('Rim',(62,0,150),1.6)):l=bpy.data.lights.new(nm,'SUN');l.energy=e;l.angle=.12;o=bpy.data.objects.new(nm,l);o.rotation_euler=[math.radians(x) for x in rot];sc.collection.objects.link(o)
bpy.ops.wm.save_as_mainfile(filepath='/home/claude/cm/serie/j13/NinjaDuel_BucheTranchee.blend')
cam=bpy.data.objects.new('Cam',bpy.data.cameras.new('Cam'));sc.collection.objects.link(cam);sc.camera=cam;cam.data.lens=60;sc.cycles.samples=16;sc.render.resolution_x=520;sc.render.resolution_y=520;sc.view_settings.view_transform='Standard'
def shot(name,eye,look):cam.location=eye;cam.rotation_euler=(Vector(look)-Vector(eye)).to_track_quat('-Z','Y').to_euler();sc.render.filepath='/home/claude/cm/serie/j13/'+name;bpy.ops.render.render(write_still=True)
shot('l0.png',(1.7,-9,1.2),(1.7,0,0))
