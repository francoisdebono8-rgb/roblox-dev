# (21/12, DEC-063, TENUE-002) The silhouettes of the first wave: a first pass
# of every outfit on Roblox's template mannequin, rendered anime-style (flat
# colour, two-tone painted shadow, an ink line), face / profile / back, for
# François to approve or correct BEFORE any final modelling.
#
# Pieces are made the cheap way on purpose (it is a silhouette): a shell cut
# from the template's body cage and lifted off it, plus simple primitives
# (collars, pockets, plates, soles, knots). No clan symbol, no village emblem:
# the headband's plate is plain, engraved lines only.
#
#   blender -b Combined-Template.blend --python silhouettes.py -- <out dir>
import bpy, bmesh, math, os, sys, json
from mathutils import Vector, Matrix

ARM=None
def bone(name):
	b=ARM.data.bones[name]; return ARM.matrix_world@b.head_local, ARM.matrix_world@b.tail_local
def along(p,a,b):
	d=b-a; return (p-a).dot(d)/d.length_squared
def armside(p): return "Left" if p.x>0 else "Right"
def tu(p):  # 0 at the shoulder, 1 at the elbow (upper arm)
	a,b=bone(armside(p)+"UpperArm"); return along(p,a,b)
def tl(p):  # 0 at the elbow, 1 at the wrist
	a,b=bone(armside(p)+"LowerArm"); return along(p,a,b)
def is_arm(p): return abs(p.x)>.5 and p.z<1.45 and p.z>-.45 and (abs(p.x)>.62 or p.z>.9)
def is_hand(p): return is_arm(p) and tl(p)>1.0
def is_head(p): return p.z>1.62
def is_leg(p): return p.z<-.2 and not is_arm(p)

COLLECT=None
def new_obj(name,me):
	ob=bpy.data.objects.new(name,me); COLLECT.objects.link(ob); return ob

def toon(name,rgb):
	m=bpy.data.materials.get("toon_"+name)
	if m: return m
	m=bpy.data.materials.new("toon_"+name); m.use_nodes=True; nt=m.node_tree
	for n in list(nt.nodes): nt.nodes.remove(n)
	out=nt.nodes.new("ShaderNodeOutputMaterial")
	d=nt.nodes.new("ShaderNodeBsdfDiffuse"); d.inputs["Color"].default_value=(1,1,1,1)
	s2r=nt.nodes.new("ShaderNodeShaderToRGB")
	ramp=nt.nodes.new("ShaderNodeValToRGB"); ramp.color_ramp.interpolation='CONSTANT'
	c=[x/255 for x in rgb]; lin=lambda v: (v/12.92 if v<=.04045 else ((v+.055)/1.055)**2.4)
	lit=[lin(v) for v in c]; sh=[lin(v*.62) for v in c]
	ramp.color_ramp.elements[0].position=0; ramp.color_ramp.elements[0].color=(*sh,1)
	ramp.color_ramp.elements[1].position=.28; ramp.color_ramp.elements[1].color=(*lit,1)
	em=nt.nodes.new("ShaderNodeEmission")
	nt.links.new(d.outputs[0],s2r.inputs[0]); nt.links.new(s2r.outputs["Color"],ramp.inputs["Fac"])
	nt.links.new(ramp.outputs["Color"],em.inputs["Color"]); nt.links.new(em.outputs[0],out.inputs[0])
	return m

