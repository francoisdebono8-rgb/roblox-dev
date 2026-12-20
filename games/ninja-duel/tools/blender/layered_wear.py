# (20/12, DEC-061, TENUE-001) Layered clothing for Roblox, made from Roblox's
# own Combined-Template.blend (R15 armature + the shared body cage, from
# create.roblox.com "Project files", prod.docsiteassets.roblox.com).
#
# A garment is ONE shell, cut from the template's inner cage (subdivided,
# shrink-wrapped back on it, lifted a little), skinned to the R15 armature
# with automatic weights, flat colours from a small swatch texture. Its cages:
#   <Name>_InnerCage  the template's inner cage, untouched (Roblox: keep it)
#   <Name>_OuterCage  the template's outer cage, pushed out just where the
#                     garment is, so the whole garment is inside it
# Exported as FBX the way Roblox's "Export" page asks (Path Mode Copy, embed
# textures, selected objects, FBX Unit Scale, no leaf bones, no animation).
#
# Run in background Blender:
#   blender -b Combined-Template.blend --python layered_wear.py -- <out dir> [jacket|pants|all]
# or import it and call build(name, out).
import bpy, bmesh, math, os, sys, json
from mathutils import Vector
from mathutils.bvhtree import BVHTree

def srgb(c): return tuple(x/255 for x in c)

# The swatch texture: 4x4 cells of flat colour; a face's UVs all sit at the
# centre of its cell, so it is drawn in exactly that colour.
SW=4

GARMENTS={
	# SetSeriesHero's jacket (Catalog: SeriesJacketCloth/Trim/Belt; CM
	# INBOX-CM-TENUES-20261220): long sleeves to the wrist, a standing
	# collar, a belt that is part of the jacket, hem over the hips, cream edges.
	"SeriesJacket":{"type":"Jacket","lift":.045,
		"colors":{"cloth":(38,132,146),"trim":(236,228,210),"belt":(34,36,44),"seam":(28,100,112)}},
	# SetSeriesHero's trousers: dark, cream shin wraps, dark tabi feet.
	"SeriesPants":{"type":"Pants","lift":.022,
		"colors":{"cloth":(40,44,54),"trim":(236,228,210),"belt":(24,24,28),"seam":(30,33,40)}},
}

ARM_SIDES=[("Left",1),("Right",-1)]

def bone_line(arm,name):
	b=arm.data.bones[name]
	return arm.matrix_world@b.head_local, arm.matrix_world@b.tail_local

def along(p,a,b):
	d=b-a
	return (p-a).dot(d)/d.length_squared

def world_cage_copy(src,name):
	me=src.data.copy(); ob=bpy.data.objects.new(name,me)
	bpy.context.scene.collection.objects.link(ob)
	ob.matrix_world=src.matrix_world.copy()
	return ob

def apply_all(ob):
	bpy.ops.object.select_all(action='DESELECT')
	ob.select_set(True); bpy.context.view_layer.objects.active=ob
	bpy.ops.object.transform_apply(location=True,rotation=True,scale=True)
	for m in list(ob.modifiers):
		bpy.ops.object.modifier_apply(modifier=m.name)

def bisect(bm,co,no,keep_positive,select=None):
	"""Cut the mesh by a plane; drop the side opposite to `no` (when keep_positive)
	among the geometry `select` accepts (a face-centre test), keep everything else."""
	geom=bm.verts[:]+bm.edges[:]+bm.faces[:]
	bmesh.ops.bisect_plane(bm,geom=geom,plane_co=co,plane_no=no,clear_inner=False,clear_outer=False)
	bm.faces.ensure_lookup_table()
	kill=[]
	for f in bm.faces:
		c=f.calc_center_median()
		s=(c-co).dot(no)
		if (s<0 if keep_positive else s>0) and (select is None or select(c)):
			kill.append(f)
	bmesh.ops.delete(bm,geom=kill,context='FACES')

def keep_largest(bm):
	bm.faces.ensure_lookup_table()
	seen=set(); islands=[]
	for f in bm.faces:
		if f.index in seen: continue
		stack=[f]; isl=[]; seen.add(f.index)
		while stack:
			g=stack.pop(); isl.append(g)
			for e in g.edges:
				for h in e.link_faces:
					if h.index not in seen: seen.add(h.index); stack.append(h)
		islands.append(isl)
	islands.sort(key=len,reverse=True)
	kill=[f for isl in islands[1:] for f in isl]
	if kill: bmesh.ops.delete(bm,geom=kill,context='FACES')
	return len(islands)

