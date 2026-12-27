# Ninja Duel: the wardrobe's product pictures. Each top is cut again as a real garment (same cut and
# colours as the game's), its cloth simulated on a form, then photographed. Blender, no asset from outside.
import bpy,math,sys,random
from mathutils import Vector,noise
import warnings;warnings.filterwarnings("ignore")
OUT="/tmp/dz/r2/"
def C(r,g,b): return tuple((x/255)**2.2 for x in (r,g,b))
def clear():
    for o in list(bpy.data.objects): bpy.data.objects.remove(o)
    for m in list(bpy.data.meshes): bpy.data.meshes.remove(m)
    for m in list(bpy.data.materials): bpy.data.materials.remove(m)
def lerp(a,b,t): return a+(b-a)*t
def interp(tab,z):
    if z<=tab[0][0]: return tab[0][1:]
    for p,q in zip(tab,tab[1:]):
        if z<=q[0]:
            t=(z-p[0])/(q[0]-p[0]);t=t*t*(3-2*t);return tuple(lerp(a,b,t) for a,b in zip(p[1:],q[1:]))
    return tab[-1][1:]
BODY=[(-1.3,.80,.50),(-.75,.80,.50),(-.15,.70,.43),(.55,.81,.47),(1.0,.86,.46),(1.22,.85,.41)]
def se(a,b,t,p=2.5):
    c,s=math.cos(t),math.sin(t);return a*math.copysign(abs(c)**(2/p),c),b*math.copysign(abs(s)**(2/p),s)
def torso_rings(hem,ease,flare,top=True,n=112,nz=66,neck=(.37,.33,1.63)):
    rings=[]
    zs=[lerp(hem,1.22,i/(nz-1)) for i in range(nz)]
    for z in zs:
        a,b=interp(BODY,z);f=max(0,(-.2-z))/.9*flare
        rings.append([Vector((*se(a+ease+f,b+ease+f*.8,k/n*math.tau),z)) for k in range(n)])
    if top:
        m=22
        for i in range(1,m+1):
            u=i/m;a=lerp(.85+ease,neck[0],u);b=lerp(.42+ease,neck[1],u**1.3);z=lerp(1.22,neck[2],1-(1-u)**1.9)
            r=[]
            for k in range(n):
                x,y=se(a,b,k/n*math.tau,lerp(2.5,2.1,u));dip=.13*u*max(0,-math.sin(k/n*math.tau));r.append(Vector((x,y,z-dip)))
            rings.append(r)
    return rings
def bez(P,t):
    a=[P[i].lerp(P[i+1],t) for i in range(3)];b=[a[i].lerp(a[i+1],t) for i in range(2)];return b[0].lerp(b[1],t)
def sleeve_rings(side,length,r0,r1,n=56,nz=60,bend=.10):
    P=[Vector((.52,0,1.16)),Vector((1.04,0,1.36)),Vector((1.25,.0,.85)),Vector((1.40,-bend,.75-1.55*length))]
    rings=[];prev=None
    for i in range(nz):
        t=i/(nz-1);c=bez(P,t);d=(bez(P,min(1,t+.01))-bez(P,max(0,t-.01))).normalized()
        y=Vector((0,1,0));x=y.cross(d).normalized();y=d.cross(x).normalized();r=lerp(r0,r1,t)
        rings.append([Vector(((c+x*math.cos(k/n*math.tau)*r+y*math.sin(k/n*math.tau)*r*1.0).x*side,(c+x*math.cos(k/n*math.tau)*r+y*math.sin(k/n*math.tau)*r).y,(c+x*math.cos(k/n*math.tau)*r+y*math.sin(k/n*math.tau)*r).z)) for k in range(n)])
    return rings