def cage_shell(name,lift,keep,colorfn,sub=2,flare=None):
	"""A shell from the template's inner cage: faces whose centre `keep`s, lifted
	by `lift` (a number or a function of the point), coloured per face by
	`colorfn(center)` -> (material name, rgb)."""
	src=bpy.data.objects["YourClothingName_InnerCage"]
	me=src.data.copy(); me.materials.clear(); ob=new_obj(name,me); ob.matrix_world=src.matrix_world.copy()
	bpy.context.view_layer.objects.active=ob
	for a in ("custom_normal","sharp_edge","sharp_face","colorSet1"):
		at=ob.data.attributes.get(a)
		if at: ob.data.attributes.remove(at)
	bm=bmesh.new(); bm.from_mesh(me); bm.transform(ob.matrix_world); ob.matrix_world=Matrix()
	bmesh.ops.remove_doubles(bm,verts=bm.verts,dist=1e-4)
	if sub: bmesh.ops.subdivide_edges(bm,edges=bm.edges[:],cuts=sub,use_grid_fill=True)
	bm.faces.ensure_lookup_table()
	kill=[f for f in bm.faces if not keep(f.calc_center_median())]
	bmesh.ops.delete(bm,geom=kill,context='FACES')
	# soften the cut: the open rim pulled a little toward its neighbours
	for _ in range(2):
		rim=[v for v in bm.verts if v.is_boundary]
		new={}
		for v in rim:
			nb=[e.other_vert(v) for e in v.link_edges if e.other_vert(v).is_boundary]
			if len(nb)==2: new[v]=(v.co*2+nb[0].co+nb[1].co)/4
		for v,c in new.items(): v.co=c
	bm.normal_update()
	for v in bm.verts:
		l=lift(v.co) if callable(lift) else lift
		v.co=v.co+v.normal*l
	if flare:
		for v in bm.verts: v.co=flare(v.co)
	mats={}
	for f in bm.faces:
		nm,rgb=colorfn(f.calc_center_median())
		if nm not in mats: mats[nm]=len(mats); ob.data.materials.append(toon(nm,rgb))
		f.material_index=mats[nm]; f.smooth=True
	bm.to_mesh(me); bm.free()
	return ob

def ring_up(ob,zmin,height,scale,rgb,name):
	"""A collar: the open rim above zmin, extruded up and opened."""
	bm=bmesh.new(); bm.from_mesh(ob.data)
	rim=[e for e in bm.edges if e.is_boundary and all(v.co.z>zmin for v in e.verts)]
	if not rim: bm.free(); return
	ret=bmesh.ops.extrude_edge_only(bm,edges=rim)
	nv=[g for g in ret["geom"] if isinstance(g,bmesh.types.BMVert)]
	cen=sum((v.co for v in nv),Vector())/len(nv)
	for v in nv:
		r=Vector((v.co.x-cen.x,v.co.y-cen.y,0)); v.co=Vector((cen.x+r.x*scale,cen.y+r.y*scale,v.co.z+height))
	mi=len(ob.data.materials); ob.data.materials.append(toon(name,rgb))
	for g in ret["geom"]:
		if isinstance(g,bmesh.types.BMEdge):
			for f in g.link_faces:
				if all(v.co.z>zmin-.01 for v in f.verts): f.material_index=mi
	bm.to_mesh(ob.data); bm.free()

def box(name,center,size,rgb,rot=None,bevel=.02):
	me=bpy.data.meshes.new(name); bm=bmesh.new()
	bmesh.ops.create_cube(bm,size=1)
	for v in bm.verts: v.co=Vector((v.co.x*size[0],v.co.y*size[1],v.co.z*size[2]))
	if bevel: bmesh.ops.bevel(bm,geom=bm.edges[:],offset=bevel,segments=2,affect='EDGES')
	if rot: bm.transform(rot)
	for v in bm.verts: v.co+=Vector(center)
	bm.to_mesh(me); bm.free(); ob=new_obj(name,me); ob.data.materials.append(toon(name,rgb))
	for p in ob.data.polygons: p.use_smooth=True
	return ob

def sphere(name,center,scale,rgb):
	me=bpy.data.meshes.new(name); bm=bmesh.new()
	bmesh.ops.create_uvsphere(bm,u_segments=12,v_segments=8,radius=1)
	for v in bm.verts: v.co=Vector((v.co.x*scale[0],v.co.y*scale[1],v.co.z*scale[2]))+Vector(center)
	bm.to_mesh(me); bm.free(); ob=new_obj(name,me); ob.data.materials.append(toon(name,rgb))
	for p in ob.data.polygons: p.use_smooth=True
	return ob

# ------------------------------------------------------------------ colours
NAVY=(34,44,78); CREAM=(232,224,204); RUST=(150,58,40); CHAR=(52,54,62); WHITE=(236,234,228)
ORANGE=(236,120,36); NAVYDK=(28,32,52); BLUE=(40,72,150); GREEN=(46,120,62); LORANGE=(240,128,40)
OLIVE=(92,112,62); OLIVEDK=(72,88,48); STEEL=(150,156,164); CLOTH=(30,36,64); SKIN=(214,210,204)

