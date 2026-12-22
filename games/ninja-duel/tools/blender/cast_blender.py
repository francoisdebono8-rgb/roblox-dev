"""Run inside Blender (background): models the Tollkeeper and his purse
(percepteur_model.py), dresses a stand-in body, bakes the shadows of the hollows
(ambient occlusion, Cycles) into the vertex colours, saves the .blend, an FBX,
two check renders and cast_baked.npz (read by pack.py for Studio)."""
import bpy,sys,os,math,time
import numpy as np
D=HERE;sys.path.insert(0,D)
for k in list(sys.modules):
    if k.startswith(('percepteur_model','rodeur_model','bandit_model','thief_model','cast_model')):del sys.modules[k]
import cast_model as PM
t0=time.time();bpy.ops.wm.read_factory_settings(use_empty=True);sc=bpy.context.scene
OFF=PM.OFF
AWAY={'Purse':(6,0,0),'Coin':(9,0,0)}
def Z(v): return np.stack([v[:,0],v[:,2],v[:,1]],1)          # Roblox (Y up, front -Z) -> Blender (Z up, front -Y)
mat=bpy.data.materials.new('Painted');mat.use_nodes=True;nt=mat.node_tree;bs=nt.nodes['Principled BSDF'];vc=nt.nodes.new('ShaderNodeVertexColor');vc.layer_name='Final';nt.links.new(vc.outputs['Color'],bs.inputs['Base Color']);bs.inputs['Roughness'].default_value=.42
def add(name,V,C,T,at):
    me=bpy.data.meshes.new(name);W=Z(V);me.from_pydata(W.tolist(),[],T[:,::-1].tolist());me.update()
    me.polygons.foreach_set('use_smooth',[True]*len(me.polygons))
    for a in('Base','AO','Final'): me.color_attributes.new(a,'FLOAT_COLOR','POINT')
    lin=np.where(C/255<=.04045,C/255/12.92,((C/255+.055)/1.055)**2.4);q=np.c_[lin,np.ones(len(C))].astype(np.float32).ravel()
    for a in('Base','Final'):me.color_attributes[a].data.foreach_set('color',q)
    ob=bpy.data.objects.new(name,me);ob.location=(at[0],at[2],at[1]);sc.collection.objects.link(ob);me.materials.append(mat);return ob
obs={}
k=0
for (n,on),m in PM.P.items():
    V,C,T=m.out();sx=PM.SHIFT[n[0]]
    if on=='-':at=(sx+k*7,0,0);k+=1
    else:o=OFF[on];at=(o[0]+sx,o[1],o[2])
    obs[n]=add(n,V,C,T,at)
for p,body in(('B',PM.B.BODY),('T',PM.T.BODY),('G',PM.T.BODY),('A',PM.T.BODY)):
    for on,m in body.items():
        v,c,t=m.out();o=OFF[on];add('Body_'+p+on,v,(c*0+np.array([150,104,128.]) if p=='G' and on!='Head' and 'Hand' not in on else c),t,(o[0]+PM.SHIFT[p],o[1],o[2]))
# the hollows' shadows
sc.render.engine='CYCLES';sc.cycles.device='CPU';sc.cycles.samples=40
w=bpy.data.worlds.new('W');sc.world=w;w.use_nodes=True;w.node_tree.nodes['Background'].inputs[0].default_value=(.62,.74,.86,1);w.light_settings.distance=.45
bpy.ops.object.select_all(action='DESELECT')
for o in obs.values(): o.select_set(True);o.data.color_attributes.active_color=o.data.color_attributes['AO'];bpy.context.view_layer.objects.active=o
sc.render.bake.target='VERTEX_COLORS';bpy.ops.object.bake(type='AO')
out={}
for n,o in obs.items():
    me=o.data;k=len(me.vertices);a=np.empty(k*4,np.float32);me.color_attributes['AO'].data.foreach_get('color',a);ao=np.clip(a.reshape(-1,4)[:,0],0,1)
    b_=np.empty(k*4,np.float32);me.color_attributes['Base'].data.foreach_get('color',b_);b_=b_.reshape(-1,4);sh=(.34+.66*ao**.9)[:,None]
    b_[:,:3]*=sh**1.6;me.color_attributes['Final'].data.foreach_set('color',b_.ravel());me.color_attributes.active_color=me.color_attributes['Final'];out[n]=ao
np.savez_compressed(os.path.join(D,'cast_baked.npz'),**out);t1=time.time()
for nm,rot,e in(('Key',(50,8,-32),3.2),('Rim',(62,0,150),1.6)):
    l=bpy.data.lights.new(nm,'SUN');l.energy=e;l.angle=.12;o=bpy.data.objects.new(nm,l);o.rotation_euler=[math.radians(x) for x in rot];sc.collection.objects.link(o)
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(D,'NinjaDuel_Casting.blend'))
bpy.ops.object.select_all(action='DESELECT')
for o in obs.values():o.select_set(True)
try: bpy.ops.export_scene.fbx(filepath=os.path.join(D,'NinjaDuel_Casting.fbx'),use_selection=True,colors_type='SRGB',bake_anim=False);fbx=True
except Exception as e: fbx=str(e)
cam=bpy.data.objects.new('Cam',bpy.data.cameras.new('Cam'));sc.collection.objects.link(cam);sc.camera=cam;cam.data.lens=60
sc.cycles.samples=24;sc.cycles.use_denoising=True;sc.render.resolution_x=540;sc.render.resolution_y=760;sc.view_settings.view_transform='Standard'
from mathutils import Vector
def shot(name,eye,look):
    cam.location=eye;cam.rotation_euler=(Vector(look)-Vector(eye)).to_track_quat('-Z','Y').to_euler();sc.render.filepath=os.path.join(D,name);bpy.ops.render.render(write_still=True)
for n in('B_Shock','B_Dizzy','T_Scared','T_Rope','T_RopeUp','G_Happy','A_AvSad'):obs[n].hide_render=True
sc.render.film_transparent=True;sc.render.image_settings.color_mode='RGBA';sc.render.resolution_x=900;sc.render.resolution_y=900
shot('c_granny.png',(9-1.5,-6.6,5.7),(9,0,5.0))
result={'pieces':len(obs),'bake_s':round(t1-t0,1),'total_s':round(time.time()-t0,1),'fbx':fbx,'verts':sum(len(o.data.vertices) for o in obs.values())}
