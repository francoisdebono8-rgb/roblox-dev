"""The forest set as Blender objects. HOME = the fight's place in the village's plan (x, z, yaw): the film's X = right of the picture, Z = toward the lens."""
import bpy,pickle,math,numpy as np
from mathutils import Matrix,Vector
HOME=(0.,640.,0.)
lin=lambda c:np.where(np.asarray(c,float)/255<=.04045,np.asarray(c,float)/255/12.92,((np.asarray(c,float)/255+.055)/1.055)**2.4)
def material(kind):
    n='set_'+kind;m=bpy.data.materials.get(n)
    if m:return m
    m=bpy.data.materials.new(n);nt=m.node_tree;bs=nt.nodes['Principled BSDF'];vc=nt.nodes.new('ShaderNodeVertexColor');vc.layer_name='C';nt.links.new(vc.outputs['Color'],bs.inputs['Base Color']);bs.inputs['Roughness'].default_value=.85;bs.inputs['Specular IOR Level'].default_value=.2
    if kind=='Neon':nt.links.new(vc.outputs['Color'],bs.inputs['Emission Color']);bs.inputs['Emission Strength'].default_value=1.2
    return m
def mesh(name,V,C,N,T,mat):                                             # game axes (x,y up,z) -> Blender (x,-z,y)
    me=bpy.data.meshes.new(name);W=np.c_[V[:,0],-V[:,2],V[:,1]];me.from_pydata(W.tolist(),[],T.tolist());me.update();me.validate();me.polygons.foreach_set('use_smooth',[True]*len(me.polygons))
    a=me.color_attributes.new('C','FLOAT_COLOR','POINT');a.data.foreach_set('color',np.c_[lin(C),np.ones(len(V))].astype(np.float32).ravel());n_=len(me.vertices);assert n_==len(V),(name,n_,len(V));me.normals_split_custom_set_from_vertices(np.c_[N[:,0],-N[:,2],N[:,1]].tolist());me.materials.append(material(mat));return me
def build(sc,home=HOME,near=None,skip=()):
    D=pickle.load(open('wood.pkl','rb'));ME={n:[mesh(f'{n}_{p}',V,C,N,T,m) for p,m,V,C,N,T in L if not (n.startswith('Wood') and p=='Ground')] for n,L in D['models'].items()};root=bpy.data.objects.new('place',None);sc.collection.objects.link(root)
    a=math.radians(home[2]);root.matrix_world=(Matrix.Translation((home[0],-home[1],0))@Matrix.Rotation(a,4,'Z')).inverted();k=0
    for m,x,y,z,yaw,s,tag in D['put']:
        if m in skip or (near and math.hypot(x-home[0],z-home[1])>near):continue
        s=s if isinstance(s,tuple) else (s,)*3
        for i,me in enumerate(ME[m]):
            o=bpy.data.objects.new(f'{m}_{k}_{i}',me);o.parent=root;o.matrix_local=Matrix.Translation((x,-z,y))@Matrix.Rotation(math.radians(yaw),4,'Z')@Matrix.Diagonal((s[0],s[2],s[1],1));sc.collection.objects.link(o);o.visible_shadow=not m.startswith(('Wood','Tree','Rope','Garland'))
        k+=1
    v=[(-400,-520,-.12),(400,-520,-.12),(400,520,-.12),(-400,520,-.12)];me=bpy.data.meshes.new('grass');me.from_pydata([(x,y-400,z) for x,y,z in v],[],[(0,1,2,3)]);me.update();at=me.color_attributes.new('C','FLOAT_COLOR','POINT');at.data.foreach_set('color',np.tile(np.r_[lin((74,104,52)),1],4).astype(np.float32));me.materials.append(material('Grass'));o=bpy.data.objects.new('grass',me);o.parent=root;sc.collection.objects.link(o)
    return root
def light(sc,az=30,el=48,e=4.4):
    wd=bpy.data.worlds.new('W');sc.world=wd;bg=wd.node_tree.nodes['Background'];bg.inputs[0].default_value=(.42,.62,.92,1);bg.inputs[1].default_value=.9
    l=bpy.data.lights.new('sun','SUN');l.energy=e;l.angle=.02;l.color=(1,.90,.74);o=bpy.data.objects.new('sun',l);o.rotation_euler=(math.radians(90-el),0,math.radians(az));sc.collection.objects.link(o);sc.view_settings.view_transform='Standard'
def cycles(sc,w,spp=6):
    sc.render.engine='CYCLES';c=sc.cycles;c.device='CPU';c.samples=spp;c.use_adaptive_sampling=True;c.adaptive_threshold=.1;c.use_denoising=True;c.denoiser='OPENIMAGEDENOISE';c.denoising_quality='FAST';c.max_bounces=2;c.diffuse_bounces=1;c.glossy_bounces=1;sc.render.use_persistent_data=True;sc.render.resolution_x,sc.render.resolution_y=w,w*16//9;sc.render.image_settings.file_format='JPEG';sc.render.threads_mode='FIXED';sc.render.threads=2
def lens(sc,eye,at,fov,name='L'):
    cd=bpy.data.cameras.new(name);co=bpy.data.objects.new(name,cd);sc.collection.objects.link(co);cd.sensor_fit='VERTICAL';cd.sensor_height=24;cd.lens=12/math.tan(math.radians(fov)/2);cd.clip_end=2000;e=Vector((eye[0],-eye[2],eye[1]));t=Vector((at[0],-at[2],at[1]));co.location=e;co.rotation_euler=(t-e).to_track_quat('-Z','Y').to_euler();sc.camera=co;return co
if __name__=='__main__':
    import sys,cv2,time
    bpy.ops.wm.read_factory_settings(use_empty=True);sc=bpy.context.scene;build(sc,(0,0,0));light(sc);cycles(sc,360);ims=[]
    V=[('gate giants',(-13,3.2,588),(-9,5,520),44),('left trunk',(-13,3,586),(-24,6,560),44),('clearing N',(0,3,672),(0,5,600),44),('clearing NE',(-6,3,665),(14,6,610),44),('reverse S',(-13,3,536),(-9,5,600),44),('giant6',(18,3,548),(26,6,515),44),('east look',(-34,3,540),(10,5,540),44),('gate near',(-4,3,470),(0,8,421),50)]
    for n,e,a,f in V:
        lens(sc,e,a,f);t=time.time();sc.render.filepath='/tmp/_s.jpg';bpy.ops.render.render(write_still=True);im=cv2.imread('/tmp/_s.jpg');cv2.putText(im,n,(6,18),0,.55,(0,0,255),2,cv2.LINE_AA);ims.append(im);print('TIME',n,round(time.time()-t,1))
    cv2.imwrite('set1.jpg',np.vstack([np.hstack(ims[:4]),np.hstack(ims[4:])]))
