"""Blender: the two fighters, the alley and the lens, one key per frame of the film (60 a second). blend.py build | render f0 f1 step | still f.."""
import sys,os,math,pickle,numpy as np,bpy,time
sys.path.insert(0,'/home/claude/cm/serie/j10');import thief_model as TM
from film import *
from mathutils import Matrix
M=np.array([[1,0,0],[0,0,-1],[0,1,0]],float);BL='NinjaDuel_JustOneHit.blend';FP=60;N=int(LEN*FP)+1
FULL={'LowerTorso':'LowerTorso','UpperTorso':'UpperTorso','Head':'Head','RUA':'RightUpperArm','LUA':'LeftUpperArm','RLA':'RightLowerArm','LLA':'LeftLowerArm','RH':'RightHand','LH':'LeftHand','RUL':'RightUpperLeg','LUL':'LeftUpperLeg','RLL':'RightLowerLeg','LLL':'LeftLowerLeg','RF':'RightFoot','LF':'LeftFoot'}
SK=(236,204,150);TEAL=(38,170,186);NAVY=(24,27,46);BLK=(24,22,28);TS=(206,164,134);TT=(36,44,64);TL=(26,31,44)
def build():
    bpy.ops.wm.read_factory_settings(use_empty=True);sc=bpy.context.scene;sc.render.fps=FP;sc.frame_start,sc.frame_end=0,N-1
    P=pickle.load(open('../j17/clans.pkl','rb'))
    mat=bpy.data.materials.new('Painted');nt=mat.node_tree;bs=nt.nodes['Principled BSDF'];vc=nt.nodes.new('ShaderNodeVertexColor');vc.layer_name='C';nt.links.new(vc.outputs['Color'],bs.inputs['Base Color']);bs.inputs['Roughness'].default_value=.75;bs.inputs['Specular IOR Level'].default_value=.25
    lin=lambda c:np.where(np.asarray(c,float)/255<=.04045,np.asarray(c,float)/255/12.92,((np.asarray(c,float)/255+.055)/1.055)**2.4)
    def mesh(n,V,C,T,par=None,smooth=True):
        V=np.asarray(V,float);T=np.asarray(T);me_=bpy.data.meshes.new(n);me_.from_pydata((V@M.T).tolist(),[],T.tolist());me_.update();me_.polygons.foreach_set('use_smooth',[smooth]*len(me_.polygons))
        C=np.broadcast_to(np.asarray(C,float),(len(V),3));a=me_.color_attributes.new('C','FLOAT_COLOR','POINT');a.data.foreach_set('color',np.c_[lin(C),np.ones(len(V))].astype(np.float32).ravel());ob=bpy.data.objects.new(n,me_);sc.collection.objects.link(ob);me_.materials.append(mat)
        if par:ob.parent=par
        return ob
    def box(n,lo,hi,c,par=None):
        lo,hi=np.array(lo,float),np.array(hi,float);v=np.array([[x,y,z] for x in(lo[0],hi[0]) for y in(lo[1],hi[1]) for z in(lo[2],hi[2])]);t=[]
        for q in([0,1,3,2],[4,6,7,5],[0,4,5,1],[2,3,7,6],[0,2,6,4],[1,5,7,3]):t+=[[q[0],q[1],q[2]],[q[0],q[2],q[3]]]
        return mesh(n,v[np.array(t).ravel()],c,np.arange(36).reshape(-1,3),par,False)
    obs={}
    for who in('me','foe'):
        for i,b in enumerate(B):
            full=FULL[b[4]];v,c,t=TM.BODY[full].out();e=bpy.data.objects.new(f'{who}_{full}',None);e.empty_display_size=.2;sc.collection.objects.link(e);e.rotation_mode='QUATERNION';obs[who,i]=e
            if who=='me':col=SK if full=='Head' or 'Hand' in full else BLK if 'Foot' in full else NAVY if 'Leg' in full or full=='LowerTorso' else TEAL
            else:col=TS if full=='Head' or 'Hand' in full else BLK if 'Foot' in full else TL if 'Leg' in full else TT
            mesh(f'{who}_{full}_body',v,np.where(np.asarray(v)[:,1:2]>-.4,np.array(TEAL),np.array(NAVY)) if who=='me' and full=='LowerTorso' else col,t,e)
            if who=='me' and 'LowerLeg' in full:box(full+'_hem',(-.485,-.44,-.485),(.485,-.26,.485),(236,236,232),e)
            if who=='me' and full=='UpperTorso':box('seam',(-.05,-.72,-.575),(.05,.70,-.55),(236,236,232),e)
            if who=='me' and full=='LowerTorso':box('sash',(-1.10,-.02,-.60),(1.10,.24,.60),BLK,e);box('hem',(-1.10,-.44,-.60),(1.10,-.34,.60),(236,236,232),e)
            if who=='me' and full=='Head':
                E_=bpy.data.objects.new('eyes',None);sc.collection.objects.link(E_);E_.parent=e
                for x in(-.27,.27):obs['eye%d'%(x>0)]=box('eye',(x-.075,-.02,-.79),(x+.075,.26,-.74),(20,18,22),e)
                obs['eye2']=box('mouth',(-.17,-.34,-.79),(.17,-.28,-.74),(20,18,22),e)
            for (n,on),(V,C,T) in P.items():
                if on==full and n[:2]==('A_' if who=='me' else 'E_') and n not in('A_Swollen','E_Hat','A_AvDizzy'):
                    o=mesh(n,V,C,T,e)
                    if n.startswith('A_Av'):obs[n]=o
    h=obs['me',2]                                                       # a stand-in for the avatar's hair
    r=np.random.RandomState(4)
    for i in range(46):
        a=r.uniform(0,2*math.pi);k=r.uniform(.15,1);x,z=.62*k*math.cos(a),.62*k*math.sin(a);s=r.uniform(.24,.38);o=box(f'hair{i}',(-s,-s*.7,-s),(s,s*.7,s),np.array((52,36,26))*r.uniform(.8,1.25),h);o.location=(x,-z,.72+r.uniform(0,.16)*(1.2-k));o.rotation_euler=[r.uniform(-.5,.5) for _ in range(3)]
    for i in range(16):
        a=math.radians(50+260*i/15)+math.pi/2+math.radians(0);x,z=.72*math.cos(a-math.pi/2+math.radians(-90)),.72*math.sin(a-math.pi/2+math.radians(-90));o=box(f'side{i}',(-.17,-.42,-.12),(.17,.3,.12),np.array((52,36,26))*r.uniform(.8,1.2),h);o.location=(x,-z,.36);o.rotation_euler=(0,0,math.atan2(-z,x)+math.pi/2)
    V,C,T=P['D_Shock','Head'];obs['E_Shock']=mesh('E_Shock',V,C,T,obs['foe',2]);obs['E_Calm']=bpy.data.objects['E_Calm']
    e=bpy.data.objects.new('hat',None);sc.collection.objects.link(e);e.rotation_mode='QUATERNION';obs['hat']=e;V,C,T=P['E_Hat','Head'];mesh('E_Hat',V,C,T,e)
    # the alley: a paved floor, a house on each side, a gate far away
    r=np.random.RandomState(1);vs,cs,ts=[],[],[];n=0
    for i in range(-10,11):
        for k in range(-40,14):
            x0,z0=i*1.9+(k%2)*.95,k*1.5;j=lambda:r.uniform(-.16,.16);q=[[x0+.06+j()*.4,0,z0+.06],[x0+1.84+j()*.4,0,z0+.06],[x0+1.84+j()*.4,0,z0+1.44],[x0+.06+j()*.4,0,z0+1.44]];c=np.array((190,160,128))*r.uniform(.84,1.08);vs+=q;cs+=[c]*4;ts+=[[n,n+2,n+1],[n,n+3,n+2]];n+=4
    mesh('stones',np.array(vs),np.array(cs),np.array(ts),smooth=False);box('earth',(-60,-1,-110),(60,-.03,60),(120,98,76))
    for sx in(-1,1):
        f=14.2*sx;w=lambda a,b_,y0,y1,z0,z1,c,n:box(n,(min(a,b_),y0,z0),(max(a,b_),y1,z1),c)
        for h_ in range(4):
            z1=26-h_*22;z0=z1-20;pl=[(214,204,180),(196,198,186),(222,206,170),(200,190,176)][(h_+(sx>0))%4];w(f,f+6*sx,0,13,z0,z1,pl,'house')
            w(f-.12*sx,f,0,2.0,z0,z1,(96,74,58),'plinth')
            for z in np.linspace(z0+.4,z1-.4,5):w(f-.22*sx,f,0,13,z-.28,z+.28,(74,52,40),'post')
            for y in(6.6,12.4):w(f-.26*sx,f,y,y+.5,z0,z1,(74,52,40),'beam')
            for z in(z0+5.2,z0+14.6):w(f-.1*sx,f,8.0,11.4,z-1.6,z+1.6,(44,42,52),'window');w(f-.16*sx,f,9.55,9.75,z-1.6,z+1.6,(110,84,62),'bar')
            o=box('roof',(-3.2,-.22,(z0-z1)/2-1),(3.2,.22,(z1-z0)/2+1),(58,66,92));o.location=(f-.9*sx,-(z0+z1)/2,13.6);o.rotation_euler=(0,-.42*sx*-1,0)
            if sx>0 and h_<2:continue
            o=box('eave',(-1.6,-.14,(z0-z1)/2),(1.6,.14,(z1-z0)/2),(66,74,100));o.location=(f-1.2*sx,-(z0+z1)/2,7.4);o.rotation_euler=(0,.34*sx,0)
        for z in(-20,-40):o=mesh('lamp',*(lambda u:(u[0],(214,52,40),u[2]))(TM.BODY['Head'].out()));o.location=(f-2.4*sx,-z,8.8);o.scale=(.9,.9,1.2)
    w=lambda *a:box('gate',*a);w((-22,0,-66),(22,16,-60),(176,160,132));w((-24,16,-68),(24,17,-58),(58,66,92))
    # puffs of dust
    V,C,T=P['P_Puff','-'];puff=mesh('puff0',V,(226,206,176),T);puff.hide_render=True;puffs=[]
    for di,(t,p,s,k) in enumerate(DUST):
        rr=np.random.RandomState(di+3)
        for i in range(k):
            a=rr.uniform(0,6.28);o=bpy.data.objects.new(f'dust{di}_{i}',puff.data);sc.collection.objects.link(o);puffs.append((o,t,np.array(p,float),s,np.array([math.cos(a)*rr.uniform(.4,1),rr.uniform(.05,.8),math.sin(a)*rr.uniform(.4,1)]),rr.uniform(.7,1.2)))
    # keys
    T_=[when(f/FP) for f in range(N)];data={k:np.zeros((N,7)) for k in obs if isinstance(k,tuple) or k=='hat'};cam_=np.zeros((N,8));mq=lambda R:matq(M@R@M.T)
    for f,(t,nm,cm) in enumerate(T_):
        for who,a in(('me',me),('foe',foe)):
            for i,(R,c) in enumerate(a.parts(t)):q=mq(R);data[who,i][f]=[*(M@c),q[3],*q[:3]]
        R,c=hat(t);q=mq(R);data['hat'][f]=[*(M@c),q[3],*q[:3]]
        e,at,fv,ro=cm(t);e_,R,fv=camera(e,at,fv,ro);q=matq(M@R);cam_[f]=[*(M@e_),q[3],*q[:3],fv]
    def key(ob,path,arr,const=False):
        if ob.animation_data is None:ob.animation_data_create()
        if ob.animation_data.action is None:ob.animation_data.action=bpy.data.actions.new(ob.name)
        ac=ob.animation_data.action
        for i in range(arr.shape[1]):
            fc=ac.fcurve_ensure_for_datablock(ob,path,index=i if arr.shape[1]>1 else -1) if arr.shape[1]>1 else ac.fcurve_ensure_for_datablock(ob,path);fc.keyframe_points.add(len(arr));co=np.empty(2*len(arr),np.float32);co[::2]=np.arange(len(arr));co[1::2]=arr[:,i];fc.keyframe_points.foreach_set('co',co);fc.keyframe_points.foreach_set('interpolation',[0 if const else 1]*len(arr));fc.update()
    for k,a in data.items():
        q=a[:,3:]
        for i in range(1,N):
            if q[i]@q[i-1]<0:q[i]*=-1
        key(obs[k],'location',a[:,:3]);key(obs[k],'rotation_quaternion',q)
    cd=bpy.data.cameras.new('lens');co=bpy.data.objects.new('lens',cd);sc.collection.objects.link(co);sc.camera=co;co.rotation_mode='QUATERNION';cd.sensor_fit='VERTICAL';cd.sensor_height=24;key(co,'location',cam_[:,:3]);key(co,'rotation_quaternion',cam_[:,3:7]);key(cd,'lens',(12/np.tan(np.radians(cam_[:,7])/2))[:,None])
    tt=np.array([x[0] for x in T_])
    for n in('AvAngry','AvWide','AvSad','AvYell'):
        on=np.array([face(t)==n for t in tt]);key(obs['A_'+n],'hide_render',(~on).astype(float)[:,None],True)
    ey=np.array([face(t) in('','AvAngry') for t in tt])
    for i in range(3):key(obs['eye%d'%i],'hide_render',(~ey).astype(float)[:,None],True)
    sh=np.array([t>=10.60 for t in tt]);key(obs['E_Shock'],'hide_render',(~sh).astype(float)[:,None],True);key(obs['E_Calm'],'hide_render',sh.astype(float)[:,None],True)
    for o,t,p,s,d,z in puffs:
        e=(tt-t)/.62;on=(e>=0)&(e<1);x=np.clip(e,0,1);o3=1-(1-x)**3;sz=np.where(on,s*.55*z*(1-(1-np.clip(x*5,0,1))**3)*(1-np.clip((x-.35)/.65,0,1)**2*(3-2*np.clip((x-.35)/.65,0,1))),0.0001);pos=p+d*s*(.35+1.05*o3)[:,None]+np.array([0,1,0])*(s*.7*x)[:,None];key(o,'location',pos@M.T);key(o,'scale',np.repeat(sz[:,None],3,1))
    # light: late afternoon, the sun low behind the camera's shoulder
    wd=bpy.data.worlds.new('W');sc.world=wd;bg=wd.node_tree.nodes['Background'];bg.inputs[0].default_value=(.36,.60,.92,1);bg.inputs[1].default_value=.85
    for nm,ro,e_,cl_ in(('sun',(47,0,14),4.6,(1,.91,.76)),('fill',(65,0,-70),.7,(.8,.88,1))):l=bpy.data.lights.new(nm,'SUN');l.energy=e_;l.angle=.03;l.color=cl_;o=bpy.data.objects.new(nm,l);o.rotation_euler=[math.radians(x) for x in ro];sc.collection.objects.link(o)
    sc.view_settings.view_transform='Standard';sc.render.resolution_x,sc.render.resolution_y=540,960
    bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath(BL),compress=True);print('saved',N,'frames')