def mesh(name,rings,close=True,drop=None):
    n=len(rings[0]);v=[p for r in rings for p in r];f=[]
    for i in range(len(rings)-1):
        for k in range(n if close else n-1):
            q=(i*n+k,i*n+(k+1)%n,(i+1)*n+(k+1)%n,(i+1)*n+k)
            if drop and drop(sum((v[j] for j in q),Vector())/4,k,i): continue
            f.append(q)
    me=bpy.data.meshes.new(name);me.from_pydata([tuple(p) for p in v],[],f);me.update()
    for p in me.polygons: p.use_smooth=True
    o=bpy.data.objects.new(name,me);bpy.context.scene.collection.objects.link(o)
    uv=me.uv_layers.new(name="UV")
    for l in me.loops:
        i,k=divmod(l.vertex_index,n);uv.data[l.index].uv=(k/n,i/max(1,len(rings)-1))
    return o,n
def fabric(name,col,kind="cotton",fn=None):
    m=bpy.data.materials.new(name);m.use_nodes=True;nt=m.node_tree;b=nt.nodes["Principled BSDF"]
    b.inputs["Base Color"].default_value=(*col,1);b.inputs["Roughness"].default_value=.78
    b.inputs["Sheen Weight"].default_value=.5;b.inputs["Sheen Roughness"].default_value=.45;b.inputs["Sheen Tint"].default_value=(*[min(1,c*1.6+.12) for c in col],1)
    tc=nt.nodes.new("ShaderNodeTexCoord");w=nt.nodes.new("ShaderNodeTexNoise");w.inputs["Scale"].default_value=120
    bp=nt.nodes.new("ShaderNodeBump");bp.inputs["Strength"].default_value=.12;bp.inputs["Distance"].default_value=.012
    nt.links.new(tc.outputs["Object"],w.inputs["Vector"]);nt.links.new(w.outputs[0],bp.inputs["Height"]);nt.links.new(bp.outputs[0],b.inputs["Normal"])
    # hollows a shade deeper, ridges a shade lighter: drawn folds
    ao=nt.nodes.new("ShaderNodeAmbientOcclusion");ao.inputs["Distance"].default_value=.5;ao.samples=6
    mx=nt.nodes.new("ShaderNodeMix");mx.data_type="RGBA";mx.inputs[6].default_value=(*[c*.42 for c in col],1);mx.inputs[7].default_value=(*col,1)
    nt.links.new(ao.outputs["AO"],mx.inputs[0]);nt.links.new(mx.outputs[2],b.inputs["Base Color"])
    return m
def solid(name,col,rough=.4,metal=0):
    m=bpy.data.materials.new(name);m.use_nodes=True;b=m.node_tree.nodes["Principled BSDF"];b.inputs["Base Color"].default_value=(*col,1);b.inputs["Roughness"].default_value=rough;b.inputs["Metallic"].default_value=metal;return m
def pin(o,fn):
    g=o.vertex_groups.new(name="pin")
    for v in o.data.vertices:
        w=fn(v.co,v.index)
        if w>0: g.add([v.index],w,"REPLACE")
def sim(o,grow=-.06,stiff=8,bend=.6,frames=34):
    m=o.modifiers.new("cloth","CLOTH");s=m.settings;s.quality=6;s.mass=.25;s.tension_stiffness=s.compression_stiffness=stiff;s.shear_stiffness=stiff*.6;s.bending_stiffness=bend
    s.vertex_group_mass="pin";s.pin_stiffness=1;s.shrink_min=grow;s.air_damping=2.5
    m.collision_settings.distance_min=.012;m.collision_settings.collision_quality=3;m.collision_settings.use_self_collision=False
    m.point_cache.frame_end=frames
def finish(o,mat,thick=.035,lv=1):
    o.data.materials.append(mat)
    s=o.modifiers.new("th","SOLIDIFY");s.thickness=thick;s.offset=1
    q=o.modifiers.new("ss","SUBSURF");q.levels=q.render_levels=lv
def collider():
    c,_=mesh("form",torso_rings(-1.35,-.02,0))
    c.modifiers.new("c","COLLISION");c.collision.thickness_outer=.015;c.hide_render=True
    return [c]