def shell(name,inner,arm,spec):
	"""The garment's surface: the cage, subdivided, wrapped back on it at `lift`."""
	ob=world_cage_copy(inner,name)
	ob.data.materials.clear()
	apply_all(ob)
	# the template's cage is split along its UV seams (duplicate vertices):
	# weld the garment's copy, or each piece is lifted its own way (cracks, crumple)
	bm=bmesh.new(); bm.from_mesh(ob.data)
	bmesh.ops.remove_doubles(bm,verts=bm.verts,dist=1e-4)
	bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
	bm.to_mesh(ob.data); bm.free()
	# SIMPLE subdivision: the new vertices stay ON the cage's faces, evenly
	# spread (barycentric), so Roblox maps them the same way across a face.
	# (v1-v5 shrink-wrapped a smoothed copy back on the faceted cage: the
	# vertices bunched along the cage's edges and came back on a wide body,
	# a block, as horizontal folds, an accordion.)
	lv=spec.get("subdiv",0)
	if lv>0:
		sub=ob.modifiers.new("sub","SUBSURF"); sub.subdivision_type='SIMPLE'; sub.levels=lv; sub.render_levels=lv
	apply_all(ob)
	# then lift: the vertices already lie on the cage, so a shrink-wrap to the
	# nearest surface point moves each one straight out of its own face by
	# `lift` (Blender decides which side is out; a plain vertex normal points
	# inward on ~6% of this cage, measured)
	sw=ob.modifiers.new("wrap","SHRINKWRAP"); sw.target=inner; sw.wrap_method='NEAREST_SURFACEPOINT'
	sw.wrap_mode='OUTSIDE_SURFACE'; sw.offset=spec["lift"]
	apply_all(ob)
	return ob

def cut(bm,planes):
	for co,no in planes:
		geom=bm.verts[:]+bm.edges[:]+bm.faces[:]
		bmesh.ops.bisect_plane(bm,geom=geom,plane_co=co,plane_no=no)

def front_line(z): return -.06+(z-.13)*.10   # the cross-over opening, x at height z
def JACKET_CUTS(arm):
	pl=[(Vector((0,0,z)),Vector((0,0,1))) for z in (-.11,-.01,.13,.16)]
	for side,_ in ARM_SIDES:
		a,b=bone_line(arm,side+"LowerArm"); pl.append((a+(b-a)*.76,(b-a).normalized()))
	d=Vector((.10,0,1)).normalized(); nx=Vector((d.z,0,-d.x))
	for off in (-.045,.045): pl.append((Vector((front_line(.13)+off,0,.13)),nx))
	return pl

def cut_jacket(ob,arm):
	bm=bmesh.new(); bm.from_mesh(ob.data)
	up=Vector((0,0,1))
	bisect(bm,Vector((0,0,-.22)),up,True)              # hem over the hips
	bisect(bm,Vector((0,0,1.56)),-up,True)             # neck
	for side,s in ARM_SIDES:                           # the wrists
		a,b=bone_line(arm,side+"LowerArm")
		d=(b-a).normalized(); w=a+(b-a)*.93
		bisect(bm,w,-d,True,select=lambda c,a=a,b=b:along(c,a,b)>.5 and (c-b).length<.9)
	n=keep_largest(bm)
	# the standing collar: the neck rim, raised and opened a little
	rim=[e for e in bm.edges if e.is_boundary and all(v.co.z>1.45 for v in e.verts)]
	collar=set()
	if rim:
		ret=bmesh.ops.extrude_edge_only(bm,edges=rim)
		nv=[g for g in ret["geom"] if isinstance(g,bmesh.types.BMVert)]
		cen=sum((v.co for v in nv),Vector())/len(nv)
		for v in nv:
			r=Vector((v.co.x-cen.x,v.co.y-cen.y,0))
			v.co=Vector((cen.x+r.x*1.07,cen.y+r.y*1.07,v.co.z+.11))
		for g in ret["geom"]:
			if isinstance(g,bmesh.types.BMEdge):
				for f in g.link_faces: collar.add(f)
	cut(bm,JACKET_CUTS(arm))
	bm.to_mesh(ob.data); bm.free()
	return n,len(collar)

