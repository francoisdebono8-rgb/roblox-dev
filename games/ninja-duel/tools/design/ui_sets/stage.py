"""the lake at sunset: sky, sun, far village, living water; and everything the fight throws up (drops, crowns, smoke, dragon)"""
import bpy,math,numpy as np
from models import *
SUN=np.array([-.62,.40,-.68]);SUN/=np.linalg.norm(SUN)                    # towards the sun (game axes): low, behind the far shore, so that shadows come to us
LOOK=dict(cool=(.50,.36,.52),cool2=(.84,.66,.70),warm=(1.12,1.0,.86),hot=(1.,.78,.45),rim=(1.,.60,.26),rimk=.75,cut=.17,hi=.66)
def smooth(o):o.data.polygons.foreach_set('use_smooth',[True]*len(o.data.polygons))
def world():
    w=bpy.data.worlds.new('W');bpy.context.scene.world=w;w.use_nodes=True;t=w.node_tree;t.nodes.clear();N=lambda k,**a:mk(t,k,a);L=t.links.new
    g=N('ShaderNodeTexCoord');s=N('ShaderNodeSeparateXYZ');L(g.outputs['Generated'],s.inputs[0]);r=N('ShaderNodeValToRGB');L(s.outputs[2],r.inputs[0]);e=r.color_ramp.elements
    e[0].position=0;e[0].color=(*lin((255,206,120)),1);e[1].position=1;e[1].color=(*lin((58,62,132)),1)
    for p,c in((.045,(255,170,96)),(.13,(246,120,104)),(.26,(190,92,136)),(.48,(108,78,150))):q=e.new(p);q.color=(*lin(c),1)
    # the sun's disc and its glow, painted
    d=N('ShaderNodeVectorMath',operation='DOT_PRODUCT');n=N('ShaderNodeVectorMath',operation='NORMALIZE');L(g.outputs['Generated'],n.inputs[0]);L(n.outputs[0],d.inputs[0]);S=M@SUN.copy();S/=np.linalg.norm(S);d.inputs[1].default_value=S
    r2=N('ShaderNodeValToRGB');L(d.outputs['Value'],r2.inputs[0]);e=r2.color_ramp.elements;e[0].position=.80;e[0].color=(0,0,0,1);e[1].position=.993;e[1].color=(.30,.16,.05,1);q=e.new(.9945);q.color=(1.5,1.15,.62,1)
    a=N('ShaderNodeMix',data_type='RGBA',blend_type='ADD');a.inputs[0].default_value=1;L(r.outputs[0],a.inputs[6]);L(r2.outputs[0],a.inputs[7])
    # long flat clouds
    mp=N('ShaderNodeMapping');mp.inputs['Scale'].default_value=(2.2,2.2,15);L(g.outputs['Generated'],mp.inputs[0]);no=N('ShaderNodeTexNoise');no.inputs['Scale'].default_value=1.5;no.inputs['Detail'].default_value=4;L(mp.outputs[0],no.inputs[0]);r3=N('ShaderNodeValToRGB');L(no.outputs[0],r3.inputs[0]);e=r3.color_ramp.elements;e[0].position=.555;e[0].color=(0,0,0,1);e[1].position=.585;e[1].color=(1,1,1,1)
    r4=N('ShaderNodeValToRGB');L(s.outputs[2],r4.inputs[0]);e=r4.color_ramp.elements;e[0].position=.03;e[0].color=(*lin((255,226,170)),1);e[1].position=.5;e[1].color=(*lin((214,130,160)),1);f=N('ShaderNodeMath',operation='MULTIPLY');f.inputs[1].default_value=.62;L(r3.outputs[0],f.inputs[0])
    b=N('ShaderNodeMix',data_type='RGBA');L(f.outputs[0],b.inputs[0]);L(a.outputs[2],b.inputs[6]);L(r4.outputs[0],b.inputs[7]);bg=N('ShaderNodeBackground');L(b.outputs[2],bg.inputs[0]);bg.inputs[1].default_value=1.;o=N('ShaderNodeOutputWorld')
    # the light of the sky on the bodies is weak and cool: the sun does the drawing
    lp=N('ShaderNodeLightPath');bk=N('ShaderNodeBackground');bk.inputs[0].default_value=(.30,.30,.42,1);bk.inputs[1].default_value=.10;ms=N('ShaderNodeMixShader');mx=N('ShaderNodeMath',operation='MAXIMUM');L(lp.outputs['Is Camera Ray'],mx.inputs[0]);L(lp.outputs['Is Glossy Ray'],mx.inputs[1]);L(mx.outputs[0],ms.inputs[0]);L(bk.outputs[0],ms.inputs[1]);L(bg.outputs[0],ms.inputs[2]);L(ms.outputs[0],o.inputs[0])