def bake(frames):
    S=bpy.context.scene;S.frame_start=1;S.frame_end=frames
    for f in range(1,frames+1): S.frame_set(f)
def freeze(o):
    dg=bpy.context.evaluated_depsgraph_get();me=bpy.data.meshes.new_from_object(o.evaluated_get(dg));
    o.modifiers.clear();o.data=me
    return o
# a band laid on the settled cloth: a path of points (x,z) on the front, projected
def ribbon(name,path,w,mat,targets,off=.03,back=False,thick=.03,taper=None):
    import mathutils
    dg=bpy.context.evaluated_depsgraph_get()
    pts=[]
    N=70
    def at(t):
        s=t*(len(path)-1);i=min(int(s),len(path)-2);u=s-i
        p0,p1,p2,p3=[Vector(path[max(0,min(len(path)-1,j))]) for j in (i-1,i,i+1,i+2)]
        return .5*((2*p1)+(p2-p0)*u+(2*p0-5*p1+4*p2-p3)*u*u+(3*p1-p0-3*p2+p3)*u**3)
    rows=[]
    for i in range(N):
        t=i/(N-1);p=at(t);d=(at(min(1,t+.01))-at(max(0,t-.01))).normalized();nrm=Vector((-d.y,d.x))
        ww=w*(taper(t) if taper else 1);r=[]
        for j in range(7):
            q=p+nrm*ww*(j/6-.5);best=None
            for o in targets:
                sy=3 if back else -3
                ok,loc,n,_=o.ray_cast(Vector((q.x,sy,q.y)),Vector((0,-1 if back else 1,0)))
                if ok and (best is None or (loc.y<best if not back else loc.y>best)): best=loc.y
            r.append([q.x,best,q.y])
        rows.append(r)
    flat=[y for r in rows for (_,y,_) in r if y is not None];base=sum(flat)/max(1,len(flat))
    last=base
    for r in rows:
        for c in r:
            if c[1] is None: c[1]=last
            else: last=c[1]
    # smooth so the band keeps its own stiffness
    for _ in range(5):
        for i in range(N):
            for j in range(7):
                a=rows[max(0,i-1)][j][1];b=rows[min(N-1,i+1)][j][1];rows[i][j][1]=(rows[i][j][1]*2+a+b)/4
    sg=1 if back else -1
    o,_=mesh(name,[[Vector((x,y+sg*off,z)) for x,y,z in r] for r in rows],close=False)
    o.data.materials.append(mat);s=o.modifiers.new("t","SOLIDIFY");s.thickness=thick;s.offset=0
    bv=o.modifiers.new("b","BEVEL");bv.width=.008;bv.segments=2;q=o.modifiers.new("s","SUBSURF");q.levels=q.render_levels=1
    return o
