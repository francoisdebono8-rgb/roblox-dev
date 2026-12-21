"""Run inside Blender (background): models the Tollkeeper and his purse
(percepteur_model.py), dresses a stand-in body, bakes the shadows of the hollows
(ambient occlusion, Cycles) into the vertex colours, saves the .blend, an FBX,
two check renders and baked.npz (read by pack.py for Studio)."""
import bpy,sys,os,math,time
import numpy as np
D=HERE;sys.path.insert(0,D)
for k in list(sys.modules):
    if k.startswith('percepteur_model'):del sys.modules[k]
import percepteur_model as PM
t0=time.time();bpy.ops.wm.read_factory_settings(use_empty=True);sc=bpy.context.scene
OFF={'Head':(0,1.52,0),'UpperTorso':(0,0,0),'LowerTorso':(0,-1.0,0),'LeftUpperArm':(-1.5,.2,0),'RightUpperArm':(1.5,.2,0),'LeftLowerArm':(-1.55,-.85,0),'RightLowerArm':(1.55,-.85,0),'LeftLowerLeg':(-.52,-3.0,0),'RightLowerLeg':(.52,-3.0,0)}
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
for (n,on),m in PM.P.items():
    V,C,T=m.out();obs[n]=add(n,V,C,T,OFF.get(on) or AWAY[n])
b=PM.M()
for c,r,k in(((0,0,0),(1,.8,.5),PM.NAVY),((0,-1,0),(1,.3,.5),PM.NAVY),((-1.5,.2,0),(.5,.62,.5),PM.NAVY),((1.5,.2,0),(.5,.62,.5),PM.NAVY),((-1.55,-.85,0),(.48,.6,.48),PM.NAVY),((1.55,-.85,0),(.48,.6,.48),PM.NAVY),((-1.55,-1.55,0),(.4,.28,.4),PM.INK),((1.55,-1.55,0),(.4,.28,.4),PM.INK),((-.52,-1.8,0),(.5,.75,.5),PM.NAVY*.8),((.52,-1.8,0),(.5,.75,.5),PM.NAVY*.8),((-.52,-3,0),(.46,.7,.46),PM.NAVY*.8),((.52,-3,0),(.46,.7,.46),PM.NAVY*.8),((-.52,-3.7,-.1),(.5,.2,.6),PM.INK),((.52,-3.7,-.1),(.5,.2,.6),PM.INK)): PM.ball(b,c,r,k)
add('StandIn',*b.out(),(0,0,0))
# the hollows' shadows
sc.render.engine='CYCLES';sc.cycles.device='CPU';sc.cycles.samples=40
w=bpy.data.worlds.new('W');sc.world=w;w.use_nodes=True;w.node_tree.nodes['Background'].inputs[0].default_value=(.62,.74,.86,1);w.light_settings.distance=.55
bpy.ops.object.select_all(action='DESELECT')
for o in obs.values(): o.select_set(True);o.data.color_attributes.active_color=o.data.color_attributes['AO'];bpy.context.view_layer.objects.active=o
sc.render.bake.target='VERTEX_COLORS';bpy.ops.object.bake(type='AO')
out={}
for n,o in obs.items():
    me=o.data;k=len(me.vertices);a=np.empty(k*4,np.float32);me.color_attributes['AO'].data.foreach_get('color',a);ao=np.clip(a.reshape(-1,4)[:,0],0,1)
    b_=np.empty(k*4,np.float32);me.color_attributes['Base'].data.foreach_get('color',b_);b_=b_.reshape(-1,4);sh=(.34+.66*ao**.9)[:,None]
    b_[:,:3]*=sh**1.6;me.color_attributes['Final'].data.foreach_set('color',b_.ravel());me.color_attributes.active_color=me.color_attributes['Final'];out[n]=ao
np.savez_compressed(os.path.join(D,'baked.npz'),**out);t1=time.time()
for nm,rot,e in(('Key',(50,8,-32),3.2),('Rim',(62,0,150),1.6)):
    l=bpy.data.lights.new(nm,'SUN');l.energy=e;l.angle=.12;o=bpy.data.objects.new(nm,l);o.rotation_euler=[math.radians(x) for x in rot];sc.collection.objects.link(o)
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(D,'NinjaDuel_Percepteur.blend'))
bpy.ops.object.select_all(action='DESELECT')
for o in obs.values():o.select_set(True)
try: bpy.ops.export_scene.fbx(filepath=os.path.join(D,'NinjaDuel_Percepteur.fbx'),use_selection=True,colors_type='SRGB',bake_anim=False);fbx=True
except Exception as e: fbx=str(e)
cam=bpy.data.objects.new('Cam',bpy.data.cameras.new('Cam'));sc.collection.objects.link(cam);sc.camera=cam;cam.data.lens=60
sc.cycles.samples=24;sc.cycles.use_denoising=True;sc.render.resolution_x=540;sc.render.resolution_y=760;sc.view_settings.view_transform='Standard'
from mathutils import Vector
def shot(name,eye,look):
    cam.location=eye;cam.rotation_euler=(Vector(look)-Vector(eye)).to_track_quat('-Z','Y').to_euler();sc.render.filepath=os.path.join(D,name);bpy.ops.render.render(write_still=True)
shot('r_full.png',(5.2,-15.5,.2),(0,0,-1.0));shot('r_face.png',(-1.6,-7.4,1.6),(0,0,1.0));shot('r_purse.png',(6.9,-6.0,1.0),(6.05,0,.1))
result={'pieces':len(obs),'bake_s':round(t1-t0,1),'total_s':round(time.time()-t0,1),'fbx':fbx,'verts':sum(len(o.data.vertices) for o in obs.values())}