def sunlight():
    l=bpy.data.lights.new('Sun','SUN');l.energy=3.4;l.angle=.004;l.color=(1,1,1);o=bpy.data.objects.new('Sun',l);bpy.context.scene.collection.objects.link(o);o.rotation_euler=Vector(M@SUN).to_track_quat('Z','Y').to_euler();return o
def water_mat():
    m=bpy.data.materials.new('Water');t,N,L=nodes(m);P=N('ShaderNodeNewGeometry')
    mp=N('ShaderNodeMapping');L(P.outputs['Position'],mp.inputs[0]);mp.name='Drift';mp.label='Drift'
    d=N('ShaderNodeBsdfDiffuse');sr=N('ShaderNodeShaderToRGB');bw=N('ShaderNodeRGBToBW');L(d.outputs[0],sr.inputs[0]);L(sr.outputs[0],bw.inputs[0]);lit=N('ShaderNodeValToRGB');e=lit.color_ramp.elements;e[0].position=.10;e[0].color=(0,0,0,1);e[1].position=.14;e[1].color=(1,1,1,1);L(bw.outputs[0],lit.inputs[0])
    # the mirror of the sky and of the bodies
    gl=N('ShaderNodeBsdfGlossy');gl.inputs['Roughness'].default_value=.04;bp=N('ShaderNodeBump');bp.inputs['Strength'].default_value=.10;no=N('ShaderNodeTexNoise');no.inputs['Scale'].default_value=.9;mp2=N('ShaderNodeMapping');mp2.inputs['Scale'].default_value=(1,.35,1);L(mp.outputs[0],mp2.inputs[0]);L(mp2.outputs[0],no.inputs[0]);L(no.outputs[0],bp.inputs['Height']);L(bp.outputs[0],gl.inputs['Normal']);gs=N('ShaderNodeShaderToRGB');L(gl.outputs[0],gs.inputs[0])
    def mix(a,b,f,mode='MIX'):
        n=N('ShaderNodeMix',data_type='RGBA',blend_type=mode)
        for s,v in((n.inputs[6],a),(n.inputs[7],b),(n.inputs[0],f)):
            if hasattr(v,'is_output'):L(v,s)
            else:s.default_value=(*v,1) if isinstance(v,tuple) else v
        return n.outputs[2]
    lw=N('ShaderNodeLayerWeight');lw.inputs[0].default_value=.5;fr=N('ShaderNodeValToRGB');e=fr.color_ramp.elements;e[0].position=.35;e[0].color=(.12,)*3+(1,);e[1].position=.97;e[1].color=(.86,)*3+(1,);L(lw.outputs['Facing'],fr.inputs[0])
    deep=mix(tuple(lin((18,46,86))),tuple(lin((26,120,146))),lit.outputs[0]);c=mix(deep,gs.outputs[0],fr.outputs[0])
    # the shadow on the water: a flat dark blue (the clue of the film)
    sh=N('ShaderNodeMath',operation='SUBTRACT');sh.inputs[0].default_value=1;L(lit.outputs[0],sh.inputs[1]);s2=N('ShaderNodeMath',operation='MULTIPLY');s2.inputs[1].default_value=.74;L(sh.outputs[0],s2.inputs[0]);c=mix(c,tuple(lin((26,30,74))),s2.outputs[0])
    # drawn wavelets: thin light lines that drift
    mp3=N('ShaderNodeMapping');mp3.inputs['Scale'].default_value=(.42,.85,1);L(mp.outputs[0],mp3.inputs[0]);n1=N('ShaderNodeTexNoise');n1.inputs['Scale'].default_value=1.1;L(mp3.outputs[0],n1.inputs[0]);ad=N('ShaderNodeMix',data_type='VECTOR') if 0 else N('ShaderNodeVectorMath',operation='MULTIPLY_ADD');L(n1.outputs[1],ad.inputs[0]);ad.inputs[1].default_value=(.9,.9,0);L(mp3.outputs[0],ad.inputs[2])
    vo=N('ShaderNodeTexVoronoi',feature='DISTANCE_TO_EDGE');vo.inputs['Scale'].default_value=.62;L(ad.outputs[0],vo.inputs[0]);ln=N('ShaderNodeValToRGB');e=ln.color_ramp.elements;e[0].position=.012;e[0].color=(1,1,1,1);e[1].position=.034;e[1].color=(0,0,0,1);L(vo.outputs[0],ln.inputs[0])
    n2=N('ShaderNodeTexNoise');n2.inputs['Scale'].default_value=.22;L(mp.outputs[0],n2.inputs[0]);bk=N('ShaderNodeValToRGB');e=bk.color_ramp.elements;e[0].position=.50;e[0].color=(0,0,0,1);e[1].position=.60;e[1].color=(1,1,1,1);L(n2.outputs[0],bk.inputs[0]);k=N('ShaderNodeMath',operation='MULTIPLY');L(ln.outputs[0],k.inputs[0]);L(bk.outputs[0],k.inputs[1]);k2=N('ShaderNodeMath',operation='MULTIPLY');L(k.outputs[0],k2.inputs[0]);k2.inputs[1].default_value=.75
    c=mix(c,tuple(lin((255,214,160))),k2.outputs[0])
    # foam: painted on the points where the fight breaks the water
    at=N('ShaderNodeVertexColor',layer_name='C');se=N('ShaderNodeSeparateColor');L(at.outputs[0],se.inputs[0]);n3=N('ShaderNodeTexNoise');n3.inputs['Scale'].default_value=2.6;n3.inputs['Detail'].default_value=3;L(P.outputs['Position'],n3.inputs[0]);su=N('ShaderNodeMath',operation='ADD');L(se.outputs[0],su.inputs[0]);L(n3.outputs[0],su.inputs[1]);fo=N('ShaderNodeValToRGB');e=fo.color_ramp.elements;e[0].position=.93;e[0].color=(0,0,0,1);e[1].position=.96;e[1].color=(1,1,1,1);L(su.outputs[0],fo.inputs[0])
    fc=mix(tuple(lin((150,190,226))),tuple(lin((255,250,236))),lit.outputs[0]);c=mix(c,fc,fo.outputs[0]);em=N('ShaderNodeEmission');L(c,em.inputs[0]);o=N('ShaderNodeOutputMaterial');L(em.outputs[0],o.inputs[0]);return m