def radii(z,targets,n,off):
    rr=[]
    for k in range(n):
        t=k/n*math.tau;d=Vector((math.cos(t),math.sin(t),0));best=0
        for o in targets:
            ok,loc,_,_=o.ray_cast(Vector((d.x*3,d.y*3,z)),-d)
            if ok: best=max(best,Vector((loc.x,loc.y)).length)
        rr.append(best)
    m=sorted(rr)[n//2];rr=[r if r>0 else m for r in rr]
    for _ in range(6): rr=[max(rr[k],(rr[k-1]+2*rr[k]+rr[(k+1)%n])/4)*.55+.45*(rr[k-1]+rr[(k+1)%n])/2 for k in range(n)]
    return [r+off for r in rr]
def belt(z,h,mat,target,grow=.05,tilt=0,seed=0,n=128,rows=3):
    base=[radii(z+dz*h*.4,target[:1],n,.02) for dz in (-1,0,1)];base=[max(q) for q in zip(*base)]
    # wound round the waist: `rows` turns of cloth, each a shade off the other
    objs=[]
    for r in range(rows):
        z0=z+(r-(rows-1)/2)*h/rows*.86;hh=h/rows*1.05
        rings=[]
        for i in range(7):
            u=i/6-.5;ring=[]
            for k in range(n):
                t=k/n*math.tau;zz=z0+u*hh+tilt*math.cos(t)*(1 if r%2 else -1)*.5+.012*noise.noise(Vector((math.cos(t)*2+seed,math.sin(t)*2,r*3.1)))
                bul=math.cos(u*math.pi)*.035;rd=base[k]+bul;ring.append(Vector((rd*math.cos(t),rd*math.sin(t),zz)))
            rings.append(ring)
        o,_=mesh("belt",rings);o.data.materials.append(mat);s=o.modifiers.new("t","SOLIDIFY");s.thickness=.03;s.offset=1;q=o.modifiers.new("s","SUBSURF");q.levels=q.render_levels=1;objs.append(o)
    return objs
def knot(x,z,mat,scale=1,y=-.60,tails=((-.12,-.62),(.10,-.74))):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=32,ring_count=20,radius=.115*scale,location=(x,y,z));k=bpy.context.object;k.scale=(1.05,.72,1.15);k.data.materials.append(mat)
    for p in k.data.polygons:p.use_smooth=True
    for i,(dx,dz) in enumerate(tails):
        rows=[]
        for a in range(24):
            t=a/23;w=lerp(.07,.12,t)*scale;cx=x+dx*scale*t+.02*math.sin(t*5+i*2);cz=z+dz*scale*t;cy=y-.02-.05*math.sin(t*3.0)+i*.02
            rows.append([Vector((cx+w*(j/4-.5)*2*.9,cy+.018*math.sin(j*1.6+t*6),cz)) for j in range(5)])
        o,_=mesh("tail",rows,close=False);o.data.materials.append(mat);s=o.modifiers.new("t","SOLIDIFY");s.thickness=.025;q=o.modifiers.new("s","SUBSURF");q.levels=q.render_levels=2
def collar(h,lean,open_,mat,neck=(.37,.33,1.63),n=96,thick=.04,z0=-.03,flare=0):
    st=-math.pi/2 if open_ else math.pi/2
    rings=[]
    for i in range(12):
        u=i/11;r=[]
        for k in range(n+1):
            t=st+open_+(math.tau-2*open_)*k/n
            a=neck[0]+.02+lean*u+flare*u*u;b=neck[1]+.02+lean*u+flare*u*u;x,y=se(a,b,t,2.1);dip=.13*max(0,-math.sin(t))
            r.append(Vector((x,y,neck[2]+z0-dip+h*u*(1-.18*max(0,-math.sin(t))))))
        rings.append(r)
    o,_=mesh("collar",rings,close=False);o.data.materials.append(mat);s=o.modifiers.new("t","SOLIDIFY");s.thickness=thick;s.offset=0;q=o.modifiers.new("s","SUBSURF");q.levels=q.render_levels=2;return o
def light(ctr,k):
    S=bpy.context.scene
    def area(loc,size,e,col=(1,1,1)):
        l=bpy.data.lights.new("a","AREA");l.energy=e;l.size=size;l.color=col;o=bpy.data.objects.new("a",l);o.location=ctr+Vector(loc);o.rotation_euler=(ctr-o.location).to_track_quat("-Z","Y").to_euler();S.collection.objects.link(o)
    area((-3.6,-3.4,4.2),2.2,430,(1,.965,.92));area((4.2,2.6,2.6),2.4,360,(.86,.92,1));area((3.4,-4.2,.2),4,90);area((0,-2,-4),4,40)