def sandals(prefix,rgb,open_toes=True):
	"""Ninja sandals: a sole, the heel and instep wrapped, toes open."""
	obs=[]
	def keep(c):
		if c.z>-2.74: return False
		if open_toes and c.y<-.2 and c.z<-2.86: return False   # toes and the front of the foot stay bare
		return True
	obs.append(cage_shell(prefix+"_Sandals",.02,keep,lambda c:("sandal_"+prefix,rgb)))
	for s in (1,-1):
		obs.append(box(prefix+"_Sole%d"%s,(.62*s+.03*s,-.16,-2.985),(.3,.66,.035),(60,46,36),bevel=.01))
	return obs

def base_outfit():
	"""The newcomer's base, ORIGINAL (Konoha spirit, not a copy of anyone):
	a short-sleeved cross-over tunic in navy with cream edges and a rust obi
	knotted at the side; loose charcoal trousers bound at the shin; open sandals."""
	obs=[]
	def top_keep(c):
		if is_head(c) or c.z<-.42 or is_hand(c): return False
		if is_arm(c): return (tl(c)<.12)                      # sleeve to just past the elbow
		return not (c.z<-.2 and abs(c.x)<.12 and c.y>-.1 and False)
	def top_col(c):
		if is_arm(c) and tl(c)>-.02: return ("cream",CREAM)
		if c.z<-.33: return ("cream",CREAM)
		if c.y<-.2 and not is_arm(c) and c.z>.2:
			xl=.14-.24*(c.z-.2)
			if abs(c.x-xl)<.05: return ("cream",CREAM)
		return ("navy",NAVY)
	def flare(p):
		if p.z<-.12 and not is_arm(p):
			k=1+min(.1,(-p.z-.12)*.4); return Vector((p.x*k,p.y*k-.0,p.z))
		return p
	t=cage_shell("Base_Top",.05,top_keep,top_col,flare=flare); obs.append(t)
	ring_up(t,1.5,.08,1.06,CREAM,"cream")
	obs.append(cage_shell("Base_Obi",.1,lambda c: (not is_arm(c)) and -.04<c.z<.15,lambda c:("rust",RUST)))
	obs.append(sphere("Base_Knot",( .36,-.44,.06),(.08,.05,.07),RUST))
	obs.append(box("Base_Tail1",(.40,-.47,-.14),(.08,.025,.26),RUST,rot=Matrix.Rotation(.22,4,'Y')))
	obs.append(box("Base_Tail2",(.31,-.47,-.17),(.07,.025,.3),RUST,rot=Matrix.Rotation(-.12,4,'Y')))
	def pants_keep(c): return c.z<.22 and c.z>-2.62 and not is_arm(c)
	def pants_lift(p):  # looser at the thigh, bound at the shin
		if p.z<-1.95: return .03
		return .06+.03*max(0,min(1,(p.z+1.9)/.8))
	obs.append(cage_shell("Base_Pants",pants_lift,pants_keep,lambda c:("char",CHAR)))
	obs.append(cage_shell("Base_Wraps",.055,lambda c: -2.6<c.z<-1.98 and not is_arm(c),
		lambda c:("white" if int((c.z+3)*14)%2 else "white2",WHITE if int((c.z+3)*14)%2 else (214,212,204))))
	obs+=sandals("Base",NAVY)
	return obs

