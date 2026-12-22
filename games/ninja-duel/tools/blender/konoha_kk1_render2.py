# (22/12, François: « le rendu Blender de la map doit être poussé ») The whole KK1 village of kit 2
# rendered as the game will place it (konoha_kk1_place2.py), in matter: plaster, wood, clay tiles,
# cloth, leaves, packed earth, water; a late-afternoon sun, a warm haze.
#   python3 konoha_kk1_render2.py <kit dir> <plan.json> <map.jpg> <out dir> <view> [w h samples]
import bpy, bmesh, os, sys, json, math, random
import numpy as np
from mathutils import Vector, Matrix

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import konoha_kk1_place2 as P2


def lin(c):
	return tuple(((v / 255) / 12.92 if v / 255 <= .04045 else ((v / 255 + .055) / 1.055) ** 2.4) for v in c)


def node_mat(name, build):
	m = bpy.data.materials.new(name); m.use_nodes = True
	nt = m.node_tree
	for n in list(nt.nodes):
		nt.nodes.remove(n)
	out = nt.nodes.new("ShaderNodeOutputMaterial")
	sh = build(nt)
	nt.links.new(sh.outputs[0], out.inputs["Surface"])
	return m


def objcolor(nt):
	oi = nt.nodes.new("ShaderNodeObjectInfo")
	return oi.outputs["Color"]


def bsdf(nt, rough=.8):
	b = nt.nodes.new("ShaderNodeBsdfPrincipled")
	b.inputs["Roughness"].default_value = rough
	return b


def textured(nt, base, scale, strength, kind="noise", bump=.3, rough=.85):
	"""Base colour (a socket) darkened and lightened by a pattern; the same pattern bumps the surface."""
	b = bsdf(nt, rough)
	tc = nt.nodes.new("ShaderNodeTexCoord")
	if kind == "noise":
		tx = nt.nodes.new("ShaderNodeTexNoise"); tx.inputs["Scale"].default_value = scale; tx.inputs["Detail"].default_value = 6
		nt.links.new(tc.outputs["Object"], tx.inputs["Vector"])
		fac = tx.outputs["Fac"]
	elif kind == "planks":
		tx = nt.nodes.new("ShaderNodeTexWave"); tx.wave_type = 'BANDS'; tx.bands_direction = 'Z'
		tx.inputs["Scale"].default_value = scale; tx.inputs["Distortion"].default_value = 2.5; tx.inputs["Detail"].default_value = 4
		nt.links.new(tc.outputs["Object"], tx.inputs["Vector"])
		fac = tx.outputs["Fac"]
	elif kind == "tiles":
		tx = nt.nodes.new("ShaderNodeTexBrick")
		tx.inputs["Scale"].default_value = scale; tx.inputs["Mortar Size"].default_value = .03
		tx.inputs["Color1"].default_value = (1, 1, 1, 1); tx.inputs["Color2"].default_value = (.8, .8, .8, 1)
		tx.inputs["Mortar"].default_value = (.35, .35, .35, 1)
		nt.links.new(tc.outputs["Object"], tx.inputs["Vector"])
		fac = tx.outputs["Fac"] if "Fac" in tx.outputs else tx.outputs["Color"]
	mix = nt.nodes.new("ShaderNodeMix"); mix.data_type = 'RGBA'; mix.blend_type = 'MULTIPLY'
	mix.inputs["Factor"].default_value = strength
	nt.links.new(base, mix.inputs["A"])
	ramp = nt.nodes.new("ShaderNodeMapRange")
	ramp.inputs["To Min"].default_value = .55; ramp.inputs["To Max"].default_value = 1.15
	nt.links.new(fac, ramp.inputs["Value"])
	nt.links.new(ramp.outputs["Result"], mix.inputs["B"])
	nt.links.new(mix.outputs["Result"], b.inputs["Base Color"])
	bp = nt.nodes.new("ShaderNodeBump"); bp.inputs["Strength"].default_value = bump
	nt.links.new(fac, bp.inputs["Height"])
	nt.links.new(bp.outputs["Normal"], b.inputs["Normal"])
	return b


