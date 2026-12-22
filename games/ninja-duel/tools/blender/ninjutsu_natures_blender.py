"""Blender (cloud, bpy): the three village ninjas dressed on the stand-in body, shadows of the hollows baked in, .blend, check renders."""
import bpy,math,pickle,time,sys,numpy as np
from mathutils import Vector
sys.path.insert(0,'/home/claude/cm/serie/j10');import thief_model as TM
from bandit_model import OFF
D='/home/claude/cm/serie/j19/';P=pickle.load(open(D+'clans.pkl','rb'));bpy.ops.wm.read_factory_settings(use_empty=True);sc=bpy.context.scene
Z=lambda v:np.stack([v[:,0],v[:,2],v[:,1]],1);SH={'D':-5,'E':0,'F':5,'A':10,'P':0};PR={'P_Post':(18,0),'P_PostA':(20.4,0),'P_PostB':(20.4,0),'P_Shield':(24.5,0),'P_Garden':(32,0),'P_Wave':(46,0),'P_Crack':(58,3),'P_Rake':(61,3),'P_BallCore':(66,2),'P_BallFire':(66,2),'P_BallFlame':(66,2),'P_Shard1':(70,1),'P_Shard2':(72,1),'P_Shard3':(74,1),'P_Shard4':(76,1)}
mat=bpy.data.materials.new('Painted');mat.use_nodes=True;nt=mat.node_tree;bs=nt.nodes['Principled BSDF'];vc=nt.nodes.new('ShaderNodeVertexColor');vc.layer_name='Final';nt.links.new(vc.outputs['Color'],bs.inputs['Base Color']);bs.inputs['Roughness'].default_value=.85
obs={}
mat2=mat.copy();mat2.node_tree.nodes['Principled BSDF'].inputs['Roughness'].default_value=1.;mat2.node_tree.nodes['Principled BSDF'].inputs['Specular IOR Level'].default_value=0.
SANDY=()
def add(n,V,C,T,at):
    V,C,T=np.asarray(V,float),np.asarray(C,float),np.asarray(T);me=bpy.data.meshes.new(n);me.from_pydata(Z(V).tolist(),[],T[:,::-1].tolist());me.update();me.polygons.foreach_set('use_smooth',[True]*len(me.polygons))
    lin=np.where(C/255<=.04045,C/255/12.92,((C/255+.055)/1.055)**2.4);q=np.c_[lin,np.ones(len(C))].astype(np.float32).ravel()
    for a in('Base','AO','Final'):me.color_attributes.new(a,'FLOAT_COLOR','POINT')
    for a in('Base','Final'):me.color_attributes[a].data.foreach_set('color',q)
    ob=bpy.data.objects.new(n,me);ob.location=(at[0],at[2],at[1]);sc.collection.objects.link(ob);me.materials.append(mat2 if n in SANDY else mat);return ob
k=0
for (n,on),(V,C,T) in P.items():
    if on=='-':x=PR.get(n);x=x or (90+16*k,0);k+=1;obs[n]=add(n,V,C,T,(x[0],0 if n!='P_PostA' else .9,x[1]))
    else:o=OFF[on];obs[n]=add(n,V,C,T,(o[0]+SH[n[0]],o[1],o[2]))
COL={'D':((84,68,50),(54,45,38),(196,146,108)),'E':((34,44,66),(26,32,48),(206,164,134)),'F':((48,48,54),(34,34,40),(140,98,72)),'A':((40,170,190),(24,28,48),(226,196,140))}
for p,(top,leg,sk) in COL.items():
    for on,m in TM.BODY.items():
        v,c,t=m.out();o=OFF[on];col=sk if on=='Head' or 'Hand' in on else leg if 'Leg' in on or 'Foot' in on or on=='LowerTorso' else top;add('Body_'+p+on,v,np.broadcast_to(np.array(col,float),np.asarray(v).shape),t,(o[0]+SH[p],o[1],o[2]))