def naruto():
	"""Iconic (Naruto, the first series): an orange track jacket with dark
	shoulders, a high white-edged zip collar, orange trousers, blue sandals.
	No swirl, no emblem."""
	obs=[]
	def keep(c): return not is_head(c) and c.z>-.32 and not is_hand(c) and (not is_arm(c) or tl(c)<.9)
	def col(c):
		if is_arm(c) and tl(c)>.78: return ("orange_cuff",(220,104,28))
		if c.z>.95 and not (is_arm(c) and tu(c)>.45): return ("navydk",NAVYDK)
		if abs(c.x)<.025 and c.y<-.2: return ("zip",(60,60,66))
		if c.z<-.22: return ("orange_cuff",(220,104,28))
		return ("orange",ORANGE)
	j=cage_shell("Naruto_Jacket",.06,keep,col); obs.append(j)
	ring_up(j,1.5,.2,1.18,(236,232,222),"collar_white")
	obs.append(cage_shell("Naruto_Pants",lambda p: .05 if p.z>-2.0 else .07,lambda c: c.z<.15 and c.z>-2.68 and not is_arm(c),
		lambda c:("orange_p",ORANGE) if c.z>-2.55 else ("orange_cuff",(220,104,28))))
	obs.append(cage_shell("Naruto_Holster",.09,lambda c: (c.x<-.2) and -1.05<c.z<-.88 and not is_arm(c),lambda c:("white",WHITE)))
	obs.append(box("Naruto_Pouch",(-.62,-.08,-1.05),(.1,.2,.16),NAVYDK))
	obs+=sandals("Naruto",BLUE)
	return obs

def sasuke():
	"""Iconic (Sasuke, the first series): a dark blue short-sleeved shirt with
	a tall open collar, white shorts, arm warmers. No clan fan."""
	obs=[]
	def keep(c): return not is_head(c) and c.z>-.3 and (not is_arm(c) or tu(c)<.5)
	s=cage_shell("Sasuke_Shirt",.05,keep,lambda c:("sas_navy",(30,40,84))); obs.append(s)
	ring_up(s,1.5,.27,1.36,(30,40,84),"sas_navy")
	obs.append(cage_shell("Sasuke_Shorts",lambda p:.07 if p.z<-.3 else .055,lambda c: c.z<.2 and c.z>-1.05 and not is_arm(c),lambda c:("sas_white",(226,224,216))))
	obs.append(cage_shell("Sasuke_Warmers",.045,lambda c: is_arm(c) and -.05<tl(c)<.92,lambda c:("sas_navy",(30,40,84)) if tl(c)>.03 else ("sas_band",(22,28,58))))
	obs.append(cage_shell("Sasuke_Legwrap",.04,lambda c: c.x<-.2 and -1.35<c.z<-1.1 and not is_arm(c),lambda c:("white",WHITE)))
	obs+=sandals("Sasuke",(30,40,84))
	return obs

def lee():
	"""Iconic (Lee): a green one-piece suit, orange leg warmers rolled at the
	knee, bandaged hands, his headband as a belt."""
	obs=[]
	def keep(c): return not is_head(c) and c.z>-2.7 and (not is_arm(c) or tl(c)<.8)
	s=cage_shell("Lee_Suit",.025,keep,lambda c:("lee_green",GREEN) if not (is_arm(c) and tl(c)>.68) else ("lee_green_dk",(36,98,50)))
	obs.append(s); ring_up(s,1.5,.06,1.04,(36,98,50),"lee_green_dk")
	obs.append(cage_shell("Lee_Warmers",lambda p:.09 if p.z>-1.95 else .075,lambda c: -2.66<c.z<-1.78 and not is_arm(c),lambda c:("lee_orange",LORANGE) if c.z<-1.86 else ("lee_orange_dk",(214,104,30))))
	obs.append(cage_shell("Lee_Belt",.05,lambda c: (not is_arm(c)) and 0<c.z<.11,lambda c:("cloth",CLOTH)))
	obs.append(box("Lee_BeltPlate",(0,-.43,.055),(.26,.03,.11),STEEL,bevel=.015))
	obs.append(cage_shell("Lee_Wraps",.045,lambda c: is_arm(c) and .72<tl(c)<1.16,lambda c:("white",WHITE) if int(tl(c)*18)%2 else ("white2",(214,212,204))))
	obs+=sandals("Lee",BLUE)
	return obs

