"""Blender: episode 1. The two of them, what they hold, his tree, the game's forest, and the lens: one key per frame (60 a second).
blend.py build | sheet out.jpg w f0 f1 n cols | still w f.. """
import sys,os,math,pickle,numpy as np,bpy,time
sys.path.insert(0,'/home/claude/cm/serie/j10');import thief_model as TM
from film import *
import setb
from mathutils import Matrix
M=np.array([[1,0,0],[0,0,-1],[0,1,0]],float);BL='NinjaDuel_Ep1_WatchTheScroll.blend';FP=60;N=int(LEN*FP)+1
FULL={'LowerTorso':'LowerTorso','UpperTorso':'UpperTorso','Head':'Head','RUA':'RightUpperArm','LUA':'LeftUpperArm','RLA':'RightLowerArm','LLA':'LeftLowerArm','RH':'RightHand','LH':'LeftHand','RUL':'RightUpperLeg','LUL':'LeftUpperLeg','RLL':'RightLowerLeg','LLL':'LeftLowerLeg','RF':'RightFoot','LF':'LeftFoot'}
SK=(236,204,150);TEAL=(38,170,186);NAVY=(24,27,46);BLK=(24,22,28)
WEAR={'tide':('E_',(36,43,52),(26,31,38),(206,164,134)),'sand':('D_',(88,70,50),(54,45,38),(196,146,108)),'storm':('F_',(88,88,88),(50,50,51),(140,98,72))}
lin=setb.lin
def props_at(t):
    """everything that is not a body: name -> (turn, centre, scale) or None"""
    o={n:None for n in('X_Open','X_Seals','X_Roll','X_Kunai','X_Tag')};k,R,c=scroll(t);o[{'open':'X_Open','open2':'X_Seals','roll':'X_Roll'}[k]]=(R,c,(1,1,1))
    q=kunai(t)
    if q:o['X_Kunai']=(*q,(1,1,1))
    q=tag_at(t)
    if q:k_=tagk(t);o['X_Tag']=(*q,(k_,k_*(1-.60*fuse(t)),k_))
    return o
