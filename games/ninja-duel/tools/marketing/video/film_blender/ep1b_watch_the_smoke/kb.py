"""key pictures of fight 1, « WATCH THE SMOKE. »: the avenue at sunset, the avatar and his clones, one ninja of the Storm clan.
kb.py w spp shot shot ..    (game axes: x along the street, y up, z across; the lens in the same axes)"""
import sys,os,math,pickle,random,time,numpy as np,bpy,cv2
sys.path.insert(0,'/home/claude/cm/serie/j10');import thief_model as TM
from act import *
import setb
from mathutils import Matrix,Vector
M=np.array([[1,0,0],[0,0,-1],[0,1,0]],float);lin=setb.lin
FULL={'LowerTorso':'LowerTorso','UpperTorso':'UpperTorso','Head':'Head','RUA':'RightUpperArm','LUA':'LeftUpperArm','RLA':'RightLowerArm','LLA':'LeftLowerArm','RH':'RightHand','LH':'LeftHand','RUL':'RightUpperLeg','LUL':'LeftUpperLeg','RLL':'RightLowerLeg','LLL':'LeftLowerLeg','RF':'RightFoot','LF':'LeftFoot'}
SK=(236,204,150);TOP=(30,122,140);NAVY=(24,27,46);BLK=(24,22,28);ST=dict(top=(104,104,108),leg=(58,58,62),sk=(140,98,72))
P=pickle.load(open('clans.pkl','rb'));X=pickle.load(open('props.pkl','rb'))
bpy.ops.wm.open_mainfile(filepath=os.path.abspath(os.environ.get('SET','street.blend')));sc=bpy.context.scene
for o in list(sc.objects):
    if o.name.startswith(('cliff_far','kage_','clouds')):o.hide_render=True
for vl in sc.view_layers:vl.use_sky=True
sc.render.film_transparent=False
mat=setb.material('Paint');LIVE=[]
GONE={o.name for o in sc.objects if o.hide_render};WORLD={}
for o in sc.objects:
    if o.type in('MESH','CURVE'):b=[(o.matrix_world@Vector(c)).y for c in o.bound_box];WORLD[o.name]=(min(b)+max(b))/2
def emis(n,c,e,edge=None):
    m=bpy.data.materials.get(n)
    if m:return m
    m=bpy.data.materials.new(n);nt=m.node_tree;nt.nodes.clear();o=nt.nodes.new('ShaderNodeOutputMaterial');em=nt.nodes.new('ShaderNodeEmission');em.inputs[1].default_value=e
    if edge:
        lw=nt.nodes.new('ShaderNodeLayerWeight');lw.inputs[0].default_value=.45;mx=nt.nodes.new('ShaderNodeValToRGB');mx.color_ramp.elements[0].color=(*lin(c),1);mx.color_ramp.elements[1].color=(*lin(edge),1);nt.links.new(lw.outputs['Facing'],mx.inputs[0]);nt.links.new(mx.outputs[0],em.inputs[0])
    else:em.inputs[0].default_value=(*lin(c),1)
    nt.links.new(em.outputs[0],o.inputs[0]);return m
