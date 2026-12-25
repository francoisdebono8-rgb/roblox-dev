"""ONE JUTSU LEFT. - the two ninjas, drawn for the film (25/12). Our own characters: the avatar (teal jacket) and SLY TANUKI (black coat, red scarf, white lock).
Everything in the game's axes (x right, y up, -z ahead), turned for Blender by M. One toon material reads the colour of the points."""
import bpy,math,numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree
M=np.array([[1,0,0],[0,0,-1],[0,1,0]],float)
def lin(c):c=np.asarray(c,float)/255;return np.where(c<=.04045,c/12.92,((c+.055)/1.055)**2.4)
def col(o,C):
    me=o.data;n=len(me.vertices);C=np.broadcast_to(lin(C),(n,3));a=me.color_attributes.get('C') or me.color_attributes.new('C','FLOAT_COLOR','POINT');a.data.foreach_set('color',np.c_[C,np.ones(n)].astype(np.float32).ravel())
def mesh(n,V,F,C,mat,par=None,smooth=True,out=None):
    V=np.asarray(V,float);me=bpy.data.meshes.new(n);me.from_pydata((V@M.T).tolist(),[],[list(map(int,f)) for f in F]);me.validate();me.polygons.foreach_set('use_smooth',[smooth]*len(me.polygons));o=bpy.data.objects.new(n,me);bpy.context.scene.collection.objects.link(o)
    me.materials.append(mat);col(o,C)
    if par is not None:o.parent=par
    if out:line(o,out)
    return o
def line(o,w=.035):
    o.data.materials.append(bpy.data.materials['Ink']);s=o.modifiers.new('ink','SOLIDIFY');s.thickness=w;s.offset=1;s.use_flip_normals=True;s.use_rim=False;s.material_offset=len(o.data.materials)-1;s.use_quality_normals=True;return s
# ---------------------------------------------------------------- materials
def nodes(m):m.use_nodes=True;t=m.node_tree;t.nodes.clear();return t,(lambda k,**a:mk(t,k,a)),(lambda a,b:t.links.new(a,b))
def mk(t,k,a):
    n=t.nodes.new(k)
    for x,v in a.items():setattr(n,x,v)
    return n