class Lake:
    """a fine sheet where they fight, a flat one to the horizon; h(x,z) and foam given for every picture"""
    def __init__(s,half=34,n=230):
        m=water_mat();u=np.linspace(-1,1,n);u=np.sign(u)*(abs(u)**1.35)*half;X,Z=np.meshgrid(u,u);s.X,s.Z,s.n=X.ravel(),Z.ravel(),n
        i=np.arange(n-1);a=(i[:,None]*n+i[None]).ravel();F=np.stack([a,a+n,a+n+1,a+1],1);V=np.c_[s.X,0*s.X,s.Z];me=bpy.data.meshes.new('lake');me.vertices.add(len(V));me.loops.add(len(F)*4);me.polygons.add(len(F));me.loops.foreach_set('vertex_index',F.ravel().astype(np.int32));me.polygons.foreach_set('loop_start',np.arange(0,len(F)*4,4,dtype=np.int32));me.vertices.foreach_set('co',(V@M.T).astype(np.float32).ravel());me.update(calc_edges=True);me.polygons.foreach_set('use_smooth',[True]*len(F))
        s.o=bpy.data.objects.new('lake',me);bpy.context.scene.collection.objects.link(s.o);me.materials.append(m);s.a=me.color_attributes.new('C','FLOAT_COLOR','POINT');s.m=m;s.edge=np.clip((half-np.maximum(abs(s.X),abs(s.Z)))/6,0,1)
        q=420;L=[]
        for lo,hi in(((-q,-q),(q,-half)),((-q,half),(q,q)),((-q,-half),(-half,half)),((half,-half),(q,half))):L.append((np.array([[lo[0],0,lo[1]],[hi[0],0,lo[1]],[hi[0],0,hi[1]],[lo[0],0,hi[1]]],float),[(0,3,2,1)],(0,0,0)))
        s.far=mesh('lake_far',*join(L),m,smooth=False);s.t=None
    def set(s,t,h=None,foam=None,at=(0,0)):
        X,Z=s.X+at[0],s.Z+at[1];y=(.035*np.sin(.9*X+1.7*t)+.03*np.sin(.7*Z-1.3*t+.6*X)+.02*np.sin(1.9*X-1.1*Z+2.6*t))*s.edge
        if h is not None:y=y+h(X,Z)*s.edge
        V=np.c_[X,y,Z];me=s.o.data;me.vertices.foreach_set('co',(V@M.T).astype(np.float32).ravel());f=np.clip(foam(X,Z),0,1) if foam is not None else 0*X;me.color_attributes['C'].data.foreach_set('color',np.c_[f,f,f,np.ones(len(f))].astype(np.float32).ravel());me.update();s.m.node_tree.nodes['Drift'].inputs['Location'].default_value=(.25*t,.10*t,0)