def build(stage=True):
    bpy.ops.wm.read_factory_settings(use_empty=True);sc=bpy.context.scene;sc.render.fps=FP;sc.frame_start,sc.frame_end=0,N-1
    P=pickle.load(open('../j17/clans.pkl','rb'));X=pickle.load(open('props.pkl','rb'));BD=pickle.load(open('bandit_film.pkl','rb'));mat=setb.material('Paint')
    def mesh(n,V,C,T,par=None,smooth=True,N_=None):
        V=np.asarray(V,float);T=np.asarray(T);me_=bpy.data.meshes.new(n);me_.from_pydata((V@M.T).tolist(),[],T.tolist());me_.update();me_.polygons.foreach_set('use_smooth',[smooth]*len(me_.polygons))
        C=np.broadcast_to(np.asarray(C,float),(len(V),3));a=me_.color_attributes.new('C','FLOAT_COLOR','POINT');a.data.foreach_set('color',np.c_[lin(C),np.ones(len(V))].astype(np.float32).ravel());ob=bpy.data.objects.new(n,me_);sc.collection.objects.link(ob);me_.materials.append(mat)
        if N_ is not None:me_.normals_split_custom_set_from_vertices((np.asarray(N_)@M.T).tolist())
        if par:ob.parent=par
        return ob
    def box(n,lo,hi,c,par=None):
        lo,hi=np.array(lo,float),np.array(hi,float);v=np.array([[x,y,z] for x in(lo[0],hi[0]) for y in(lo[1],hi[1]) for z in(lo[2],hi[2])]);t=[]
        for q in([0,1,3,2],[4,6,7,5],[0,4,5,1],[2,3,7,6],[0,2,6,4],[1,5,7,3]):t+=[[q[0],q[1],q[2]],[q[0],q[2],q[3]]]
        return mesh(n,v[np.array(t).ravel()],c,np.arange(36).reshape(-1,3),par,False)
    def empty(n):e=bpy.data.objects.new(n,None);e.empty_display_size=.2;sc.collection.objects.link(e);e.rotation_mode='QUATERNION';return e
    obs={}
    for who in('me','foe'):
        for i,b in enumerate(B):
            full=FULL[b[4]];e=empty(f'{who}_{full}');obs[who,i]=e
            if who=='foe':
                for (n,on,body_),(V,C,N_,T) in BD.items():
                    if on==full:
                        o=mesh('B_'+n,V,C,T,e,True,N_)
                        if n in('Face','Head'):obs['B_'+n]=o
                for n in('B_Shock','B_Dizzy','B_Soot'):
                    if full=='Head':_,_,V,C,N_,T=X[n];obs[n]=mesh(n,V,C,T,e,True,N_)
                continue
            v,c,t=TM.BODY[full].out();col=SK if full=='Head' or 'Hand' in full else BLK if 'Foot' in full else NAVY if 'Leg' in full or full=='LowerTorso' else TEAL
            mesh(f'{who}_{full}_body',v,np.where(np.asarray(v)[:,1:2]>-.4,np.array(TEAL),np.array(NAVY)) if full=='LowerTorso' else col,t,e)
            if 'LowerLeg' in full:box(full+'_hem',(-.485,-.44,-.485),(.485,-.26,.485),(236,236,232),e)
            if full=='UpperTorso':box('seam',(-.05,-.72,-.575),(.05,.70,-.55),(236,236,232),e)
            if full=='LowerTorso':box('sash',(-1.10,-.02,-.60),(1.10,.24,.60),BLK,e);box('hem',(-1.10,-.44,-.60),(1.10,-.34,.60),(236,236,232),e)
            if full=='Head':
                for x in(-.27,.27):obs['eye%d'%(x>0)]=box('eye',(x-.075,-.02,-.79),(x+.075,.26,-.74),(20,18,22),e)
                obs['eye2']=box('mouth',(-.17,-.34,-.79),(.17,-.28,-.74),(20,18,22),e)
            for (n,on),(V,C,T) in P.items():
                if on==full and n[:2]=='A_' and n not in('A_Swollen','A_AvDizzy'):
                    o=mesh(n,V,C,T,e)
                    if n.startswith('A_Av'):obs[n]=o
    h=obs['me',2];r=np.random.RandomState(4)                            # a stand-in for the avatar's hair
    for i in range(46):
        a=r.uniform(0,2*math.pi);k=r.uniform(.15,1);x,z=.62*k*math.cos(a),.62*k*math.sin(a);s=r.uniform(.24,.38);o=box(f'hair{i}',(-s,-s*.7,-s),(s,s*.7,s),np.array((52,36,26))*r.uniform(.8,1.25),h);o.location=(x,-z,.72+r.uniform(0,.16)*(1.2-k));o.rotation_euler=[r.uniform(-.5,.5) for _ in range(3)]
    for i in range(16):
        a=math.radians(50+260*i/15);x,z=.72*math.cos(a-math.pi/2),.72*math.sin(a-math.pi/2);o=box(f'side{i}',(-.17,-.42,-.12),(.17,.3,.12),np.array((52,36,26))*r.uniform(.8,1.2),h);o.location=(x,-z,.36);o.rotation_euler=(0,0,math.atan2(-z,x)+math.pi/2)
    for n in('X_Open','X_Seals','X_Roll','X_Kunai','X_Tag'):_,_,V,C,N_,T=X[n];obs[n]=mesh(n,V,C,T,None,True,N_);obs[n].rotation_mode='QUATERNION'
    for n in('X_Bark','X_Leaves'):_,m_,V,C,N_,T=X[n];o=mesh(n,V,C,T,None,True,N_);o.location=(-16.8,1,0);o.visible_shadow=False
    wait=[]                                                             # the three who wait at the end
    for kind,x,z,fa in WAIT:
        g,top,leg,sk=WEAR[kind];ps=dict(tide=dict(Waist=(3,0,0),Right=(-54,56,-10),RightElbow=(66,0,0),Left=(-54,-56,10),LeftElbow=(66,0,0)),sand=dict(Waist=(4,0,0),Right=(44,-40,20),RightElbow=(104,0,0),Left=(44,40,-20),LeftElbow=(104,0,0)),storm=dict(Waist=(2,0,0),Right=(6,0,16),RightElbow=(16,0,0),Left=(6,0,-16),LeftElbow=(16,0,0)))[kind]
        for i,(R,c) in enumerate(fk(yawR(fa),np.array([x,3.,z]),*pose(ps))):
            full=FULL[B[i][4]];v,_,t=TM.BODY[full].out();e=empty(f'{kind}_{full}');mesh(f'{kind}_{full}_b',v,sk if full=='Head' or 'Hand' in full else leg if 'Leg' in full or 'Foot' in full else top,t,e);q=matq(M@R@M.T);e.location=M@c;e.rotation_quaternion=(q[3],*q[:3]);wait.append(e)
            for (n,on),(V,C,T) in P.items():
                if on==full and n[:2]==g and 'Shock' not in n:mesh(n,V,C,T,e)
    if stage:setb.build(sc,near=1200)
    # puffs: dust, then fire and smoke for the paper bomb
    V,C,T=P['P_Puff','-'];puffs=[]
    base={c:mesh('puff_'+c,V,rgb,T) for c,rgb in dict(dust=(206,186,150),fire=(255,168,52),hot=(255,238,170),smoke=(86,78,80)).items()}
    for o in base.values():o.hide_render=True
    for c in('hot','fire'):base[c].data.materials.clear();base[c].data.materials.append(setb.material('Neon'))
    def puff(kind,n,t,p,s,d,z,life):o=bpy.data.objects.new(n,base[kind].data);sc.collection.objects.link(o);puffs.append((o,t,np.array(p,float),s,np.array(d,float),z,life))
    for di,(t,p,s,k) in enumerate(DUST):
        rr=np.random.RandomState(di+3)
        for i in range(k):a=rr.uniform(0,6.28);puff('dust',f'dust{di}_{i}',t,p,s,(math.cos(a)*rr.uniform(.4,1),rr.uniform(.05,.8),math.sin(a)*rr.uniform(.4,1)),rr.uniform(.7,1.2),.62)
    for kind,t,p,s,d,z,life in BLAST:puff(kind,f'b{len(puffs)}',t,p,s,d,z,life)
    # keys
    T_=[when(f/FP) for f in range(N)];data={k:np.zeros((N,7)) for k in obs if isinstance(k,tuple)};cam_=np.zeros((N,8));mq=lambda R:matq(M@R@M.T);PN_=('X_Open','X_Seals','X_Roll','X_Kunai','X_Tag');pd={n:np.zeros((N,10)) for n in PN_};pv={n:np.zeros(N) for n in PN_}
    for f,(t,nm,cm) in enumerate(T_):
        for who,a in(('me',me),('foe',foe)):
            for i,(R,c) in enumerate(a.parts(t)):q=mq(R);data[who,i][f]=[*(M@c),q[3],*q[:3]]
        for n,v in props_at(t).items():
            if v:q=mq(v[0]);pd[n][f]=[*(M@v[1]),q[3],*q[:3],v[2][0],v[2][2],v[2][1]];pv[n][f]=1
            else:pd[n][f]=pd[n][f-1] if f else [0,0,-50,1,0,0,0,1,1,1]
        e,at,fv,ro=cm(t);e_,R,fv=camera(e,at,fv,ro);q=matq(M@R);cam_[f]=[*(M@e_),q[3],*q[:3],fv]
    def key(ob,path,arr,const=False):
        if ob.animation_data is None:ob.animation_data_create()
        if ob.animation_data.action is None:ob.animation_data.action=bpy.data.actions.new(ob.name)
        ac=ob.animation_data.action
        for i in range(arr.shape[1]):
            fc=ac.fcurve_ensure_for_datablock(ob,path,index=i) if arr.shape[1]>1 else ac.fcurve_ensure_for_datablock(ob,path);fc.keyframe_points.add(len(arr));co=np.empty(2*len(arr),np.float32);co[::2]=np.arange(len(arr));co[1::2]=arr[:,i];fc.keyframe_points.foreach_set('co',co);fc.keyframe_points.foreach_set('interpolation',[0 if const else 1]*len(arr));fc.update()
    def sign(q):
        for i in range(1,N):
            if q[i]@q[i-1]<0:q[i]*=-1
    for k,a in data.items():sign(a[:,3:]);key(obs[k],'location',a[:,:3]);key(obs[k],'rotation_quaternion',a[:,3:])
    for n in PN_:sign(pd[n][:,3:7]);key(obs[n],'location',pd[n][:,:3]);key(obs[n],'rotation_quaternion',pd[n][:,3:7]);key(obs[n],'scale',pd[n][:,7:]);key(obs[n],'hide_render',(1-pv[n])[:,None],True)
    cd=bpy.data.cameras.new('lens');co=bpy.data.objects.new('lens',cd);sc.collection.objects.link(co);sc.camera=co;co.rotation_mode='QUATERNION';cd.sensor_fit='VERTICAL';cd.sensor_height=24;cd.clip_end=2000;key(co,'location',cam_[:,:3]);key(co,'rotation_quaternion',cam_[:,3:7]);key(cd,'lens',(12/np.tan(np.radians(cam_[:,7])/2))[:,None])
    tt=np.array([x[0] for x in T_]);on=lambda ob,m:key(ob,'hide_render',(~np.asarray(m)).astype(float)[:,None],True)
    fm=[face_me(t) for t in tt];ff=[face_foe(t) for t in tt]
    for n in('AvAngry','AvWide','AvSad','AvYell'):on(obs['A_'+n],[x==n for x in fm])
    for i in range(3):on(obs['eye%d'%i],[x in('','AvAngry') for x in fm])
    on(obs['B_Face'],[x=='Face' for x in ff]);on(obs['B_Shock'],[x=='Shock' for x in ff]);on(obs['B_Dizzy'],[x=='Dizzy' for x in ff]);on(obs['B_Soot'],[x=='Dizzy' for x in ff]);on(obs['B_Head'],[x!='Dizzy' for x in ff])
    for e in wait:
        for o in e.children:on(o,tt>=M0)
    for o,t,p,s,d,z,life in puffs:
        e=(tt-t)/life;x=np.clip(e,0,1);o3=1-(1-x)**3;sz=np.where((e>=0)&(e<1),s*.55*z*(1-(1-np.clip(x*5,0,1))**3)*(1-np.clip((x-.35)/.65,0,1)**2*(3-2*np.clip((x-.35)/.65,0,1))),0.0001);pos=p+d*s*(.35+1.05*o3)[:,None]+np.array([0,1,0])*(s*.7*x)[:,None];key(o,'location',pos@M.T);key(o,'scale',np.repeat(sz[:,None],3,1))
    setb.light(sc,az=SUN[0],el=SUN[1]);l=bpy.data.lights.new('fill','SUN');l.energy=.8;l.angle=.5;l.color=(.84,.9,1);o=bpy.data.objects.new('fill',l);o.rotation_euler=(math.radians(62),0,math.radians(-30));sc.collection.objects.link(o)
    l=bpy.data.lights.new('back','SUN');l.energy=1.3;l.angle=.5;l.color=(1,.95,.88);o=bpy.data.objects.new('back',l);o.rotation_euler=(math.radians(60),0,math.radians(160));sc.collection.objects.link(o)
    bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath(BL),compress=True);print('saved',N,'frames')