def face(t):
    if 6.2<=t<8.3:return 'AvWide'
    if t<.55 or t>=HIT+.6 or 8.6<=t<9.95 or 10.52<=t<10.78:return ''
    return 'AvAngry'
def setup(w=540,s=int(os.environ.get('SPP','4'))):
    bpy.ops.wm.open_mainfile(filepath=os.path.abspath(BL));sc=bpy.context.scene;sc.render.engine='CYCLES';c=sc.cycles;c.device='CPU';c.samples=s;c.use_adaptive_sampling=True;c.adaptive_threshold=.12;c.use_denoising=True;c.denoiser='OPENIMAGEDENOISE';c.denoising_quality='FAST';c.denoising_prefilter='FAST';c.max_bounces=2;c.diffuse_bounces=1;c.glossy_bounces=1;c.caustics_reflective=c.caustics_refractive=False
    sc.render.use_persistent_data=True;sc.render.resolution_x,sc.render.resolution_y=w,w*16//9;sc.render.use_motion_blur=os.environ.get('MB')=='1';sc.render.motion_blur_shutter=.8;sc.render.image_settings.file_format='JPEG';sc.render.image_settings.quality=94;sc.render.threads_mode='FIXED';sc.render.threads=2;return sc
if __name__=='__main__':
    m=sys.argv[1]
    if m=='build':build()
    elif m=='still':
        sc=setup(int(sys.argv[2]))
        for f in sys.argv[3:]:t=time.time();sc.frame_set(int(float(f)*FP));sc.render.filepath=os.path.abspath(f'st_{f}.jpg');bpy.ops.render.render(write_still=True);print('TIME',f,round(time.time()-t,2))
    elif m=='sheet':
        sc=setup(int(sys.argv[3]));sc.render.use_motion_blur=False;t0=time.time();ims=[]
        for f in np.linspace(float(sys.argv[4]),float(sys.argv[5]),int(sys.argv[6])):
            sc.frame_set(int(f*FP));sc.render.filepath='/tmp/_q.jpg';bpy.ops.render.render(write_still=True);im=cv2.imread('/tmp/_q.jpg');t,nm,_=when(f);cv2.putText(im,f'{f:.2f} {nm} {t:.2f}',(5,14),0,.42,(0,0,220),1,cv2.LINE_AA);ims.append(im)
        k=int(sys.argv[7]);ims+=[np.zeros_like(ims[0])]*(-len(ims)%k);cv2.imwrite(sys.argv[2],np.vstack([np.hstack(ims[i:i+k]) for i in range(0,len(ims),k)]));print('TIME sheet',time.time()-t0)
    elif m=='render':
        sc=setup(int(sys.argv[2]));os.makedirs('fr',exist_ok=True)
        for f in range(int(sys.argv[3]),min(N,int(sys.argv[4])),2):
            p=os.path.abspath(f'fr/{f:05d}.jpg')
            if not os.path.exists(p):sc.frame_set(f);sc.render.filepath=p;bpy.ops.render.render(write_still=True)