def shore():
    """far away: hills, our village (round roofs, a tall gate), all in the colours of the evening"""
    r=np.random.RandomState(5);F=bpy.data.materials['Flat'];L=[]
    def ridge(z,y0,a,c,seed,step=5):
        q=np.random.RandomState(seed);x=np.arange(-260,261,step);h=y0+a*(.5*np.sin(x*.021+seed)+.3*np.sin(x*.047+2*seed)+.2*np.sin(x*.11+seed*3))+q.uniform(-.5,.5,len(x))*a*.12;n=len(x);V=np.r_[np.c_[x,0*x-2,0*x+z],np.c_[x,h,0*x+z]];L.append((V,[(i,i+1,n+i+1,n+i) for i in range(n-1)],c))
    ridge(-250,34,16,(206,112,132),1);ridge(-225,22,10,(168,86,124),4);ridge(-200,11,6,(120,66,112),7)
    c1,c2,c3=(84,52,98),(66,42,86),(255,206,120)
    for i in range(34):
        x=-150+i*9+r.uniform(-3,3);z=-186+r.uniform(-7,7);w,h=r.uniform(4,7.5),r.uniform(5,10.5);L.append((*rbox((x-w/2,-1,z-3),(x+w/2,h,z+3),.2),c1 if i%2 else c2));k=8;q=np.linspace(0,2*math.pi,k,endpoint=False);V=np.r_[np.c_[x+.86*w*np.cos(q),0*q+h,z+3.8*np.sin(q)],[[x,h+w*.55,z]]];L.append((V,[(j,(j+1)%k,k) for j in range(k)],c2))
        for wx in(-.22,.22):
            if r.uniform()<.7:L.append((np.array([[x+w*wx-.45,h*.45,z+3.05],[x+w*wx+.45,h*.45,z+3.05],[x+w*wx+.45,h*.45+1.3,z+3.05],[x+w*wx-.45,h*.45+1.3,z+3.05]]),[(0,1,2,3)],c3))
    for i in range(60):
        x=-190+i*6.6+r.uniform(-3,3);z=-176+r.uniform(-4,4);R=r.uniform(2.4,5);q=np.linspace(0,2*math.pi,9,endpoint=False);V=np.c_[x+R*np.cos(q),R*.75+R*.8*np.sin(q),0*q+z+3.5];L.append((V,[tuple(range(9))],(74,46,88) if i%2 else (92,56,98)))
    # the gate: two leaning pillars, a beam like a wave, a lantern
    gx,gz=26,-170
    for sx in(-1,1):L.append((*tube(np.array([[gx+sx*8.6,-1,gz],[gx+sx*7.2,17,gz]]),[1.25,1.0],8),(150,52,66)))
    x=np.linspace(-12.5,12.5,15);L.append((*tube(np.c_[gx+x,17.5+1.5*np.cos(x*.42)+.012*x*x,0*x+gz],[.9]*15,8),(168,58,68)));L.append((*tube(np.c_[gx+x*.72,14.2+0*x,0*x+gz],[.6]*15,8),(130,46,62)));L.append((*tube(np.array([[gx,13.8,gz],[gx,12.8,gz],[gx,11.2,gz],[gx,10.4,gz]]),[.5,1.2,1.2,.5],10),(255,196,110)))
    return mesh('shore',*join(L),F,smooth=False)