def materials(P):
    """P: the light of the scene: cool (shade), warm (lit), rim"""
    m=bpy.data.materials.new('Toon');t,N,L=nodes(m)
    at=N('ShaderNodeVertexColor',layer_name='C');d=N('ShaderNodeBsdfDiffuse');sr=N('ShaderNodeShaderToRGB');bw=N('ShaderNodeRGBToBW');L(d.outputs[0],sr.inputs[0]);L(sr.outputs[0],bw.inputs[0])
    r=N('ShaderNodeValToRGB');r.color_ramp.interpolation='LINEAR';e=r.color_ramp.elements;e[0].position=P.get('cut',.16);e[0].color=(0,0,0,1);e[1].position=P.get('cut',.16)+.025;e[1].color=(1,1,1,1);L(bw.outputs[0],r.inputs[0])
    r2=N('ShaderNodeValToRGB');e=r2.color_ramp.elements;e[0].position=P.get('hi',.62);e[0].color=(0,0,0,1);e[1].position=P.get('hi',.62)+.03;e[1].color=(1,1,1,1);L(bw.outputs[0],r2.inputs[0])
    def mix(a,b,f,mode='MIX'):
        n=N('ShaderNodeMix',data_type='RGBA',blend_type=mode,clamp_factor=True)
        for s,v in((n.inputs[6],a),(n.inputs[7],b),(n.inputs[0],f)):
            if hasattr(v,'is_output'):L(v,s)
            else:s.default_value=v if not isinstance(v,tuple) or len(v)==4 else (*v,1)
        return n.outputs[2]
    wt=N('ShaderNodeAttribute',attribute_type='OBJECT',attribute_name='wet');geo=N('ShaderNodeNewGeometry');dt=N('ShaderNodeVectorMath',operation='DOT_PRODUCT');L(geo.outputs['Normal'],dt.inputs[0]);F_=M@np.array(P.get('fill',(-.30,.50,.80)));dt.inputs[1].default_value=F_/np.linalg.norm(F_)
    r3=N('ShaderNodeValToRGB');e=r3.color_ramp.elements;e[0].position=P.get('fcut',.42);e[0].color=(0,0,0,1);e[1].position=P.get('fcut',.42)+.03;e[1].color=(1,1,1,1);L(dt.outputs['Value'],r3.inputs[0])
    sz=N('ShaderNodeSeparateXYZ');L(geo.outputs['Position'],sz.inputs[0]);wc=N('ShaderNodeValToRGB');e=wc.color_ramp.elements;e[0].position=.0;e[0].color=(*lin((10,104,196)),1);e[1].position=1.;e[1].color=(*lin((150,240,255)),1);mr=N('ShaderNodeMapRange');mr.inputs['From Min'].default_value=0;mr.inputs['From Max'].default_value=5.5;L(sz.outputs[2],mr.inputs[0]);L(mr.outputs[0],wc.inputs[0])
    base=mix(at.outputs[0],wc.outputs[0],wt.outputs['Fac'])
    sh=mix(mix(base,P['cool'],1.,'MULTIPLY'),mix(base,P['cool2'],1.,'MULTIPLY'),r3.outputs[0]);lt=mix(base,P['warm'],1.,'MULTIPLY');hi=mix(lt,(1.22,1.16,1.02),1.,'MULTIPLY')
    c=mix(sh,lt,r.outputs[0]);c=mix(c,hi,r2.outputs[0])
    lw=N('ShaderNodeLayerWeight');lw.inputs[0].default_value=.32;rr=N('ShaderNodeValToRGB');e=rr.color_ramp.elements;e[0].position=.70;e[0].color=(0,0,0,1);e[1].position=.75;e[1].color=(1,1,1,1);L(lw.outputs['Facing'],rr.inputs[0])
    c=mix(c,P['rim'],0.,'ADD');rimmix=c.node;mu=N('ShaderNodeMath',operation='MULTIPLY');mu.inputs[1].default_value=P.get('rimk',.55);L(rr.outputs[0],mu.inputs[0]);L(mu.outputs[0],rimmix.inputs[0])
    em=N('ShaderNodeEmission');L(c,em.inputs[0]);o=N('ShaderNodeOutputMaterial');L(em.outputs[0],o.inputs[0])
    m=bpy.data.materials.new('Ink');t,N,L=nodes(m);em=N('ShaderNodeEmission');em.inputs[0].default_value=(*lin((26,18,34)),1);o=N('ShaderNodeOutputMaterial');L(em.outputs[0],o.inputs[0]);m.use_backface_culling=True
    if hasattr(m,'use_backface_culling_shadow'):m.use_backface_culling_shadow=True
    m=bpy.data.materials.new('Flat');t,N,L=nodes(m);at=N('ShaderNodeVertexColor',layer_name='C');em=N('ShaderNodeEmission');L(at.outputs[0],em.inputs[0]);o=N('ShaderNodeOutputMaterial');L(em.outputs[0],o.inputs[0])   # not lit: the drawing of a face, sparks
# ---------------------------------------------------------------- shapes
def tube(pts,rad,k=6,flat=1.,up=(0,1,0),cap=True):
    """a tapered lock or ribbon along pts; rad per point; flat squeezes it"""
    P=np.asarray(pts,float);n=len(P);T=np.gradient(P,axis=0);T/=np.linalg.norm(T,axis=1,keepdims=True)+1e-9;V=[];u0=np.asarray(up,float)
    for i in range(n):
        a=np.cross(T[i],u0);a=a if np.linalg.norm(a)>.05 else np.cross(T[i],[1,0,.01]);a/=np.linalg.norm(a);b=np.cross(a,T[i])
        for j in range(k):q=2*math.pi*j/k;V.append(P[i]+rad[i]*(math.cos(q)*a+math.sin(q)*flat*b))
    F=[(i*k+j,i*k+(j+1)%k,(i+1)*k+(j+1)%k,(i+1)*k+j) for i in range(n-1) for j in range(k)]
    if cap:F+=[tuple(range(k))[::-1],tuple((n-1)*k+j for j in range(k))]
    return np.array(V),F
def join(L):
    V,F,C=[],[],[];o=0
    for v,f,c in L:V.append(v);F+=[tuple(i+o for i in q) for q in f];C.append(np.broadcast_to(np.asarray(c,float),(len(v),3)));o+=len(v)
    return np.concatenate(V),F,np.concatenate(C)
