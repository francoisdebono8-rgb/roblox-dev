# Les hauts recousus (coudre.py) allégés pour le jeu : Client/ClothData1..n, une pièce par partie du corps et par couleur,
# autour du centre de la partie, à la taille du corps unique (Shared/OutfitMeshes.Ref = Server/World.RIG). 27/12, DESIGN.
#   python3 alleger.py            -> /tmp/cz/cloth_rig.json (pour le banc)
#   python3 alleger.py --poser    -> src/Client/ClothData1..n
# Ce qui change de atelier_v5/cloth5.py : le corps, et la taille. Le buste et les hanches se recouvrent (LAP) : quand il se
# penche, le trou qui s'ouvrait dans le dos montre le tissu des hanches, plus la peau.
import sys;POSER="--poser" in sys.argv;sys.argv=sys.argv[:1]
import bpy,math,pickle,json,numpy as np
from mathutils import Vector
def lap(g): return .16 if g in('tunic','highcollar','gi') else .22      # under the belt ; with no belt, a fold of cloth
def wipe():
    for c in (bpy.data.objects,bpy.data.meshes,bpy.data.materials):
        for o in list(c): c.remove(o)
def gar(n): return pickle.load(open("/tmp/cz/g/"+n+".pkl","rb"))
WAIST,ELBOW,AX,OPEN=.65,.55,1.45,1.15
CUT=ELBOW-.012      # a hair under the elbow : OutfitDress.skinChain only bends a sleeve whose upper half goes past it   # OPEN : OutfitDress.BLOCKY_OPEN ouvre les manches d'autant, rendu ici
import base64,glob,os,bmesh
MODEL={"tunic":"Tunic","highcollar":"HighCollar","jacket":"TrackJacket","haori":"Haori","gi":"Gi","turtle":"Turtleneck"}
def slot(g,n):
    n=n.split(".")[0]
    if n in("belt","tail","Sphere"): return "Belt"
    if n=="under": return "Under"
    if g=="highcollar" and n=="collar": return "Collar"
    if g=="jacket" and n in("collar","zip","hem","cuffL","cuffR","bandL","bandR","yk","yk2","zz"): return "Trim"
    if g=="haori" and n in("band","cord"): return "Trim"
    if g=="tunic" and n in("l1","l2"): return "Trim"
    return "Cloth"
KEEP=dict(body=2600,under=1300,sl=1100,collar=900,belt=300,tail=180,Sphere=90,l1=260,l2=200,zip=130,zz=90,hem=420,cuff=260,band=220,yk=170,yk2=170,cord=200)
REF=dict(UpperTorso=(0,1.15,0),LowerTorso=(0,0,0),RightUpperArm=(AX,1.10,0),LeftUpperArm=(-AX,1.10,0),RightLowerArm=(AX,.10,0),LeftLowerArm=(-AX,.10,0))
def clear(w,k,low=.03):
    """the avatars are boxes: what the cloth leaves of a corner outside is brought over it, each layer keeping its place"""
    w=w.copy();arm=k.startswith("sl") or k[:-1] in("cuff","band") and k[-1] in "LR";cx=AX*np.sign(w[:,0].mean()) if arm else 0;h=np.array([.4,.4]) if arm else np.array([1.0,.5]);r=.07
    p=np.c_[w[:,0]-cx,w[:,1]];q=np.abs(p)-(h-r);o=np.maximum(q,0);L=np.linalg.norm(o,axis=1);d=L+np.minimum(q.max(1),0)-r
    g=np.where((q>0).all(1)[:,None],o/(L[:,None]+1e-9),np.where((q[:,0]>q[:,1])[:,None],[1.,0.],[0.,1.]))*np.sign(p)
    nd=np.where(d<.14,low+(np.clip(d,-.22,.14)+.22)*((.14-low)/.36),d);fade=np.clip(((1.70 if arm else 1.90)-w[:,2])/.05,0,1)
    w[:,:2]+=g*((nd-d)*fade)[:,None]
    if arm:                                   # room at the elbow, most of all behind it: bent, the cloth folds in and the arm's corner came out
        b=np.exp(-((w[:,2]-ELBOW)/.24)**2);w[:,:2]+=g*(b*(.04+.045*np.clip(g[:,1],0,1)))[:,None]
    return w