def materials():
	M = {}
	M["wall"] = node_mat("wall", lambda nt: textured(nt, objcolor(nt), 1.2, .35, "noise", .15))
	M["wood"] = node_mat("wood", lambda nt: textured(nt, objcolor(nt), .5, .32, "planks", .25))
	M["trim"] = node_mat("trim", lambda nt: textured(nt, objcolor(nt), 2.0, .4, "planks", .2))
	M["bark"] = M["trim"]
	M["stair"] = M["wood"]
	M["roof"] = node_mat("roof", lambda nt: textured(nt, objcolor(nt), .55, .7, "tiles", .6, .7))
	M["stone"] = node_mat("stone", lambda nt: textured(nt, objcolor(nt), .5, .6, "tiles", .5))
	M["rock"] = node_mat("rock", lambda nt: textured(nt, objcolor(nt), .08, .7, "noise", 1.2, .95))
	M["cloth"] = node_mat("cloth", lambda nt: textured(nt, objcolor(nt), 6, .2, "noise", .05, .95))
	M["paper"] = M["cloth"]
	M["leaf"] = node_mat("leaf", lambda nt: textured(nt, objcolor(nt), 3.5, .8, "noise", .8, .9))
	def metal(nt):
		b = bsdf(nt, .35); b.inputs["Metallic"].default_value = .7
		nt.links.new(objcolor(nt), b.inputs["Base Color"]); return b
	M["metal"] = node_mat("metal", metal)
	def glass(nt):
		b = bsdf(nt, .08); b.inputs["Base Color"].default_value = (.03, .06, .08, 1)
		b.inputs["Specular IOR Level"].default_value = .8
		return b
	M["glass"] = node_mat("glass", glass)
	def lamp(nt):
		e = nt.nodes.new("ShaderNodeEmission"); e.inputs["Strength"].default_value = 3.0
		nt.links.new(objcolor(nt), e.inputs["Color"]); return e
	M["lamp"] = node_mat("lamp", lamp)
	return M