def render(name,turn=-20,res=768,samples=40,ctr=Vector((0,0,.40)),span=3.75):
    S=bpy.context.scene;S.render.engine="CYCLES";S.cycles.samples=samples;S.cycles.use_denoising=True;S.cycles.max_bounces=5
    S.render.film_transparent=True;S.render.resolution_x=S.render.resolution_y=res;S.view_settings.view_transform="Standard"
    w=S.world or bpy.data.worlds.new("W");S.world=w;w.use_nodes=True;w.node_tree.nodes["Background"].inputs[0].default_value=(.92,.95,1,1);w.node_tree.nodes["Background"].inputs[1].default_value=.40
    light(ctr,1)
    cam=bpy.data.objects.new("c",bpy.data.cameras.new("c"));cam.data.lens=90;S.collection.objects.link(cam);S.camera=cam
    a=math.radians(turn);d=Vector((math.sin(a),-math.cos(a),.16)).normalized();cam.location=ctr+d*(span*90/36);cam.rotation_euler=(ctr-cam.location).to_track_quat("-Z","Y").to_euler()
    S.render.filepath=OUT+name+".png";bpy.ops.render.render(write_still=True)
def edge_pin(rows,n,which,lo=0,hi=0):
    def f(co,i):
        r=i//n
        return 1 if (r<lo or r>=rows-hi or r in which) else 0
    return f