SUN=(28,46)
rr=np.random.RandomState(8);BC=foe.bare(BOOM-.01)[1][1];BLAST=[]
for i in range(9):a=rr.uniform(0,6.28);BLAST.append(('hot',BOOM,BC,2.2,(math.cos(a)*.5,rr.uniform(-.3,.6),math.sin(a)*.5),rr.uniform(.8,1.2),.22))
for i in range(16):a=rr.uniform(0,6.28);BLAST.append(('fire',BOOM+.02,BC,3.0,(math.cos(a)*rr.uniform(.4,.9),rr.uniform(-.3,1.0),math.sin(a)*rr.uniform(.4,.9)),rr.uniform(.7,1.2),.44))
for i in range(18):a=rr.uniform(0,6.28);BLAST.append(('smoke',BOOM+.10+rr.uniform(0,.08),BC,3.4,(math.cos(a)*rr.uniform(.3,1),rr.uniform(-.2,1.2),math.sin(a)*rr.uniform(.3,1)),rr.uniform(.7,1.2),1.15))
def setup(w=540,s=int(os.environ.get('SPP','4'))):
    bpy.ops.wm.open_mainfile(filepath=os.path.abspath(BL));sc=bpy.context.scene;setb.cycles(sc,w,s);sc.render.image_settings.quality=94;return sc