def cut_pants(ob,arm):
	bm=bmesh.new(); bm.from_mesh(ob.data)
	bisect(bm,Vector((0,0,.22)),Vector((0,0,-1)),True)  # waist, under the jacket
	n=keep_largest(bm)                                    # drops the hands
	cut(bm,[(Vector((0,0,z)),Vector((0,0,1))) for z in (-2.72,-2.62,-2.33,-2.30,-2.07,-1.98)])
	bm.to_mesh(ob.data); bm.free()
	return n,0

def zone_jacket(c,no,arm):
	lines={s:bone_line(arm,s+"LowerArm") for s,_ in ARM_SIDES}
	for s,_ in ARM_SIDES:
		a,b=lines[s]
		t=along(c,a,b)
		if abs(c.x)>.55 and c.z<1.3 and t>.76: return "trim"      # cuffs
	if c.z>1.55: return "trim"                                   # collar
	if c.z<-.11: return "trim"                                   # hem band
	if abs(c.x)<.62 and -.01<c.z<.13: return "belt"              # the belt, in the jacket
	# the cross-over opening: a cream band from the collar to the belt
	if no.y<-.35 and c.z>.13:
		xl=front_line(c.z)
		if xl-.045<c.x<xl+.045: return "trim"
	if abs(c.x)<.62 and (.13<c.z<.16): return "seam"
	return "cloth"

def zone_pants(c,no,arm):
	if c.z<-2.72: return "belt"                                  # tabi feet
	if -2.62<c.z<-1.98: return "trim"                            # shin wraps
	if -2.07<c.z<-1.98 or -2.33<c.z<-2.30: return "seam"
	return "cloth"