def top(hem,sleeve,mats,grow=-.06,flare=.12,waist=None,open_front=None,ease=.05,r=(.33,.26),frames=34,smat=None,sgrow=-.10,neck=(.37,.33,1.63),arm=None):
    collider()
    R=torso_rings(hem,ease,flare,neck=neck);drop=None
    if open_front: drop=lambda p,k,i:abs(((k+.5)/112*math.tau-1.5*math.pi+math.pi)%math.tau-math.pi)<open_front and True
    if arm: drop=lambda p,k,i:abs(p.x)>.5 and (p.y/arm[1])**2+((p.z-arm[0])/arm[2])**2<1
    o,n=mesh("body",R,drop=drop)
    zs=[r_[0].z for r_ in R];nz=66
    def pf(co,i):
        k=i//n
        if k>=len(R)-8: return 1
        if arm and .8<(co.y/arm[1])**2+((co.z-arm[0])/arm[2])**2<1.5 and abs(co.x)>.5: return 1
        if waist is not None and abs(R[k][0].z-waist)<.09 and k<nz: return .9
        return 0
    pin(o,pf);sim(o,grow,frames=frames);out=[o]
    if sleeve:
        for s in (-1,1):
            q,m=mesh("sl",sleeve_rings(s,sleeve,*r));RN=60
            g=lambda co,i,m=m:1 if (i//m<14 or i//m>=RN-2) else 0
            pin(q,g);sim(q,sgrow,frames=frames);out.append(q)
    bake(frames)
    for x in out:
        freeze(x);RAW[x.name]=[v.co.copy() for v in x.data.vertices]
    for x in out:
        x.data.materials.clear();finish(x,(smat if (smat and x.name.startswith("sl")) else mats))
    bpy.context.view_layer.update()
    return out
def cuff(o,mat,rings=8,grow=1.17,n=56,ends=60,out=0):
    vs=[v.co.copy() for v in o["raw"]] if False else RAW[o.name]
    R=[vs[i*n:(i+1)*n] for i in range(ends-rings,ends)]
    res=[]
    c1=sum(R[0],Vector())/n;c2=sum(R[-1],Vector())/n;r=max((p-c2).length for p in R[-1])*grow
    r=sorted((p-c2).length for p in R[-1])[int(n*.8)]*grow;d=(c2-c1).normalized();y=Vector((0,1,0));x=y.cross(d).normalized();y=d.cross(x)
    L=(c2-c1).length+.03
    for i in range(10):
        t=i/9;c=c1+d*L*t;q=r*(1+.05*math.sin(t*math.pi))
        res.append([c+x*math.cos(k/n*math.tau)*q+y*math.sin(k/n*math.tau)*q for k in range(n)])
    c_,_=mesh("cuff",res);c_.data.materials.append(mat);s=c_.modifiers.new("t","SOLIDIFY");s.thickness=.045;s.offset=0;q=c_.modifiers.new("s","SUBSURF");q.levels=q.render_levels=1
RAW={}
def holes(o,mat,cz=.98,ry=.30,rz=.42,x0=.70):
    # the armholes' binding: a cord of cloth along the opening
    for s in (-1,1):
        pts=[]
        for k in range(64):
            t=k/64*math.tau;y,z=ry*math.cos(t),cz+rz*math.sin(t)
            ok,loc,nr,_=o.ray_cast(Vector((s*3,y*1.10,cz+(z-cz)*1.08)),Vector((-s,0,0)));pts.append(Vector((loc.x if ok and abs(loc.x)>.4 else s*x0,y*1.04,cz+(z-cz)*1.04)))
        for _ in range(8): pts=[(pts[i-1]+pts[i]*2+pts[(i+1)%64])/4 for i in range(64)]
        rows=[]
        for i in range(65):
            p=pts[i%64];d=(pts[(i+1)%64]-pts[i-1 if i<64 else -1]).normalized();u=(Vector((0,0,cz))-p);u.x=0;u=(u-d*u.dot(d)).normalized();v=d.cross(u)
            rows.append([p+u*math.cos(a)*.055+v*math.sin(a)*.04 for a in [j/12*math.tau for j in range(12)]])
        b_,_=mesh("bind",rows);b_.data.materials.append(mat)
def tunic(cl=(44,54,92),tr=(98,114,166),be=(214,66,50)):
    m,t,b=fabric("c",C(*cl)),fabric("t",C(*tr)),fabric("b",C(*be))
    o=top(-1.02,0,m,waist=-.12,flare=.24,neck=(.40,.35,1.60),arm=(.98,.30,.42),grow=-.045)
    ribbon("l1",[(-.33,1.58),(-.26,1.30),(.02,.85),(.36,.40),(.55,.02)],.17,t,o);ribbon("l2",[(.35,1.58),(.27,1.28),(.06,.95),(-.05,.80)],.17,t,o,off=.015)
    collar(.10,.03,.30,t,neck=(.40,.35,1.60))
    belt(-.12,.36,b,o,grow=.09,tilt=.03);knot(-.34,-.12,b,1.15)
    holes(o[0],t)
def highcollar(cl=(38,50,104),be=(34,34,42)):
    m,b=fabric("c",C(*cl)),fabric("b",C(*be));inn=fabric("i",C(26,34,76))
    o=top(-.98,.50,m,waist=-.12,flare=.24,r=(.35,.33));collar(.50,.05,.34,m,flare=.16,thick=.05);belt(-.12,.30,b,o,grow=.08,rows=2);knot(.32,-.12,b,1)
def jacket(cl=(240,124,34),tr=(38,50,104)):
    m,t=fabric("c",C(*cl)),fabric("t",C(*tr));z=solid("z",C(206,210,218),.3,.7)
    o=top(-.62,1.0,m,waist=None,flare=.0,grow=-.05,ease=.06,r=(.34,.27),sgrow=-.12);collar(.30,.02,.20,t,flare=.05,thick=.06)
    ribbon("zip",[(0,1.44),(0,.8),(0,0),(0,-.60)],.075,t,o,off=.02);ribbon("zz",[(0,1.44),(0,.8),(0,0),(0,-.60)],.028,z,o,off=.042,thick=.015)
    belt(-.58,.20,t,o,rows=1)
    for q in o[1:]: cuff(q,t)
    ribbon("y1",[(-.97,1.05),(-.5,.98),(-.06,.95)],.085,t,o,off=.016);ribbon("y2",[(.97,1.05),(.5,.98),(.06,.95)],.085,t,o,off=.016)
def band(o,s,mat,n=112,w=.19):
    # the haori's long collar, sewn on the edge of the open front
    vs=RAW[o.name];R=len(vs)//n
    ks=[k for k in range(n) if abs(((k+.5)/n*math.tau-1.5*math.pi+math.pi)%math.tau-math.pi)>=.50]
    side=[k for k in ks if (vs[k].x>0)==(s>0) and vs[k].y<0];k0=min(side,key=lambda k:abs(vs[k].x))
    e=[vs[i*n+k0].copy() for i in range(R)]
    for _ in range(10): e=[(e[max(0,i-1)]+e[i]*2+e[min(R-1,i+1)])/4 for i in range(R)]
    rows=[[Vector((p.x+s*w*(j/6-.55),p.y-.045-.02*math.sin(j/6*math.pi)-.03*(j/6-.5),p.z)) for j in range(7)] for p in e]
    b,_=mesh("band",rows,close=False);b.data.materials.append(mat);q=b.modifiers.new("t","SOLIDIFY");q.thickness=.05;q.offset=0;v=b.modifiers.new("b","BEVEL");v.width=.012;v.segments=2;q=b.modifiers.new("s","SUBSURF");q.levels=q.render_levels=1
def haori(cl=(166,208,226),tr=(244,240,230),un=(44,48,66)):
    u=fabric("u",C(*un));m,t=fabric("c",C(*cl)),fabric("t",C(*tr))
    i,n=mesh("under",torso_rings(-.80,.0,0,neck=(.36,.32,1.62)));finish(i,u,.02)
    f=.50
    o=top(-1.12,.78,m,waist=None,flare=.22,open_front=f,ease=.10,r=(.40,.50),grow=-.05,neck=(.40,.36,1.62),sgrow=-.05)
    for s in (-1,1): band(o[0],s,t)
    c=solid("cord",C(244,240,230),.6);ribbon("cord",[(-.22,.42),(-.10,.33),(0,.32),(.10,.33),(.22,.42)],.035,c,o+[i],off=.12,thick=.04)
    bpy.ops.mesh.primitive_uv_sphere_add(radius=.055,location=(0,-.66,.31));bpy.context.object.data.materials.append(c)
def gi(cl=(226,221,209),be=(40,38,44)):
    m,b=fabric("c",C(*cl)),fabric("b",C(*be));t=fabric("t",C(238,234,224))
    o=top(-1.0,.66,m,waist=-.12,flare=.22,r=(.38,.40),ease=.07,neck=(.40,.35,1.60))
    ribbon("l2",[(.35,1.58),(.27,1.28),(.06,.92),(-.02,.78)],.20,t,o,off=.015,thick=.05);ribbon("l1",[(-.33,1.58),(-.27,1.30),(0,.82),(.34,.36),(.52,-.02)],.20,t,o,thick=.05);collar(.11,.03,.30,t,neck=(.40,.35,1.60),thick=.06)
    belt(-.12,.26,b,o,grow=.10,rows=2,tilt=.02);knot(0,-.12,b,1.1,y=-.64,tails=((-.26,-.60),(.26,-.66)))
def turtle(cl=(134,72,140)):
    m=fabric("c",C(*cl));o=top(-.74,1.0,m,waist=None,flare=.02,grow=-.10,ease=.03,r=(.32,.24),sgrow=-.13);collar(.34,-.01,0,m,thick=.07,flare=.02)
ALL=dict(tunic=tunic,highcollar=highcollar,jacket=jacket,haori=haori,gi=gi,turtle=turtle)
if __name__=="__main__":
    import os,time;os.makedirs(OUT,exist_ok=True)
    res,smp=int(sys.argv[2]),int(sys.argv[3])
    for n in sys.argv[1].split(","):
        t=time.time();clear();ALL[n]();t1=time.time();render(n,res=res,samples=smp,**({'ctr':Vector((0,0,.22)),'span':4.15} if n=='haori' else {}));print("OK",n,round(t1-t,1),round(time.time()-t1,1),flush=True)