def vest():
	"""The chûnin vest (rank): a padded olive vest, a thick rolled collar, two
	scroll pockets either side of the chest; shown over a plain navy long-sleeved
	shirt so the vest reads as a layer."""
	obs=[]
	obs.append(cage_shell("Vest_Under",.02,lambda c: not is_head(c) and c.z>-.32 and not is_hand(c) and (not is_arm(c) or tl(c)<.9),lambda c:("navy",NAVY)))
	def keep(c): return not is_head(c) and not is_arm(c) and c.z>-.34 and (abs(c.x)<.5 or c.z<1.0)
	v=cage_shell("Vest",lambda p: .11 if p.z<1.3 else .08,keep,lambda c:("olive",OLIVE) if c.z>-.25 else ("olive_dk",OLIVEDK))
	obs.append(v); ring_up(v,1.45,.16,1.28,OLIVEDK,"olive_dk")
	for s in (1,-1):
		for k,z in enumerate((.72,.42)):
			obs.append(box("Vest_Pocket%d%d"%(s,k),(.2*s,-.52+.02*k,z),(.17,.06,.24),OLIVEDK,bevel=.025))
	obs.append(box("Vest_Zip",(0,-.53,.55),(.015,.02,1.5),(52,60,36),bevel=0))
	obs+=sandals("Vest",NAVY)
	obs.append(cage_shell("Vest_Pants",.05,lambda c: c.z<.18 and c.z>-2.62 and not is_arm(c),lambda c:("navy_p",NAVY)))
	return obs

def headband(where):
	"""The headband: navy cloth, a plain steel plate (engraved lines, no
	emblem), the knot and its two tails; at one of four places."""
	obs=[]
	if where=="front":
		band=lambda c: is_head(c) and 2.12<c.z<2.27; plate=((0,-.46,2.2),(.34,.03,.13)); knot=(0,.42,2.2)
	elif where=="cou":
		band=lambda c: 1.6<c.z<1.68 and not is_arm(c); plate=((0,-.25,1.63),(.26,.03,.1)); knot=(0,.2,1.64)
	elif where=="bras":
		band=lambda c: is_arm(c) and c.x>0 and .28<tu(c)<.52; a,b=bone("LeftUpperArm"); m=a+(b-a)*.4
		plate=((m.x+.19,m.y-.02,m.z),(.03,.26,.11)); knot=(m.x-.16,m.y,m.z)
	else:
		band=lambda c: (not is_arm(c)) and 0<c.z<.12; plate=((0,-.46,.06),(.32,.03,.11)); knot=(0,.33,.06)
	obs.append(cage_shell("HB_"+where,.035 if where=="cou" else .05,band,lambda c:("cloth",CLOTH)))
	obs.append(box("HB_Plate_"+where,plate[0],plate[1],STEEL,bevel=.02))
	# engraved lines on the plate: two thin dark grooves, no symbol
	px,py,pz=plate[0]; sx,sy,sz=plate[1]
	horizontal=sx>sy
	for k in (-1,1):
		off=Vector((0,-.018,k*sz*.22)) if horizontal else Vector((-.018 if px<0 else .018,0,k*sz*.22))
		obs.append(box("HB_Line_%s%d"%(where,k),(px+off.x,py+off.y,pz+off.z),(sx*.7 if horizontal else .006,.006 if horizontal else sy*.7,.01),(80,84,92),bevel=0))
	kx,ky,kz=knot
	obs.append(sphere("HB_Knot_"+where,knot,(.05,.04,.045),CLOTH))
	if where!="bras":
		obs.append(box("HB_TailA_"+where,(kx+.05,ky+.04,kz-.14),(.06,.015,.26),CLOTH,rot=Matrix.Rotation(.2,4,'Y'),bevel=0))
		obs.append(box("HB_TailB_"+where,(kx-.05,ky+.04,kz-.16),(.06,.015,.3),CLOTH,rot=Matrix.Rotation(-.15,4,'Y'),bevel=0))
	return obs

