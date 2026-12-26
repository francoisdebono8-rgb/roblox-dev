# The simulated cloth of V4 (tools/design/v4/wear.py) made light for the game: Client/ClothData1..n, in Shared/OutfitMeshes' own
# contract (a piece per body part and colour slot, round the part's centre at the standard R15 size). A proposal for the ANIMATEUR.
import sys;sys.argv=sys.argv[:1]
sys.path.insert(0,"/tmp/dz/v5")
from hero import *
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
REF=dict(UpperTorso=(0,1.0,0),LowerTorso=(0,0,0),RightUpperArm=(1.5,1.2155,0),LeftUpperArm=(-1.5,1.2155,0),RightLowerArm=(1.5,.105,0),LeftLowerArm=(-1.5,.105,0))
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components
def outer(v,F,k):
    """a cloth with a thickness -> its outer sheet alone (the game shows both sides of it): the sheets meet only at the hems, on a sharp turn"""
    F=np.array(F);n=np.cross(v[F[:,2]]-v[F[:,0]],v[F[:,3]]-v[F[:,1]]);n/=np.linalg.norm(n,axis=1)[:,None]+1e-12
    e=np.sort(np.stack([F,np.roll(F,-1,1)],2).reshape(-1,2),1);id_=np.repeat(np.arange(len(F)),4);o=np.lexsort((e[:,1],e[:,0]));e=e[o];id_=id_[o];m=(e[1:]==e[:-1]).all(1);a,b=id_[:-1][m],id_[1:][m]
    ok=(n[a]*n[b]).sum(1)>math.cos(math.radians(33));C=connected_components(coo_matrix((np.ones(ok.sum()),(a[ok],b[ok])),shape=(len(F),)*2),directed=False)[1]
    c=v[F].mean(1);ax=np.array([v[:,0].mean() if k.startswith("sl") else 0,0,0]);d=c-ax;d[:,2]=0;w=np.array([.30,.55,0]) if not k.startswith("sl") else np.array([1,1,0]);s=np.sign((n*d*w).sum(1))
    big=[q for q,z in enumerate(np.bincount(C)) if z>len(F)*.02];keep=[q for q in big if s[C==q].mean()>0]
    print("   ",k,len(F),[(int((C==q).sum()),round(float(s[C==q].mean()),2)) for q in big]);return F[np.isin(C,keep)] if len(big)>1 else F
def clear(w,k):
    """the avatars are boxes: what the cloth leaves of a corner outside is brought over it, each layer keeping its place"""
    w=w.copy();arm=k.startswith("sl") or k[:-1] in("cuff","band") and k[-1] in "LR";cx=1.5*np.sign(w[:,0].mean()) if arm else 0;h=np.array([.5,.5]) if arm else np.array([1.0,.5]);r=.10
    p=np.c_[w[:,0]-cx,w[:,1]];q=np.abs(p)-(h-r);o=np.maximum(q,0);L=np.linalg.norm(o,axis=1);d=L+np.minimum(q.max(1),0)-r
    g=np.where((q>0).all(1)[:,None],o/(L[:,None]+1e-9),np.where((q[:,0]>q[:,1])[:,None],[1.,0.],[0.,1.]))*np.sign(p)
    nd=np.where(d<.14,.03+(np.clip(d,-.22,.14)+.22)*(.11/.36),d);fade=np.clip((1.88-w[:,2])/.07,0,1)
    w[:,:2]+=g*((nd-d)*fade)[:,None]
    if arm:                                   # the lower half goes into the upper one at the elbow
        t=1.0;w[:,0]=cx+(w[:,0]-cx)*t;w[:,1]*=t
    return w
