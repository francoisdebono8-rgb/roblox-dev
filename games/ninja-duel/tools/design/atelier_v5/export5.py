# The workshop's pieces -> Client/AtelierData1..n.luau (Client/MeshKit's packing). The very meshes of the picture.
import sys,base64,os,glob;sys.argv=sys.argv[:1]
from scene5 import *
D=set5=None
OUT=[]
def rgb(m):
    if "rgb" in m: return tuple(m["rgb"])
    return m.get("c",(200,200,200))
TEX={}
SMOOTH={"Posts","Stones","Coping","Pots","Leaves","Threads","Spools","Stock","Tape","Pan","Linen","Roll","Core","Rod","Rail","Knobs","Hanger","Hook"}
def grab(names):
    dg=bpy.context.evaluated_depsgraph_get();G={}
    for o in bpy.data.objects:
        n=PIECE.get(o.name)
        if o.type!="MESH" or n is None or (names and n not in names): continue
        e=o.evaluated_get(dg);me=e.to_mesh();me.calc_loop_triangles();W=o.matrix_world
        v=np.array([(W@q.co)[:] for q in me.vertices]);t=np.array([l.vertices[:] for l in me.loop_triangles]);mats=[q.material for q in o.material_slots]
        c=np.array([mats[l.material_index].get("c") or (200,200,200) for l in me.loop_triangles],float) if mats else None
        G.setdefault(n,[]).append((v,t,c));e.to_mesh_clear()
    return G
def pack(name,L,mat="SmoothPlastic",origin=None):
    V=[];T=[];C=[];b=0
    for v,t,c in L:
        # a vertex takes its own triangle's colour (one material an object)
        vc=np.zeros((len(v),3));vc[t.reshape(-1)]=np.repeat(c,3,axis=0);V.append(v);T.append(t+b);C.append(vc);b+=len(v)
    V=np.concatenate(V);T=np.concatenate(T);C=np.concatenate(C)
    V=np.c_[V[:,0],V[:,2]-FLOOR,-V[:,1]]
    if name in TEX: C[:]=np.clip(C/np.maximum(C.mean(0),1)*236,0,255)     # the surface of the village's kit gives the colour
    if name in SMOOTH:
        u,inv=np.unique(np.c_[V.round(4),C.round()],axis=0,return_inverse=True);T=inv.reshape(-1)[T];V,C=u[:,:3],u[:,3:]
    T=T[(T[:,0]!=T[:,1])&(T[:,1]!=T[:,2])&(T[:,0]!=T[:,2])]
    lo,hi=V.min(0),V.max(0);o=(lo+hi)/2;h=np.maximum((hi-lo)/2,1e-3)
    if len(T)>19000 or len(V)>60000: raise SystemExit((name,len(V),len(T)))
    q=np.clip(np.round(((V-o)/h+1)/2*65535),0,65535).astype("<u2");d=q.tobytes()+np.clip(C.round(),0,255).astype(np.uint8).tobytes()+T.astype("<u2").tobytes()
    more="" if name in SMOOTH else "flat=true,"
    if name in TEX: more+='tex="%s",axis="%s",tile=%g,'%TEX[name]
    if name=="Linen": more+='axis="y",tile=%.4f,'%(h[1]*2)
    return '{name="%s",mat="%s",%so={%.4f,%.4f,%.4f},h={%.4f,%.4f,%.4f},n=%d,m=%d,\n\t\td="%s"}'%(name,"Neon" if name=="Glow" else "Wood" if name in TEX and "bois" in TEX[name][0] else mat,more,*o,*h,len(V),len(T),base64.b64encode(d).decode()),len(V),len(T)