# ------------------------------------------------------------------ render
def setup_scene():
	scn=bpy.context.scene
	scn.render.engine='BLENDER_EEVEE_NEXT' if 'BLENDER_EEVEE_NEXT' in [e.identifier for e in bpy.types.RenderSettings.bl_rna.properties['engine'].enum_items] else 'BLENDER_EEVEE'
	scn.render.resolution_x=520; scn.render.resolution_y=820
	scn.render.film_transparent=False
	scn.world=scn.world or bpy.data.worlds.new("W"); scn.world.use_nodes=True
	bg=scn.world.node_tree.nodes.get("Background"); bg.inputs[0].default_value=(.93,.91,.87,1); bg.inputs[1].default_value=1
	scn.view_settings.view_transform='Standard'
	scn.render.use_freestyle=True; scn.render.line_thickness_mode='ABSOLUTE'; scn.render.line_thickness=1.6
	vl=scn.view_layers[0]; vl.use_freestyle=True
	fs=vl.freestyle_settings
	ls=fs.linesets[0] if fs.linesets else fs.linesets.new("L")
	ls.select_by_visibility=True; ls.select_silhouette=True; ls.select_border=True; ls.select_crease=True
	ls.linestyle.color=(.08,.07,.08)
	sun=bpy.data.objects.get("sil_sun") or bpy.data.objects.new("sil_sun",bpy.data.lights.new("sil_sun","SUN"))
	if sun.name not in scn.collection.objects: scn.collection.objects.link(sun)
	sun.data.energy=4
	cam=bpy.data.objects.get("sil_cam") or bpy.data.objects.new("sil_cam",bpy.data.cameras.new("sil_cam"))
	if cam.name not in scn.collection.objects: scn.collection.objects.link(cam)
	cam.data.type='ORTHO'; scn.camera=cam
	return scn,cam,sun

def mannequin():
	body=bpy.data.objects["std_cage_deformable"]
	m=toon("skin",SKIN); body.data.materials.clear(); body.data.materials.append(m)
	for a in ("custom_normal","sharp_edge"):
		at=body.data.attributes.get(a)
		if at: body.data.attributes.remove(at)
	for p in body.data.polygons: p.use_smooth=True
	return body

VIEWS={"face":Vector((0,-1,0)),"profil":Vector((1,0,0)),"dos":Vector((0,1,0))}

def shoot(scn,cam,sun,show,path,view,frame=None):
	for o in scn.objects:
		if o.type=='MESH': o.hide_render=o not in show
	(cx,cz,scale)=frame or (0,-.2,6.4)
	cam.data.ortho_scale=scale
	pos={"face":Vector((cx,-10,cz)),"dos":Vector((-cx,10,cz)),"profil":Vector((10,cx,cz))}[view]
	tgt={"face":Vector((cx,0,cz)),"dos":Vector((-cx,0,cz)),"profil":Vector((0,cx,cz))}[view]
	cam.location=pos; cam.rotation_euler=(tgt-pos).to_track_quat('-Z','Y').to_euler()
	# the key light from the camera side, above, a little to one side
	side={"face":Vector((-.55,-1,.9)),"dos":Vector((.55,1,.9)),"profil":Vector((1,-.55,.9))}[view]
	sun.rotation_euler=(-side).to_track_quat('-Z','Y').to_euler()
	scn.render.filepath=path; bpy.ops.render.render(write_still=True)
	return path

def main(out):
	global ARM,COLLECT
	os.makedirs(out,exist_ok=True)
	ARM=bpy.data.objects["Armature"]
	COLLECT=bpy.data.collections.new("Silhouettes"); bpy.context.scene.collection.children.link(COLLECT)
	scn,cam,sun=setup_scene()
	body=mannequin()
	outfits={"base":base_outfit,"naruto":naruto,"sasuke":sasuke,"lee":lee,"gilet":vest}
	shots={}
	for key,fn in outfits.items():
		obs=fn()
		for v in VIEWS: shots[key+"_"+v]=shoot(scn,cam,sun,[body]+obs,os.path.join(out,key+"_"+v+".png"),v)
		for o in obs: o.hide_render=True
	# the headband: four close views
	frames={"front":("face",(0,1.95,2.2)),"cou":("dos",(0,1.5,2.2)),"bras":("profil",(0,1.0,2.2)),"ceinture":("face",(0,.1,2.2))}
	for where,(view,fr) in frames.items():
		obs=headband(where)
		shots["bandeau_"+where]=shoot(scn,cam,sun,[body]+obs,os.path.join(out,"bandeau_"+where+".png"),view,frame=fr)
		for o in obs: o.hide_render=True
	json.dump(shots,open(os.path.join(out,"shots.json"),"w"),indent=1)
	return shots

if __name__=="__main__" and "--" in sys.argv:
	main(sys.argv[sys.argv.index("--")+1])