def fire_mat(n,e,scale=1.6):
    m=bpy.data.materials.get(n)
    if m:return m
    m=bpy.data.materials.new(n);nt=m.node_tree;nt.nodes.clear();o=nt.nodes.new('ShaderNodeOutputMaterial');em=nt.nodes.new('ShaderNodeEmission');em.inputs[1].default_value=e;tc=nt.nodes.new('ShaderNodeTexCoord');no=nt.nodes.new('ShaderNodeTexNoise');no.inputs['Scale'].default_value=scale;no.inputs['Detail'].default_value=5;no.inputs['Distortion'].default_value=.6;lw=nt.nodes.new('ShaderNodeLayerWeight');lw.inputs[0].default_value=.5;ma=nt.nodes.new('ShaderNodeMath');ma.operation='MULTIPLY_ADD';ma.inputs[1].default_value=.55;cr=nt.nodes.new('ShaderNodeValToRGB')
    nt.links.new(tc.outputs['Object'],no.inputs['Vector']);nt.links.new(lw.outputs['Facing'],ma.inputs[0]);nt.links.new(no.outputs[0],ma.inputs[2]);nt.links.new(ma.outputs[0],cr.inputs[0]);nt.links.new(cr.outputs[0],em.inputs[0]);el=cr.color_ramp.elements;el[0].position=.34;el[0].color=(1,.80,.34,1);el[1].position=1.0;el[1].color=(.10,.012,.004,1)
    for p_,c in((.50,(1,.40,.05,1)),(.68,(.85,.13,.012,1)),(.84,(.42,.035,.006,1))):q=el.new(p_);q.color=c
    nt.links.new(em.outputs[0],o.inputs[0]);return m
def smoke_mat(n,c,k):                                                     # a puff that lets the light through at its edges
    m=bpy.data.materials.get(n)
    if m:return m
    m=bpy.data.materials.new(n);nt=m.node_tree;bs=nt.nodes['Principled BSDF'];bs.inputs['Base Color'].default_value=(*lin(c),1);bs.inputs['Roughness'].default_value=1;bs.inputs['Specular IOR Level'].default_value=0;bs.inputs['Emission Color'].default_value=(*lin(c),1);bs.inputs['Emission Strength'].default_value=.10
    lw=nt.nodes.new('ShaderNodeLayerWeight');lw.inputs[0].default_value=.5;mr=nt.nodes.new('ShaderNodeMapRange');mr.inputs[1].default_value=.25;mr.inputs[2].default_value=.95;mr.inputs[3].default_value=k;mr.inputs[4].default_value=0;nt.links.new(lw.outputs['Facing'],mr.inputs[0]);nt.links.new(mr.outputs[0],bs.inputs['Alpha']);return m
MESH={}
def mesh(n,V,C,T,m=None,N_=None,smooth=True):
    if n in MESH:return MESH[n]
    V=np.asarray(V,float);T=np.asarray(T);d=bpy.data.meshes.new(n);d.from_pydata((V@M.T).tolist(),[],T.tolist());d.update();d.polygons.foreach_set('use_smooth',[smooth]*len(d.polygons));C=np.broadcast_to(np.asarray(C,float),(len(V),3));a=d.color_attributes.new('C','FLOAT_COLOR','POINT');a.data.foreach_set('color',np.c_[lin(C),np.ones(len(V))].astype(np.float32).ravel());d.materials.append(m or mat)
    if N_ is not None:d.normals_split_custom_set_from_vertices((np.asarray(N_)@M.T).tolist())
    MESH[n]=d;return d
def ball(n,m,sub=4,rough=0.,seed=0):
    if n not in MESH:
        import bmesh;bm=bmesh.new();bmesh.ops.create_icosphere(bm,subdivisions=sub,radius=1);r=np.random.RandomState(seed);W=r.normal(size=(7,3))*2.4;F=r.uniform(0,6,7)
        for v in bm.verts:p=np.array(v.co);v.co=v.co*(1+rough*float(np.sin(W@p+F).mean()*2))
        d=bpy.data.meshes.new(n);bm.to_mesh(d);bm.free();d.polygons.foreach_set('use_smooth',[True]*len(d.polygons));d.materials.append(m);MESH[n]=d
    return MESH[n]
def bx(n,lo,hi,c,m=None):
    lo,hi=np.array(lo,float),np.array(hi,float);v=np.array([[x,y,z] for x in(lo[0],hi[0]) for y in(lo[1],hi[1]) for z in(lo[2],hi[2])]);t=[]
    for q in([0,1,3,2],[4,6,7,5],[0,4,5,1],[2,3,7,6],[0,2,6,4],[1,5,7,3]):t+=[[q[0],q[1],q[2]],[q[0],q[2],q[3]]]
    return mesh(n,v[np.array(t).ravel()],c,np.arange(36).reshape(-1,3),m,None,False)