def rbox(lo,hi,b=.06,c=None):
    """a box with cut edges"""
    lo,hi=np.array(lo,float),np.array(hi,float);V=[];ax=[(lo[i],lo[i]+b,hi[i]-b,hi[i]) for i in range(3)]
    import itertools
    pts=[p for p in itertools.product(range(4),repeat=3) if sum(1 for q in p if q in(0,3))==1 or sum(1 for q in p if q in(0,3))==0]
    v=[(ax[0][p[0]],ax[1][p[1]],ax[2][p[2]]) for p in pts if sum(1 for q in p if q in(0,3))==1];import bmesh
    bm=bmesh.new();[bm.verts.new(q) for q in v];r=bmesh.ops.convex_hull(bm,input=bm.verts);bm.normal_update();bm.verts.index_update();bm.verts.ensure_lookup_table();V=np.array([q.co[:] for q in bm.verts]);F=[tuple(q.index for q in f.verts) for f in bm.faces];bm.free();return V,F
def lock(base,d,L,w,drop=.5,k=5,flat=.55,n=6,side=0.):
    """a lock of hair: from base, along d, falling by drop, ending in a point"""
    d=np.asarray(d,float);d/=np.linalg.norm(d);s=np.linspace(0,1,n);rt=np.cross(d,[0,1,0]);rt/=np.linalg.norm(rt)+1e-6
    P=np.array([np.asarray(base)+d*L*u+np.array([0,-1,0])*drop*L*u*u+rt*side*L*u*u for u in s]);r=w*np.array([.75,1.,.95,.75,.45,.04])[:n] if n==6 else w*(1-s**2)+.01
    return tube(P,r,k,flat)