new={}
for (n,on),(V,C,T) in P.items():
    o=obs[n];lim=14500 if on!='-' else 10**9
    if len(T)>lim*1.02:
        bpy.context.view_layer.objects.active=o;m=o.modifiers.new('d','DECIMATE');m.ratio=lim/len(T);bpy.ops.object.modifier_apply(modifier='d')
    me=o.data;me.calc_loop_triangles();k=len(me.vertices);v=np.empty(k*3,np.float32);me.vertices.foreach_get('co',v);v=v.reshape(-1,3);t=np.empty(len(me.loop_triangles)*3,np.int32);me.loop_triangles.foreach_get('vertices',t);t=t.reshape(-1,3);c=np.empty(k*4,np.float32);me.color_attributes['Base'].data.foreach_get('color',c);c=np.clip(c.reshape(-1,4)[:,:3],0,1);c=np.where(c<=.0031308,c*12.92,1.055*c**(1/2.4)-.055)*255
    new[n,on]=(v[:,[0,2,1]].astype(float),c.astype(float),t[:,::-1].astype(int))
pickle.dump(new,open(D+'clans.pkl','wb'));print('triangles',sum(len(q[2]) for q in new.values()),{k[0]:len(q[2]) for k,q in new.items() if len(q[2])>5000})
sc.render.engine='CYCLES';sc.cycles.device='CPU';sc.cycles.samples=24;w=bpy.data.worlds.new('W');sc.world=w;w.use_nodes=True;w.node_tree.nodes['Background'].inputs[0].default_value=(.62,.74,.86,1);w.light_settings.distance=.6
for o in obs.values():o.select_set(True);o.data.color_attributes.active_color=o.data.color_attributes['AO'];bpy.context.view_layer.objects.active=o
sc.render.bake.target='VERTEX_COLORS';t=time.time();bpy.ops.object.bake(type='AO');out={}
for n,o in obs.items():
    me=o.data;k=len(me.vertices);a=np.empty(k*4,np.float32);me.color_attributes['AO'].data.foreach_get('color',a);ao=np.clip(a.reshape(-1,4)[:,0],0,1);b=np.empty(k*4,np.float32);me.color_attributes['Base'].data.foreach_get('color',b);b=b.reshape(-1,4);b[:,:3]*=((.34+.66*ao**.9)[:,None])**1.6;me.color_attributes['Final'].data.foreach_set('color',b.ravel());me.color_attributes.active_color=me.color_attributes['Final'];out[n]=ao
np.savez_compressed(D+'clans_baked.npz',**out);print('bake %.1f s'%(time.time()-t))
for nm,rot,e in(('Key',(50,8,-32),3.2),('Rim',(62,0,150),1.6)):l=bpy.data.lights.new(nm,'SUN');l.energy=e;l.angle=.12;o=bpy.data.objects.new(nm,l);o.rotation_euler=[math.radians(x) for x in rot];sc.collection.objects.link(o)
bpy.ops.wm.save_as_mainfile(filepath=D+'NinjaDuel_CinqNatures.blend')
for n in('D_Shock','A_AvYell','A_AvWide','A_AvAngry','A_AvSad'):obs[n].hide_render=True
cam=bpy.data.objects.new('Cam',bpy.data.cameras.new('Cam'));sc.collection.objects.link(cam);sc.camera=cam;cam.data.lens=60;sc.cycles.samples=12;sc.view_settings.view_transform='Standard'
def shot(name,eye,look,w=900,h=640):sc.render.resolution_x=w;sc.render.resolution_y=h;cam.location=eye;cam.rotation_euler=(Vector(look)-Vector(eye)).to_track_quat('-Z','Y').to_euler();sc.render.filepath=D+name;bpy.ops.render.render(write_still=True)
names=[n for n,on in P if on=='-'];pos={n:obs[n].location for n in names};print({n:round(pos[n][0]) for n in names})
for i,(n,d,h) in enumerate((('P_WheelFire',11,0),('P_KoiA',12,.8),('P_Drum',4.5,0),('P_Bell',17,3.6),('P_LeafA',4,0),('P_Crown',11,1.6))):
    x=pos[n][0];shot('v%d.png'%i,(x-d*.72,-d*.80,h+d*.30),(x,0,h),440,440)