def put(d,R,c,s=(1,1,1),shadow=True):
    o=bpy.data.objects.new(d.name,d);sc.collection.objects.link(o);LIVE.append(o);s=np.array(s,float) if np.ndim(s) else np.ones(3)*s
    W=np.eye(4);W[:3,:3]=M@np.asarray(R)@np.diag(s)@M.T;W[:3,3]=M@np.asarray(c,float);o.matrix_world=Matrix(W.tolist());o.visible_shadow=shadow;return o
HAIR=[];_r=np.random.RandomState(4)
for i in range(46):
    a=_r.uniform(0,2*math.pi);k=_r.uniform(.15,1);x,z=.62*k*math.cos(a),.62*k*math.sin(a);s=_r.uniform(.24,.38);HAIR.append((np.array([x,.72+_r.uniform(0,.16)*(1.2-k),z]),qmat(qrot(*[_r.uniform(-28,28) for _ in range(3)])),s))
for i in range(16):a=math.radians(50+260*i/15);HAIR.append((np.array([.72*math.cos(a-math.pi/2),.36,.72*math.sin(a-math.pi/2)]),yawR(_r.uniform(0,90)),.2))
def who(kind,pts,face='AvAngry',skip=()):
    for i,b in enumerate(B):
        full=FULL[b[4]];R,c=pts[i];v,_,t=TM.BODY[full].out()
        if kind=='me':
            col=SK if full=='Head' or 'Hand' in full else BLK if 'Foot' in full else NAVY if 'Leg' in full or full=='LowerTorso' else TOP
            put(mesh('me_'+full,v,np.where(np.asarray(v)[:,1:2]>-.4,np.array(TOP),np.array(NAVY)) if full=='LowerTorso' else col,t),R,c)
            if 'LowerLeg' in full:put(bx('hem',(-.485,-.44,-.485),(.485,-.26,.485),(226,226,222)),R,c)
            if full=='UpperTorso':put(bx('seam',(-.05,-.72,-.575),(.05,.70,-.55),(226,226,222)),R,c)
            if full=='LowerTorso':put(bx('sash',(-1.10,-.02,-.60),(1.10,.24,.60),BLK),R,c)
            if full=='Head':
                if face in('','AvAngry'):
                    for x in(-.27,.27):put(bx('eye%d'%(x>0),(x-.075,-.02,-.79),(x+.075,.26,-.74),(20,18,22)),R,c)
                    put(bx('mouth',(-.17,-.34,-.79),(.17,-.28,-.74),(20,18,22)),R,c)
                h=bx('lock',(-1,-.7,-1),(1,.7,1),(46,32,24))
                for p,r,s in HAIR:put(h,R@r,c+R@p,s)
            for (n,on),(V,C,T) in P.items():
                if on==full and (n=='A_Band' or n=='A_'+face):put(mesh(n,V,C,T),R,c)
        else:
            put(mesh('st_'+full,v,ST['sk'] if full=='Head' or 'Hand' in full else ST['leg'] if 'Leg' in full or 'Foot' in full else ST['top'],t),R,c)
            for (n,on),(V,C,T) in P.items():
                if on==full and n[:2]=='F_' and n not in skip:put(mesh(n,V,C,T),R,c)
                if on==full and n in('D_Cowl','D_Tail') and 'scarf' not in skip:C=np.asarray(C,float);put(mesh('red'+n,V,np.array((168,38,34))*(C.mean(1,keepdims=True)/C.mean()),T),R,c)
            if full=='UpperTorso':
                for sg in(-1,1):put(bx('lapel%d'%sg,(-.07,-.80,-.03),(.07,.62,.03),(58,58,64)),qmat(qrot(0,0,0)) if False else R@qmat(qrot(0,0,-24*sg)),c+R@np.array([.10*sg,-.10,-.555]))
            if full=='LowerTorso':put(bx('belt',(-1.10,.02,-.60),(1.10,.30,.60),(128,30,28)),R,c);put(bx('skirt',(-1.09,-.46,-.59),(1.09,.02,.59),(84,84,90)),R,c)