def add(model,names=None):
    for n,L in grab(names).items():
        s,v,t=pack(n,L);OUT.append((model,s));print(model,n,v,t,len(s)//1000,"k")
def only(fn):
    wipe();PIECE.clear();fn();bpy.context.view_layer.update()
# the colour given to a material, kept on it
import hero,room as RM,pose
_M=M_
def keep(f):
    def g(name,c,*a,**k):
        m=f(name,c,*a,**k)
        if isinstance(m,bpy.types.Material) and hasattr(c,"__len__") and len(c)==3 and max(c)>1: m["c"]=[float(q) for q in c]
        return m
    return g
import set5 as S5
for mod in (S5,RM):
    mod.M_=keep(mod.M_);mod.wood=keep(mod.wood)
    pl=mod.plaster
S5.plaster=lambda c:(lambda m:(m.__setitem__("c",[float(q) for q in c]),m)[1])(RM.plaster(c))
def room_():
    S5.shell5();S5.gate5();S5.lintel();S5.yard();z=S5.chest();S5.spools(z);S5.tape((GX1+.02,-4.45,2.5));S5.lamp((7.7,-3.6,FLOOR),.8);S5.dais(4.18)
    for o in bpy.data.objects:
        if PIECE.get(o.name)=="Dais": o.location.y=-2.95
    for o in bpy.data.objects:
        for m in getattr(o,"material_slots",[]):
            if m.material and m.material.name.startswith("glow"): m.material["c"]=[255,216,150]
# --- the room itself: the faces the fixed lens can see, plain (their detail is in the picture put back on them)
A5,EYE,PITCH,FOV=2458/1214,(0,15.6,1.52),-1.0,31.5
import set5,bmesh
_bx=S5.bx_
S5.bx_=lambda a,b,m,bev=.04,name="b":_bx(a,b,m,0,name)
RM.bx_=S5.bx_
def fr(p): return S5.proj(p,A5,(EYE,PITCH,FOV))
only(room_)
bpy.context.view_layer.update();LR={"L":[[],[]],"R":[[],[]]};E=Vector(EYE)
for o in bpy.data.objects:
    if o.type!="MESH" or o.name not in PIECE: continue
    dg=bpy.context.evaluated_depsgraph_get();e=o.evaluated_get(dg);bm=bmesh.new();bm.from_mesh(e.to_mesh());bm.transform(o.matrix_world)
    # (a picture is laid along a face in a straight line: what runs away from the lens is cut short)
    ys=[v.co.y for v in bm.verts];st=1.0 if PIECE[o.name]=="Floor" else .30 if PIECE[o.name] in("Stock","Chest","ChestTop","Fold") else .5;y=min(ys)+st
    while y<max(ys)-.05: bmesh.ops.bisect_plane(bm,geom=bm.verts[:]+bm.edges[:]+bm.faces[:],plane_co=(0,y,0),plane_no=(0,1,0));y+=st
    if min(v.co.x for v in bm.verts)<0<max(v.co.x for v in bm.verts): bmesh.ops.bisect_plane(bm,geom=bm.verts[:]+bm.edges[:]+bm.faces[:],plane_co=(0,0,0),plane_no=(1,0,0))
    bmesh.ops.triangulate(bm,faces=bm.faces[:]);bm.verts.ensure_lookup_table()
    for f in bm.faces:
        c=f.calc_center_median()
        if f.calc_area()<1e-6 or f.normal.dot(E-c)<=1e-4 or c.y>12: continue
        q=[fr(v.co) for v in f.verts];xs=[p[0] for p in q];yy=[p[1] for p in q]
        if max(xs)<-.02 or min(xs)>1.02 or max(yy)<-.02 or min(yy)>1.02: continue
        k="L" if max(xs)<=.544 else "R"
        if k=="R" and min(xs)<.456: print("wide",PIECE[o.name],min(xs),max(xs))
        V,T=LR[k];b=len(V);V+=[v.co[:] for v in f.verts];T.append((b,b+1,b+2))
    bm.free()
SMOOTH.add("RoomL");SMOOTH.add("RoomR")
for k in "LR":
    V,T=LR[k];V=np.array(V);T=np.array(T);s_,nv,nt=pack("Room"+k,[(V,T,np.full((len(T),3),255.))])
    x0,x1=(0,.545) if k=="L" else (.455,1)
    s_=s_.replace('mat="SmoothPlastic",','mat="SmoothPlastic",flat=true,pic="room_%s",from={0,%.4f,%.4f,%g,%g,%.5f,%g,%g},'%(k,EYE[2]-FLOOR,-EYE[1],PITCH,FOV,A5,x0,x1),1)
    OUT.append(("AtRoom",s_));print("Room"+k,nv,nt,len(s_)//1000,"k")
S5.bx_=_bx;RM.bx_=_bx
only(lambda:S5.rod(5,-5,0,FLOOR,.10));add("AtRod")
only(lambda:S5.pan(1,1,.5,-.5,0,FLOOR,1.42,(255,255,255)));add("AtPan")
def lin_():
    S5.M_=keep(_M)
    before=set(bpy.data.objects)
    nu,nv=14,18;w,h=2.436,3.444;v=[]
    for b in range(nv+1):
        t=b/nv
        for a in range(nu+1): s=a/nu;v.append(((.5-s)*w,.05*(.2+t)*math.sin(s*math.tau*1.1)+.03*t,FLOOR+.08-t*h))
    with S5.part("Linen"): S5.ob("lin",v,[(b*(nu+1)+a,b*(nu+1)+a+1,(b+1)*(nu+1)+a+1,(b+1)*(nu+1)+a) for b in range(nv) for a in range(nu)],S5.M_("lin",(255,255,255)),True)
    o=list(set(bpy.data.objects)-before)[0];q=o.modifiers.new("t","SOLIDIFY");q.thickness=.03
only(lin_);add("AtLinen")
only(lambda:S5.roll_cut(0,0,FLOOR,(255,255,255)));add("AtRoll")
from thumbs import hanger
import thumbs as TH
def hang_():
    TH.M_=keep(_M);b=set(bpy.data.objects);hanger()
    for o in set(bpy.data.objects)-b: PIECE[o.name]="Hook" if o.name.startswith("hk") else "Hanger"
def shelf_():
    with S5.part("Shelf"): S5.bx_((.5,-.35,FLOOR-.14),(-.5,.35,FLOOR),S5.wood("shelf",(150,104,66),.8,.45,"X"),.02)
only(hang_);add("AtHanger");only(shelf_);add("AtShelf")
OD=sys.path and "/home/claude/roblox-dev/games/ninja-duel/src/Client/"
for f in glob.glob(OD+"AtelierData*.luau"): os.remove(f)
mods=[[]];size=0
for m,s in OUT:
    if size+len(s)>170000 and mods[-1]: mods.append([]);size=0
    mods[-1].append((m,s));size+=len(s)
for i,q in enumerate(mods):
    open(OD+"AtelierData%d.luau"%(i+1),"w").write("-- Generated by tools/design/atelier_v5/export5.py (DESIGN, V5). Do not edit: re-run the script.\n-- {model, piece} pairs of the tailor's workshop: the meshes of the Blender picture itself (Client/MeshKit's packing).\nreturn {\n"+"".join('\t{"%s",%s},\n'%(m,s) for m,s in q)+"}\n");print(i+1,sum(len(s) for _,s in q)//1000,"k")