def paint(ob,spec,zone,arm,out,name):
	keys=list(spec["colors"].keys())
	size=SW*8
	img=bpy.data.images.new(name+"_tex",size,size,alpha=False)
	px=[0.0]*(size*size*4)
	for i,k in enumerate(keys):
		col=srgb(spec["colors"][k]); cx,cy=i%SW,i//SW
		for y in range(cy*8,cy*8+8):
			for x in range(cx*8,cx*8+8):
				o=(y*size+x)*4; px[o:o+4]=[col[0],col[1],col[2],1.0]
	img.pixels=px
	path=os.path.join(out,name+"_tex.png"); img.filepath_raw=path; img.file_format='PNG'; img.save()
	mat=bpy.data.materials.new(name+"_mat"); mat.use_nodes=True
	bsdf=mat.node_tree.nodes["Principled BSDF"]
	tn=mat.node_tree.nodes.new("ShaderNodeTexImage"); tn.image=img
	mat.node_tree.links.new(tn.outputs["Color"],bsdf.inputs["Base Color"])
	ob.data.materials.clear(); ob.data.materials.append(mat)
	me=ob.data
	while me.uv_layers: me.uv_layers.remove(me.uv_layers[0])
	uv=me.uv_layers.new(name="UVMap")
	for p in me.polygons: p.use_smooth=True
	count={k:0 for k in keys}
	for p in me.polygons:
		k=zone(p.center,p.normal,arm); count[k]+=1
		i=keys.index(k); u=((i%SW)*8+4)/size; v=((i//SW)*8+4)/size
		for li in p.loop_indices: uv.data[li].uv=(u,v)
	return count

def skin(ob,arm):
	bpy.ops.object.select_all(action='DESELECT')
	ob.select_set(True); arm.select_set(True); bpy.context.view_layer.objects.active=arm
	bpy.ops.object.parent_set(type='ARMATURE_AUTO')
	for g in list(ob.vertex_groups):
		if g.name in ("Root","HumanoidRootNode"): ob.vertex_groups.remove(g)
	# every vertex weighted (a vertex with no weight would stay behind)
	empty=0
	for v in ob.data.vertices:
		if not any(g.weight>1e-4 for g in v.groups): empty+=1
	return empty,[g.name for g in ob.vertex_groups]

def _tris(ob):
	me=ob.data; me.calc_loop_triangles(); mw=ob.matrix_world
	vs=[mw@v.co for v in me.vertices]
	return vs,[t.vertices[:] for t in me.loop_triangles]

def _bary(p,a,b,c):
	v0=b-a;v1=c-a;v2=p-a
	d00=v0.dot(v0);d01=v0.dot(v1);d11=v1.dot(v1);d20=v2.dot(v0);d21=v2.dot(v1)
	den=d00*d11-d01*d01 or 1e-9
	v=(d11*d20-d01*d21)/den;w=(d00*d21-d01*d20)/den
	return 1-v-w,v,w

def cage_breach(garment,inner,cage,margin):
	"""For each garment vertex: its spot on the inner cage (nearest), the same
	spot on the outer cage (same triangle, same barycentric), how far the
	vertex is past it along the outer cage's normal (+ margin). Returns
	{outer cage vertex: push needed} and the count/worst of breaches."""
	iv,it=_tris(inner); ov,_=_tris(cage)
	bvh=BVHTree.FromPolygons(iv,it)
	need={};n=0;worst=0
	for v in garment.data.vertices:
		g=garment.matrix_world@v.co
		loc,no,ti,d=bvh.find_nearest(g)
		if loc is None: continue
		a,b,c=it[ti]
		u,vv,w=_bary(loc,iv[a],iv[b],iv[c])
		q=ov[a]*u+ov[b]*vv+ov[c]*w
		nn=(ov[b]-ov[a]).cross(ov[c]-ov[a])
		if nn.length<1e-9: continue
		nn.normalize()
		if nn.dot(no)<0: nn=-nn
		s=(g-q).dot(nn)+margin
		if s>0:
			n+=1;worst=max(worst,s)
			for vi in (a,b,c): need[vi]=max(need.get(vi,0),s)
	return need,n,worst

def outer_cage(name,outer,garment,lift,inner=None):
	"""The outer cage: the template's, pushed out along its normals by a SMOOTH
	field. Roblox maps the garment between the inner and the outer cage; an
	uneven outer cage (one triangle pushed more than its neighbour) comes back
	on the body as folds, an accordion. So: a uniform base over every cage
	vertex the garment covers, then whatever the garment still needs, then
	many passes of averaging that never go below what is needed."""
	cage=world_cage_copy(outer,name)
	cage.data.materials.clear()
	me=cage.data; mw=cage.matrix_world; inv=mw.inverted()
	base=[mw@v.co for v in me.vertices]
	nrm=[(mw.to_3x3()@v.normal).normalized() for v in me.vertices]
	nb=[[] for _ in me.vertices]
	for e in me.edges: a_,b_=e.vertices; nb[a_].append(b_); nb[b_].append(a_)
	nv=len(me.vertices)
	def place(push):
		for v in me.vertices: v.co=inv@(base[v.index]+nrm[v.index]*push[v.index])
		me.update()
	def smooth(push,floor,passes):
		for _ in range(passes):
			push=[max(floor[i],(push[i]+sum(push[j] for j in nb[i])/max(1,len(nb[i])))*.5) for i in range(nv)]
		return push
	# covered: every cage vertex of a triangle a garment vertex sits on
	iv,it=_tris(inner)
	bvh=BVHTree.FromPolygons(iv,it)
	covered=set()
	for v in garment.data.vertices:
		loc,no,ti,d=bvh.find_nearest(garment.matrix_world@v.co)
		if loc is not None: covered.update(it[ti])
	uniform=lift+.035
	floor=[uniform if i in covered else 0.0 for i in range(nv)]
	push=smooth(floor[:],[0.0]*nv,4)
	push=[max(push[i],floor[i]) for i in range(nv)]
	place(push)
	for it_ in range(10):
		need,n,worst=cage_breach(garment,inner,cage,.02)
		if not need: break
		for vi,sv in need.items(): floor[vi]=max(floor[vi],push[vi]+sv)
		push=[max(push[i],floor[i]) for i in range(nv)]
		push=smooth(push,floor,6)
		place(push)
	return cage

def render(objs,path,views=((0,-1),(1,0),(0,1))):
	"""Front / side / back stills of the garment on the template body cage."""
	import bpy
	scn=bpy.context.scene
	scn.render.engine='BLENDER_EEVEE_NEXT' if 'BLENDER_EEVEE_NEXT' in [e.identifier for e in bpy.types.RenderSettings.bl_rna.properties['engine'].enum_items] else 'BLENDER_EEVEE'
	scn.render.resolution_x=600; scn.render.resolution_y=900
	for o in scn.objects: o.hide_render=True
	body=bpy.data.objects["std_cage_deformable"]; body.hide_render=False; body.hide_set(False)
	if not body.data.materials:
		m=bpy.data.materials.new("skin"); m.diffuse_color=(.75,.6,.5,1); m.use_nodes=True
		m.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value=(.75,.6,.5,1); body.data.materials.append(m)
	for o in objs: o.hide_render=False; o.hide_set(False)
	cam=bpy.data.objects.get("lwcam") or bpy.data.objects.new("lwcam",bpy.data.cameras.new("lwcam"))
	if cam.name not in scn.collection.objects: scn.collection.objects.link(cam)
	cam.data.type='ORTHO'; cam.data.ortho_scale=6.2; scn.camera=cam
	sun=bpy.data.objects.get("lwsun") or bpy.data.objects.new("lwsun",bpy.data.lights.new("lwsun","SUN"))
	if sun.name not in scn.collection.objects: scn.collection.objects.link(sun)
	sun.data.energy=4; sun.hide_render=False
	files=[]
	for i,(x,y) in enumerate(views):
		cam.location=(x*10,y*10,-.2)
		d=Vector((0,0,-.2))-cam.location; cam.rotation_euler=d.to_track_quat('-Z','Y').to_euler()
		sun.rotation_euler=(Vector((0,0,0))-Vector((x*5+2,y*5-3,6))).to_track_quat('-Z','Y').to_euler()
		f=path+"_%d.png"%i; scn.render.filepath=f; bpy.ops.render.render(write_still=True); files.append(f)
	return files

def inside_report(garment,cage):
	"""How many garment vertices are outside the outer cage (must be 0)."""
	cm=cage.data; mw=cage.matrix_world
	verts=[mw@v.co for v in cm.vertices]
	bvh=BVHTree.FromPolygons(verts,[p.vertices[:] for p in cm.polygons])
	out=0;worst=0
	for v in garment.data.vertices:
		p=garment.matrix_world@v.co
		loc,no,i,d=bvh.find_nearest(p)
		if loc is None: continue
		s=(p-loc).dot(no)
		if s>0: out+=1; worst=max(worst,s)
	return out,round(worst,4)

def build(name,out):
	spec=GARMENTS[name]
	arm=bpy.data.objects["Armature"]
	inner_src=bpy.data.objects["YourClothingName_InnerCage"]
	outer_src=bpy.data.objects["YourClothingName_OuterCage"]
	g=shell(name,inner_src,arm,spec)
	n,collar=(cut_jacket if spec["type"]=="Jacket" else cut_pants)(g,arm)
	count=paint(g,spec,zone_jacket if spec["type"]=="Jacket" else zone_pants,arm,out,name)
	empty,groups=skin(g,arm)
	ic=world_cage_copy(inner_src,name+"_InnerCage"); ic.data.materials.clear()
	oc=outer_cage(name+"_OuterCage",outer_src,g,spec["lift"],inner=inner_src)
	_,nout,worst=cage_breach(g,inner_src,oc,0.0); outside=[nout,round(worst,4)]
	# the template's cage carries debug vertex colours (red/green/blue by body
	# region): Roblox multiplies them with the texture, so none may travel
	for o in (g,ic,oc):
		for ca in list(o.data.color_attributes): o.data.color_attributes.remove(ca)
	tris=sum(len(p.vertices)-2 for p in g.data.polygons)
	bpy.ops.object.select_all(action='DESELECT')
	for o in (arm,g,ic,oc): o.hide_set(False); o.hide_select=False; o.select_set(True)
	bpy.context.view_layer.objects.active=g
	fbx=os.path.join(out,name+".fbx")
	bpy.ops.export_scene.fbx(filepath=fbx,use_selection=True,object_types={'ARMATURE','MESH'},
		path_mode='COPY',embed_textures=True,apply_scale_options='FBX_SCALE_UNITS',
		add_leaf_bones=False,bake_anim=False,use_mesh_modifiers=True)
	rep={"name":name,"type":spec["type"],"islands_before_keep":n,"collar_faces":collar,"zones":count,
		"tris":tris,"verts":len(g.data.vertices),"unweighted":empty,"groups":groups,
		"outside_outer_cage":outside,"fbx":fbx}
	# hide this garment's objects for the next one
	for o in (g,ic,oc): o.hide_set(True); o.select_set(False)
	return rep

if __name__=="__main__" and "--" in sys.argv:
	args=sys.argv[sys.argv.index("--")+1:]
	out=args[0]; which=args[1] if len(args)>1 else "all"
	os.makedirs(out,exist_ok=True)
	names=list(GARMENTS) if which=="all" else [n for n in GARMENTS if n.lower().find(which)>=0]
	reps=[build(n,out) for n in names]
	json.dump(reps,open(os.path.join(out,"report.json"),"w"),indent=1)
	print(json.dumps(reps))