def cast(kind,src,at,yaw,t=0,pit=0,rol=0,mir=False,ground=False,add=None,fix=None,**k):
    q,p=samp(src,t) if isinstance(src,str) else pose(src);q=q.copy()
    if mir:q,p=mirror(q,p)
    for n,v in (add or {}).items():q[IX[n]]=qm(q[IX[n]],qrot(*v))
    for n,v in (fix or {}).items():q[IX[n]]=qrot(*v)
    R=eul(pit,yaw,rol);pts=fk(R,np.array(at,float)+np.array([0,3 if ground else 0,0]),q,p)
    if ground:
        lo=min((c[1]+(CN*np.array(B[i][5])@r.T)[:,1].min()) for i,(r,c) in enumerate(pts));pts=[(r,c-np.array([0,lo-at[1],0])) for r,c in pts]
    who(kind,pts,**k);return pts
from mathutils import noise as NZ
def billow(k):
    n=f'bil{k}'
    if n in MESH:return MESH[n]
    import bmesh;bm=bmesh.new();bmesh.ops.create_icosphere(bm,subdivisions=5,radius=1);o=Vector((k*7.3,k*3.1,k*1.7))
    for v in bm.verts:
        p=v.co.copy();h=0;a=.34;f=1.35
        for _ in range(4):h+=a*(1-abs(NZ.noise(p*f+o))*2.1);a*=.5;f*=2.1
        v.co=p*(.72+h)
    d=bpy.data.meshes.new(n);bm.to_mesh(d);bm.free();d.polygons.foreach_set('use_smooth',[True]*len(d.polygons));MESH[n]=d;return d
def puff(c,s,kind='smoke',seed=0,sq=1.):
    m=dict(smoke=smoke_mat('smk',(238,226,214),.95),dark=smoke_mat('dk',(70,58,56),.96),fire=fire_mat('fire',2.0),hot=emis('hot',(255,240,196),9),dust=smoke_mat('dst',(214,186,148),.8))[kind];r=np.random.RandomState(seed);R=qmat(qrot(*r.uniform(0,360,3)))
    k=seed%5;n=f'bil{k}{kind}'
    if n not in MESH:MESH[n]=billow(k).copy();MESH[n].materials.append(m)
    return put(MESH[n],R,c,(s,s*sq,s),False)
def cloud(c,s,n,kind='smoke',seed=0,flat=.7):
    r=np.random.RandomState(seed)
    for i in range(n):
        d=r.normal(size=3);d/=np.linalg.norm(d);d[1]=abs(d[1])*flat;puff(np.array(c)+d*s*r.uniform(.25,1),s*r.uniform(.28,.6),kind,seed*50+i)