OUT=[];JS=[]
for g,model in MODEL.items():
    wipe();obs=[]
    for p in gar(g):
        k=p["name"].split(".")[0];q=KEEP.get(k) or KEEP[k[:-1]] ;v=np.array(p["v"])
        fs=[list(map(int,f)) for f in p["f"]];w=np.c_[v[:,0],-v[:,1],v[:,2]]
        if k!='collar': w=clear(w,k,{'under':.015,'body':.075 if g=='haori' else .035}.get(k,.03))
        if k=="belt": q_=np.maximum(np.abs(w[:,:2])-[.95,.45],0);w[:,:2]+=np.sign(w[:,:2])*q_/(np.linalg.norm(q_,axis=1)[:,None]+1e-9)*.035      # proud of the cloth that slides under it
        nf=np.array([np.cross(w[f[1]]-w[f[0]],w[f[2]]-w[f[0]]) for f in fs]);cf=np.array([w[f].mean(0) for f in fs]);arm_=k.startswith("sl");cx_=AX*np.sign(w[:,0].mean()) if arm_ else 0
        if k in("body","under","slL","slR","collar") and (nf*(cf-np.c_[np.full(len(cf),cx_),0*cf[:,1],np.minimum(cf[:,2],1.2)])).sum()<0: fs=[f[::-1] for f in fs]      # it looks outward : its shade is baked on that side
        # (the pickles are x, depth, up; the front is -depth)
        me=bpy.data.meshes.new(k);me.from_pydata(w.tolist(),[],fs);me.update();o=bpy.data.objects.new(k,me);bpy.context.scene.collection.objects.link(o)
        me.polygons.foreach_set("use_smooth",[True]*len(me.polygons))
        n=len(me.polygons)*2 if len(me.polygons[0].vertices)==4 else len(me.polygons)
        w=o.modifiers.new("w","WELD");w.merge_threshold=1e-4;m=o.modifiers.new("d","DECIMATE")
        if k in("body","under","slL","slR"): m.decimate_type="UNSUBDIV";m.iterations=max(1,round(math.log2(n/q)))      # the cloth's own grid, thinner: no sliver
        else: m.ratio=min(1,q/n);m.use_collapse_triangulate=True
        o["slot"]=slot(g,p["name"]);o["k"]=k;obs.append(o)
    dg=bpy.context.evaluated_depsgraph_get();new=[]
    for o in obs:
        me=bpy.data.meshes.new_from_object(o.evaluated_get(dg));r=bpy.data.objects.new(o.name+"_l",me);bpy.context.scene.collection.objects.link(r);r["slot"]=o["slot"];r["k"]=o["k"];me.color_attributes.new("ao","FLOAT_COLOR","POINT");me.materials.clear();me.materials.append(bpy.data.materials.new("m"));new.append(r)
        # cut where one part of the body hands over to the next (they are not scaled alike)
        bm=bmesh.new();bm.from_mesh(me)
        if o['k'] not in('body','under','slL','slR'): bmesh.ops.recalc_face_normals(bm,faces=bm.faces[:])      # the lapels, the belt : a closed band looks outward (their shade was baked inside : dirty grey in the game)
        arm=o['k'].startswith(('sl','cuff','band')) and o['k'][-1] in 'LR'
        for z in ((ELBOW-.11,CUT,ELBOW+.11) if arm else () if o['k']=='collar' else (WAIST-(.02 if o['k']=='under' else lap(g)),WAIST+.30)):
            bmesh.ops.bisect_plane(bm,geom=bm.verts[:]+bm.edges[:]+bm.faces[:],plane_co=(0,0,z),plane_no=(0,0,1))
        bmesh.ops.triangulate(bm,faces=bm.faces[:]);bm.to_mesh(me);bm.free()
    for o in obs: bpy.data.objects.remove(o)
    S=bpy.context.scene;S.render.engine="CYCLES";S.cycles.samples=48;S.world=S.world or bpy.data.worlds.new("W");S.world.light_settings.distance=.55
    isarm=lambda o:o["k"].startswith(("sl","cuff","band")) and o["k"][-1] in "LR"
    for side in(True,False):                  # the arm that hangs does not darken the flank : it will be raised
        L=[o for o in new if isarm(o)==side]
        if not L: continue
        bpy.ops.object.select_all(action="DESELECT")
        for o in new: o.hide_render=isarm(o)!=side
        for o in L: o.select_set(True)
        bpy.context.view_layer.objects.active=L[0];bpy.ops.object.bake(type="AO",target="VERTEX_COLORS")
    P={};tot=0
    for o in new:
        me=o.data;me.calc_loop_triangles();v=np.array([q.co[:] for q in me.vertices]);v=np.c_[v[:,0],v[:,2],-v[:,1]]
        c=np.array([d.color[0] for d in me.color_attributes["ao"].data]);t=np.array([l.vertices[:] for l in me.loop_triangles])
        k=o["k"];cy=v[t].mean(1)
        if k.startswith("sl") or k[:-1] in("cuff","band") and k[-1] in "LR":
            s="Right" if v[:,0].mean()>0 else "Left";sp=[(s+"UpperArm",cy[:,1]>=CUT),(s+"LowerArm",cy[:,1]<CUT)]
        elif k in("collar",): sp=[("UpperTorso",cy[:,1]>-9)]
        elif k in('belt','tail','Sphere'): sp=[('LowerTorso',cy[:,1]>-9)]
        else: sp=[('UpperTorso',cy[:,1]>=WAIST-(.02 if k=='under' else lap(g))),('LowerTorso',cy[:,1]<=WAIST+.30)]
        for on,m in sp:
            if m.sum()<6: continue
            q=v.copy()
            if on=="UpperTorso" and k in("body","under"):                  # its lower edge goes in under the belt
                u=np.clip((WAIST+.02-v[:,1])/.12,0,1)*(.03 if lap(g)<.2 else 0);q[:,0]-=np.sign(q[:,0])*np.clip(np.abs(q[:,0])-1.0,0,u);q[:,2]-=np.sign(q[:,2])*np.clip(np.abs(q[:,2])-.5,0,u)
            if on=="LowerTorso" and k not in("belt","tail","Sphere"):      # under the chest's cloth : close to the body
                u=np.clip((v[:,1]-(WAIST-lap(g)-.02))/.10,0,1);u=u*u*(3-2*u);d=.012 if k=="under" else .02 if g=="haori" else .045
                lx=np.abs(q[:,0])>1.0;q[:,0]-=np.sign(q[:,0])*u*np.clip(np.abs(q[:,0])-1.0,0,d);q[:,2]-=np.sign(q[:,2])*u*np.clip(np.abs(q[:,2])-.5,0,d)
            P.setdefault((on,o["slot"]),[]).append((q,t[m],c))
    for (on,sl),L in P.items():
        V=[];T=[];C=[];b=0
        for v,t,c in L: V.append(v);T.append(t+b);C.append(c);b+=len(v)
        V=np.concatenate(V)-np.array(REF[on]);V=V/np.array([OPEN,1,OPEN]) if 'Arm' in on else V;T=np.concatenate(T);C=np.concatenate(C)
        u=np.unique(T);mp=np.full(len(V),-1);mp[u]=range(len(u));V,C,T=V[u],C[u],mp[T]
        lo,hi=V.min(0),V.max(0);o_=(lo+hi)/2;h=np.maximum((hi-lo)/2,1e-3)
        col=np.clip(255*(.42+.58*np.clip(C,0,1)**.9),0,255).round().astype(np.uint8);q=np.clip(np.round(((V-o_)/h+1)/2*65535),0,65535).astype("<u2")
        d=base64.b64encode(q.tobytes()+np.repeat(col[:,None],3,1).tobytes()+T.astype("<u2").tobytes()).decode()
        JS.append(dict(model=model,on=on,slot=sl,o=list(map(float,o_)),h=list(map(float,h)),n=len(V),m=len(T),d=d))
        OUT.append('{"%s","%s","%s",{name="%s_%s_5",mat="Fabric",both=true,o={%.4f,%.4f,%.4f},h={%.4f,%.4f,%.4f},n=%d,m=%d,\n\t\td="%s"}}'%(model,on,sl,on,sl,*o_,*h,len(V),len(T),d));tot+=len(T)
    print(model,tot,len(P),flush=True)
json.dump(JS,open("/tmp/cz/cloth_rig.json","w"))
if not POSER: sys.exit()
D="/home/claude/roblox-dev/games/ninja-duel/src/Client/"
for f in glob.glob(D+"ClothData*.luau"): os.remove(f)
M=[[]];n=0
for s in OUT:
    if n+len(s)>170000: M.append([]);n=0
    M[-1].append(s);n+=len(s)
for i,q in enumerate(M): open(D+f"ClothData{i+1}.luau","w").write("-- Generated by tools/design/tenues/alleger.py (DESIGN, 27/12). Do not edit: re-run the script.\n-- {model, body part, colour slot, piece}: the cloth simulated on the one body (Server/World.RIG), made light (a proposal, Client/Cloth).\nreturn {\n"+"".join("\t"+s+",\n" for s in q)+"}\n")
print(len(M),sum(map(len,OUT))//1000,"k")