OUT=[]
for g,model in MODEL.items():
    wipe();obs=[]
    for p in gar(g):
        k=p["name"].split(".")[0];q=KEEP.get(k) or KEEP[k[:-1]] ;v=np.array(p["v"])
        fs=[list(map(int,f)) for f in p["f"]];w=np.c_[v[:,0],-v[:,1],v[:,2]]
        if k in("body","under","slL","slR","collar"): fs=outer(w,fs,k).tolist()
        if k!='collar': w=clear(w,k)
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
        for z in ((.62,) if o["k"].startswith(("sl","cuff","band")) and o["k"][-1] in "LR" else () if o["k"]=="collar" else (.2,)):
            bmesh.ops.bisect_plane(bm,geom=bm.verts[:]+bm.edges[:]+bm.faces[:],plane_co=(0,0,z),plane_no=(0,0,1))
        bmesh.ops.triangulate(bm,faces=bm.faces[:]);bm.to_mesh(me);bm.free()
    for o in obs: bpy.data.objects.remove(o)
    S=bpy.context.scene;S.render.engine="CYCLES";S.cycles.samples=48;S.world=S.world or bpy.data.worlds.new("W");S.world.light_settings.distance=.55
    bpy.ops.object.select_all(action="DESELECT")
    for o in new: o.select_set(True)
    bpy.context.view_layer.objects.active=new[0]
    bpy.ops.object.bake(type="AO",target="VERTEX_COLORS")
    P={};tot=0
    for o in new:
        me=o.data;me.calc_loop_triangles();v=np.array([q.co[:] for q in me.vertices]);v=np.c_[v[:,0],v[:,2],-v[:,1]]
        c=np.array([d.color[0] for d in me.color_attributes["ao"].data]);t=np.array([l.vertices[:] for l in me.loop_triangles])
        k=o["k"];cy=v[t].mean(1)
        if k.startswith("sl") or k[:-1] in("cuff","band") and k[-1] in "LR":
            s="Right" if v[:,0].mean()>0 else "Left";sp=[(s+"UpperArm",cy[:,1]>=.62),(s+"LowerArm",cy[:,1]<.62)]
        elif k in("collar",): sp=[("UpperTorso",cy[:,1]>-9)]
        else: sp=[("UpperTorso",cy[:,1]>=.2),("LowerTorso",cy[:,1]<.2)]
        for on,m in sp:
            if m.sum()<6: continue
            P.setdefault((on,o["slot"]),[]).append((v,t[m],c))
    for (on,sl),L in P.items():
        V=[];T=[];C=[];b=0
        for v,t,c in L: V.append(v);T.append(t+b);C.append(c);b+=len(v)
        V=np.concatenate(V)-np.array(REF[on]);T=np.concatenate(T);C=np.concatenate(C)
        u=np.unique(T);mp=np.full(len(V),-1);mp[u]=range(len(u));V,C,T=V[u],C[u],mp[T]
        lo,hi=V.min(0),V.max(0);o_=(lo+hi)/2;h=np.maximum((hi-lo)/2,1e-3)
        col=np.clip(255*(.42+.58*np.clip(C,0,1)**.9),0,255).round().astype(np.uint8);q=np.clip(np.round(((V-o_)/h+1)/2*65535),0,65535).astype("<u2")
        d=base64.b64encode(q.tobytes()+np.repeat(col[:,None],3,1).tobytes()+T.astype("<u2").tobytes()).decode()
        OUT.append('{"%s","%s","%s",{name="%s_%s_5",mat="Fabric",both=true,o={%.4f,%.4f,%.4f},h={%.4f,%.4f,%.4f},n=%d,m=%d,\n\t\td="%s"}}'%(model,on,sl,on,sl,*o_,*h,len(V),len(T),d));tot+=len(T)
    print(model,tot,len(P),flush=True)
D="/home/claude/roblox-dev/games/ninja-duel/src/Client/"
for f in glob.glob(D+"ClothData*.luau"): os.remove(f)
M=[[]];n=0
for s in OUT:
    if n+len(s)>170000: M.append([]);n=0
    M[-1].append(s);n+=len(s)
for i,q in enumerate(M): open(D+f"ClothData{i+1}.luau","w").write("-- Generated by tools/design/atelier_v5/cloth5.py (DESIGN, V5). Do not edit: re-run the script.\n-- {model, body part, colour slot, piece}: the cloth simulated for the validated pictures, made light (a proposal, Client/Cloth).\nreturn {\n"+"".join("\t"+s+",\n" for s in q)+"}\n")
print(len(M),sum(map(len,OUT))//1000,"k")