def tag(c,R,s=1.,lit=0,curl=.10):
    """our paper bomb, its middle at c, its face toward -Z (and +Z); lit: how much of it glows (0..1), it burns from below"""
    n=f'tag{lit:.2f}{curl:.2f}'
    if n not in MESH:
        m=bpy.data.materials.new(n);nt=m.node_tree;bs=nt.nodes['Principled BSDF'];im=nt.nodes.new('ShaderNodeTexImage');im.image=bpy.data.images.load(os.path.abspath('tag.png'),check_existing=True);bs.inputs['Roughness'].default_value=.8;nt.links.new(im.outputs[0],bs.inputs['Base Color'])
        if lit:                                                          # the paper glows from inside, hottest at its foot
            uv=nt.nodes.new('ShaderNodeTexCoord');sp=nt.nodes.new('ShaderNodeSeparateXYZ');cr=nt.nodes.new('ShaderNodeValToRGB');nt.links.new(uv.outputs['UV'],sp.inputs[0]);nt.links.new(sp.outputs['Y'],cr.inputs[0]);e=cr.color_ramp.elements;e[0].position=0;e[0].color=(1,.55,.12,1);e[1].position=.75;e[1].color=(.5,.10,.01,1);mx=nt.nodes.new('ShaderNodeMix');mx.data_type='RGBA';mx.blend_type='MULTIPLY';mx.inputs[0].default_value=1;nt.links.new(cr.outputs[0],mx.inputs[6]);nt.links.new(im.outputs[0],mx.inputs[7]);nt.links.new(mx.outputs[2],bs.inputs['Emission Color']);bs.inputs['Emission Strength'].default_value=9*lit
        V=[];T=[];U=[]
        for i in range(9):
            y=-1+i/4
            for x in(-.5,.5):V.append((x,y,curl*(1-y*y)*-1+curl*.6*(y>.6)*(y-.6)));U.append((x+.5,(y+1)/2))
        for i in range(8):T+=[(2*i,2*i+1,2*i+3,2*i+2)]
        d=bpy.data.meshes.new(n);d.from_pydata((np.array(V)@M.T).tolist(),[],T);l=d.uv_layers.new();
        for p in d.polygons:
            for k in p.loop_indices:l.data[k].uv=U[d.loops[k].vertex_index]
        d.update();d.materials.append(m);MESH[n]=d
    return put(MESH[n],R,c,s)
def kunai(c,R,s=1.):_,_,V,C,N_,T=X['X_Kunai'];put(mesh('kun',V,C,T,None,N_),R,c,s)
def sword(c,R,L=4.4,hot=False):
    n=14;y=np.linspace(0,L,n);b=.012*y**2;w=.13*np.ones(n);w[-1]=.0;w[-2]=.1;V=[];T=[]
    for i in range(n):V+=[(b[i]-w[i],y[i],0),(b[i],y[i],-.035),(b[i]+w[i],y[i],0),(b[i],y[i],.035)]
    for i in range(n-1):
        for j in range(4):a,b_,c_,d=4*i+j,4*i+(j+1)%4,4*i+4+(j+1)%4,4*i+4+j;T+=[(a,b_,c_),(a,c_,d)]
    st=bpy.data.materials.get('steel')
    if not st:st=bpy.data.materials.new('steel');bs=st.node_tree.nodes['Principled BSDF'];bs.inputs['Base Color'].default_value=(.62,.64,.68,1);bs.inputs['Metallic'].default_value=1;bs.inputs['Roughness'].default_value=.22
    put(mesh('blade',V,(230,230,235),T,st),R,c);put(bx('grip',(-.09,-1.05,-.075),(.09,0,.075),(26,24,30)),R,c);put(bx('tsuba',(-.22,-.05,-.18),(.22,.04,.18),(70,60,48)),R,c)
def light(name,kind,e,col,at=None,to=None,size=.05,r=0,shade=True):
    l=bpy.data.lights.new(name,kind);l.use_shadow=shade;l.energy=e;l.color=col;o=bpy.data.objects.new(name,l);sc.collection.objects.link(o);LIVE.append(o)
    if kind=='SUN':l.angle=size;o.rotation_euler=Vector((M@(np.array(to,float)-np.array(at,float))).tolist()).to_track_quat('-Z','Y').to_euler()
    else:o.location=(M@np.array(at,float)).tolist();l.shadow_soft_size=size
    return o