class Soup:
    """many small solids drawn as one mesh, given again for every picture"""
    def __init__(s,name,mat,ink=0):
        s.me=bpy.data.meshes.new(name);s.o=bpy.data.objects.new(name,s.me);bpy.context.scene.collection.objects.link(s.o);s.me.materials.append(bpy.data.materials[mat])
        if ink:line(s.o,ink)
        a=(1+5**.5)/2;v=np.array([[-1,a,0],[1,a,0],[-1,-a,0],[1,-a,0],[0,-1,a],[0,1,a],[0,-1,-a],[0,1,-a],[a,0,-1],[a,0,1],[-a,0,-1],[-a,0,1]],float);f=[[0,11,5],[0,5,1],[0,1,7],[0,7,10],[0,10,11],[1,5,9],[5,11,4],[11,10,2],[10,7,6],[7,1,8],[3,9,4],[3,4,2],[3,2,6],[3,6,8],[3,8,9],[4,9,5],[2,4,11],[6,2,10],[8,6,7],[9,8,1]]
        v/=np.linalg.norm(v[0]);s.ico=[(v,np.array(f))]
        for _ in range(2):
            V,F=s.ico[-1];V=V.tolist();K={};G=[]
            def md(i,j):
                k=(min(i,j),max(i,j))
                if k not in K:q=(np.array(V[i])+V[j])/2;V.append((q/np.linalg.norm(q)).tolist());K[k]=len(V)-1
                return K[k]
            for a_,b,c in F.tolist():x,y,z=md(a_,b),md(b,c),md(c,a_);G+=[[a_,x,z],[b,y,x],[c,z,y],[x,y,z]]
            s.ico.append((np.array(V),np.array(G)))
    def balls(s,P,R,C,lod=1,stretch=None):
        """P n x 3, R n (or n x 3), C n x 3; stretch: n x 3 velocities: a drop is long along its way"""
        v,f=s.ico[lod];n=len(P);R=np.asarray(R,float);R=R[:,None] if R.ndim==1 else R;W=v[None]*R[:,None]
        if stretch is not None:
            S=np.asarray(stretch,float);l=np.linalg.norm(S,axis=1,keepdims=True);d=S/(l+1e-9);k=np.clip(l*.075,0,3.2);W=W+(W@d[:,:,None])*d[:,None]*k[:,None]
        V=(W+np.asarray(P)[:,None]).reshape(-1,3);F=(f[None]+(np.arange(n)*len(v))[:,None,None]).reshape(-1,3);return V,F,np.repeat(np.broadcast_to(C,(n,3)),len(v),0)
    def set(s,L):
        L=[(np.asarray(v,float),np.asarray(f),np.broadcast_to(np.asarray(c,float),(len(v),3))) for v,f,c in L if len(v)];s.o.hide_render=not L;me=s.me;me.clear_geometry()
        if not L:return
        V=np.concatenate([l[0] for l in L]);o=0;LV,LS=[],[];k=0
        for v,f,c in L:
            LV.append((f+o).ravel());m=f.shape[1];LS.append(k+np.arange(len(f))*m);k+=len(f)*m;o+=len(v)
        LV,LS=np.concatenate(LV),np.concatenate(LS);me.vertices.add(len(V));me.loops.add(len(LV));me.polygons.add(len(LS));me.vertices.foreach_set('co',(V@M.T).astype(np.float32).ravel());me.loops.foreach_set('vertex_index',LV.astype(np.int32));me.polygons.foreach_set('loop_start',LS.astype(np.int32));me.update(calc_edges=True);me.polygons.foreach_set('use_smooth',[True]*len(LS))
        C=np.concatenate([l[2] for l in L]);a=me.color_attributes.new('C','FLOAT_COLOR','POINT');a.data.foreach_set('color',np.c_[lin(C),np.ones(len(V))].astype(np.float32).ravel())
def camera():
    c=bpy.data.cameras.new('lens');o=bpy.data.objects.new('lens',c);bpy.context.scene.collection.objects.link(o);bpy.context.scene.camera=o;c.sensor_fit='VERTICAL';c.clip_end=900;c.clip_start=.05;return o
def aim(o,eye,at,fov,roll=0):
    e,a=Vector(M@np.asarray(eye,float)),Vector(M@np.asarray(at,float));o.location=e;q=(a-e).to_track_quat('-Z','Y');from mathutils import Quaternion
    o.rotation_mode='QUATERNION';o.rotation_quaternion=q@Quaternion((0,0,1),math.radians(roll));o.data.angle=math.radians(fov)
def engine(w=1080,h=1920,spp=16):
    S=bpy.context.scene;S.render.engine='BLENDER_EEVEE';S.render.resolution_x,S.render.resolution_y,S.render.resolution_percentage=w,h,100;S.eevee.taa_render_samples=spp;S.view_settings.view_transform='Standard';S.render.image_settings.file_format='JPEG';S.render.image_settings.quality=95
    try:S.eevee.use_raytracing=True if w>300 else False;S.eevee.ray_tracing_options.resolution_scale='1' if w<700 else '2'
    except Exception as x:print('rt',x)
    try:S.eevee.use_shadows=True;S.eevee.shadow_ray_count=1;S.eevee.shadow_step_count=6
    except Exception as x:print('sh',x)
    S.render.use_motion_blur=False