def ground_image(cls, path, size=4096):
	"""The ground: packed warm earth for the streets, paving for the avenue and squares, grass, water, the
	lots in earth and grass; noise everywhere so nothing is flat colour."""
	import cv2
	C = konoha_city.CX, konoha_city.CY, konoha_city.RPX
	cx, cy, R = C
	crop = cls[cy - R:cy + R, cx - R:cx + R]
	crop = cv2.resize(crop.astype(np.uint8), (size, size), interpolation=cv2.INTER_NEAREST).astype(np.int32)
	# the street is the whole way between the houses: the map's street lines widened into the lots' edges
	st = (crop == 1).astype(np.uint8)
	k = max(3, int(size / 1800 * 9))
	wide_st = cv2.dilate(st, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (2 * k + 1, 2 * k + 1))) > 0
	crop = crop.copy()
	crop[wide_st & (crop >= 5)] = 1
	rng = np.random.default_rng(3)
	def noise(sc, amp):
		n = rng.random((size // sc + 2, size // sc + 2)).astype(np.float32)
		n = cv2.resize(n, (size, size), interpolation=cv2.INTER_CUBIC)
		return (n - .5) * amp
	n1 = noise(64, 1.0) + noise(16, .6) + noise(4, .35)
	img = np.zeros((size, size, 3), np.float32)
	cols = {0: (96, 128, 70), 1: (204, 176, 132), 2: (196, 180, 150), 3: (104, 144, 74), 4: (58, 104, 112)}
	for c, col in cols.items():
		img[crop == c] = col
	lots = crop >= 5
	grassy = (noise(48, 1.0) + noise(12, .4)) > .18
	img[lots & ~grassy] = (186, 156, 116)
	img[lots & grassy] = (122, 150, 84)
	img *= (1 + .12 * n1)[..., None]
	# the streets' edges a little darker (worn), the grass's edges yellower
	street = (crop == 1).astype(np.uint8)
	edge = cv2.morphologyEx(street, cv2.MORPH_GRADIENT, np.ones((5, 5), np.uint8)) > 0
	img[edge] *= .88
	img = np.clip(img, 0, 255).astype(np.uint8)
	cv2.imwrite(path, img[:, :, ::-1])
	return crop


konoha_city = None


def build(kit, plan_path, map_path, out, view, W=1600, Hh=1000, samples=24):
	global konoha_city
	import importlib.util
	spec = importlib.util.spec_from_file_location("kc", os.path.join(HERE, "konoha_kk1_city.py"))
	konoha_city = importlib.util.module_from_spec(spec); spec.loader.exec_module(konoha_city)
	for o in list(bpy.data.objects):
		bpy.data.objects.remove(o, do_unlink=True)
	scn = bpy.context.scene
	P = json.load(open(os.path.join(kit, "pieces2.json")))
	plan = json.load(open(plan_path))
	M = materials()
	tmpl = {}
	for f in sorted(os.listdir(kit)):
		if f.startswith("kit2__") and f.endswith(".fbx"):
			bpy.ops.import_scene.fbx(filepath=os.path.join(kit, f))
	for o in list(bpy.data.objects):
		if o.type == 'MESH' and "__" in o.name:
			bpy.context.view_layer.update()
			o.data.transform(o.matrix_world); o.matrix_world = Matrix.Identity(4)
			o.data.materials.clear()
			tmpl[o.name.split(".")[0]] = o
			o.hide_render = True; o.hide_viewport = True
	col = bpy.data.collections.new("V"); scn.collection.children.link(col)
	pieces = P["pieces"]; roles = P["roles"]
	n = 0
	for pl in P2.placements(plan, pieces):
		m = Matrix.Translation((pl["s"], pl["e"], pl.get("y", 0.0))) @ Matrix.Rotation(pl["phi"], 4, 'Z') @ Matrix.Diagonal((pl["sx"], pl.get("sy", 1.0), 1, 1))
		for s in pieces[pl["piece"]]["subs"]:
			t = tmpl.get(s["name"])
			if t is None or s["role"] in ("col", "roofcol"):
				continue
			ob = bpy.data.objects.new(s["name"], t.data); col.objects.link(ob)
			ob.matrix_world = m
			rgb = pl["colors"].get(s["role"], s["rgb"]) if s["recolor"] else s["rgb"]
			if s["recolor"] and s["role"] not in pl["colors"]:
				rgb = roles[s["role"]][1]
			ob.color = (*lin(rgb), 1)
			ob.material_slots and None
			ob.data.materials.append(M[s["role"]]) if not t.data.materials else None
			n += 1
	# every template's mesh wears its role's material (the colour comes from the object)
	for name, t in tmpl.items():
		role = None
		for pc in pieces.values():
			for s in pc["subs"]:
				if s["name"] == name:
					role = s["role"]
		if role and not t.data.materials:
			t.data.materials.append(M[role])
	# the ground, from the map's classes
	cls, _ = konoha_city.classify(map_path)
	gpath = os.path.join(out, "ground_4096.png")
	crop = ground_image(cls, gpath)
	R = 900.0
	bm = bmesh.new(); uv = bm.loops.layers.uv.verify()
	seg = 128
	ring = [bm.verts.new((R * math.cos(a), R * math.sin(a), 0)) for a in [i / seg * 2 * math.pi for i in range(seg)]]
	ctr = bm.verts.new((0, 0, 0))
	for i in range(seg):
		f = bm.faces.new((ctr, ring[i], ring[(i + 1) % seg]))
		for l in f.loops:
			l[uv].uv = ((l.vert.co.y + R) / (2 * R), 1 - (l.vert.co.x + R) / (2 * R))
	me = bpy.data.meshes.new("ground"); bm.to_mesh(me); bm.free()
	g = bpy.data.objects.new("ground", me); col.objects.link(g)
	def gmat(nt):
		b = bsdf(nt, .95)
		tx = nt.nodes.new("ShaderNodeTexImage"); tx.image = bpy.data.images.load(gpath); tx.interpolation = 'Cubic'
		nt.links.new(tx.outputs["Color"], b.inputs["Base Color"])
		return b
	g.data.materials.append(node_mat("groundm", gmat))
	# water: a glossy sheet over the water cells
	import cv2
	wm = (crop == 4).astype(np.uint8)
	cnts, _ = cv2.findContours(wm, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_SIMPLE)
	k = 2 * R / crop.shape[0]
	def water(nt):
		b = bsdf(nt, .05); b.inputs["Base Color"].default_value = (.04, .16, .18, 1)
		return b
	wmat = node_mat("water", water)
	for c in cnts:
		if cv2.contourArea(c) < 40:
			continue
		pts = c[:, 0, :]
		bm = bmesh.new()
		vs = [bm.verts.new((p[1] * k - R, p[0] * k - R, .35)) for p in pts[::2]]
		if len(vs) >= 3:
			try:
				bm.faces.new(vs); bmesh.ops.triangulate(bm, faces=bm.faces[:])
			except ValueError:
				pass
		me = bpy.data.meshes.new("w"); bm.to_mesh(me); bm.free()
		w = bpy.data.objects.new("water", me); col.objects.link(w); w.data.materials.append(wmat)
	# beyond the wall: grass, a forest ring, hills
	bm = bmesh.new(); bmesh.ops.create_circle(bm, cap_ends=True, segments=96, radius=4000)
	me = bpy.data.meshes.new("land"); bm.to_mesh(me); bm.free()
	land = bpy.data.objects.new("land", me); col.objects.link(land); land.location.z = -.2
	land.data.materials.append(node_mat("landm", lambda nt: textured(nt, _rgbsock(nt, (84, 118, 62)), .02, .5, "noise", .0)))
	rng = random.Random(9)
	trees = [s for s in tmpl if s.startswith("KTree")]
	for i in range(3500):
		a = rng.uniform(0, 2 * math.pi); r = 935 + abs(rng.gauss(0, 500))
		x, y = r * math.cos(a), r * math.sin(a)
		if -1 < math.cos(a) < 1 and abs(math.degrees(a) - 90) < 4 and r < 1300:
			continue
		t = rng.choice((0, 1, 1, 2))
		for s in pieces["KTree%d" % t]["subs"]:
			ob = bpy.data.objects.new(s["name"], tmpl[s["name"]].data); col.objects.link(ob)
			sc = rng.uniform(1.2, 2.2)
			ob.matrix_world = Matrix.Translation((x, y, 0)) @ Matrix.Rotation(rng.uniform(0, 6.3), 4, 'Z') @ Matrix.Scale(sc, 4)
			ob.color = (*lin(rng.choice(P2.LEAVES) if s["role"] == "leaf" else s["rgb"]), 1)
	for i in range(0):
		a = i / 14 * 2 * math.pi + .2
		bm = bmesh.new(); bmesh.ops.create_uvsphere(bm, u_segments=24, v_segments=12, radius=1)
		me = bpy.data.meshes.new("hill"); bm.to_mesh(me); bm.free()
		h = bpy.data.objects.new("hill", me); col.objects.link(h)
		h.location = (2900 * math.cos(a), 2900 * math.sin(a), -120)
		h.scale = (rng.uniform(700, 1100), rng.uniform(700, 1100), rng.uniform(260, 480))
		h.data.materials.append(node_mat("hillm%d" % i, lambda nt: textured(nt, _rgbsock(nt, (44, 74, 40)), .004, .5, "noise", 0)))
	# light: a low warm sun, a sky, a haze
	scn.render.engine = 'CYCLES'; scn.cycles.device = 'CPU'; scn.cycles.samples = samples
	scn.cycles.use_denoising = True
	scn.render.resolution_x, scn.render.resolution_y = W, Hh
	scn.view_settings.view_transform = 'AgX'; scn.view_settings.look = 'AgX - Medium High Contrast'; scn.view_settings.exposure = -.3
	wd = bpy.data.worlds.new("w"); scn.world = wd; wd.use_nodes = True
	nt = wd.node_tree
	sky = nt.nodes.new("ShaderNodeTexSky")
	try:
		sky.sky_type = 'NISHITA'
	except TypeError:
		pass
	sky.sun_elevation = math.radians(22); sky.sun_rotation = math.radians(208)
	try:
		sky.dust_density = 2.5; sky.air_density = 1.2
	except AttributeError:
		pass
	nt.links.new(sky.outputs["Color"], nt.nodes["Background"].inputs["Color"])
	nt.nodes["Background"].inputs["Strength"].default_value = .22
	sun = bpy.data.objects.new("sun", bpy.data.lights.new("sun", 'SUN')); scn.collection.objects.link(sun)
	sun.data.energy = 3.2; sun.data.color = (1.0, .86, .68); sun.data.angle = math.radians(1.5)
	sun.rotation_euler = (math.radians(68), 0, math.radians(208 + 90))
	# the haze: a bounded box of thin warm volume (a world volume would swallow the sun)
	bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1)
	me = bpy.data.meshes.new("haze"); bm.to_mesh(me); bm.free()
	hz = bpy.data.objects.new("haze", me); col.objects.link(hz)
	hz.scale = (6000, 6000, 700); hz.location = (0, 0, 340)
	def haze(nt2):
		v = nt2.nodes.new("ShaderNodeVolumePrincipled"); v.inputs["Density"].default_value = .00002
		v.inputs["Color"].default_value = (1.0, .88, .74, 1)
		return v
	hm = bpy.data.materials.new("hazem"); hm.use_nodes = True
	for nn in list(hm.node_tree.nodes):
		hm.node_tree.nodes.remove(nn)
	o2 = hm.node_tree.nodes.new("ShaderNodeOutputMaterial")
	hm.node_tree.links.new(haze(hm.node_tree).outputs[0], o2.inputs["Volume"])
	hz.data.materials.append(hm)
	cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); scn.collection.objects.link(cam); scn.camera = cam
	cam.data.clip_end = 12000
	views = {
		"aerial": ((760, 1350, 820), (40, -120, 0), 30),
		"gate": ((40, 1020, 60), (0, 500, 34), 22),
		"street": None,
		"avenue": ((14, 560, 10), (0, -300, 40), 20),
		"kage": ((160, -330, 70), (0, -760, 60), 26),
	}
	if view == "street":
		# a residential street: the first string of lanterns found, seen from 6 studs high down the street
		st = [p for p in P2.placements(plan, pieces) if p["piece"] == "KCable"]
		bpy.context.view_layer.update()
		dg = bpy.context.evaluated_depsgraph_get()
		pick = int(os.environ.get("KK_STREET", "0"))
		found = []
		for p in st:
			ang = p["phi"]
			for sgn in (1, -1):
				ux, uy = sgn * math.cos(ang + math.pi / 2), sgn * math.sin(ang + math.pi / 2)
				loc = Vector((p["s"] + ux * 34, p["e"] + uy * 34, 6)); tgt = Vector((p["s"] - ux * 60, p["e"] - uy * 60, 12))
				d = (tgt - loc)
				hit = scn.ray_cast(dg, loc, d.normalized(), distance=d.length)[0]
				back = scn.ray_cast(dg, loc, -d.normalized(), distance=4)[0]
				if not hit and not back:
					found.append((loc, tgt))
		loc, tgt = found[min(pick, len(found) - 1)]
		print("street views", len(found))
		lens = 20
	else:
		loc, tgt, lens = Vector(views[view][0]), Vector(views[view][1]), views[view][2]
	cam.location = loc; cam.data.lens = lens
	cam.rotation_euler = (tgt - loc).to_track_quat('-Z', 'Y').to_euler()
	scn.render.filepath = os.path.join(out, view + ".png")
	print("objects", n)
	bpy.ops.render.render(write_still=True)


def _rgbsock(nt, rgb):
	r = nt.nodes.new("ShaderNodeRGB"); r.outputs[0].default_value = (*lin(rgb), 1)
	return r.outputs[0]


if __name__ == "__main__":
	a = sys.argv[1:]
	extra = [int(x) for x in a[5:8]] if len(a) > 5 else []
	build(a[0], a[1], a[2], a[3], a[4], *extra)