def dusk(el=17,az=0,key=5.0,fill=.9,back=0,sky=1.):
    """the sun at the end of the street (+x), low; az turns it"""
    a=math.radians(az);d=np.array([-math.cos(a)*math.cos(math.radians(el)),-math.sin(math.radians(el)),-math.sin(a)*math.cos(math.radians(el))]);light('sun','SUN',key,(1,.62,.32),(0,0,0),d,.03);FILL[0]=fill
    w=bpy.data.worlds.get('dusk')
    if not w:
        w=bpy.data.worlds.new('dusk');nt=w.node_tree;bg=nt.nodes['Background'];tc=nt.nodes.new('ShaderNodeTexCoord');sp=nt.nodes.new('ShaderNodeSeparateXYZ');cr=nt.nodes.new('ShaderNodeValToRGB');nt.links.new(tc.outputs['Generated'],sp.inputs[0]);nt.links.new(sp.outputs['Z'],cr.inputs[0]);nt.links.new(cr.outputs[0],bg.inputs[0]);e=cr.color_ramp.elements;e[0].position=0;e[0].color=(*lin((255,168,92)),1);e[1].position=.75;e[1].color=(*lin((58,62,118)),1)
        for p_,c in((.14,(250,132,84)),(.32,(196,98,112)),(.52,(112,82,136))):q=e.new(p_);q.color=(*lin(c),1)
    sc.world=w;w.node_tree.nodes['Background'].inputs[1].default_value=.75*sky
FILL=[0]
def wall(side):                                                          # hide what stands on the side of the lens (+1: z > 0)
    for o in sc.objects:
        if o.name in WORLD:c=WORLD[o.name];o.hide_render=o.name in GONE or (side!=0 and 'street' not in os.environ.get('SET','street.blend') and (c*side<-11.5 or o.name.startswith('A_tuft') and c*side<0) and not o.name.startswith(('ground','street','lot','kerb','hill','A_path')))
def lens(eye,at,fov,roll=0,near=0):
    wall(near);v=np.array(at,float)-np.array(eye,float);v/=np.linalg.norm(v);light('fill','SUN',FILL[0],(1,.88,.80),(0,0,0),v+np.array([0,-.42,0])+np.cross(v,[0,1,0])*.35,.5,shade=False)
    e,R,f=camera(eye,at,fov,roll);cd=bpy.data.cameras.new('L');o=bpy.data.objects.new('L',cd);sc.collection.objects.link(o);LIVE.append(o);cd.sensor_fit='VERTICAL';cd.sensor_height=24;cd.lens=12/math.tan(math.radians(f)/2);cd.clip_end=3000;W=np.eye(4);W[:3,:3]=M@R;W[:3,3]=M@e;o.matrix_world=Matrix(W.tolist());sc.camera=o;return cd
def onscreen(eye,at,fov,sx,sy,d):
    """the place seen at sx,sy (-1..1 across, -1..1 up) at a distance d of the lens"""
    e,R,f=camera(eye,at,fov);k=math.tan(math.radians(f)/2);v=np.array([sx*k*9/16,sy*k,-1.]);return e+R@v*d
SHOTS={}
def shot(f):SHOTS[f.__name__]=f;return f
exec(open('kshots.py').read())
def render(w,spp,names):
    c=sc.cycles;sc.render.engine='CYCLES';c.device='CPU';c.samples=spp;c.use_adaptive_sampling=True;c.adaptive_threshold=.06;c.use_denoising=True;c.denoiser='OPENIMAGEDENOISE';c.max_bounces=4;c.diffuse_bounces=2;c.glossy_bounces=1;c.transparent_max_bounces=24;sc.render.resolution_x,sc.render.resolution_y=w,w*16//9;sc.render.image_settings.file_format='JPEG';sc.render.image_settings.quality=94;sc.render.threads_mode='FIXED';sc.render.threads=2;sc.render.use_persistent_data=True;sc.view_settings.view_transform='Khronos PBR Neutral'
    os.makedirs('k',exist_ok=True)
    for n in names:
        t=time.time();sc.view_settings.exposure=.15;SHOTS[n]();sc.render.filepath=os.path.abspath(f'k/{n}.jpg');bpy.ops.render.render(write_still=True);print('SHOT',n,round(time.time()-t,1),flush=True)
        for o in LIVE:bpy.data.objects.remove(o,do_unlink=True)
        LIVE.clear()
if __name__=='__main__':render(int(sys.argv[1]),int(sys.argv[2]),sys.argv[3:] or list(SHOTS))