NAMES={'LowerTorso':'LowerTorso','UpperTorso':'UpperTorso','Head':'Head','RUA':'RightUpperArm','LUA':'LeftUpperArm','RLA':'RightLowerArm','LLA':'LeftLowerArm','RH':'RightHand','LH':'LeftHand','RUL':'RightUpperLeg','LUL':'LeftUpperLeg','RLL':'RightLowerLeg','LLL':'LeftLowerLeg','RF':'RightFoot','LF':'LeftFoot'}
ORDER=['LowerTorso','UpperTorso','Head','RUA','LUA','RLA','LLA','RH','LH','RUL','LUL','RLL','LLL','RF','LF']
SKIN=(247,214,160);SKIN2=(238,190,146);TEAL=(58,88,176);CREAM=(246,238,216);NAVY=(44,46,72);BLACK=(34,32,46);BLUE=(38,70,190);STEEL=(196,204,216);HAIR=(112,66,36);HAIR2=(140,86,46)
COAT=(46,44,64);COAT2=(60,56,80);RED=(206,40,48);INK=(24,18,30);WHITE=(244,242,240);WRAP=(226,214,192);LEATH=(120,74,48);JET=(38,34,52)
class Ninja:
    def __init__(s,who,body,line_=.036,back=False):
        s.back=back
        s.who=who;T=bpy.data.materials['Toon'];s.e=[];me=who!='foe';w=line_
        c=dict(LowerTorso=NAVY if me else COAT,UpperTorso=TEAL if me else COAT,Head=SKIN if me else SKIN2,RUA=TEAL if me else COAT,LUA=TEAL if me else COAT,RLA=TEAL if me else COAT,LLA=TEAL if me else COAT,RH=SKIN if me else JET,LH=SKIN if me else JET,RUL=NAVY if me else COAT,LUL=NAVY if me else COAT,RLL=NAVY if me else COAT,LLL=NAVY if me else COAT,RF=BLACK if me else JET,LF=BLACK if me else JET)
        for p in ORDER:
            e=bpy.data.objects.new(f'{who}_{p}',None);bpy.context.scene.collection.objects.link(e);e.rotation_mode='QUATERNION';s.e.append(e);V,F=body[NAMES[p]+'_v'],body[NAMES[p]+'_t'];C=np.broadcast_to(np.array(c[p],float),(len(V),3)).copy()
            if me and p=='LowerTorso':C[V[:,1]>-.42]=TEAL
            mesh(f'{who}_{p}_m',V,F,C,T,e,True,w)
        E=dict(zip(ORDER,s.e));add=lambda n,L,p,o=w,sm=True:mesh(f'{who}_{n}',*join(L),T,E[p],sm,o)
        bx=lambda lo,hi,cc,b=.05:(*rbox(lo,hi,b),cc)
        if me:
            add('sash',[bx((-1.14,-.06,-.65),(1.14,.30,.65),RED,.07)],'LowerTorso')
            kn=[bx((-.62,-.04,-.86),(-.26,.30,-.60),(228,66,60),.09)]
            for (x0,x1,ln,dz) in ((-.56,-.86,1.05,-.80),(-.34,-.10,.86,-.84)):
                for sd in (0,):
                    a=np.array([[x0,.02,-.74],[(x0+x1)/2-.02,-.30,dz-.06],[x1,-ln,dz+.02]]);v,f=tube(a,[.10,.15,.17],6,.32,(0,0,1));kn.append((v,f,RED))
            if s.back:kn=[(np.asarray(v_)*np.array([-1.6,1,-1])+np.array([-.55,0,0]),[tuple(q) for q in f_],c_) for v_,f_,c_ in kn]
            add('knot2',kn,'LowerTorso');add('hem',[bx((-1.12,-.50,-.63),(1.12,-.36,.63),CREAM,.03)],'LowerTorso')
            # the slanted edge of the jacket, its collar
            q=[];P=np.array([[-.50,.74,-.575],[-.34,.40,-.59],[-.08,-.10,-.59],[.16,-.72,-.585]]);v,f=tube(P,[.085]*4,6,.5,(0,0,1));q.append((v,f,CREAM));add('edge',[(v_,f_,(188,204,244)) for v_,f_,_ in q],'UpperTorso',.022)
            add('collar',[bx((-.62,.62,-.52),(.62,.86,.52),CREAM,.10)],'UpperTorso')
            for a in('RLA','LLA'):add('cuff'+a,[bx((-.47,-.50,-.47),(.47,-.30,.47),CREAM,.05)],a)
            for a in('RLL','LLL'):add('cuff'+a,[bx((-.50,-.50,-.50),(.50,-.30,.50),CREAM,.05)],a)
            s.hair_me(add);s.band(add,BLUE,STEEL)
        else:
            add('belt',[bx((-1.13,.02,-.64),(1.13,.28,.64),LEATH),bx((-.16,-.02,-.72),(.16,.32,-.6),STEEL,.05)],'LowerTorso')
            add('skirt',[bx((-1.12,-.86,-.63),(-.12,.05,.63),COAT2,.08),bx((.12,-.86,-.63),(1.12,.05,.63),COAT2,.08),bx((-1.13,-.92,-.64),(-.12,-.80,.64),RED,.03),bx((.12,-.92,-.64),(1.13,-.80,.64),RED,.03)],'LowerTorso')
            v,f=tube(np.array([[-.06,.72,-.585],[-.06,-.72,-.585]]),[.07]*2,6,.5,(0,0,1));add('zip',[(v,f,RED)],'UpperTorso',.02)
            for a in('RLA','LLA'):add('guard'+a,[bx((-.49,-.46,-.49),(.49,.22,.49),COAT2,.08),bx((-.50,-.50,-.50),(.50,-.38,.50),RED,.04)],a)
            for a in('RLL','LLL'):add('wrap'+a,[bx((-.51,y,-.51),(.51,y+.15,.51),WRAP,.05) for y in(-.42,-.26,-.10,.06)],a)
            a=np.linspace(0,2*math.pi,25);R=np.c_[.86*np.cos(a),.80+.05*np.sin(3*a),.66*np.sin(a)];v,f=tube(R,[.26]*25,8,.85,cap=False);R2=np.c_[.80*np.cos(a),1.0+.05*np.sin(2*a+1),.62*np.sin(a)];v2,f2=tube(R2,[.20]*25,8,.8,cap=False);add('scarf',[(v,f,RED),(v2,f2,(222,58,60))],'UpperTorso')
            s.hair_foe(add)
        s.head=E['Head'];s.top=E['UpperTorso'];s.face_=None;V,F=body['Head_v'],body['Head_t'];s.bvh=BVHTree.FromPolygons([Vector(q) for q in V.tolist()],[list(map(int,f)) for f in F])
        s.fm=bpy.data.meshes.new(who+'_face');s.fo=bpy.data.objects.new(who+'_face',s.fm);bpy.context.scene.collection.objects.link(s.fo);s.fo.parent=s.head;s.fm.materials.append(bpy.data.materials['Flat'])
    def hair_me(s,add):
        r=np.random.RandomState(3);L=[]
        a=np.linspace(0,math.pi,7);cap=[];n=20                                                # the mass
        v=[];
        for i in range(8):
            ph=math.radians(4+i*13.5)
            for j in range(n):q=2*math.pi*j/n;rr=.84+.05*math.sin(3*q)+(.03 if math.sin(q)>.2 else 0);v.append((rr*math.sin(ph)*math.cos(q),.18+.80*math.cos(ph)*(1.05),rr*math.sin(ph)*math.sin(q)))
        f=[(i*n+j,(i+1)*n+j,(i+1)*n+(j+1)%n,i*n+(j+1)%n) for i in range(7) for j in range(n)]+[tuple(range(n))];v=np.array(v);v[(v[:,1]<.42)&(v[:,2]<-.30),1]=.46;L.append((v,f,HAIR))
        for i in range(17):                                                                   # the crown, swept to his right and forward
            q=math.radians(-90+(i-8)*21+r.uniform(-5,5));b=np.array([.44*math.cos(q),.86,.44*math.sin(q)]);d=np.array([math.cos(q)*.9+.35,.55,math.sin(q)*.8-.1]);L.append((*lock(b,d,r.uniform(.56,.74),r.uniform(.22,.27),.75,6,.55),HAIR2 if i%3==0 else HAIR))
        for i,x in enumerate(np.linspace(-.66,.66,7)):L.append((*lock((x*.80,.84,-.44),(x*.5+.26,.22,-1),.50,.215,.62,6,.55,side=.25),HAIR2 if i%2 else HAIR))      # over the forehead, above the band
        for sx in(-1,1):                                                                      # the sides: short, thick, tucked against the head
            for i,z in enumerate((-.46,-.20,.08,.36,.58)):L.append((*lock((.66*sx,.60,z),(.42*sx,-.62,-.16),.40+.06*(i%2),.225,.9,6,.5),HAIR if i%2 else HAIR2))
            L.append((*lock((.60*sx,.66,-.56),(.24*sx,-.75,-.22),.44,.15,.4,6,.5),HAIR2))
        for i,x in enumerate(np.linspace(-.56,.56,6)):L.append((*lock((x,.46,.64),(x*.25,-.55,.42),.52,.225,.6,6,.5),HAIR if i%2 else HAIR2))
        add('hair',L,'Head',.034)
    def hair_foe(s,add):
        r=np.random.RandomState(9);L=[];n=20;v=[]
        for i in range(8):
            ph=math.radians(4+i*13.0)
            for j in range(n):q=2*math.pi*j/n;rr=.85;v.append((rr*math.sin(ph)*math.cos(q),.18+.84*math.cos(ph),rr*math.sin(ph)*math.sin(q)))
        f=[(i*n+j,(i+1)*n+j,(i+1)*n+(j+1)%n,i*n+(j+1)%n) for i in range(7) for j in range(n)]+[tuple(range(n))];v=np.array(v);v[(v[:,1]<.42)&(v[:,2]<-.34),1]=.47;L.append((v,f,JET))
        for i,x in enumerate(np.linspace(-.60,.60,7)):L.append((*lock((x,.78,-.54),(x*.30-.10,-.30,-.62),(.44,.62,.78,.40,.42,.40,.42)[i],.20 if i!=2 else .22,.8,6,.5),WHITE if i in(1,2) else JET))      # a white lock over one eye
        for sx in(-1,1):
            for i,z in enumerate((-.48,-.22,.06,.34,.56)):L.append((*lock((.68*sx,.56,z),(.40*sx,-.66,-.10),.46+.06*(i%2),.215,.8,6,.5),JET if i!=2 else (62,56,82)))
        for i,x in enumerate(np.linspace(-.56,.56,6)):L.append((*lock((x,.44,.64),(x*.25,-.6,.40),.50,.22,.6,6,.5),JET))
        for i in range(9):q=2*math.pi*i/9;L.append((*lock((.05,1.05,.32),(math.cos(q)*.70,.80,math.sin(q)*.70+.35),r.uniform(.50,.72),.19,.35,6,.6),JET if i%4 else WHITE))    # the knot
        v,f=tube(np.array([[.05,.94,.28],[.05,1.10,.34]]),[.20,.17],8);L.append((v,f,RED));add('hair',L,'Head',.034)
    def band(s,add,c,m):
        a=np.linspace(0,2*math.pi,33);R=np.c_[.80*np.cos(a),.40+0*a,.80*np.sin(a)];v=[];n=33
        for y in(.27,.53):
            for k in(.0,.05):v+=[((.80+k)*np.sign(math.cos(q))*abs(math.cos(q))**.72,y,(.80+k)*np.sign(math.sin(q))*abs(math.sin(q))**.72) for q in a]
        f=[]
        for i in range(n-1):f+=[(n+i,n+i+1,3*n+i+1,3*n+i),(i,i+1,n+i+1,n+i)[::-1],(2*n+i,2*n+i+1,3*n+i+1,3*n+i)]
        add('band',[(np.array(v),f,c)],'Head',.026);v2=[(*tube(np.array([[.80*np.sign(math.cos(q))*abs(math.cos(q))**.72*1.075,y,.80*np.sign(math.sin(q))*abs(math.sin(q))**.72*1.075] for q in a]),[.020]*33,5,.6,cap=False),CREAM) for y in(.33,.47)];add('piping',v2,'Head',None);kn=[(*rbox((-.17,.24,.80),(.17,.56,1.02),.07),c)];add('knot',kn,'Head',.024)
    # -------------------------------------------------- the face, drawn again for every picture
    def z(s,x,y):
        h=s.bvh.ray_cast(Vector((x,y,-3)),Vector((0,0,1)));return h[0].z if h[0] else -.72
    def face(s,g):
        """g: eye (0 shut .. 1 .. 1.4 wide), look (x,y), brow (angle, + = angry), browy, mouth (curve), open (0..1), w (width), teeth, blush"""
        L=[];foe=s.who=='foe'
        def shape(P,c,lift):
            P=np.asarray(P,float);n=len(P);m=P.mean(0);Q=np.concatenate([P,m+(P-m)*.66,m+(P-m)*.33,m[None]])      # rings to the middle: it lies on the roundness of the head
            V=np.array([[x,y,s.z(max(-.62,min(.62,x)),y)-lift] for x,y in Q]);F=[(k*n+i,k*n+(i+1)%n,(k+1)*n+(i+1)%n,(k+1)*n+i) for k in(0,1) for i in range(n)]+[(2*n+i,2*n+(i+1)%n,3*n) for i in range(n)];L.append((V,F,c))
        def ell(x,y,a,b,c,lift,n=18,rot=0,cut=None):
            q=np.linspace(0,2*math.pi,n,endpoint=False);X=a*np.cos(q);Y=b*np.sin(q)
            if cut is not None:Y=np.minimum(Y,cut(X))
            cr,sr=math.cos(rot),math.sin(rot);shape(np.c_[x+X*cr-Y*sr,y+X*sr+Y*cr],c,lift)
        def stroke(P,w,c,lift):
            P=np.asarray(P,float);T=np.gradient(P,axis=0);T/=np.linalg.norm(T,axis=1,keepdims=True)+1e-9;N=np.c_[-T[:,1],T[:,0]];w=np.broadcast_to(np.asarray(w,float),(len(P),))[:,None];A=P+N*w;Bq=P-N*w;V=np.r_[A,Bq];n=len(P)
            V=np.array([[x,y,s.z(max(-.62,min(.62,x)),y)-lift] for x,y in V]);L.append((V,[(i,i+1,n+i+1,n+i) for i in range(n-1)],c))
        e=g.get('eye',1.);lx,ly=g.get('look',(0,0));br=g.get('brow',0.);by=g.get('browy',0.);y0=-.02 if foe else .0;xe=.275
        for sx in(-1,1):
            ee=e*(g.get('l',1.) if sx<0 else g.get('r',1.))
            if ee<.18:stroke([(sx*xe-.13,y0-.03),(sx*xe,y0-.07+(.05 if g.get('happy') else 0)),(sx*xe+.13,y0-.03)],.022,INK,.012)
            else:
                b=.165*min(ee,1.25);a=.115 if not foe else .135
                ell(sx*xe,y0,a+.028,b+.028,INK,.008);ell(sx*xe,y0,a,b,WHITE,.013);k=.72 if ee<1.2 else .46
                lid=(lambda X,sx=sx,b=b:b*(.98-.62*max(0,br))+X*sx*(.9*br)) if br>0 else None
                ell(sx*xe+lx*.045,y0+ly*.04-.005,a*k*(1 if not foe else .78),b*k*.98,(40,96,120) if not foe else (170,46,40),.018);ell(sx*xe+lx*.05,y0+ly*.045-.005,a*k*.6,b*k*.62,INK,.022);ell(sx*xe+lx*.045+.035,y0+ly*.04+.05,.026,.034,WHITE,.026,10)
                if br>0:                                                                            # the lid comes down with the brow
                    X=np.linspace(-a-.03,a+.03,9);up=np.full(9,b+.05);lo=np.array([lid(x) for x in X]);shape(np.r_[np.c_[sx*xe+X,y0+np.maximum(lo,-b)],np.c_[sx*xe+X[::-1],y0+up]],SKIN if not foe else SKIN2,.030);stroke(np.c_[sx*xe+X,y0+np.maximum(lo,-b)],.020,INK,.034)
            by_=y0+.235+by+(.03 if e>1.15 else 0);stroke([(sx*(xe-.145),by_-.10*br),(sx*xe,by_-.01*br),(sx*(xe+.15),by_+.07*br)],[.034,.040,.018],HAIR if not foe else INK,.036)
        mc,op,w=g.get('mouth',0.),g.get('open',0.),g.get('w',.19);my=-.36
        X=np.linspace(-w,w,13);up=my+mc*(X/w)**2*.13+g.get('skew',0)*X
        if op>.05:
            lo=up-(op*.30)*np.sqrt(np.clip(1-(X/w)**2,0,1));shape(np.r_[np.c_[X,up],np.c_[X[::-1],lo[::-1]]],(96,22,34),.012)
            if g.get('teeth'):t=np.maximum(lo,up-.085);shape(np.r_[np.c_[X[1:-1],up[1:-1]],np.c_[X[1:-1][::-1],t[1:-1][::-1]]],WHITE,.016)
            else:shape(np.r_[np.c_[X[3:-3],(lo+.02)[3:-3]],np.c_[X[3:-3][::-1],np.minimum(lo+op*.10,up-.01)[3:-3][::-1]]],(226,96,96),.016)
            stroke(np.r_[np.c_[X,up],np.c_[X[::-1],lo[::-1]],[[X[0],up[0]]]],.016,INK,.020)
        elif g.get('grit'):
            h=.075;shape(np.r_[np.c_[X,up+h/2],np.c_[X[::-1],(up-h/2)[::-1]]],WHITE,.012);stroke(np.r_[np.c_[X,up+h/2],np.c_[X[::-1],(up-h/2)[::-1]],[[X[0],up[0]+h/2]]],.016,INK,.018);stroke(np.c_[X,up],.008,INK,.018)
            for x in np.linspace(-w*.6,w*.6,4):stroke([(x,my+h/2),(x,my-h/2)],.007,INK,.018)
        else:stroke(np.c_[X,up],[.012]+[.024]*11+[.012],INK,.014)
        if foe:stroke([(.30,.24),(.33,.05),(.31,-.22)],[.012,.020,.010],(196,84,74),.024 if g.get('eye',1)<.18 else .040)       # his scar
        if g.get('hurt'):                                                                           # what the fight left on his face
            for x,y,q in((.40,-.18,.5),(-.44,-.24,-.4)):stroke([(x-.09,y-.03),(x+.08,y+.03+q*.03)],[.008,.022],(214,92,74),.014)
        if g.get('sweat'):
            for x,y in((.50,.16),(-.52,-.02)):shape([(x,y+.07),(x+.03,y),(x,y-.035),(x-.03,y)],(196,236,250),.016)
        V,F,C=join(L);s.fm.clear_geometry();s.fm.from_pydata((V@M.T).tolist(),[],F);a=s.fm.color_attributes.new('C','FLOAT_COLOR','POINT');a.data.foreach_set('color',np.c_[lin(C),np.ones(len(V))].astype(np.float32).ravel());s.fm.update()
    def pose(s,q,c):
        """q: 15 quaternions x y z w (game axes), c: 15 centres"""
        for e,a,p in zip(s.e,q,c):e.rotation_quaternion=(a[3],a[0],-a[2],a[1]);e.location=(p[0],-p[2],p[1])
    def show(s,on):
        for e in s.e:
            for o in e.children_recursive:o.hide_render=not on