if __name__=='__main__':
    m=sys.argv[1]
    if m=='build':build()
    elif m=='still':
        sc=setup(int(sys.argv[2]))
        for f in sys.argv[3:]:t=time.time();sc.frame_set(int(float(f)*FP));sc.render.filepath=os.path.abspath(f'st_{f}.jpg');bpy.ops.render.render(write_still=True);print('TIME',f,round(time.time()-t,2))
    elif m=='sheet':
        sc=setup(int(sys.argv[3]));t0=time.time();ims=[];fs=[float(x) for x in sys.argv[4].split(',')] if ',' in sys.argv[4] else list(np.linspace(float(sys.argv[4]),float(sys.argv[5]),int(sys.argv[6])));k=int(sys.argv[-1])
        for f in fs:
            sc.frame_set(int(f*FP));sc.render.filepath='/tmp/_q.jpg';bpy.ops.render.render(write_still=True);im=cv2.imread('/tmp/_q.jpg');t,nm,_=when(f);cv2.putText(im,f'{f:.2f} {nm} {t:.2f}',(5,14),0,.42,(0,0,220),1,cv2.LINE_AA);ims.append(im)
        ims+=[np.zeros_like(ims[0])]*(-len(ims)%k);cv2.imwrite(sys.argv[2],np.vstack([np.hstack(ims[i:i+k]) for i in range(0,len(ims),k)]),[1,90]);print('TIME sheet',time.time()-t0)
